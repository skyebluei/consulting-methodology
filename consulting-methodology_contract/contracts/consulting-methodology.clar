;; title: consulting-methodology
;; version: 1.0.0
;; summary: IP registry for consulting frameworks and advisory methods
;; description: This contract provides a decentralized registry for protecting
;;              intellectual property rights of consulting frameworks, methodologies,
;;              and advisory methods on the Stacks blockchain.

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
(define-data-var registry-counter uint u0)

;; data maps
;;

;; Main registry mapping methodology ID to details
(define-map methodologies
  { methodology-id: uint }
  {
    owner: principal,
    title: (string-ascii 256),
    description: (string-utf8 1024),
    category: (string-ascii 64),
    registered-at: uint,
    updated-at: uint,
    active: bool
  }
)

;; Mapping from owner to their methodology IDs
(define-map owner-methodologies
  { owner: principal, methodology-id: uint }
  { exists: bool }
)

;; Mapping for methodology hash verification (prevents duplicates)
(define-map methodology-hashes
  { content-hash: (buff 32) }
  { methodology-id: uint }
)

;; Licensing information
(define-map licenses
  { methodology-id: uint }
  {
    license-type: (string-ascii 64),
    terms: (string-utf8 512),
    royalty-percentage: uint,
    active: bool
  }
)

;; public functions
;;

;; Register a new consulting methodology
(define-public (register-methodology
  (title (string-ascii 256))
  (description (string-utf8 1024))
  (category (string-ascii 64))
  (content-hash (buff 32)))
  (let
    (
      (methodology-id (+ (var-get registry-counter) u1))
    )
    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)

    ;; Check if hash already exists
    (asserts! (is-none (map-get? methodology-hashes { content-hash: content-hash }))
              err-already-exists)

    ;; Register the methodology
    (map-set methodologies
      { methodology-id: methodology-id }
      {
        owner: tx-sender,
        title: title,
        description: description,
        category: category,
        registered-at: block-height,
        updated-at: block-height,
        active: true
      }
    )

    ;; Map owner to methodology
    (map-set owner-methodologies
      { owner: tx-sender, methodology-id: methodology-id }
      { exists: true }
    )

    ;; Register content hash
    (map-set methodology-hashes
      { content-hash: content-hash }
      { methodology-id: methodology-id }
    )

    ;; Increment counter
    (var-set registry-counter methodology-id)

    (ok methodology-id)
  )
)

;; Update methodology details (owner only)
(define-public (update-methodology
  (methodology-id uint)
  (title (string-ascii 256))
  (description (string-utf8 1024))
  (category (string-ascii 64)))
  (let
    (
      (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id })
                            err-not-found))
    )
    ;; Check ownership
    (asserts! (is-eq (get owner methodology) tx-sender) err-unauthorized)

    ;; Validate inputs
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)

    ;; Update methodology
    (map-set methodologies
      { methodology-id: methodology-id }
      (merge methodology {
        title: title,
        description: description,
        category: category,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

;; Set license for a methodology
(define-public (set-license
  (methodology-id uint)
  (license-type (string-ascii 64))
  (terms (string-utf8 512))
  (royalty-percentage uint))
  (let
    (
      (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id })
                            err-not-found))
    )
    ;; Check ownership
    (asserts! (is-eq (get owner methodology) tx-sender) err-unauthorized)

    ;; Validate royalty percentage (max 100%)
    (asserts! (<= royalty-percentage u100) err-invalid-input)

    ;; Set license
    (map-set licenses
      { methodology-id: methodology-id }
      {
        license-type: license-type,
        terms: terms,
        royalty-percentage: royalty-percentage,
        active: true
      }
    )

    (ok true)
  )
)

;; Deactivate a methodology (soft delete)
(define-public (deactivate-methodology (methodology-id uint))
  (let
    (
      (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id })
                            err-not-found))
    )
    ;; Check ownership
    (asserts! (is-eq (get owner methodology) tx-sender) err-unauthorized)

    ;; Deactivate
    (map-set methodologies
      { methodology-id: methodology-id }
      (merge methodology { active: false, updated-at: block-height })
    )

    (ok true)
  )
)

;; Reactivate a methodology
(define-public (reactivate-methodology (methodology-id uint))
  (let
    (
      (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id })
                            err-not-found))
    )
    ;; Check ownership
    (asserts! (is-eq (get owner methodology) tx-sender) err-unauthorized)

    ;; Reactivate
    (map-set methodologies
      { methodology-id: methodology-id }
      (merge methodology { active: true, updated-at: block-height })
    )

    (ok true)
  )
)

;; Transfer ownership of a methodology
(define-public (transfer-methodology (methodology-id uint) (new-owner principal))
  (let
    (
      (methodology (unwrap! (map-get? methodologies { methodology-id: methodology-id })
                            err-not-found))
    )
    ;; Check ownership
    (asserts! (is-eq (get owner methodology) tx-sender) err-unauthorized)

    ;; Remove from old owner's mapping
    (map-delete owner-methodologies
      { owner: tx-sender, methodology-id: methodology-id }
    )

    ;; Add to new owner's mapping
    (map-set owner-methodologies
      { owner: new-owner, methodology-id: methodology-id }
      { exists: true }
    )

    ;; Update methodology owner
    (map-set methodologies
      { methodology-id: methodology-id }
      (merge methodology { owner: new-owner, updated-at: block-height })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get methodology details
(define-read-only (get-methodology (methodology-id uint))
  (map-get? methodologies { methodology-id: methodology-id })
)

;; Get license details
(define-read-only (get-license (methodology-id uint))
  (map-get? licenses { methodology-id: methodology-id })
)

;; Check if user owns a specific methodology
(define-read-only (is-owner (owner principal) (methodology-id uint))
  (match (map-get? methodologies { methodology-id: methodology-id })
    methodology (is-eq (get owner methodology) owner)
    false
  )
)

;; Get methodology by content hash
(define-read-only (get-methodology-by-hash (content-hash (buff 32)))
  (map-get? methodology-hashes { content-hash: content-hash })
)

;; Get total registered methodologies count
(define-read-only (get-registry-count)
  (ok (var-get registry-counter))
)

;; Check if methodology is active
(define-read-only (is-active (methodology-id uint))
  (match (map-get? methodologies { methodology-id: methodology-id })
    methodology (get active methodology)
    false
  )
)

;; private functions
;;
