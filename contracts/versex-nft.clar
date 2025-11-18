;; VerseX NFT Poetry Publishing Platform
;; A comprehensive smart contract for minting, managing, and trading poetry NFTs
;; with embedded metadata, royalty support, and creator verification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-royalty (err u104))
(define-constant err-invalid-input (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-transfer-failed (err u107))
(define-constant err-already-minted (err u108))
(define-constant err-invalid-recipient (err u109))

;; Maximum royalty percentage (10%)
(define-constant max-royalty-percentage u1000)

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var platform-fee-percentage uint u250)
(define-data-var total-poems-published uint u0)
(define-data-var contract-paused bool false)

;; Data Maps

;; Core NFT ownership mapping
(define-map token-owners uint principal)

;; Poetry metadata storage
(define-map poetry-metadata
    uint
    {
        title: (string-ascii 100),
        content: (string-utf8 2000),
        genre: (string-ascii 50),
        word-count: uint,
        line-count: uint,
        creator: principal,
        publication-block: uint,
        publication-timestamp: uint
    }
)

;; Royalty configuration per token
(define-map token-royalties
    uint
    {
        percentage: uint,
        beneficiary: principal
    }
)

;; Track all tokens created by each author
(define-map author-token-count principal uint)
(define-map author-tokens
    { author: principal, index: uint }
    uint
)

;; Transfer history tracking
(define-map transfer-history
    { token-id: uint, transfer-index: uint }
    {
        from: principal,
        to: principal,
        block-height: uint,
        timestamp: uint
    }
)

(define-map token-transfer-count uint uint)

;; Token URI mapping for off-chain metadata
(define-map token-uris uint (string-ascii 256))

;; Approved operators for token transfers
(define-map token-approvals
    { token-id: uint, operator: principal }
    bool
)

;; Track verified authors
(define-map verified-authors principal bool)

;; Publication statistics
(define-map genre-counts (string-ascii 50) uint)

;; Private Functions

(define-private (is-valid-string (text (string-ascii 100)))
    (> (len text) u0)
)

(define-private (is-valid-content (text (string-utf8 2000)))
    (> (len text) u0)
)

(define-private (increment-token-id)
    (let ((current-id (var-get last-token-id)))
        (var-set last-token-id (+ current-id u1))
        (+ current-id u1)
    )
)

(define-private (record-transfer-event (token-id uint) (from principal) (to principal))
    (let
        (
            (transfer-count (default-to u0 (map-get? token-transfer-count token-id)))
        )
        (map-set transfer-history
            { token-id: token-id, transfer-index: transfer-count }
            {
                from: from,
                to: to,
                block-height: burn-block-height,
                timestamp: burn-block-height
            }
        )
        (map-set token-transfer-count token-id (+ transfer-count u1))
        true
    )
)

(define-private (update-author-registry (author principal) (token-id uint))
    (let
        (
            (current-count (default-to u0 (map-get? author-token-count author)))
        )
        (map-set author-tokens
            { author: author, index: current-count }
            token-id
        )
        (map-set author-token-count author (+ current-count u1))
        true
    )
)

(define-private (increment-genre-count (genre (string-ascii 50)))
    (let
        (
            (current-count (default-to u0 (map-get? genre-counts genre)))
        )
        (map-set genre-counts genre (+ current-count u1))
        true
    )
)

;; Read-only Functions

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-owner (token-id uint))
    (ok (map-get? token-owners token-id))
)

(define-read-only (get-poetry-metadata (token-id uint))
    (ok (map-get? poetry-metadata token-id))
)

(define-read-only (get-poetry-details (token-id uint))
    (match (map-get? poetry-metadata token-id)
        metadata (ok metadata)
        (err err-token-not-found)
    )
)

(define-read-only (get-token-royalty (token-id uint))
    (ok (map-get? token-royalties token-id))
)

(define-read-only (get-author-token-count (author principal))
    (ok (default-to u0 (map-get? author-token-count author)))
)

(define-read-only (get-author-token-at-index (author principal) (index uint))
    (ok (map-get? author-tokens { author: author, index: index }))
)

(define-read-only (get-transfer-history (token-id uint) (transfer-index uint))
    (ok (map-get? transfer-history { token-id: token-id, transfer-index: transfer-index }))
)

(define-read-only (get-transfer-count (token-id uint))
    (ok (default-to u0 (map-get? token-transfer-count token-id)))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (map-get? token-uris token-id))
)

