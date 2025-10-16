;; RenewX - Marketplace Contract
;; Facilitates trading of renewable energy credits between buyers and sellers

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_ORDER_NOT_FOUND (err u201))
(define-constant ERR_INVALID_PRICE (err u202))
(define-constant ERR_INVALID_QUANTITY (err u203))
(define-constant ERR_INSUFFICIENT_FUNDS (err u204))
(define-constant ERR_ORDER_INACTIVE (err u205))
(define-constant ERR_SELF_TRADE (err u206))
(define-constant ERR_QUANTITY_MISMATCH (err u207))
(define-constant ERR_TRANSFER_FAILED (err u208))
(define-constant ERR_INVALID_ORDER_TYPE (err u209))
(define-constant ERR_ORDER_EXPIRED (err u210))

;; Order type constants
(define-constant ORDER_TYPE_BUY u1)
(define-constant ORDER_TYPE_SELL u2)

;; Order status constants
(define-constant ORDER_STATUS_ACTIVE u1)
(define-constant ORDER_STATUS_FILLED u2)
(define-constant ORDER_STATUS_CANCELLED u3)
(define-constant ORDER_STATUS_EXPIRED u4)

;; Energy source constants (matching credit-token contract)
(define-constant ENERGY_SOLAR u1)
(define-constant ENERGY_WIND u2)
(define-constant ENERGY_HYDRO u3)
(define-constant ENERGY_GEOTHERMAL u4)
(define-constant ENERGY_BIOMASS u5)
(define-constant ENERGY_OCEAN u6)
(define-constant ENERGY_ANY u99) ;; For orders accepting any energy source

;; Data Variables
(define-data-var order-counter uint u0)
(define-data-var trade-counter uint u0)
(define-data-var platform-fee-rate uint u25) ;; 0.25% in basis points
(define-data-var min-order-size uint u1) ;; Minimum 1 MWh
(define-data-var max-order-duration uint u144) ;; ~24 hours in blocks

;; Data Maps
(define-map market-orders
  { order-id: uint }
  {
    creator: principal,
    order-type: uint,
    energy-source: uint,
    quantity: uint, ;; in MWh
    price-per-mwh: uint, ;; in micro-STX
    total-value: uint,
    filled-quantity: uint,
    status: uint,
    creation-block: uint,
    expiry-block: uint,
    specific-credit-id: (optional uint) ;; For selling specific credits
  }
)

(define-map completed-trades
  { trade-id: uint }
  {
    order-id: uint,
    buyer: principal,
    seller: principal,
    credit-id: uint,
    quantity: uint,
    price-per-mwh: uint,
    total-value: uint,
    platform-fee: uint,
    execution-block: uint,
    energy-source: uint
  }
)

(define-map user-orders
  { user: principal, index: uint }
  { order-id: uint }
)

(define-map user-order-count
  { user: principal }
  { count: uint }
)

(define-map order-book-by-source
  { energy-source: uint, order-type: uint, index: uint }
  { order-id: uint }
)

(define-map source-order-count
  { energy-source: uint, order-type: uint }
  { count: uint }
)

(define-map market-stats
  { energy-source: uint }
  {
    last-price: uint,
    volume-24h: uint,
    trades-24h: uint,
    high-24h: uint,
    low-24h: uint
  }
)

(define-map platform-revenue
  { period: uint }
  { total-fees: uint }
)

