;; title: TherapyMint
;; version: 1.0.0
;; summary: Digital therapeutics protocol tokenizing software medicine adoption, AI-driven treatment protocols, and digital health innovation.
;; description: A smart contract for minting, managing, and tracking digital therapeutic protocols as NFTs with adoption metrics and AI-driven treatment data.

;; traits
;; NFT trait definition for compatibility
(define-trait sip009-nft-trait
    (
        ;; Last token ID, limited to uint range
        (get-last-token-id () (response uint uint))

        ;; URI for metadata associated with the token
        (get-token-uri (uint) (response (optional (string-ascii 256)) uint))

        ;; Owner of a given token identifier
        (get-owner (uint) (response (optional principal) uint))

        ;; Transfer from the sender to a new principal
        (transfer (uint principal principal) (response bool uint))
    )
)

;; token definitions
(define-non-fungible-token therapy-protocol uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-protocol (err u104))
(define-constant err-protocol-inactive (err u105))

;; data vars
(define-data-var last-protocol-id uint u0)
(define-data-var platform-fee uint u250) ;; 2.5% fee in basis points

;; data maps
(define-map protocol-metadata
    uint
    {
        name: (string-ascii 64),
        creator: principal,
        ai-model-hash: (string-ascii 64),
        category: (string-ascii 32),
        created-at: uint,
        active: bool
    }
)

(define-map protocol-adoption
    uint
    {
        total-patients: uint,
        successful-treatments: uint,
        active-treatments: uint,
        effectiveness-score: uint ;; 0-100 scale
    }
)

(define-map protocol-innovation
    uint
    {
        version: uint,
        peer-reviewed: bool,
        citations: uint,
        innovation-score: uint ;; 0-100 scale
    }
)

(define-map authorized-providers principal bool)

(define-map patient-protocols
    { patient: principal, protocol-id: uint }
    {
        started-at: uint,
        status: (string-ascii 16), ;; "active", "completed", "discontinued"
        outcome-score: (optional uint)
    }
)

;; public functions

;; Mint a new therapy protocol NFT
(define-public (mint-protocol
    (name (string-ascii 64))
    (ai-model-hash (string-ascii 64))
    (category (string-ascii 32)))
    (let
        (
            (protocol-id (+ (var-get last-protocol-id) u1))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (try! (nft-mint? therapy-protocol protocol-id tx-sender))
        (map-set protocol-metadata protocol-id {
            name: name,
            creator: tx-sender,
            ai-model-hash: ai-model-hash,
            category: category,
            created-at: stacks-block-height,
            active: true
        })
        (map-set protocol-adoption protocol-id {
            total-patients: u0,
            successful-treatments: u0,
            active-treatments: u0,
            effectiveness-score: u0
        })
        (map-set protocol-innovation protocol-id {
            version: u1,
            peer-reviewed: false,
            citations: u0,
            innovation-score: u50
        })
        (var-set last-protocol-id protocol-id)
        (ok protocol-id)
    )
)

;; Transfer protocol ownership
(define-public (transfer (protocol-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-unauthorized)
        (nft-transfer? therapy-protocol protocol-id sender recipient)
    )
)

;; Authorize healthcare provider
(define-public (authorize-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-providers provider true))
    )
)

;; Revoke provider authorization
(define-public (revoke-provider (provider principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-providers provider))
    )
)

