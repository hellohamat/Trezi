;; Trezi - A Secure Digital Treasury Smart Contract
;; This contract manages user treasuries with deposits, withdrawals, and balance tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-treasury-not-found (err u103))
(define-constant err-transfer-failed (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-unauthorized (err u106))

;; Data Variables
(define-data-var total-treasuries uint u0)
(define-data-var total-deposited uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map treasuries 
    principal 
    {
        balance: uint,
        total-deposited: uint,
        total-withdrawn: uint,
        created-at: uint,
        last-activity: uint
    }
)

(define-map treasury-metadata
    principal
    {
        name: (string-ascii 50),
        description: (string-ascii 200)
    }
)

;; Read-only functions
(define-read-only (get-treasury (user principal))
    (map-get? treasuries user)
)

(define-read-only (get-treasury-balance (user principal))
    (match (map-get? treasuries user)
        treasury (ok (get balance treasury))
        (err err-treasury-not-found)
    )
)

(define-read-only (get-treasury-metadata (user principal))
    (map-get? treasury-metadata user)
)

(define-read-only (get-total-treasuries)
    (ok (var-get total-treasuries))
)

(define-read-only (get-total-deposited)
    (ok (var-get total-deposited))
)

(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Private functions
(define-private (treasury-exists (user principal))
    (is-some (map-get? treasuries user))
)

;; Public functions
(define-public (create-treasury (name (string-ascii 50)) (description (string-ascii 200)))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
        )
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (not (treasury-exists caller)) err-already-exists)
        
        (map-set treasuries caller {
            balance: u0,
            total-deposited: u0,
            total-withdrawn: u0,
            created-at: current-block,
            last-activity: current-block
        })
        
        (map-set treasury-metadata caller {
            name: name,
            description: description
        })
        
        (var-set total-treasuries (+ (var-get total-treasuries) u1))
        (ok true)
    )
)

(define-public (deposit (amount uint))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
            (treasury-data (unwrap! (map-get? treasuries caller) err-treasury-not-found))
        )
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        
        ;; Transfer STX from caller to contract
        (try! (stx-transfer? amount caller (as-contract tx-sender)))
        
        ;; Update treasury data
        (map-set treasuries caller {
            balance: (+ (get balance treasury-data) amount),
            total-deposited: (+ (get total-deposited treasury-data) amount),
            total-withdrawn: (get total-withdrawn treasury-data),
            created-at: (get created-at treasury-data),
            last-activity: current-block
        })
        
        (var-set total-deposited (+ (var-get total-deposited) amount))
        (ok amount)
    )
)

(define-public (withdraw (amount uint))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
            (treasury-data (unwrap! (map-get? treasuries caller) err-treasury-not-found))
            (current-balance (get balance treasury-data))
        )
        (asserts! (not (var-get contract-paused)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= current-balance amount) err-insufficient-balance)
        
        ;; Transfer STX from contract to caller
        (try! (as-contract (stx-transfer? amount tx-sender caller)))
        
        ;; Update treasury data
        (map-set treasuries caller {
            balance: (- current-balance amount),
            total-deposited: (get total-deposited treasury-data),
            total-withdrawn: (+ (get total-withdrawn treasury-data) amount),
            created-at: (get created-at treasury-data),
            last-activity: current-block
        })
        
        (ok amount)
    )
)

(define-public (update-treasury-metadata (name (string-ascii 50)) (description (string-ascii 200)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (treasury-exists caller) err-treasury-not-found)
        
        (map-set treasury-metadata caller {
            name: name,
            description: description
        })
        
        (ok true)
    )
)

;; Admin functions
(define-public (toggle-pause)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused (not (var-get contract-paused)))
        (ok (var-get contract-paused))
    )
)

(define-public (emergency-withdraw (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (as-contract (stx-transfer? amount tx-sender recipient)))
        (ok amount)
    )
)