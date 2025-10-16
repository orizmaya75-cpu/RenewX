;; RenewX - Credit Token Contract
;; Manages renewable energy credit tokens and producer verification

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_PRODUCER_NOT_FOUND (err u101))
(define-constant ERR_PRODUCER_NOT_VERIFIED (err u102))
(define-constant ERR_INVALID_ENERGY_AMOUNT (err u103))
(define-constant ERR_INSUFFICIENT_BALANCE (err u104))
(define-constant ERR_INVALID_ENERGY_SOURCE (err u105))
(define-constant ERR_CREDIT_NOT_FOUND (err u106))
(define-constant ERR_ALREADY_REGISTERED (err u107))
(define-constant ERR_TRANSFER_FAILED (err u108))
(define-constant ERR_INVALID_METADATA (err u109))
(define-constant ERR_CREDIT_RETIRED (err u110))

;; Energy source constants
(define-constant ENERGY_SOLAR u1)
(define-constant ENERGY_WIND u2)
(define-constant ENERGY_HYDRO u3)
(define-constant ENERGY_GEOTHERMAL u4)
(define-constant ENERGY_BIOMASS u5)
(define-constant ENERGY_OCEAN u6)

;; Producer status constants
(define-constant STATUS_PENDING u0)
(define-constant STATUS_VERIFIED u1)
(define-constant STATUS_SUSPENDED u2)
(define-constant STATUS_REJECTED u3)

;; Data Variables
(define-data-var credit-counter uint u0)
(define-data-var producer-counter uint u0)
(define-data-var total-supply uint u0)
(define-data-var platform-fee uint u25) ;; 0.25% in basis points

;; Data Maps
(define-map producers
  { producer-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    energy-source: uint,
    location: (string-ascii 50),
    capacity-kw: uint,
    status: uint,
    registration-date: uint,
    total-credits-issued: uint,
    certification-ids: (list 5 (string-ascii 50))
  }
)

(define-map producer-lookup
  { owner: principal }
  { producer-id: uint }
)

(define-map renewable-credits
  { credit-id: uint }
  {
    producer-id: uint,
    energy-amount: uint, ;; in MWh
    energy-source: uint,
    production-period: (string-ascii 20),
    vintage-year: uint,
    certification-id: (string-ascii 50),
    creation-date: uint,
    retired: bool,
    retirement-date: (optional uint)
  }
)

(define-map credit-balances
  { owner: principal }
  { balance: uint }
)

(define-map credit-ownership
  { credit-id: uint }
  { owner: principal }
)

(define-map owner-credits
  { owner: principal, index: uint }
  { credit-id: uint }
)

(define-map owner-credit-count
  { owner: principal }
  { count: uint }
)

(define-map energy-source-names
  { source-id: uint }
  { name: (string-ascii 20) }
)

;; Initialize energy source names
(map-set energy-source-names { source-id: ENERGY_SOLAR } { name: "Solar" })
(map-set energy-source-names { source-id: ENERGY_WIND } { name: "Wind" })
(map-set energy-source-names { source-id: ENERGY_HYDRO } { name: "Hydro" })
(map-set energy-source-names { source-id: ENERGY_GEOTHERMAL } { name: "Geothermal" })
(map-set energy-source-names { source-id: ENERGY_BIOMASS } { name: "Biomass" })
(map-set energy-source-names { source-id: ENERGY_OCEAN } { name: "Ocean" })

;; Register new renewable energy producer
(define-public (register-producer (name (string-ascii 100))
                                  (energy-source uint)
                                  (location (string-ascii 50))
                                  (capacity-kw uint)
                                  (certification-ids (list 5 (string-ascii 50))))
  (let (
    (producer-id (+ (var-get producer-counter) u1))
    (owner tx-sender)
  )
    (begin
      ;; Check if producer already registered
      (asserts! (is-none (map-get? producer-lookup { owner: owner })) ERR_ALREADY_REGISTERED)
      
      ;; Validate energy source
      (asserts! (is-valid-energy-source energy-source) ERR_INVALID_ENERGY_SOURCE)
      
      ;; Validate inputs
      (asserts! (> (len name) u0) ERR_INVALID_METADATA)
      (asserts! (> capacity-kw u0) ERR_INVALID_METADATA)
      (asserts! (> (len location) u0) ERR_INVALID_METADATA)
      
      ;; Create producer record
      (map-set producers
        { producer-id: producer-id }
        {
          owner: owner,
          name: name,
          energy-source: energy-source,
          location: location,
          capacity-kw: capacity-kw,
          status: STATUS_PENDING,
          registration-date: stacks-block-height,
          total-credits-issued: u0,
          certification-ids: certification-ids
        }
      )
      
      ;; Create lookup mapping
      (map-set producer-lookup
        { owner: owner }
        { producer-id: producer-id }
      )
      
      ;; Update counter
      (var-set producer-counter producer-id)
      
      (ok producer-id)
    )
  )
)

