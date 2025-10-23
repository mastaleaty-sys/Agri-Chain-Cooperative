(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-FARMER-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-REGISTERED (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-RESOURCE-NOT-FOUND (err u104))
(define-constant ERR-INSUFFICIENT-FUNDS (err u105))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u106))
(define-constant ERR-VOTING-CLOSED (err u107))
(define-constant ERR-ALREADY-VOTED (err u108))
(define-constant ERR-HARVEST-NOT-FOUND (err u109))
(define-constant ERR-INVALID-QUANTITY (err u110))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-MEMBERSHIP-FEE u10000)
(define-constant VOTING-PERIOD u1000)
(define-constant MIN-PROPOSAL-AMOUNT u50000)
(define-constant RESOURCE-FEE-RATE u20)

(define-data-var farmer-counter uint u0)
(define-data-var resource-counter uint u0)
(define-data-var proposal-counter uint u0)
(define-data-var harvest-counter uint u0)
(define-data-var cooperative-fund uint u0)
(define-data-var total-members uint u0)

(define-map farmers
  principal
  {
    name: (string-ascii 256),
    farm-size: uint,
    crop-type: (string-ascii 64),
    location: (string-ascii 128),
    membership-fee-paid: uint,
    joined-at: uint,
    is-active: bool,
    reputation-score: uint,
    total-contributions: uint
  }
)

(define-map resources
  uint
  {
    owner: principal,
    resource-type: (string-ascii 64),
    description: (string-ascii 256),
    cost-per-use: uint,
    availability: bool,
    location: (string-ascii 128),
    total-uses: uint,
    created-at: uint
  }
)

(define-map resource-bookings
  {resource-id: uint, farmer: principal}
  {
    start-date: uint,
    duration: uint,
    total-cost: uint,
    status: uint,
    booked-at: uint
  }
)

(define-map proposals
  uint
  {
    proposer: principal,
    title: (string-ascii 256),
    description: (string-ascii 512),
    amount-requested: uint,
    voting-ends: uint,
    votes-for: uint,
    votes-against: uint,
    is-executed: bool,
    created-at: uint
  }
)

(define-map votes
  {proposal-id: uint, voter: principal}
  {
    vote: bool,
    voted-at: uint
  }
)

(define-map harvests
  uint
  {
    farmer: principal,
    crop-type: (string-ascii 64),
    quantity: uint,
    quality-grade: uint,
    price-per-unit: uint,
    harvest-date: uint,
    is-sold: bool,
    buyer: (optional principal)
  }
)

(define-map farmer-resources
  principal
  (list 20 uint)
)

(define-map farmer-harvests
  principal
  (list 50 uint)
)

(define-read-only (get-farmer (farmer principal))
  (map-get? farmers farmer)
)

(define-read-only (get-resource (resource-id uint))
  (map-get? resources resource-id)
)

(define-read-only (get-resource-booking (resource-id uint) (farmer principal))
  (map-get? resource-bookings {resource-id: resource-id, farmer: farmer})
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes {proposal-id: proposal-id, voter: voter})
)

(define-read-only (get-harvest (harvest-id uint))
  (map-get? harvests harvest-id)
)

(define-read-only (get-farmer-resources (farmer principal))
  (default-to (list) (map-get? farmer-resources farmer))
)

(define-read-only (get-farmer-harvests (farmer principal))
  (default-to (list) (map-get? farmer-harvests farmer))
)

(define-read-only (get-cooperative-stats)
  {
    total-members: (var-get total-members),
    cooperative-fund: (var-get cooperative-fund),
    total-resources: (var-get resource-counter),
    total-proposals: (var-get proposal-counter),
    total-harvests: (var-get harvest-counter)
  }
)

(define-read-only (calculate-resource-fee (cost uint))
  (/ (* cost RESOURCE-FEE-RATE) u1000)
)

(define-private (add-resource-to-farmer (farmer principal) (resource-id uint))
  (let (
    (current-resources (get-farmer-resources farmer))
  )
    (map-set farmer-resources farmer
      (unwrap-panic (as-max-len? (append current-resources resource-id) u20))
    )
  )
)

(define-private (add-harvest-to-farmer (farmer principal) (harvest-id uint))
  (let (
    (current-harvests (get-farmer-harvests farmer))
  )
    (map-set farmer-harvests farmer
      (unwrap-panic (as-max-len? (append current-harvests harvest-id) u50))
    )
  )
)

