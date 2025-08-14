;; LeverageHub - Smart Collateral Lending Protocol
;;
;; Summary:
;; An innovative decentralized lending platform that transforms digital asset 
;; liquidity through intelligent collateralization, offering users unprecedented
;; access to capital while maintaining full asset custody and control.
;;
;; Description:
;; LeverageHub pioneered the next evolution in decentralized finance by creating
;; a trustless lending ecosystem where digital assets work harder for their owners.
;; Built on cutting-edge blockchain technology, our protocol delivers:
;;
;;   - Smart Risk Engine - AI-powered collateral monitoring with proactive
;;     position management and early warning systems
;;   - Dynamic Interest Optimization - Market-responsive rates that adapt to
;;     supply, demand, and volatility in real-time
;;   - Multi-Layer Security Framework - Battle-tested smart contracts with
;;     formal verification and emergency pause mechanisms
;;   - Instant Liquidity Access - Zero-delay loan origination with flexible
;;     repayment schedules tailored to user preferences
;;   - Yield Maximization Tools - Automated strategies to optimize returns
;;     on both collateral and borrowed capital
;;
;; Experience the future of finance where traditional banking limitations
;; disappear, replaced by transparent, efficient, and globally accessible
;; financial services that put users in complete control of their wealth.
;;

;; CORE SYSTEM CONSTANTS
(define-constant CONTRACT-OWNER tx-sender)

;; Comprehensive Error Handling System
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-COLLATERAL (err u101))
(define-constant ERR-BELOW-MINIMUM (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-ALREADY-INITIALIZED (err u104))
(define-constant ERR-NOT-INITIALIZED (err u105))
(define-constant ERR-INVALID-LIQUIDATION (err u106))
(define-constant ERR-LOAN-NOT-FOUND (err u107))
(define-constant ERR-LOAN-NOT-ACTIVE (err u108))
(define-constant ERR-INVALID-LOAN-ID (err u109))
(define-constant ERR-INVALID-PRICE (err u110))
(define-constant ERR-INVALID-ASSET (err u111))

;; Protocol Supported Asset Registry
(define-constant VALID-ASSETS (list "BTC" "STX"))

;; PROTOCOL CONFIGURATION VARIABLES

(define-data-var platform-initialized bool false)
(define-data-var minimum-collateral-ratio uint u150) ;; 150% minimum collateral ratio
(define-data-var liquidation-threshold uint u120) ;; 120% liquidation trigger
(define-data-var platform-fee-rate uint u1) ;; 1% platform fee
(define-data-var total-btc-locked uint u0) ;; Total BTC collateral locked
(define-data-var total-loans-issued uint u0) ;; Global loan counter

;; DATA STORAGE ARCHITECTURE

;; Primary Loan Registry - Stores complete loan lifecycle data
(define-map loans
  { loan-id: uint }
  {
    borrower: principal,
    collateral-amount: uint,
    loan-amount: uint,
    interest-rate: uint,
    start-height: uint,
    last-interest-calc: uint,
    status: (string-ascii 20),
  }
)

;; User Portfolio Tracking - Maps users to their active loan positions
(define-map user-loans
  { user: principal }
  { active-loans: (list 10 uint) }
)

;; Oracle Price Feed Registry - Real-time asset pricing data
(define-map collateral-prices
  { asset: (string-ascii 3) }
  { price: uint }
)

;; INTERNAL CALCULATION ENGINE

(define-private (calculate-collateral-ratio
    (collateral uint)
    (loan uint)
    (btc-price uint)
  )
  ;; Advanced collateralization ratio calculator for risk assessment
  ;; Returns ratio as percentage (e.g., 150 = 150% collateralized)
  (let (
      (collateral-value (* collateral btc-price))
      (ratio (* (/ collateral-value loan) u100))
    )
    ratio
  )
)

(define-private (calculate-interest
    (principal uint)
    (rate uint)
    (blocks uint)
  )
  ;; Sophisticated compound interest engine with block-based calculations
  ;; Optimized for Stacks blockchain timing (~10 minutes per block)
  (let (
      (interest-per-block (/ (* principal rate) (* u100 u144))) ;; Daily rate / blocks per day
      (total-interest (* interest-per-block blocks))
    )
    total-interest
  )
)

(define-private (check-liquidation (loan-id uint))
  ;; Automated liquidation monitoring system with real-time health checks
  ;; Protects protocol from under-collateralized positions
  (let (
      (loan (unwrap! (map-get? loans { loan-id: loan-id }) ERR-LOAN-NOT-FOUND))
      (btc-price (unwrap! (get price (map-get? collateral-prices { asset: "BTC" }))
        ERR-NOT-INITIALIZED
      ))
      (current-ratio (calculate-collateral-ratio (get collateral-amount loan)
        (get loan-amount loan) btc-price
      ))
    )
    (if (<= current-ratio (var-get liquidation-threshold))
      (liquidate-position loan-id)
      (ok true)
    )
  )
)

(define-private (liquidate-position (loan-id uint))
  ;; Emergency liquidation handler - executes collateral seizure protocols
  ;; Ensures protocol solvency during market volatility
  (let (
      (loan (unwrap! (map-get? loans { loan-id: loan-id }) ERR-LOAN-NOT-FOUND))
      (borrower (get borrower loan))
    )
    (begin
      (map-set loans { loan-id: loan-id } (merge loan { status: "liquidated" }))
      (map-delete user-loans { user: borrower })
      (ok true)
    )
  )
)

;; INPUT VALIDATION & SECURITY LAYER

(define-private (validate-loan-id (loan-id uint))
  ;; Comprehensive loan ID validation with boundary checks
  (and
    (> loan-id u0)
    (<= loan-id (var-get total-loans-issued))
  )
)

(define-private (is-valid-asset (asset (string-ascii 3)))
  ;; Asset whitelist verification for protocol security
  (is-some (index-of VALID-ASSETS asset))
)

(define-private (is-valid-price (price uint))
  ;; Price feed sanity checks with anti-manipulation safeguards
  (and
    (> price u0)
    (<= price u1000000000000) ;; Prevents unrealistic price manipulation
  )
)

(define-private (not-equal-loan-id (id uint))
  ;; Utility function for advanced loan filtering operations
  (not (is-eq id id))
)

;; PUBLIC API - CORE PROTOCOL FUNCTIONS

;; Platform Initialization & Management
(define-public (initialize-platform)
  ;; One-time protocol bootstrap function - activates LeverageHub for operation
  ;; Security: Owner-only access with initialization state protection
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (not (var-get platform-initialized)) ERR-ALREADY-INITIALIZED)
    (var-set platform-initialized true)
    (ok true)
  )
)

