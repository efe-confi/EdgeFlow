;; title: EdgeFlow
;; version: 1.0.0
;; summary: Network infrastructure protocol providing synthetic exposure to 5G proliferation, edge computing deployment, and distributed compute advancement
;; description: EdgeFlow enables users to stake STX and gain synthetic exposure to network infrastructure metrics through a tokenized protocol

;; traits
;;

;; token definitions
(define-fungible-token edge-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-staked (err u104))
(define-constant err-not-staked (err u105))
(define-constant err-cooldown-active (err u106))
(define-constant err-invalid-metric (err u107))

;; Minimum stake amount (1000 microSTX)
(define-constant min-stake-amount u1000)

;; Cooldown period for unstaking (144 blocks, ~24 hours)
(define-constant unstake-cooldown u144)

;; data vars
(define-data-var total-staked uint u0)
(define-data-var protocol-enabled bool true)
(define-data-var edge-token-supply uint u0)

;; Infrastructure metrics (scaled by 1000 for precision)
(define-data-var metric-5g-proliferation uint u1000)
(define-data-var metric-edge-computing uint u1000)
(define-data-var metric-distributed-compute uint u1000)

;; data maps
(define-map stakes
    principal
    {
        amount: uint,
        edge-tokens: uint,
        staked-at: uint,
        unstake-requested: (optional uint)
    }
)

(define-map user-exposure
    principal
    {
        exposure-5g: uint,
        exposure-edge: uint,
        exposure-compute: uint,
        last-updated: uint
    }
)

;; public functions

;; Stake STX to receive edge tokens and gain infrastructure exposure
(define-public (stake (amount uint))
    (let
        (
            (staker tx-sender)
            (current-stake (get-stake staker))
        )
        (asserts! (var-get protocol-enabled) err-owner-only)
        (asserts! (>= amount min-stake-amount) err-invalid-amount)
        (asserts! (is-none current-stake) err-already-staked)

        ;; Calculate edge tokens to mint (1:1 ratio initially)
        (let ((edge-tokens amount))
            ;; Transfer STX from user to contract
            (try! (stx-transfer? amount staker (as-contract tx-sender)))

            ;; Mint edge tokens
            (try! (ft-mint? edge-token edge-tokens staker))

            ;; Update state
            (var-set total-staked (+ (var-get total-staked) amount))
            (var-set edge-token-supply (+ (var-get edge-token-supply) edge-tokens))

            ;; Record stake
            (map-set stakes staker {
                amount: amount,
                edge-tokens: edge-tokens,
                staked-at: stacks-block-height,
                unstake-requested: none
            })

            ;; Initialize exposure metrics
            (map-set user-exposure staker {
                exposure-5g: u0,
                exposure-edge: u0,
                exposure-compute: u0,
                last-updated: stacks-block-height
            })

            (ok edge-tokens)
        )
    )
)

;; Request unstaking (starts cooldown period)
(define-public (request-unstake)
    (let
        (
            (staker tx-sender)
            (stake-data (unwrap! (get-stake staker) err-not-staked))
        )
        (asserts! (var-get protocol-enabled) err-owner-only)
        (asserts! (is-none (get unstake-requested stake-data)) err-cooldown-active)

        ;; Update stake with unstake request
        (map-set stakes staker (merge stake-data {
            unstake-requested: (some stacks-block-height)
        }))

        (ok stacks-block-height)
    )
)

;; Complete unstaking after cooldown period
(define-public (complete-unstake)
    (let
        (
            (staker tx-sender)
            (stake-data (unwrap! (get-stake staker) err-not-staked))
            (unstake-height (unwrap! (get unstake-requested stake-data) err-not-staked))
        )
        (asserts! (var-get protocol-enabled) err-owner-only)
        (asserts! (>= stacks-block-height (+ unstake-height unstake-cooldown)) err-cooldown-active)

        (let
            (
                (amount (get amount stake-data))
                (edge-tokens (get edge-tokens stake-data))
            )
            ;; Burn edge tokens
            (try! (ft-burn? edge-token edge-tokens staker))

            ;; Transfer STX back to user
            (try! (as-contract (stx-transfer? amount tx-sender staker)))

            ;; Update state
            (var-set total-staked (- (var-get total-staked) amount))
            (var-set edge-token-supply (- (var-get edge-token-supply) edge-tokens))

            ;; Remove stake and exposure records
            (map-delete stakes staker)
            (map-delete user-exposure staker)

            (ok amount)
        )
    )
)

;; Calculate and update user's infrastructure exposure based on staked amount
(define-public (update-exposure)
    (let
        (
            (user tx-sender)
            (stake-data (unwrap! (get-stake user) err-not-staked))
            (staked-amount (get amount stake-data))
        )
        ;; Calculate exposure based on stake amount and current metrics
        (let
            (
                (exposure-5g (/ (* staked-amount (var-get metric-5g-proliferation)) u1000))
                (exposure-edge (/ (* staked-amount (var-get metric-edge-computing)) u1000))
                (exposure-compute (/ (* staked-amount (var-get metric-distributed-compute)) u1000))
            )
            ;; Update exposure
            (map-set user-exposure user {
                exposure-5g: exposure-5g,
                exposure-edge: exposure-edge,
                exposure-compute: exposure-compute,
                last-updated: stacks-block-height
            })

            (ok {
                exposure-5g: exposure-5g,
                exposure-edge: exposure-edge,
                exposure-compute: exposure-compute
            })
        )
    )
)

;; Admin: Update infrastructure metrics (owner only)
(define-public (update-metrics (metric-5g uint) (metric-edge uint) (metric-compute uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> metric-5g u0) err-invalid-metric)
        (asserts! (> metric-edge u0) err-invalid-metric)
        (asserts! (> metric-compute u0) err-invalid-metric)

        (var-set metric-5g-proliferation metric-5g)
        (var-set metric-edge-computing metric-edge)
        (var-set metric-distributed-compute metric-compute)

        (ok true)
    )
)

;; Admin: Toggle protocol enabled/disabled (owner only)
(define-public (set-protocol-enabled (enabled bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-enabled enabled)
        (ok enabled)
    )
)

;; read only functions

;; Get stake information for a user
(define-read-only (get-stake (user principal))
    (map-get? stakes user)
)

;; Get exposure information for a user
(define-read-only (get-user-exposure (user principal))
    (map-get? user-exposure user)
)

;; Get total value staked in protocol
(define-read-only (get-total-staked)
    (ok (var-get total-staked))
)

;; Get total edge token supply
(define-read-only (get-edge-token-supply)
    (ok (var-get edge-token-supply))
)

;; Get current infrastructure metrics
(define-read-only (get-metrics)
    (ok {
        metric-5g: (var-get metric-5g-proliferation),
        metric-edge: (var-get metric-edge-computing),
        metric-compute: (var-get metric-distributed-compute)
    })
)

;; Get user's edge token balance
(define-read-only (get-edge-balance (user principal))
    (ok (ft-get-balance edge-token user))
)

;; Check if protocol is enabled
(define-read-only (is-protocol-enabled)
    (ok (var-get protocol-enabled))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Calculate potential exposure for a given stake amount
(define-read-only (calculate-potential-exposure (amount uint))
    (ok {
        exposure-5g: (/ (* amount (var-get metric-5g-proliferation)) u1000),
        exposure-edge: (/ (* amount (var-get metric-edge-computing)) u1000),
        exposure-compute: (/ (* amount (var-get metric-distributed-compute)) u1000)
    })
)

;; private functions
;;