;; Create sell order for specific renewable energy credit
(define-public (create-sell-order (credit-id uint)
                                  (price-per-mwh uint)
                                  (duration-blocks uint))
  (let (
    (order-id (+ (var-get order-counter) u1))
    (seller tx-sender)
    (expiry-block (+ stacks-block-height duration-blocks))
  )
    (begin
      ;; Validate price
      (asserts! (> price-per-mwh u0) ERR_INVALID_PRICE)
      
      ;; Validate duration
      (asserts! (<= duration-blocks (var-get max-order-duration)) ERR_INVALID_QUANTITY)
      (asserts! (> duration-blocks u0) ERR_INVALID_QUANTITY)
      
      ;; Note: In a full implementation, we would verify credit ownership here
      ;; For this demo, we'll assume the seller owns the credit
      
      ;; Create sell order with placeholder values
      (let (
        (quantity u100) ;; Placeholder - would get from credit details
        (energy-source ENERGY_SOLAR) ;; Placeholder - would get from credit details
        (total-value (* quantity price-per-mwh))
      )
        (map-set market-orders
          { order-id: order-id }
          {
            creator: seller,
            order-type: ORDER_TYPE_SELL,
            energy-source: energy-source,
            quantity: quantity,
            price-per-mwh: price-per-mwh,
            total-value: total-value,
            filled-quantity: u0,
            status: ORDER_STATUS_ACTIVE,
            creation-block: stacks-block-height,
            expiry-block: expiry-block,
            specific-credit-id: (some credit-id)
          }
        )
        
        ;; Update user order tracking
        (update-user-orders seller order-id)
        
        ;; Update order book
        (update-order-book energy-source ORDER_TYPE_SELL order-id)
        
        ;; Update counter
        (var-set order-counter order-id)
        
        (ok order-id)
      )
    )
  )
)

;; Create buy order for renewable energy credits
(define-public (create-buy-order (energy-source uint)
                                 (quantity uint)
                                 (price-per-mwh uint)
                                 (duration-blocks uint))
  (let (
    (order-id (+ (var-get order-counter) u1))
    (buyer tx-sender)
    (total-value (* quantity price-per-mwh))
    (expiry-block (+ stacks-block-height duration-blocks))
  )
    (begin
      ;; Validate inputs
      (asserts! (>= quantity (var-get min-order-size)) ERR_INVALID_QUANTITY)
      (asserts! (> price-per-mwh u0) ERR_INVALID_PRICE)
      (asserts! (is-valid-energy-source energy-source) ERR_INVALID_ORDER_TYPE)
      (asserts! (<= duration-blocks (var-get max-order-duration)) ERR_INVALID_QUANTITY)
      
      ;; Note: In a full implementation, we would escrow the STX here
      ;; For this demo, we'll assume sufficient funds
      
      ;; Create buy order
      (map-set market-orders
        { order-id: order-id }
        {
          creator: buyer,
          order-type: ORDER_TYPE_BUY,
          energy-source: energy-source,
          quantity: quantity,
          price-per-mwh: price-per-mwh,
          total-value: total-value,
          filled-quantity: u0,
          status: ORDER_STATUS_ACTIVE,
          creation-block: stacks-block-height,
          expiry-block: expiry-block,
          specific-credit-id: none
        }
      )
      
      ;; Update user order tracking
      (update-user-orders buyer order-id)
      
      ;; Update order book
      (update-order-book energy-source ORDER_TYPE_BUY order-id)
      
      ;; Update counter
      (var-set order-counter order-id)
      
      (ok order-id)
    )
  )
)