;; Verify producer (contract owner only)
(define-public (verify-producer (producer-id uint))
  (begin
    ;; Only contract owner can verify producers
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    
    ;; Get producer data
    (match (map-get? producers { producer-id: producer-id })
      producer-data
        (begin
          ;; Update verification status
          (map-set producers
            { producer-id: producer-id }
            (merge producer-data { status: STATUS_VERIFIED })
          )
          (ok true)
        )
      ERR_PRODUCER_NOT_FOUND
    )
  )
)

;; Mint renewable energy credits
(define-public (mint-credits (energy-amount uint)
                             (production-period (string-ascii 20))
                             (vintage-year uint)
                             (certification-id (string-ascii 50)))
  (let (
    (credit-id (+ (var-get credit-counter) u1))
    (producer-owner tx-sender)
  )
    (begin
      ;; Get producer info
      (match (map-get? producer-lookup { owner: producer-owner })
        lookup-data
          (let ((producer-id (get producer-id lookup-data)))
            (begin
              ;; Validate producer is verified
              (asserts! (is-producer-verified producer-id) ERR_PRODUCER_NOT_VERIFIED)
              
              ;; Validate energy amount
              (asserts! (> energy-amount u0) ERR_INVALID_ENERGY_AMOUNT)
              
              ;; Validate vintage year
              (asserts! (> vintage-year u2000) ERR_INVALID_METADATA)
              (asserts! (<= vintage-year u2030) ERR_INVALID_METADATA)
              
              ;; Get producer data for energy source
              (match (map-get? producers { producer-id: producer-id })
                producer-data
                  (begin
                    ;; Create credit record
                    (map-set renewable-credits
                      { credit-id: credit-id }
                      {
                        producer-id: producer-id,
                        energy-amount: energy-amount,
                        energy-source: (get energy-source producer-data),
                        production-period: production-period,
                        vintage-year: vintage-year,
                        certification-id: certification-id,
                        creation-date: stacks-block-height,
                        retired: false,
                        retirement-date: none
                      }
                    )
                    
                    ;; Set credit ownership
                    (map-set credit-ownership
                      { credit-id: credit-id }
                      { owner: producer-owner }
                    )
                    
                    ;; Update owner credit tracking
                    (update-owner-credits producer-owner credit-id)
                    
                    ;; Update producer stats
                    (update-producer-stats producer-id energy-amount)
                    
                    ;; Update balance
                    (update-balance producer-owner energy-amount)
                    
                    ;; Update total supply
                    (var-set total-supply (+ (var-get total-supply) energy-amount))
                    
                    ;; Update counter
                    (var-set credit-counter credit-id)
                    
                    (ok credit-id)
                  )
                ERR_PRODUCER_NOT_FOUND
              )
            )
          )
        ERR_PRODUCER_NOT_FOUND
      )
    )
  )
)

;; Transfer credits between accounts
(define-public (transfer-credits (credit-id uint) (recipient principal))
  (let (
    (sender tx-sender)
  )
    (begin
      ;; Verify ownership
      (match (map-get? credit-ownership { credit-id: credit-id })
        ownership-data
          (begin
            ;; Check if sender owns the credit
            (asserts! (is-eq sender (get owner ownership-data)) ERR_NOT_AUTHORIZED)
            
            ;; Get credit details
            (match (map-get? renewable-credits { credit-id: credit-id })
              credit-data
                (begin
                  ;; Check if credit is not retired
                  (asserts! (not (get retired credit-data)) ERR_CREDIT_RETIRED)
                  
                  ;; Update ownership
                  (map-set credit-ownership
                    { credit-id: credit-id }
                    { owner: recipient }
                  )
                  
                  ;; Update balances
                  (let ((energy-amount (get energy-amount credit-data)))
                    (update-balance sender (- u0 energy-amount))
                    (update-balance recipient energy-amount)
                  )
                  
                  ;; Update owner credit tracking
                  (update-owner-credits recipient credit-id)
                  
                  (ok true)
                )
              ERR_CREDIT_NOT_FOUND
            )
          )
        ERR_CREDIT_NOT_FOUND
      )
    )
  )
)

