;; P2P Drone Delivery Infrastructure Smart Contract
;; Robust implementation with comprehensive features

;; Data structures
(define-map drones
  { owner: principal }
  { 
    capacity: uint,
    available: bool,
    rating: uint,
    deliveries: uint,
    earnings: uint
  }
)

(define-map deliveries
  { id: uint }
  {
    sender: principal,
    receiver: principal,
    drone-owner: principal,
    amount: uint,
    status: (string-ascii 20),
    distance: uint,
    rating: (optional uint),
    timestamp: uint
  }
)

(define-map operators
  { principal: principal }
  {
    total-earned: uint,
    total-deliveries: uint,
    rating: uint,
    active: bool
  }
)

;; State variables
(define-data-var next-delivery-id uint u0)
(define-data-var platform-commission-percent uint u5)
(define-data-var min-delivery-fee uint u1000)
(define-data-var total-platform-earnings uint u0)
(define-data-var contract-owner principal tx-sender)

;; Register drone operator
(define-public (register-drone (capacity uint))
  (let ((caller tx-sender))
    (asserts! (> capacity u0) (err u1))
    (asserts! (is-none (map-get? drones { owner: caller })) (err u2))
    (map-set drones
      { owner: caller }
      {
        capacity: capacity,
        available: true,
        rating: u0,
        deliveries: u0,
        earnings: u0
      }
    )
    (ok true)
  )
)

;; Request delivery
(define-public (request-delivery (receiver principal) (distance uint) (payment uint))
  (let (
    (caller tx-sender)
    (delivery-id (var-get next-delivery-id))
  )
    (asserts! (> payment (var-get min-delivery-fee)) (err u3))
    (asserts! (> distance u0) (err u4))
    (asserts! (not (is-eq caller receiver)) (err u5))
    (map-set deliveries
      { id: delivery-id }
      {
        sender: caller,
        receiver: receiver,
        drone-owner: 'SP000000000000000000002Q6VF78,
        amount: payment,
        status: "pending",
        distance: distance,
        rating: none,
        timestamp: block-height
      }
    )
    (var-set next-delivery-id (+ delivery-id u1))
    (ok delivery-id)
  )
)

;; Accept delivery request
(define-public (accept-delivery (delivery-id uint))
  (let (
    (caller tx-sender)
    (delivery (unwrap! (map-get? deliveries { id: delivery-id }) (err u6)))
    (drone (unwrap! (map-get? drones { owner: caller }) (err u7)))
  )
    (asserts! (is-eq (get status delivery) "pending") (err u8))
    (asserts! (get available drone) (err u9))
    (asserts! (>= (get capacity drone) u1) (err u10))
    ;; Validate delivery-id exists before setting
    (asserts! (is-some (map-get? deliveries { id: delivery-id })) (err u6))
    (map-set deliveries
      { id: delivery-id }
      (merge delivery { drone-owner: caller, status: "in-transit" })
    )
    (ok true)
  )
)

;; Complete delivery
(define-public (complete-delivery (delivery-id uint))
  (let (
    (caller tx-sender)
    (delivery (unwrap! (map-get? deliveries { id: delivery-id }) (err u11)))
    (drone (unwrap! (map-get? drones { owner: caller }) (err u12)))
    (commission (/ (* (get amount delivery) (var-get platform-commission-percent)) u100))
    (operator-earnings (- (get amount delivery) commission))
  )
    (asserts! (is-eq (get drone-owner delivery) caller) (err u13))
    (asserts! (is-eq (get status delivery) "in-transit") (err u14))
    ;; Validate delivery-id exists before updating
    (asserts! (is-some (map-get? deliveries { id: delivery-id })) (err u11))
    (map-set deliveries
      { id: delivery-id }
      (merge delivery { status: "completed" })
    )
    (map-set drones
      { owner: caller }
      (merge drone {
        earnings: (+ (get earnings drone) operator-earnings),
        deliveries: (+ (get deliveries drone) u1)
      })
    )
    (var-set total-platform-earnings (+ (var-get total-platform-earnings) commission))
    (ok operator-earnings)
  )
)

;; Rate delivery
(define-public (rate-delivery (delivery-id uint) (rating uint))
  (let (
    (caller tx-sender)
    (delivery (unwrap! (map-get? deliveries { id: delivery-id }) (err u15)))
    (drone (unwrap! (map-get? drones { owner: (get drone-owner delivery) }) (err u16)))
  )
    (asserts! (is-eq (get sender delivery) caller) (err u17))
    (asserts! (is-eq (get status delivery) "completed") (err u18))
    (asserts! (<= rating u5) (err u19))
    (asserts! (> rating u0) (err u20))
    (asserts! (is-none (get rating delivery)) (err u21))
    ;; Validate delivery-id exists before rating
    (asserts! (is-some (map-get? deliveries { id: delivery-id })) (err u15))
    (map-set deliveries
      { id: delivery-id }
      (merge delivery { rating: (some rating) })
    )
    (map-set drones
      { owner: (get drone-owner delivery) }
      (merge drone {
        rating: (/ (+ (get rating drone) rating) u2)
      })
    )
    (ok true)
  )
)

;; Get drone info
(define-read-only (get-drone-info (owner principal))
  (map-get? drones { owner: owner })
)

;; Get delivery info
(define-read-only (get-delivery-info (delivery-id uint))
  (map-get? deliveries { id: delivery-id })
)

;; Get platform stats
(define-read-only (get-platform-stats)
  {
    total-deliveries: (var-get next-delivery-id),
    platform-earnings: (var-get total-platform-earnings),
    commission-percent: (var-get platform-commission-percent)
  }
)

;; Update platform commission (owner only)
(define-public (set-commission (new-percent uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) (err u22))
    (asserts! (<= new-percent u20) (err u23))
    (var-set platform-commission-percent new-percent)
    (ok true)
  )
)

;; Withdraw drone earnings
(define-public (withdraw-earnings)
  (let (
    (caller tx-sender)
    (drone (unwrap! (map-get? drones { owner: caller }) (err u24)))
    (earnings (get earnings drone))
  )
    (asserts! (> earnings u0) (err u25))
    (map-set drones
      { owner: caller }
      (merge drone { earnings: u0 })
    )
    (ok earnings)
  )
)
