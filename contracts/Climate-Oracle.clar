;; Climate Oracle Contract
;; A crowdsourced climate data collection system with token rewards

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-data (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-data-not-found (err u103))
(define-constant err-already-validated (err u104))

;; Data variables
(define-data-var next-data-id uint u0)
(define-data-var reward-per-accurate-submission uint u100)
(define-data-var validation-threshold uint u3)

;; Data maps
(define-map climate-data
  uint
  {
    submitter: principal,
    location: (string-ascii 100),
    temperature: int,
    humidity: uint,
    timestamp: uint,
    validated: bool,
    accuracy-votes: uint,
    total-votes: uint
  }
)

(define-map user-balances principal uint)
(define-map user-submissions principal (list 100 uint))
(define-map data-validators
  {data-id: uint, validator: principal}
  {vote: bool, timestamp: uint}
)

;; Public functions

;; Submit climate data
(define-public (submit-climate-data (location (string-ascii 100)) (temperature int) (humidity uint))
  (let
    (
      (data-id (var-get next-data-id))
      (current-submissions (default-to (list) (map-get? user-submissions tx-sender)))
    )
    (begin
      ;; Validate input data
      (asserts! (and (>= temperature -50) (<= temperature 60)) err-invalid-data)
      (asserts! (<= humidity u100) err-invalid-data)
      (asserts! (> (len location) u0) err-invalid-data)

      ;; Store climate data
      (map-set climate-data data-id {
        submitter: tx-sender,
        location: location,
        temperature: temperature,
        humidity: humidity,
        timestamp: block-height,
        validated: false,
        accuracy-votes: u0,
        total-votes: u0
      })

      ;; Update user submissions
      (map-set user-submissions tx-sender (unwrap-panic (as-max-len? (append current-submissions data-id) u100)))

      ;; Increment data ID
      (var-set next-data-id (+ data-id u1))

      (ok data-id)
    )
  )
)

;; Validate submitted data
(define-public (validate-data (data-id uint) (is-accurate bool))
  (let
    (
      (data (unwrap! (map-get? climate-data data-id) err-data-not-found))
      (validator-key {data-id: data-id, validator: tx-sender})
    )
    (begin
      ;; Check if already validated by this user
      (asserts! (is-none (map-get? data-validators validator-key)) err-already-validated)

      ;; Check if submitter is not validating their own data
      (asserts! (not (is-eq tx-sender (get submitter data))) err-invalid-data)

      ;; Record validation
      (map-set data-validators validator-key {
        vote: is-accurate,
        timestamp: block-height
      })

      ;; Update vote counts
      (let
        (
          (new-total-votes (+ (get total-votes data) u1))
          (new-accuracy-votes (if is-accurate (+ (get accuracy-votes data) u1) (get accuracy-votes data)))
        )
        (map-set climate-data data-id (merge data {
          accuracy-votes: new-accuracy-votes,
          total-votes: new-total-votes,
          validated: (>= new-total-votes (var-get validation-threshold))
        }))

        ;; Reward submitter if data is validated as accurate
        (if (and (>= new-total-votes (var-get validation-threshold))
                 (>= new-accuracy-votes (/ (* new-total-votes u2) u3))) ;; 2/3 majority
          (reward-user (get submitter data))
          (ok true)
        )
      )
    )
  )
)

;; Claim reward tokens
(define-public (claim-rewards)
  (let
    (
      (user-balance (default-to u0 (map-get? user-balances tx-sender)))
    )
    (begin
      (asserts! (> user-balance u0) err-insufficient-balance)
      (map-delete user-balances tx-sender)
      (ok user-balance)
    )
  )
)

;; Admin function to set reward amount
(define-public (set-reward-amount (new-reward uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (> new-reward u0) (<= new-reward u10000)) err-invalid-data)
    (var-set reward-per-accurate-submission new-reward)
    (ok true)
  )
)

;; Admin function to set validation threshold
(define-public (set-validation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-threshold u0) err-invalid-data)
    (var-set validation-threshold new-threshold)
    (ok true)
  )
)

;; Read-only functions

;; Get climate data by ID
(define-read-only (get-climate-data (data-id uint))
  (map-get? climate-data data-id)
)

;; Get user balance
(define-read-only (get-user-balance (user principal))
  (default-to u0 (map-get? user-balances user))
)

;; Get user submissions
(define-read-only (get-user-submissions (user principal))
  (default-to (list) (map-get? user-submissions user))
)

;; Get current reward amount
(define-read-only (get-reward-amount)
  (var-get reward-per-accurate-submission)
)

;; Get validation threshold
(define-read-only (get-validation-threshold)
  (var-get validation-threshold)
)

;; Get next data ID
(define-read-only (get-next-data-id)
  (var-get next-data-id)
)

;; Private functions

;; Reward user for accurate data submission
(define-private (reward-user (user principal))
  (let
    (
      (current-balance (default-to u0 (map-get? user-balances user)))
      (reward-amount (var-get reward-per-accurate-submission))
    )
    (begin
      (map-set user-balances user (+ current-balance reward-amount))
      (ok true)
    )
  )
)