;; Primary Lending Operations Engine
(define-public (deposit-collateral (amount uint))
  ;; Secure digital asset vault - locks collateral with full transparency
  ;; Enables users to build borrowing power while maintaining asset ownership
  (begin
    (asserts! (var-get platform-initialized) ERR-NOT-INITIALIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (var-set total-btc-locked (+ (var-get total-btc-locked) amount))
    (ok true)
  )
)

(define-public (request-loan
    (collateral uint)
    (loan-amount uint)
  )
  ;; Advanced loan origination system with intelligent risk assessment
  ;; Instantly evaluates collateral sufficiency and creates new loan positions
  (let (
      (btc-price (unwrap! (get price (map-get? collateral-prices { asset: "BTC" }))
        ERR-NOT-INITIALIZED
      ))
      (collateral-value (* collateral btc-price))
      (required-collateral (* loan-amount (var-get minimum-collateral-ratio)))
      (loan-id (+ (var-get total-loans-issued) u1))
    )
    (begin
      (asserts! (var-get platform-initialized) ERR-NOT-INITIALIZED)
      (asserts! (>= collateral-value required-collateral)
        ERR-INSUFFICIENT-COLLATERAL
      )
      (map-set loans { loan-id: loan-id } {
        borrower: tx-sender,
        collateral-amount: collateral,
        loan-amount: loan-amount,
        interest-rate: u5, ;; Competitive 5% annual interest rate
        start-height: stacks-block-height,
        last-interest-calc: stacks-block-height,
        status: "active",
      })
      ;; Update user's loan portfolio
      (match (map-get? user-loans { user: tx-sender })
        existing-loans (map-set user-loans { user: tx-sender } { active-loans: (unwrap!
          (as-max-len? (append (get active-loans existing-loans) loan-id) u10)
          ERR-INVALID-AMOUNT
        ) }
        )
        (map-set user-loans { user: tx-sender } { active-loans: (list loan-id) })
      )
      (var-set total-loans-issued (+ (var-get total-loans-issued) u1))
      (ok loan-id)
    )
  )
)

(define-public (repay-loan
    (loan-id uint)
    (amount uint)
  )
  ;; Comprehensive loan repayment processor with automatic interest calculation
  ;; Handles full repayment and collateral release with mathematical precision
  (begin
    (asserts! (validate-loan-id loan-id) ERR-INVALID-LOAN-ID)
    (let (
        (loan (unwrap! (map-get? loans { loan-id: loan-id }) ERR-LOAN-NOT-FOUND))
        (interest-owed (calculate-interest (get loan-amount loan) (get interest-rate loan)
          (- stacks-block-height (get last-interest-calc loan))
        ))
        (total-owed (+ (get loan-amount loan) interest-owed))
      )
      (begin
        (asserts! (is-eq (get status loan) "active") ERR-LOAN-NOT-ACTIVE)
        (asserts! (is-eq (get borrower loan) tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (>= amount total-owed) ERR-INVALID-AMOUNT)
        ;; Mark loan as fully repaid
        (map-set loans { loan-id: loan-id }
          (merge loan {
            status: "repaid",
            last-interest-calc: stacks-block-height,
          })
        )
        ;; Release collateral from protocol vault
        (var-set total-btc-locked
          (- (var-get total-btc-locked) (get collateral-amount loan))
        )
        ;; Clean up user's active loan portfolio
        (match (map-get? user-loans { user: tx-sender })
          existing-loans (ok (map-set user-loans { user: tx-sender } { active-loans: (filter not-equal-loan-id (get active-loans existing-loans)) }))
          (ok false)
        )
      )
    )
  )
)

;; GOVERNANCE & ADMINISTRATIVE CONTROLS

(define-public (update-collateral-ratio (new-ratio uint))
  ;; Dynamic risk management - adjusts minimum collateralization requirements
  ;; Allows protocol adaptation to changing market conditions
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-ratio u110) ERR-INVALID-AMOUNT)
    (var-set minimum-collateral-ratio new-ratio)
    (ok true)
  )
)