;; Start treatment protocol for a patient
(define-public (start-treatment (protocol-id uint) (patient principal))
    (let
        (
            (protocol (unwrap! (map-get? protocol-metadata protocol-id) err-not-found))
            (adoption (unwrap! (map-get? protocol-adoption protocol-id) err-not-found))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (asserts! (get active protocol) err-protocol-inactive)
        (map-set patient-protocols
            { patient: patient, protocol-id: protocol-id }
            {
                started-at: stacks-block-height,
                status: "active",
                outcome-score: none
            }
        )
        (map-set protocol-adoption protocol-id
            (merge adoption {
                total-patients: (+ (get total-patients adoption) u1),
                active-treatments: (+ (get active-treatments adoption) u1)
            })
        )
        (ok true)
    )
)

;; Complete treatment with outcome
(define-public (complete-treatment
    (protocol-id uint)
    (patient principal)
    (outcome-score uint)
    (successful bool))
    (let
        (
            (patient-treatment (unwrap! (map-get? patient-protocols { patient: patient, protocol-id: protocol-id }) err-not-found))
            (adoption (unwrap! (map-get? protocol-adoption protocol-id) err-not-found))
            (current-effectiveness (get effectiveness-score adoption))
            (total-completed (+ (get successful-treatments adoption) u1))
            (new-effectiveness (if successful
                (/ (+ (* current-effectiveness (get successful-treatments adoption)) outcome-score) total-completed)
                current-effectiveness
            ))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (asserts! (is-eq (get status patient-treatment) "active") err-invalid-protocol)
        (map-set patient-protocols
            { patient: patient, protocol-id: protocol-id }
            (merge patient-treatment {
                status: "completed",
                outcome-score: (some outcome-score)
            })
        )
        (map-set protocol-adoption protocol-id
            (merge adoption {
                active-treatments: (- (get active-treatments adoption) u1),
                successful-treatments: (if successful (+ (get successful-treatments adoption) u1) (get successful-treatments adoption)),
                effectiveness-score: new-effectiveness
            })
        )
        (ok true)
    )
)

;; Update protocol version and innovation metrics
(define-public (update-protocol-version
    (protocol-id uint)
    (peer-reviewed bool)
    (innovation-score uint))
    (let
        (
            (protocol (unwrap! (map-get? protocol-metadata protocol-id) err-not-found))
            (innovation (unwrap! (map-get? protocol-innovation protocol-id) err-not-found))
            (owner (unwrap! (nft-get-owner? therapy-protocol protocol-id) err-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-unauthorized)
        (asserts! (<= innovation-score u100) err-invalid-protocol)
        (ok (map-set protocol-innovation protocol-id
            (merge innovation {
                version: (+ (get version innovation) u1),
                peer-reviewed: peer-reviewed,
                innovation-score: innovation-score
            })
        ))
    )
)

;; Add citation to protocol
(define-public (add-citation (protocol-id uint))
    (let
        (
            (innovation (unwrap! (map-get? protocol-innovation protocol-id) err-not-found))
        )
        (asserts! (is-authorized-provider tx-sender) err-unauthorized)
        (ok (map-set protocol-innovation protocol-id
            (merge innovation {
                citations: (+ (get citations innovation) u1)
            })
        ))
    )
)

;; Toggle protocol active status
(define-public (toggle-protocol-status (protocol-id uint))
    (let
        (
            (protocol (unwrap! (map-get? protocol-metadata protocol-id) err-not-found))
            (owner (unwrap! (nft-get-owner? therapy-protocol protocol-id) err-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-unauthorized)
        (ok (map-set protocol-metadata protocol-id
            (merge protocol { active: (not (get active protocol)) })
        ))
    )
)

;; Update platform fee (owner only)
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-protocol) ;; Max 10%
        (ok (var-set platform-fee new-fee))
    )
)

;; read-only functions

;; Get protocol metadata
(define-read-only (get-protocol-metadata (protocol-id uint))
    (ok (map-get? protocol-metadata protocol-id))
)

;; Get protocol adoption metrics
(define-read-only (get-protocol-adoption (protocol-id uint))
    (ok (map-get? protocol-adoption protocol-id))
)

;; Get protocol innovation metrics
(define-read-only (get-protocol-innovation (protocol-id uint))
    (ok (map-get? protocol-innovation protocol-id))
)

;; Get patient treatment info
(define-read-only (get-patient-treatment (patient principal) (protocol-id uint))
    (ok (map-get? patient-protocols { patient: patient, protocol-id: protocol-id }))
)

;; Get protocol owner
(define-read-only (get-owner (protocol-id uint))
    (ok (nft-get-owner? therapy-protocol protocol-id))
)

;; Get last protocol ID
(define-read-only (get-last-token-id)
    (ok (var-get last-protocol-id))
)

;; Get token URI (required by NFT trait)
(define-read-only (get-token-uri (protocol-id uint))
    (ok (some "ipfs://therapymint/{id}"))
)

;; Check if provider is authorized
(define-read-only (is-authorized-provider (provider principal))
    (default-to false (map-get? authorized-providers provider))
)

;; Get platform fee
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee))
)

;; Calculate protocol impact score (composite metric)
(define-read-only (get-protocol-impact-score (protocol-id uint))
    (let
        (
            (adoption (unwrap! (map-get? protocol-adoption protocol-id) err-not-found))
            (innovation (unwrap! (map-get? protocol-innovation protocol-id) err-not-found))
            (effectiveness (get effectiveness-score adoption))
            (patient-count (get total-patients adoption))
            (citations (get citations innovation))
            (innovation-score (get innovation-score innovation))
            ;; Weighted composite score
            (impact (/
                (+
                    (* effectiveness u40)  ;; 40% weight on effectiveness
                    (* innovation-score u30)  ;; 30% weight on innovation
                    (* (min patient-count u100) u20)  ;; 20% weight on adoption (capped at 100)
                    (* (min citations u100) u10)  ;; 10% weight on citations (capped at 100)
                )
                u100
            ))
        )
        (ok impact)
    )
)

;; private functions

;; Helper function for minimum value
(define-private (min (a uint) (b uint))
    (if (<= a b) a b)
)