;; Retire credits for carbon offset
(define-public (retire-credits (credit-id uint))
  (let (
    (owner tx-sender)
  )
    (begin
      ;; Verify ownership
      (match (map-get? credit-ownership { credit-id: credit-id })
        ownership-data
          (begin
            ;; Check if sender owns the credit
            (asserts! (is-eq owner (get owner ownership-data)) ERR_NOT_AUTHORIZED)
            
            ;; Get credit details
            (match (map-get? renewable-credits { credit-id: credit-id })
              credit-data
                (begin
                  ;; Check if credit is not already retired
                  (asserts! (not (get retired credit-data)) ERR_CREDIT_RETIRED)
                  
                  ;; Mark credit as retired
                  (map-set renewable-credits
                    { credit-id: credit-id }
                    (merge credit-data 
                           { retired: true, 
                             retirement-date: (some stacks-block-height) })
                  )
                  
                  ;; Update balance (reduce by energy amount)
                  (let ((energy-amount (get energy-amount credit-data)))
                    (update-balance owner (- u0 energy-amount))
                  )
                  
                  (ok true)
                )
              ERR_CREDIT_NOT_FOUND
            )
          )
        ERR_CREDIT_NOT_FOUND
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
      (is-eq source ENERGY_OCEAN))
)

;; Check if producer is verified
(define-private (is-producer-verified (producer-id uint))
  (match (map-get? producers { producer-id: producer-id })
    producer-data (is-eq (get status producer-data) STATUS_VERIFIED)
    false
  )
)

;; Update producer statistics
(define-private (update-producer-stats (producer-id uint) (energy-amount uint))
  (match (map-get? producers { producer-id: producer-id })
    producer-data
      (map-set producers
        { producer-id: producer-id }
        (merge producer-data 
               { total-credits-issued: (+ (get total-credits-issued producer-data) energy-amount) })
      )
    false
  )
)

;; Update account balance
(define-private (update-balance (account principal) (amount uint))
  (let (
    (current-balance (default-to u0 (get balance (map-get? credit-balances { owner: account }))))
    (new-balance (+ current-balance amount))
  )
    (map-set credit-balances
      { owner: account }
      { balance: new-balance }
    )
  )
)

;; Update owner credit tracking
(define-private (update-owner-credits (owner principal) (credit-id uint))
  (let (
    (current-count (default-to u0 (get count (map-get? owner-credit-count { owner: owner }))))
    (new-count (+ current-count u1))
  )
    (map-set owner-credits
      { owner: owner, index: new-count }
      { credit-id: credit-id }
    )
    (map-set owner-credit-count
      { owner: owner }
      { count: new-count }
    )
  )
)

;; Read-only functions

;; Get producer details
(define-read-only (get-producer-details (producer-id uint))
  (map-get? producers { producer-id: producer-id })
)

;; Get producer by address
(define-read-only (get-producer-by-address (owner principal))
  (match (map-get? producer-lookup { owner: owner })
    lookup-data (map-get? producers { producer-id: (get producer-id lookup-data) })
    none
  )
)

;; Get credit details
(define-read-only (get-credit-details (credit-id uint))
  (map-get? renewable-credits { credit-id: credit-id })
)

;; Get credit owner
(define-read-only (get-credit-owner (credit-id uint))
  (map-get? credit-ownership { credit-id: credit-id })
)

;; Get account balance
(define-read-only (get-balance (owner principal))
  (default-to u0 (get balance (map-get? credit-balances { owner: owner })))
)

;; Get total supply
(define-read-only (get-total-supply)
  (var-get total-supply)
)

;; Get total credits issued
(define-read-only (get-total-credits-issued)
  (var-get credit-counter)
)

;; Get total producers
(define-read-only (get-total-producers)
  (var-get producer-counter)
)

;; Get energy source name
(define-read-only (get-energy-source-name (source-id uint))
  (map-get? energy-source-names { source-id: source-id })
)

;; Check if credit is retired
(define-read-only (is-credit-retired (credit-id uint))
  (match (map-get? renewable-credits { credit-id: credit-id })
    credit-data (get retired credit-data)
    false
  )
)

;; Get platform fee
(define-read-only (get-platform-fee)
  (var-get platform-fee)
)

;; Set platform fee (contract owner only)
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (<= new-fee u1000) ERR_INVALID_METADATA) ;; Max 10%
    (var-set platform-fee new-fee)
    (ok true)
  )
)