(define-public (register-farmer
  (name (string-ascii 256))
  (farm-size uint)
  (crop-type (string-ascii 64))
  (location (string-ascii 128)))
  (let (
    (existing-farmer (map-get? farmers tx-sender))
  )
    (asserts! (is-none existing-farmer) ERR-ALREADY-REGISTERED)
    (asserts! (> farm-size u0) ERR-INVALID-AMOUNT)
    
    (try! (stx-transfer? MIN-MEMBERSHIP-FEE tx-sender (as-contract tx-sender)))
    
    (map-set farmers tx-sender
      {
        name: name,
        farm-size: farm-size,
        crop-type: crop-type,
        location: location,
        membership-fee-paid: MIN-MEMBERSHIP-FEE,
        joined-at: stacks-block-height,
        is-active: true,
        reputation-score: u100,
        total-contributions: MIN-MEMBERSHIP-FEE
      }
    )
    
    (var-set farmer-counter (+ (var-get farmer-counter) u1))
    (var-set total-members (+ (var-get total-members) u1))
    (var-set cooperative-fund (+ (var-get cooperative-fund) MIN-MEMBERSHIP-FEE))
    
    (ok true)
  )
)

(define-public (add-resource
  (resource-type (string-ascii 64))
  (description (string-ascii 256))
  (cost-per-use uint)
  (location (string-ascii 128)))
  (let (
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
    (resource-id (+ (var-get resource-counter) u1))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (> cost-per-use u0) ERR-INVALID-AMOUNT)
    
    (map-set resources resource-id
      {
        owner: tx-sender,
        resource-type: resource-type,
        description: description,
        cost-per-use: cost-per-use,
        availability: true,
        location: location,
        total-uses: u0,
        created-at: stacks-block-height
      }
    )
    
    (add-resource-to-farmer tx-sender resource-id)
    (var-set resource-counter resource-id)
    
    (ok resource-id)
  )
)