(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

(define-read-only (get-total-poems-published)
    (ok (var-get total-poems-published))
)

(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

(define-read-only (is-verified-author (author principal))
    (ok (default-to false (map-get? verified-authors author)))
)

(define-read-only (get-genre-count (genre (string-ascii 50)))
    (ok (default-to u0 (map-get? genre-counts genre)))
)

(define-read-only (is-token-approved (token-id uint) (operator principal))
    (ok (default-to false (map-get? token-approvals { token-id: token-id, operator: operator })))
)

(define-read-only (verify-authenticity (token-id uint) (claimed-creator principal))
    (match (map-get? poetry-metadata token-id)
        metadata (ok (is-eq (get creator metadata) claimed-creator))
        (err err-token-not-found)
    )
)

;; Public Functions

(define-public (mint-poetry
    (title (string-ascii 100))
    (content (string-utf8 2000))
    (genre (string-ascii 50))
    (word-count uint)
    (line-count uint)
    (royalty-percentage uint)
)
    (let
        (
            (token-id (increment-token-id))
            (sender tx-sender)
        )
        (asserts! (not (var-get contract-paused)) (err err-unauthorized))
        (asserts! (is-valid-string title) (err err-invalid-input))
        (asserts! (is-valid-content content) (err err-invalid-input))
        (asserts! (is-valid-string genre) (err err-invalid-input))
        (asserts! (> word-count u0) (err err-invalid-input))
        (asserts! (> line-count u0) (err err-invalid-input))
        (asserts! (<= royalty-percentage max-royalty-percentage) (err err-invalid-royalty))
        
        ;; Set token owner
        (map-set token-owners token-id sender)
        
        ;; Store poetry metadata
        (map-set poetry-metadata token-id
            {
                title: title,
                content: content,
                genre: genre,
                word-count: word-count,
                line-count: line-count,
                creator: sender,
                publication-block: burn-block-height,
                publication-timestamp: burn-block-height
            }
        )
        
        ;; Set royalty configuration
        (map-set token-royalties token-id
            {
                percentage: royalty-percentage,
                beneficiary: sender
            }
        )
        
        ;; Update author registry
        (update-author-registry sender token-id)
        
        ;; Record initial ownership
        (record-transfer-event token-id sender sender)
        
        ;; Update statistics
        (var-set total-poems-published (+ (var-get total-poems-published) u1))
        (increment-genre-count genre)
        
        (ok token-id)
    )
)

(define-public (transfer-poetry (token-id uint) (sender principal) (recipient principal))
    (let
        (
            (token-owner (unwrap! (map-get? token-owners token-id) (err err-token-not-found)))
        )
        (asserts! (not (var-get contract-paused)) (err err-unauthorized))
        (asserts! (is-eq tx-sender sender) (err err-not-token-owner))
        (asserts! (is-eq token-owner sender) (err err-not-token-owner))
        (asserts! (not (is-eq sender recipient)) (err err-invalid-recipient))
        
        ;; Transfer ownership
        (map-set token-owners token-id recipient)
        
        ;; Record transfer event
        (record-transfer-event token-id sender recipient)
        
        (ok true)
    )
)

(define-public (set-token-royalty (token-id uint) (new-percentage uint))
    (let
        (
            (metadata (unwrap! (map-get? poetry-metadata token-id) (err err-token-not-found)))
            (creator (get creator metadata))
        )
        (asserts! (is-eq tx-sender creator) (err err-unauthorized))
        (asserts! (<= new-percentage max-royalty-percentage) (err err-invalid-royalty))
        
        (map-set token-royalties token-id
            {
                percentage: new-percentage,
                beneficiary: creator
            }
        )
        
        (ok true)
    )
)

(define-public (set-token-uri (token-id uint) (uri (string-ascii 256)))
    (let
        (
            (metadata (unwrap! (map-get? poetry-metadata token-id) (err err-token-not-found)))
            (creator (get creator metadata))
        )
        (asserts! (is-eq tx-sender creator) (err err-unauthorized))
        
        (map-set token-uris token-id uri)
        
        (ok true)
    )
)

(define-public (approve-operator (token-id uint) (operator principal) (approved bool))
    (let
        (
            (token-owner (unwrap! (map-get? token-owners token-id) (err err-token-not-found)))
        )
        (asserts! (is-eq tx-sender token-owner) (err err-not-token-owner))
        
        (map-set token-approvals
            { token-id: token-id, operator: operator }
            approved
        )
        
        (ok true)
    )
)

(define-public (verify-author (author principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set verified-authors author true)
        
        (ok true)
    )
)

(define-public (revoke-author-verification (author principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set verified-authors author false)
        
        (ok true)
    )
)

(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-owner-only)
        
        (var-set platform-fee-percentage new-fee)
        
        (ok true)
    )
)

(define-public (toggle-contract-pause)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (var-set contract-paused (not (var-get contract-paused)))
        
        (ok true)
    )
)

(define-public (batch-mint-poetry
    (title1 (string-ascii 100))
    (content1 (string-utf8 2000))
    (genre1 (string-ascii 50))
    (word-count1 uint)
    (line-count1 uint)
    (royalty1 uint)
    (title2 (string-ascii 100))
    (content2 (string-utf8 2000))
    (genre2 (string-ascii 50))
    (word-count2 uint)
    (line-count2 uint)
    (royalty2 uint)
)
    (let
        (
            (token-id-1 (try! (mint-poetry title1 content1 genre1 word-count1 line-count1 royalty1)))
            (token-id-2 (try! (mint-poetry title2 content2 genre2 word-count2 line-count2 royalty2)))
        )
        (ok { first-token: token-id-1, second-token: token-id-2 })
    )
)

(define-public (update-royalty-beneficiary (token-id uint) (new-beneficiary principal))
    (let
        (
            (royalty-info (unwrap! (map-get? token-royalties token-id) (err err-token-not-found)))
            (metadata (unwrap! (map-get? poetry-metadata token-id) (err err-token-not-found)))
            (creator (get creator metadata))
        )
        (asserts! (is-eq tx-sender creator) (err err-unauthorized))
        
        (map-set token-royalties token-id
            {
                percentage: (get percentage royalty-info),
                beneficiary: new-beneficiary
            }
        )
        
        (ok true)
    )
)

;; title: versex-nft
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