;; Execute trade between buy and sell orders
(define-public (execute-trade (buy-order-id uint) (sell-order-id uint))
  (let (
    (trade-id (+ (var-get trade-counter) u1))
    (executor tx-sender)
  )
    (begin
      ;; Get buy order
      (match (map-get? market-orders { order-id: buy-order-id })
        buy-order
          ;; Get sell order
          (match (map-get? market-orders { order-id: sell-order-id })
            sell-order
              (begin
                ;; Validate orders are active
                (asserts! (is-eq (get status buy-order) ORDER_STATUS_ACTIVE) ERR_ORDER_INACTIVE)
                (asserts! (is-eq (get status sell-order) ORDER_STATUS_ACTIVE) ERR_ORDER_INACTIVE)
                
                ;; Validate order types
                (asserts! (is-eq (get order-type buy-order) ORDER_TYPE_BUY) ERR_INVALID_ORDER_TYPE)
                (asserts! (is-eq (get order-type sell-order) ORDER_TYPE_SELL) ERR_INVALID_ORDER_TYPE)
                
                ;; Validate energy source compatibility
                (asserts! (or (is-eq (get energy-source buy-order) (get energy-source sell-order))
                             (is-eq (get energy-source buy-order) ENERGY_ANY)) ERR_INVALID_ORDER_TYPE)
                
                ;; Validate quantity match
                (asserts! (is-eq (get quantity buy-order) (get quantity sell-order)) ERR_QUANTITY_MISMATCH)
                
                ;; Validate price compatibility (buy price >= sell price)
                (asserts! (>= (get price-per-mwh buy-order) (get price-per-mwh sell-order)) ERR_INVALID_PRICE)
                
                ;; Calculate trade details
                (let (
                  (trade-quantity (get quantity sell-order))
                  (trade-price (get price-per-mwh sell-order))
                  (trade-value (* trade-quantity trade-price))
                  (platform-fee (/ (* trade-value (var-get platform-fee-rate)) u10000))
                  (seller-proceeds (- trade-value platform-fee))
                  (buyer (get creator buy-order))
                  (seller (get creator sell-order))
                  (credit-id (default-to u0 (get specific-credit-id sell-order)))
                )
                  ;; Prevent self-trading
                  (asserts! (not (is-eq buyer seller)) ERR_SELF_TRADE)
                  
                  ;; Record the trade
                  (map-set completed-trades
                    { trade-id: trade-id }
                    {
                      order-id: sell-order-id,
                      buyer: buyer,
                      seller: seller,
                      credit-id: credit-id,
                      quantity: trade-quantity,
                      price-per-mwh: trade-price,
                      total-value: trade-value,
                      platform-fee: platform-fee,
                      execution-block: stacks-block-height,
                      energy-source: (get energy-source sell-order)
                    }
                  )
                  
                  ;; Update order statuses
                  (map-set market-orders
                    { order-id: buy-order-id }
                    (merge buy-order { status: ORDER_STATUS_FILLED, filled-quantity: trade-quantity })
                  )
                  
                  (map-set market-orders
                    { order-id: sell-order-id }
                    (merge sell-order { status: ORDER_STATUS_FILLED, filled-quantity: trade-quantity })
                  )
                  
                  ;; Update market statistics
                  (update-market-stats (get energy-source sell-order) trade-price trade-quantity)
                  
                  ;; Update trade counter
                  (var-set trade-counter trade-id)
                  
                  (ok trade-id)
                )
              )
            ERR_ORDER_NOT_FOUND
          )
        ERR_ORDER_NOT_FOUND
      )
    )
  )
)

;; Cancel active order
(define-public (cancel-order (order-id uint))
  (let (
    (caller tx-sender)
  )
    (begin
      ;; Get order details
      (match (map-get? market-orders { order-id: order-id })
        order-data
          (begin
            ;; Validate caller is order creator
            (asserts! (is-eq caller (get creator order-data)) ERR_NOT_AUTHORIZED)
            
            ;; Validate order is active
            (asserts! (is-eq (get status order-data) ORDER_STATUS_ACTIVE) ERR_ORDER_INACTIVE)
            
            ;; Update order status
            (map-set market-orders
              { order-id: order-id }
              (merge order-data { status: ORDER_STATUS_CANCELLED })
            )
            
            (ok true)
          )
        ERR_ORDER_NOT_FOUND
      )
    )
  )
)

;; Helper functions

;; Check if energy source is valid
(define-private (is-valid-energy-source (source uint))
  (or (is-eq source ENERGY_SOLAR)
      (is-eq source ENERGY_WIND)
      (is-eq source ENERGY_HYDRO)
      (is-eq source ENERGY_GEOTHERMAL)
      (is-eq source ENERGY_BIOMASS)
      (is-eq source ENERGY_OCEAN)
      (is-eq source ENERGY_ANY))
)

