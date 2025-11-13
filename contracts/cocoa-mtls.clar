;; title: cocoa-mtls
;; version:
;; summary:
;; description:
;; cocoa-mtls: Sweet mutual TLS with zero-config cert rotation
;; This contract manages certificate lifecycle and mTLS policies for service mesh

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-CERTIFICATE-NOT-FOUND (err u101))
(define-constant ERR-CERTIFICATE-EXPIRED (err u102))
(define-constant ERR-CERTIFICATE-REVOKED (err u103))
(define-constant ERR-INVALID-CERTIFICATE (err u104))
(define-constant ERR-SERVICE-NOT-FOUND (err u105))
(define-constant ERR-DUPLICATE-CERTIFICATE (err u106))
(define-constant ERR-ROTATION-NOT-DUE (err u107))

;; Certificate validity period (in blocks - approximately 30 days)
(define-constant CERT-VALIDITY-BLOCKS u4320)

;; Auto-rotation threshold (90% of validity period)
(define-constant ROTATION-THRESHOLD u3888)

;; Data Variables
(define-data-var certificate-counter uint u0)

;; Data Maps

;; Service registry - maps service name to owner principal
(define-map services
  { service-name: (string-ascii 64) }
  {
    owner: principal,
    registered-at: uint,
    is-active: bool
  }
)

;; Certificate registry - stores certificate metadata
(define-map certificates
  { cert-id: uint }
  {
    service-name: (string-ascii 64),
    cert-hash: (buff 32),
    issued-at: uint,
    expires-at: uint,
    is-revoked: bool,
    issuer: principal
  }
)

;; Active certificate mapping - maps service to current active certificate
(define-map active-certificates
  { service-name: (string-ascii 64) }
  { cert-id: uint }
)

;; Certificate history - tracks all certificates for a service
(define-map certificate-history
  { service-name: (string-ascii 64), index: uint }
  { cert-id: uint }
)

;; Service certificate count
(define-map service-cert-count
  { service-name: (string-ascii 64) }
  { count: uint }
)

;; Trust relationships between services
(define-map trust-relationships
  { from-service: (string-ascii 64), to-service: (string-ascii 64) }
  { is-trusted: bool, established-at: uint }
)

;; Read-only functions

;; Get certificate details
(define-read-only (get-certificate (cert-id uint))
  (map-get? certificates { cert-id: cert-id })
)

;; Get active certificate for a service
(define-read-only (get-active-certificate (service-name (string-ascii 64)))
  (match (map-get? active-certificates { service-name: service-name })
    active-cert (map-get? certificates { cert-id: (get cert-id active-cert) })
    none
  )
)

;; Check if certificate is valid
(define-read-only (is-certificate-valid (cert-id uint))
  (match (map-get? certificates { cert-id: cert-id })
    cert
      (and
        (not (get is-revoked cert))
        (<= stacks-block-height (get expires-at cert))
      )
    false
  )
)

;; Check if rotation is due for a certificate
(define-read-only (is-rotation-due (cert-id uint))
  (match (map-get? certificates { cert-id: cert-id })
    cert
      (let
        (
          (age (- stacks-block-height (get issued-at cert)))
        )
        (>= age ROTATION-THRESHOLD)
      )
    false
  )
)

;; Get service information
(define-read-only (get-service (service-name (string-ascii 64)))
  (map-get? services { service-name: service-name })
)

;; Check if services have trust relationship
(define-read-only (is-trusted (from-service (string-ascii 64)) (to-service (string-ascii 64)))
  (default-to false
    (get is-trusted (map-get? trust-relationships { from-service: from-service, to-service: to-service }))
  )
)

;; Get certificate status
(define-read-only (get-certificate-status (cert-id uint))
  (match (map-get? certificates { cert-id: cert-id })
    cert
      (ok {
        is-valid: (is-certificate-valid cert-id),
        is-revoked: (get is-revoked cert),
        is-expired: (> stacks-block-height (get expires-at cert)),
        rotation-due: (is-rotation-due cert-id),
        blocks-until-expiry: (- (get expires-at cert) stacks-block-height)
      })
    ERR-CERTIFICATE-NOT-FOUND
  )
)

;; Public functions

;; Register a new service
(define-public (register-service (service-name (string-ascii 64)))
  (let
    (
      (existing-service (map-get? services { service-name: service-name }))
    )
    (asserts! (is-none existing-service) ERR-DUPLICATE-CERTIFICATE)
    (ok (map-set services
      { service-name: service-name }
      {
        owner: tx-sender,
        registered-at: stacks-block-height,
        is-active: true
      }
    ))
  )
)

