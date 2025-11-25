;; title: ChemFormula
;; version: 1.0.0
;; summary: IP Registry for Chemical Compound Formulas
;; description: A smart contract for tokenizing and registering chemical compound formulas
;; as intellectual property on the Stacks blockchain. Enables users to claim ownership of
;; chemical formulas and transfer IP rights.

;; traits
;;

;; token definitions
;; NFT for representing unique chemical formula IP
(define-non-fungible-token chem-formula-ip uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-formula-exists (err u102))
(define-constant err-formula-not-found (err u103))
(define-constant err-invalid-formula (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var formula-id-nonce uint u0)

;; data maps
;;
;; Map formula hash to token ID
(define-map formula-to-token
    (buff 32)
    uint
)

;; Map token ID to formula metadata
(define-map token-metadata
    uint
    {
        formula: (string-ascii 256),
        compound-name: (string-ascii 128),
        registered-at: uint,
        registrant: principal
    }
)

;; Map to track verification status (for future expansion)
(define-map formula-verified
    uint
    bool
)

;; public functions
;;

;; Register a new chemical formula as IP
(define-public (register-formula (formula (string-ascii 256)) (compound-name (string-ascii 128)))
    (let
        (
            (formula-buff (unwrap-panic (as-max-len? (unwrap-panic (to-consensus-buff? formula)) u1024)))
            (formula-hash (sha256 formula-buff))
            (new-token-id (+ (var-get formula-id-nonce) u1))
        )
        ;; Check if formula is not empty
        (asserts! (> (len formula) u0) err-invalid-formula)

        ;; Check if formula hasn't been registered before
        (asserts! (is-none (map-get? formula-to-token formula-hash)) err-formula-exists)

        ;; Mint the NFT to the caller
        (try! (nft-mint? chem-formula-ip new-token-id tx-sender))

        ;; Store formula-to-token mapping
        (map-set formula-to-token formula-hash new-token-id)

        ;; Store token metadata
        (map-set token-metadata new-token-id {
            formula: formula,
            compound-name: compound-name,
            registered-at: stacks-block-height,
            registrant: tx-sender
        })

        ;; Set initial verification status to false
        (map-set formula-verified new-token-id false)

        ;; Increment nonce
        (var-set formula-id-nonce new-token-id)

        ;; Return the new token ID
        (ok new-token-id)
    )
)

;; Transfer IP ownership to another principal
(define-public (transfer-ip (token-id uint) (recipient principal))
    (let
        (
            (token-owner (unwrap! (nft-get-owner? chem-formula-ip token-id) err-formula-not-found))
        )
        ;; Verify caller is the token owner
        (asserts! (is-eq tx-sender token-owner) err-not-token-owner)

        ;; Transfer the NFT
        (try! (nft-transfer? chem-formula-ip token-id tx-sender recipient))

        (ok true)
    )
)

;; Verify a formula (admin function for future expansion)
(define-public (verify-formula (token-id uint))
    (begin
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Check if token exists
        (asserts! (is-some (map-get? token-metadata token-id)) err-formula-not-found)

        ;; Set verification status
        (map-set formula-verified token-id true)

        (ok true)
    )
)

;; read only functions
;;

;; Get the owner of a formula token
(define-read-only (get-formula-owner (token-id uint))
    (ok (nft-get-owner? chem-formula-ip token-id))
)

;; Get formula metadata by token ID
(define-read-only (get-formula-metadata (token-id uint))
    (ok (map-get? token-metadata token-id))
)

;; Check if a formula is already registered
(define-read-only (is-formula-registered (formula (string-ascii 256)))
    (let
        (
            (formula-buff (unwrap-panic (as-max-len? (unwrap-panic (to-consensus-buff? formula)) u1024)))
            (formula-hash (sha256 formula-buff))
        )
        (ok (is-some (map-get? formula-to-token formula-hash)))
    )
)

;; Get token ID for a specific formula
(define-read-only (get-token-by-formula (formula (string-ascii 256)))
    (let
        (
            (formula-buff (unwrap-panic (as-max-len? (unwrap-panic (to-consensus-buff? formula)) u1024)))
            (formula-hash (sha256 formula-buff))
        )
        (ok (map-get? formula-to-token formula-hash))
    )
)

;; Check verification status
(define-read-only (is-formula-verified (token-id uint))
    (ok (default-to false (map-get? formula-verified token-id)))
)

;; Get the current formula ID nonce (total registered formulas)
(define-read-only (get-total-formulas)
    (ok (var-get formula-id-nonce))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