;; Update user order tracking
(define-private (update-user-orders (user principal) (order-id uint))
  (let (
    (current-count (default-to u0 (get count (map-get? user-order-count { user: user }))))
    (new-count (+ current-count u1))
  )
    (map-set user-orders
      { user: user, index: new-count }
      { order-id: order-id }
    )
    (map-set user-order-count
      { user: user }
      { count: new-count }
    )
  )
)

;; Update order book for energy source
(define-private (update-order-book (energy-source uint) (order-type uint) (order-id uint))
  (let (
    (current-count (default-to u0 (get count (map-get? source-order-count 
                                                      { energy-source: energy-source, order-type: order-type }))))
    (new-count (+ current-count u1))
  )
    (map-set order-book-by-source
      { energy-source: energy-source, order-type: order-type, index: new-count }
      { order-id: order-id }
    )
    (map-set source-order-count
      { energy-source: energy-source, order-type: order-type }
      { count: new-count }
    )
  )
)

;; Update market statistics
(define-private (update-market-stats (energy-source uint) (price uint) (quantity uint))
  (let (
    (current-stats (default-to 
                    { last-price: u0, volume-24h: u0, trades-24h: u0, high-24h: u0, low-24h: u0 }
                    (map-get? market-stats { energy-source: energy-source })))
    (new-volume (+ (get volume-24h current-stats) quantity))
    (new-trades (+ (get trades-24h current-stats) u1))
    (new-high (if (> price (get high-24h current-stats)) price (get high-24h current-stats)))
    (new-low (if (or (is-eq (get low-24h current-stats) u0) (< price (get low-24h current-stats))) 
                price 
                (get low-24h current-stats)))
  )
    (map-set market-stats
      { energy-source: energy-source }
      {
        last-price: price,
        volume-24h: new-volume,
        trades-24h: new-trades,
        high-24h: new-high,
        low-24h: new-low
      }
    )
  )
)

;; Read-only functions

;; Get order details
(define-read-only (get-order-details (order-id uint))
  (map-get? market-orders { order-id: order-id })
)

;; Get trade details
(define-read-only (get-trade-details (trade-id uint))
  (map-get? completed-trades { trade-id: trade-id })
)

;; Get market statistics for energy source
(define-read-only (get-market-stats (energy-source uint))
  (map-get? market-stats { energy-source: energy-source })
)

;; Get user order count
(define-read-only (get-user-order-count (user principal))
  (default-to u0 (get count (map-get? user-order-count { user: user })))
)

;; Get total orders
(define-read-only (get-total-orders)
  (var-get order-counter)
)

;; Get total trades
(define-read-only (get-total-trades)
  (var-get trade-counter)
)

;; Get platform fee rate
(define-read-only (get-platform-fee-rate)
  (var-get platform-fee-rate)
)

;; Get minimum order size
(define-read-only (get-min-order-size)
  (var-get min-order-size)
)

;; Get maximum order duration
(define-read-only (get-max-order-duration)
  (var-get max-order-duration)
)

;; Calculate trading fee for given value
(define-read-only (calculate-trading-fee (trade-value uint))
  (/ (* trade-value (var-get platform-fee-rate)) u10000)
)

;; Admin functions (contract owner only)

;; Set platform fee rate
(define-public (set-platform-fee-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (<= new-rate u1000) ERR_INVALID_PRICE) ;; Max 10%
    (var-set platform-fee-rate new-rate)
    (ok true)
  )
)

;; Set minimum order size
(define-public (set-min-order-size (new-size uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (> new-size u0) ERR_INVALID_QUANTITY)
    (var-set min-order-size new-size)
    (ok true)
  )
)

;; Set maximum order duration
(define-public (set-max-order-duration (new-duration uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (> new-duration u0) ERR_INVALID_QUANTITY)
    (var-set max-order-duration new-duration)
    (ok true)
  )
)