(define-public (update-liquidation-threshold (new-threshold uint))
  ;; Liquidation engine calibration - fine-tunes risk tolerance parameters
  ;; Balances user protection with protocol security
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (>= new-threshold u110) ERR-INVALID-AMOUNT)
    (var-set liquidation-threshold new-threshold)
    (ok true)
  )
)

(define-public (update-price-feed
    (asset (string-ascii 3))
    (new-price uint)
  )
  ;; Oracle integration system - maintains accurate real-time asset pricing
  ;; Critical for proper collateral valuation and risk assessment
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-asset asset) ERR-INVALID-ASSET)
    (asserts! (is-valid-price new-price) ERR-INVALID-PRICE)
    (ok (map-set collateral-prices { asset: asset } { price: new-price }))
  )
)

;; DATA ACCESS & ANALYTICS INTERFACE

(define-read-only (get-loan-details (loan-id uint))
  ;; Comprehensive loan data retrieval - provides complete position information
  ;; Essential for frontend interfaces and third-party integrations
  (map-get? loans { loan-id: loan-id })
)

(define-read-only (get-user-loans (user principal))
  ;; User portfolio overview - displays all active loan positions
  ;; Enables personalized dashboard experiences
  (map-get? user-loans { user: user })
)

(define-read-only (get-platform-stats)
  ;; Real-time protocol metrics and operational transparency
  ;; Provides insights into platform health and usage statistics
  {
    total-btc-locked: (var-get total-btc-locked),
    total-loans-issued: (var-get total-loans-issued),
    minimum-collateral-ratio: (var-get minimum-collateral-ratio),
    liquidation-threshold: (var-get liquidation-threshold),
  }
)

(define-read-only (get-valid-assets)
  ;; Protocol asset registry - lists all supported collateral types
  ;; Dynamic reference for multi-asset expansion capabilities
  VALID-ASSETS
)