;; Register a new certificate for a service
(define-public (register-certificate (service-name (string-ascii 64)) (cert-hash (buff 32)))
  (let
    (
      (service (unwrap! (map-get? services { service-name: service-name }) ERR-SERVICE-NOT-FOUND))
      (new-cert-id (+ (var-get certificate-counter) u1))
      (issued-at stacks-block-height)
      (expires-at (+ stacks-block-height CERT-VALIDITY-BLOCKS))
    )
    (asserts! (is-eq tx-sender (get owner service)) ERR-NOT-AUTHORIZED)
    
    ;; Create new certificate
    (map-set certificates
      { cert-id: new-cert-id }
      {
        service-name: service-name,
        cert-hash: cert-hash,
        issued-at: issued-at,
        expires-at: expires-at,
        is-revoked: false,
        issuer: tx-sender
      }
    )
    
    ;; Set as active certificate
    (map-set active-certificates
      { service-name: service-name }
      { cert-id: new-cert-id }
    )
    
    ;; Update certificate history
    (let
      (
        (current-count (default-to u0 (get count (map-get? service-cert-count { service-name: service-name }))))
      )
      (map-set certificate-history
        { service-name: service-name, index: current-count }
        { cert-id: new-cert-id }
      )
      (map-set service-cert-count
        { service-name: service-name }
        { count: (+ current-count u1) }
      )
    )
    
    ;; Increment counter
    (var-set certificate-counter new-cert-id)
    
    (ok new-cert-id)
  )
)

;; Rotate certificate - issue new certificate and revoke old one
(define-public (rotate-certificate (service-name (string-ascii 64)) (new-cert-hash (buff 32)))
  (let
    (
      (service (unwrap! (map-get? services { service-name: service-name }) ERR-SERVICE-NOT-FOUND))
      (active-cert-data (unwrap! (map-get? active-certificates { service-name: service-name }) ERR-CERTIFICATE-NOT-FOUND))
      (old-cert-id (get cert-id active-cert-data))
    )
    (asserts! (is-eq tx-sender (get owner service)) ERR-NOT-AUTHORIZED)
    (asserts! (is-rotation-due old-cert-id) ERR-ROTATION-NOT-DUE)
    
    ;; Revoke old certificate
    (match (map-get? certificates { cert-id: old-cert-id })
      old-cert
        (map-set certificates
          { cert-id: old-cert-id }
          (merge old-cert { is-revoked: true })
        )
      false
    )
    
    ;; Register new certificate
    (register-certificate service-name new-cert-hash)
  )
)

;; Revoke a certificate
(define-public (revoke-certificate (cert-id uint))
  (let
    (
      (cert (unwrap! (map-get? certificates { cert-id: cert-id }) ERR-CERTIFICATE-NOT-FOUND))
      (service (unwrap! (map-get? services { service-name: (get service-name cert) }) ERR-SERVICE-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner service)) ERR-NOT-AUTHORIZED)
    (ok (map-set certificates
      { cert-id: cert-id }
      (merge cert { is-revoked: true })
    ))
  )
)

;; Establish trust relationship between services
(define-public (establish-trust (from-service (string-ascii 64)) (to-service (string-ascii 64)))
  (let
    (
      (service (unwrap! (map-get? services { service-name: from-service }) ERR-SERVICE-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner service)) ERR-NOT-AUTHORIZED)
    (ok (map-set trust-relationships
      { from-service: from-service, to-service: to-service }
      { is-trusted: true, established-at: stacks-block-height }
    ))
  )
)

;; Revoke trust relationship
(define-public (revoke-trust (from-service (string-ascii 64)) (to-service (string-ascii 64)))
  (let
    (
      (service (unwrap! (map-get? services { service-name: from-service }) ERR-SERVICE-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner service)) ERR-NOT-AUTHORIZED)
    (ok (map-set trust-relationships
      { from-service: from-service, to-service: to-service }
      { is-trusted: false, established-at: stacks-block-height }
    ))
  )
)

;; Verify service identity using certificate
(define-public (verify-identity (service-name (string-ascii 64)) (cert-hash (buff 32)))
  (let
    (
      (active-cert (unwrap! (get-active-certificate service-name) ERR-CERTIFICATE-NOT-FOUND))
    )
    (asserts! (is-eq (get cert-hash active-cert) cert-hash) ERR-INVALID-CERTIFICATE)
    (asserts! (not (get is-revoked active-cert)) ERR-CERTIFICATE-REVOKED)
    (asserts! (<= stacks-block-height (get expires-at active-cert)) ERR-CERTIFICATE-EXPIRED)
    (ok true)
  )
)
