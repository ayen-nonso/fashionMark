;; title: fashionMark
;; version: 1.0.0
;; summary: Fashion Design IP Registry
;; description: Registers unique fashion design blueprints as on-chain IP assets,
;;              facilitating the detection of synthetic knockoffs by tracking registered design hashes.

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-DESIGN-ALREADY-REGISTERED (err u101))
(define-constant ERR-DESIGN-NOT-FOUND (err u102))
(define-constant ERR-INVALID-DESIGN-HASH (err u103))
(define-constant ERR-TRANSFER-NOT-ALLOWED (err u104))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data structure for fashion design registration
(define-map design-registry
    { design-hash: (buff 32) }
    {
        owner: principal,
        designer-name: (string-ascii 100),
        design-name: (string-ascii 100),
        description: (string-utf8 500),
        registration-block: uint,
        category: (string-ascii 50)
    }
)

;; Map to track all designs by owner
(define-map owner-designs
    { owner: principal, design-hash: (buff 32) }
    { registered: bool }
)

;; Counter for total registered designs
(define-data-var total-designs uint u0)

;; Public function to register a new fashion design
(define-public (register-design
    (design-hash (buff 32))
    (designer-name (string-ascii 100))
    (design-name (string-ascii 100))
    (description (string-utf8 500))
    (category (string-ascii 50)))
    (let
        (
            (existing-design (map-get? design-registry { design-hash: design-hash }))
        )
        ;; Check if design hash is already registered
        (asserts! (is-none existing-design) ERR-DESIGN-ALREADY-REGISTERED)

        ;; Register the design
        (map-set design-registry
            { design-hash: design-hash }
            {
                owner: tx-sender,
                designer-name: designer-name,
                design-name: design-name,
                description: description,
                registration-block: stacks-block-height,
                category: category
            }
        )

        ;; Track design by owner
        (map-set owner-designs
            { owner: tx-sender, design-hash: design-hash }
            { registered: true }
        )

        ;; Increment total designs counter
        (var-set total-designs (+ (var-get total-designs) u1))

        (ok true)
    )
)

;; Public function to transfer design ownership
(define-public (transfer-design
    (design-hash (buff 32))
    (new-owner principal))
    (let
        (
            (design-data (unwrap! (map-get? design-registry { design-hash: design-hash }) ERR-DESIGN-NOT-FOUND))
        )
        ;; Verify caller is the current owner
        (asserts! (is-eq tx-sender (get owner design-data)) ERR-NOT-AUTHORIZED)

        ;; Remove from old owner's tracking
        (map-delete owner-designs { owner: tx-sender, design-hash: design-hash })

        ;; Update design registry with new owner
        (map-set design-registry
            { design-hash: design-hash }
            (merge design-data { owner: new-owner })
        )

        ;; Add to new owner's tracking
        (map-set owner-designs
            { owner: new-owner, design-hash: design-hash }
            { registered: true }
        )

        (ok true)
    )
)

;; Read-only function to verify if a design hash is registered
(define-read-only (is-design-registered (design-hash (buff 32)))
    (is-some (map-get? design-registry { design-hash: design-hash }))
)

;; Read-only function to get design details
(define-read-only (get-design-info (design-hash (buff 32)))
    (map-get? design-registry { design-hash: design-hash })
)

;; Read-only function to get design owner
(define-read-only (get-design-owner (design-hash (buff 32)))
    (match (map-get? design-registry { design-hash: design-hash })
        design-data (some (get owner design-data))
        none
    )
)

;; Read-only function to verify design ownership
(define-read-only (verify-ownership (design-hash (buff 32)) (claimed-owner principal))
    (match (map-get? design-registry { design-hash: design-hash })
        design-data (is-eq (get owner design-data) claimed-owner)
        false
    )
)

;; Read-only function to check if an owner has registered a specific design
(define-read-only (has-owner-registered-design (owner principal) (design-hash (buff 32)))
    (default-to false
        (get registered (map-get? owner-designs { owner: owner, design-hash: design-hash }))
    )
)

;; Read-only function to get total number of registered designs
(define-read-only (get-total-designs)
    (ok (var-get total-designs))
)

;; Read-only function to detect potential knockoffs by checking if design hash exists
(define-read-only (detect-knockoff (suspect-design-hash (buff 32)))
    (let
        (
            (original-design (map-get? design-registry { design-hash: suspect-design-hash }))
        )
        (match original-design
            design-data
                (ok {
                    is-registered: true,
                    original-owner: (get owner design-data),
                    design-name: (get design-name design-data),
                    registration-block: (get registration-block design-data)
                })
            (ok {
                is-registered: false,
                original-owner: CONTRACT-OWNER,
                design-name: "",
                registration-block: u0
            })
        )
    )
)

;; Read-only function to get registration timestamp (block height)
(define-read-only (get-registration-block (design-hash (buff 32)))
    (match (map-get? design-registry { design-hash: design-hash })
        design-data (some (get registration-block design-data))
        none
    )
)

;; Read-only function to get design category
(define-read-only (get-design-category (design-hash (buff 32)))
    (match (map-get? design-registry { design-hash: design-hash })
        design-data (some (get category design-data))
        none
    )
)
