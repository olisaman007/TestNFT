;; Test NFT Contract for Marketplace Testing
;; SIP-009 compliant NFT implementation

(impl-trait 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9.nft-trait.nft-trait)

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_TOKEN_OWNER (err u101))
(define-constant ERR_TOKEN_NOT_FOUND (err u102))
(define-constant ERR_INVALID_RECIPIENT (err u103))
(define-constant ERR_INVALID_METADATA (err u104))

;; Define NFT with proper naming
(define-non-fungible-token clarity-test-nft uint)

;; Data variables
(define-data-var last-token-id uint u0)
(define-data-var contract-uri (string-ascii 256) "https://api.example.com/nft-contract")

;; Data maps
(define-map token-metadata uint {
  name: (string-ascii 64),
  description: (string-ascii 256),
  image: (string-ascii 256),
  creator: principal
})

;; --- Private Helper Functions ---
(define-private (validate-metadata (name (string-ascii 64)) (description (string-ascii 256)) (image (string-ascii 256)))
  (and 
    (> (len name) u0)
    (> (len description) u0)
    (> (len image) u0)
  )
)

(define-private (validate-principal (recipient principal))
  (not (is-eq recipient 'SP000000000000000000002Q6VF78))
)

;; --- Public and Read-Only Functions (SIP-009) ---

(define-public (mint (recipient principal) (name (string-ascii 64)) (description (string-ascii 256)) (image (string-ascii 256)))
  (let ((token-id (+ (var-get last-token-id) u1)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
      (asserts! (validate-principal recipient) ERR_INVALID_RECIPIENT)
      (asserts! (validate-metadata name description image) ERR_INVALID_METADATA)
      (try! (nft-mint? clarity-test-nft token-id recipient))
      (map-set token-metadata token-id {
        name: name,
        description: description,
        image: image,
        creator: tx-sender
      })
      (var-set last-token-id token-id)
      (ok token-id)
    )
  )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR_NOT_TOKEN_OWNER)
    (asserts! (is-some (nft-get-owner? clarity-test-nft token-id)) ERR_TOKEN_NOT_FOUND)
    (asserts! (validate-principal recipient) ERR_INVALID_RECIPIENT)
    (nft-transfer? clarity-test-nft token-id sender recipient)
  )
)

(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? clarity-test-nft token-id))
)

(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (if (is-some (nft-get-owner? clarity-test-nft token-id))
    (ok (some (var-get contract-uri)))
    (ok none)
  )
)

;; --- Additional Functions ---

(define-public (burn (token-id uint))
  (begin
    (asserts! (is-eq (some tx-sender) (nft-get-owner? clarity-test-nft token-id)) ERR_NOT_TOKEN_OWNER)
    (asserts! (is-some (nft-get-owner? clarity-test-nft token-id)) ERR_TOKEN_NOT_FOUND)
    (map-delete token-metadata token-id)
    (nft-burn? clarity-test-nft token-id tx-sender)
  )
)

(define-read-only (get-token-metadata (token-id uint))
  (map-get? token-metadata token-id)
)

(define-read-only (get-contract-uri)
  (ok (var-get contract-uri))
)

(define-public (batch-mint (recipients (list 10 principal)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (fold batch-mint-helper recipients (ok u0))
  )
)

(define-private (batch-mint-helper (recipient principal) (acc (response uint uint)))
  (match acc
    success-val 
      (let ((token-id (+ (var-get last-token-id) u1)))
        (begin
          (asserts! (validate-principal recipient) ERR_INVALID_RECIPIENT)
          (try! (nft-mint? clarity-test-nft token-id recipient))
          (map-set token-metadata token-id {
            name: "Batch NFT",
            description: "Batch minted NFT for testing",
            image: "https://example.com/batch-nft.png",
            creator: tx-sender
          })
          (var-set last-token-id token-id)
          (ok token-id)
        )
      )
    error-val (err error-val)
  )
)