(define-public (book-resource (resource-id uint) (duration uint))
  (let (
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
    (resource-data (unwrap! (get-resource resource-id) ERR-RESOURCE-NOT-FOUND))
    (total-cost (* (get cost-per-use resource-data) duration))
    (fee (calculate-resource-fee total-cost))
    (owner-payment (- total-cost fee))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (get availability resource-data) ERR-RESOURCE-NOT-FOUND)
    (asserts! (> duration u0) ERR-INVALID-AMOUNT)
    
    (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
    (try! (as-contract (stx-transfer? owner-payment tx-sender (get owner resource-data))))
    
    (map-set resource-bookings {resource-id: resource-id, farmer: tx-sender}
      {
        start-date: stacks-block-height,
        duration: duration,
        total-cost: total-cost,
        status: u1,
        booked-at: stacks-block-height
      }
    )
    
    (map-set resources resource-id
      (merge resource-data {
        total-uses: (+ (get total-uses resource-data) u1)
      })
    )
    
    (var-set cooperative-fund (+ (var-get cooperative-fund) fee))
    
    (ok true)
  )
)

(define-public (create-proposal
  (title (string-ascii 256))
  (description (string-ascii 512))
  (amount-requested uint))
  (let (
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
    (proposal-id (+ (var-get proposal-counter) u1))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (>= amount-requested MIN-PROPOSAL-AMOUNT) ERR-INVALID-AMOUNT)
    (asserts! (<= amount-requested (var-get cooperative-fund)) ERR-INSUFFICIENT-FUNDS)
    
    (map-set proposals proposal-id
      {
        proposer: tx-sender,
        title: title,
        description: description,
        amount-requested: amount-requested,
        voting-ends: (+ stacks-block-height VOTING-PERIOD),
        votes-for: u0,
        votes-against: u0,
        is-executed: false,
        created-at: stacks-block-height
      }
    )
    
    (var-set proposal-counter proposal-id)
    
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let (
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
    (proposal-data (unwrap! (get-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND))
    (existing-vote (map-get? votes {proposal-id: proposal-id, voter: tx-sender}))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (<= stacks-block-height (get voting-ends proposal-data)) ERR-VOTING-CLOSED)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    
    (map-set votes {proposal-id: proposal-id, voter: tx-sender}
      {
        vote: vote-for,
        voted-at: stacks-block-height
      }
    )
    
    (if vote-for
      (map-set proposals proposal-id
        (merge proposal-data {
          votes-for: (+ (get votes-for proposal-data) u1)
        })
      )
      (map-set proposals proposal-id
        (merge proposal-data {
          votes-against: (+ (get votes-against proposal-data) u1)
        })
      )
    )
    
    (ok true)
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let (
    (proposal-data (unwrap! (get-proposal proposal-id) ERR-PROPOSAL-NOT-FOUND))
  )
    (asserts! (> stacks-block-height (get voting-ends proposal-data)) ERR-VOTING-CLOSED)
    (asserts! (not (get is-executed proposal-data)) ERR-NOT-AUTHORIZED)
    (asserts! (> (get votes-for proposal-data) (get votes-against proposal-data)) ERR-NOT-AUTHORIZED)
    
    (try! (as-contract (stx-transfer? (get amount-requested proposal-data) tx-sender (get proposer proposal-data))))
    
    (map-set proposals proposal-id
      (merge proposal-data {is-executed: true})
    )
    
    (var-set cooperative-fund (- (var-get cooperative-fund) (get amount-requested proposal-data)))
    
    (ok true)
  )
)

(define-public (record-harvest
  (crop-type (string-ascii 64))
  (quantity uint)
  (quality-grade uint)
  (price-per-unit uint))
  (let (
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
    (harvest-id (+ (var-get harvest-counter) u1))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-QUANTITY)
    (asserts! (and (>= quality-grade u1) (<= quality-grade u5)) ERR-INVALID-QUANTITY)
    
    (map-set harvests harvest-id
      {
        farmer: tx-sender,
        crop-type: crop-type,
        quantity: quantity,
        quality-grade: quality-grade,
        price-per-unit: price-per-unit,
        harvest-date: stacks-block-height,
        is-sold: false,
        buyer: none
      }
    )
    
    (add-harvest-to-farmer tx-sender harvest-id)
    (var-set harvest-counter harvest-id)
    
    (ok harvest-id)
  )
)

(define-public (buy-harvest (harvest-id uint))
  (let (
    (harvest-data (unwrap! (get-harvest harvest-id) ERR-HARVEST-NOT-FOUND))
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
    (total-cost (* (get quantity harvest-data) (get price-per-unit harvest-data)))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-sold harvest-data)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq tx-sender (get farmer harvest-data))) ERR-NOT-AUTHORIZED)
    
    (try! (stx-transfer? total-cost tx-sender (get farmer harvest-data)))
    
    (map-set harvests harvest-id
      (merge harvest-data {
        is-sold: true,
        buyer: (some tx-sender)
      })
    )
    
    (ok true)
  )
)

(define-public (contribute-to-fund (amount uint))
  (let (
    (farmer-data (unwrap! (get-farmer tx-sender) ERR-FARMER-NOT-FOUND))
  )
    (asserts! (get is-active farmer-data) ERR-NOT-AUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    (map-set farmers tx-sender
      (merge farmer-data {
        total-contributions: (+ (get total-contributions farmer-data) amount),
        reputation-score: (+ (get reputation-score farmer-data) (/ amount u1000))
      })
    )
    
    (var-set cooperative-fund (+ (var-get cooperative-fund) amount))
    
    (ok true)
  )
)

(define-public (deactivate-farmer (farmer principal))
  (let (
    (farmer-data (unwrap! (get-farmer farmer) ERR-FARMER-NOT-FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set farmers farmer
      (merge farmer-data {is-active: false})
    )
    (ok true)
  )
)

(define-read-only (get-available-resources)
  (filter is-resource-available (list 
    u1 u2 u3 u4 u5 u6 u7 u8 u9 u10
    u11 u12 u13 u14 u15 u16 u17 u18 u19 u20
    u21 u22 u23 u24 u25 u26 u27 u28 u29 u30
    u31 u32 u33 u34 u35 u36 u37 u38 u39 u40
    u41 u42 u43 u44 u45 u46 u47 u48 u49 u50
  ))
)

(define-private (is-resource-available (resource-id uint))
  (match (get-resource resource-id)
    resource-data (get availability resource-data)
    false
  )
)
