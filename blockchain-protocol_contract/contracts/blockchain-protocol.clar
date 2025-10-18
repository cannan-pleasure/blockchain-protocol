
;; title: blockchain-protocol
;; version: 1.0.0
;; summary: IP registry for blockchain consensus mechanisms and protocol innovation
;; description: This contract manages intellectual property registration for blockchain protocols,
;; consensus mechanisms, and related innovations. It allows creators to register their IP,
;; transfer ownership, and maintain a transparent record of blockchain protocol innovations.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
;;
(define-data-var ip-registry-nonce uint u0)

;; data maps
;;
;; Main IP registry map: stores protocol IP information
(define-map ip-registry
  { ip-id: uint }
  {
    owner: principal,
    protocol-name: (string-ascii 100),
    description: (string-utf8 500),
    protocol-type: (string-ascii 50),
    consensus-mechanism: (string-ascii 100),
    timestamp: uint,
    active: bool
  }
)

;; Index map: lookup IP by owner
(define-map owner-ips
  { owner: principal, ip-id: uint }
  { exists: bool }
)

;; Protocol name index: prevent duplicate protocol names
(define-map protocol-names
  { protocol-name: (string-ascii 100) }
  { ip-id: uint }
)

;; IP metadata map: additional technical details
(define-map ip-metadata
  { ip-id: uint }
  {
    license-type: (string-ascii 50),
    technical-paper-hash: (optional (buff 32)),
    github-repository: (optional (string-ascii 200)),
    patent-pending: bool
  }
)

;; public functions
;;

;; Register a new blockchain protocol IP
(define-public (register-ip
    (protocol-name (string-ascii 100))
    (description (string-utf8 500))
    (protocol-type (string-ascii 50))
    (consensus-mechanism (string-ascii 100))
    (license-type (string-ascii 50)))
  (let
    (
      (new-ip-id (+ (var-get ip-registry-nonce) u1))
    )
    ;; Validate inputs
    (asserts! (> (len protocol-name) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (> (len protocol-type) u0) err-invalid-input)

    ;; Check if protocol name already exists
    (asserts! (is-none (map-get? protocol-names { protocol-name: protocol-name })) err-already-exists)

    ;; Store IP registration
    (map-set ip-registry
      { ip-id: new-ip-id }
      {
        owner: tx-sender,
        protocol-name: protocol-name,
        description: description,
        protocol-type: protocol-type,
        consensus-mechanism: consensus-mechanism,
        timestamp: block-height,
        active: true
      }
    )

    ;; Store metadata
    (map-set ip-metadata
      { ip-id: new-ip-id }
      {
        license-type: license-type,
        technical-paper-hash: none,
        github-repository: none,
        patent-pending: false
      }
    )

    ;; Update indices
    (map-set owner-ips
      { owner: tx-sender, ip-id: new-ip-id }
      { exists: true }
    )

    (map-set protocol-names
      { protocol-name: protocol-name }
      { ip-id: new-ip-id }
    )

    ;; Increment nonce
    (var-set ip-registry-nonce new-ip-id)

    (ok new-ip-id)
  )
)

;; Update IP metadata
(define-public (update-metadata
    (ip-id uint)
    (technical-paper-hash (optional (buff 32)))
    (github-repository (optional (string-ascii 200)))
    (patent-pending bool))
  (let
    (
      (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
      (metadata (unwrap! (map-get? ip-metadata { ip-id: ip-id }) err-not-found))
    )
    ;; Only owner can update
    (asserts! (is-eq tx-sender (get owner ip-data)) err-unauthorized)

    ;; Update metadata
    (ok (map-set ip-metadata
      { ip-id: ip-id }
      {
        license-type: (get license-type metadata),
        technical-paper-hash: technical-paper-hash,
        github-repository: github-repository,
        patent-pending: patent-pending
      }
    ))
  )
)

;; Transfer IP ownership
(define-public (transfer-ip (ip-id uint) (new-owner principal))
  (let
    (
      (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
    )
    ;; Only current owner can transfer
    (asserts! (is-eq tx-sender (get owner ip-data)) err-unauthorized)

    ;; Update owner in registry
    (map-set ip-registry
      { ip-id: ip-id }
      (merge ip-data { owner: new-owner })
    )

    ;; Update owner index
    (map-delete owner-ips { owner: tx-sender, ip-id: ip-id })
    (map-set owner-ips
      { owner: new-owner, ip-id: ip-id }
      { exists: true }
    )

    (ok true)
  )
)

;; Deactivate an IP registration
(define-public (deactivate-ip (ip-id uint))
  (let
    (
      (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
    )
    ;; Only owner can deactivate
    (asserts! (is-eq tx-sender (get owner ip-data)) err-unauthorized)

    (ok (map-set ip-registry
      { ip-id: ip-id }
      (merge ip-data { active: false })
    ))
  )
)

;; Reactivate an IP registration
(define-public (reactivate-ip (ip-id uint))
  (let
    (
      (ip-data (unwrap! (map-get? ip-registry { ip-id: ip-id }) err-not-found))
    )
    ;; Only owner can reactivate
    (asserts! (is-eq tx-sender (get owner ip-data)) err-unauthorized)

    (ok (map-set ip-registry
      { ip-id: ip-id }
      (merge ip-data { active: true })
    ))
  )
)

;; read only functions
;;

;; Get IP registration details
(define-read-only (get-ip-details (ip-id uint))
  (ok (map-get? ip-registry { ip-id: ip-id }))
)

;; Get IP metadata
(define-read-only (get-ip-metadata (ip-id uint))
  (ok (map-get? ip-metadata { ip-id: ip-id }))
)

;; Get IP ID by protocol name
(define-read-only (get-ip-by-protocol-name (protocol-name (string-ascii 100)))
  (ok (map-get? protocol-names { protocol-name: protocol-name }))
)

;; Check if an address owns a specific IP
(define-read-only (check-ownership (owner principal) (ip-id uint))
  (ok (map-get? owner-ips { owner: owner, ip-id: ip-id }))
)

;; Get current registry nonce (total registered IPs)
(define-read-only (get-total-registrations)
  (ok (var-get ip-registry-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;

