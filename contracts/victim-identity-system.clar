;; Disaster Victim Identity System
;; A blockchain-based identity verification system for disaster relief operations

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-not-verified (err u104))
(define-constant err-duplicate-aid (err u105))
(define-constant err-authority-not-active (err u106))
(define-constant err-insufficient-verifications (err u107))
(define-constant err-invalid-biometric (err u108))
(define-constant err-family-link-exists (err u109))
(define-constant err-self-verification (err u110))

;; Victim status types
(define-constant status-registered u1)
(define-constant status-verified u2)
(define-constant status-missing u3)
(define-constant status-reunited u4)
(define-constant status-deceased u5)

;; Aid types
(define-constant aid-type-food u1)
(define-constant aid-type-shelter u2)
(define-constant aid-type-medical u3)
(define-constant aid-type-financial u4)
(define-constant aid-type-clothing u5)

;; Data Variables
(define-data-var victim-count uint u0)
(define-data-var authority-count uint u0)
(define-data-var aid-distribution-count uint u0)
(define-data-var required-verifications uint u2)

;; Data Maps

;; Victim identity records
(define-map victims
  principal
  {
    victim-id: uint,
    full-name: (string-ascii 100),
    biometric-hash: (buff 32),
    date-of-birth: uint,
    disaster-event: (string-ascii 50),
    location: (string-ascii 100),
    status: uint,
    registration-time: uint,
    last-updated: uint,
    verification-count: uint,
    emergency-contact: (optional principal),
    notes: (string-ascii 200)
  }
)

;; Biometric hash to principal mapping for quick lookups
(define-map biometric-index
  (buff 32)
  principal
)

;; Authority registry
(define-map authorities
  principal
  {
    authority-id: uint,
    organization-name: (string-ascii 100),
    authority-type: (string-ascii 50),
    registration-time: uint,
    is-active: bool,
    verification-count: uint,
    reputation-score: uint
  }
)

;; Verification records (authority verifies victim)
(define-map verifications
  { victim: principal, authority: principal }
  {
    verified-at: uint,
    verification-notes: (string-ascii 200)
  }
)

;; Aid distribution records
(define-map aid-distributions
  uint
  {
    distribution-id: uint,
    victim: principal,
    aid-type: uint,
    amount: uint,
    distributed-by: principal,
    distribution-time: uint,
    location: (string-ascii 100),
    notes: (string-ascii 200)
  }
)

;; Track aid received by victim and type
(define-map victim-aid-tracking
  { victim: principal, aid-type: uint }
  {
    total-received: uint,
    last-received: uint,
    distribution-count: uint
  }
)

;; Family linkages
(define-map family-links
  { victim1: principal, victim2: principal }
  {
    relationship: (string-ascii 50),
    verified: bool,
    linked-at: uint
  }
)

;; Missing persons list
(define-map missing-persons
  principal
  {
    reported-by: principal,
    reported-at: uint,
    last-known-location: (string-ascii 100),
    description: (string-ascii 200)
  }
)

;; Read-only functions

(define-read-only (get-victim-info (victim principal))
  (ok (map-get? victims victim))
)

(define-read-only (get-victim-by-biometric (biometric-hash (buff 32)))
  (ok (map-get? biometric-index biometric-hash))
)

(define-read-only (get-authority-info (authority principal))
  (ok (map-get? authorities authority))
)

(define-read-only (is-authority-active (authority principal))
  (match (map-get? authorities authority)
    authority-data (ok (get is-active authority-data))
    (ok false)
  )
)

(define-read-only (get-verification (victim principal) (authority principal))
  (ok (map-get? verifications { victim: victim, authority: authority }))
)

(define-read-only (get-aid-distribution (distribution-id uint))
  (ok (map-get? aid-distributions distribution-id))
)

(define-read-only (get-victim-aid-summary (victim principal) (aid-type uint))
  (ok (map-get? victim-aid-tracking { victim: victim, aid-type: aid-type }))
)

(define-read-only (get-family-link (victim1 principal) (victim2 principal))
  (ok (map-get? family-links { victim1: victim1, victim2: victim2 }))
)

(define-read-only (get-missing-person-info (victim principal))
  (ok (map-get? missing-persons victim))
)

(define-read-only (get-total-victims)
  (ok (var-get victim-count))
)

(define-read-only (get-total-authorities)
  (ok (var-get authority-count))
)

(define-read-only (get-total-aid-distributions)
  (ok (var-get aid-distribution-count))
)

(define-read-only (get-required-verifications)
  (ok (var-get required-verifications))
)

(define-read-only (is-victim-verified (victim principal))
  (match (map-get? victims victim)
    victim-data (ok (>= (get verification-count victim-data) (var-get required-verifications)))
    (ok false)
  )
)

;; Public functions

;; Authority management
(define-public (register-authority (organization-name (string-ascii 100)) (authority-type (string-ascii 50)))
  (let
    (
      (new-authority-id (+ (var-get authority-count) u1))
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? authorities caller)) err-already-exists)
    (map-set authorities caller {
      authority-id: new-authority-id,
      organization-name: organization-name,
      authority-type: authority-type,
      registration-time: stacks-block-height,
      is-active: true,
      verification-count: u0,
      reputation-score: u100
    })
    (var-set authority-count new-authority-id)
    (ok new-authority-id)
  )
)

(define-public (deactivate-authority (authority principal))
  (let
    (
      (authority-data (unwrap! (map-get? authorities authority) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (map-set authorities authority
      (merge authority-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (reactivate-authority (authority principal))
  (let
    (
      (authority-data (unwrap! (map-get? authorities authority) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (map-set authorities authority
      (merge authority-data { is-active: true })
    )
    (ok true)
  )
)

;; Victim registration
(define-public (register-victim 
  (full-name (string-ascii 100))
  (biometric-hash (buff 32))
  (date-of-birth uint)
  (disaster-event (string-ascii 50))
  (location (string-ascii 100))
  (notes (string-ascii 200))
  (victim-principal principal))
  (let
    (
      (new-victim-id (+ (var-get victim-count) u1))
      (caller tx-sender)
      (authority-data (unwrap! (map-get? authorities caller) err-unauthorized))
    )
    (asserts! (get is-active authority-data) err-authority-not-active)
    (asserts! (is-none (map-get? victims victim-principal)) err-already-exists)
    (asserts! (is-none (map-get? biometric-index biometric-hash)) err-invalid-biometric)
    (asserts! (> (len biometric-hash) u0) err-invalid-biometric)
    
    (map-set victims victim-principal {
      victim-id: new-victim-id,
      full-name: full-name,
      biometric-hash: biometric-hash,
      date-of-birth: date-of-birth,
      disaster-event: disaster-event,
      location: location,
      status: status-registered,
      registration-time: stacks-block-height,
      last-updated: stacks-block-height,
      verification-count: u0,
      emergency-contact: none,
      notes: notes
    })
    
    (map-set biometric-index biometric-hash victim-principal)
    (var-set victim-count new-victim-id)
    (ok new-victim-id)
  )
)

(define-public (verify-victim-identity (victim principal) (verification-notes (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (authority-data (unwrap! (map-get? authorities caller) err-unauthorized))
      (victim-data (unwrap! (map-get? victims victim) err-not-found))
      (existing-verification (map-get? verifications { victim: victim, authority: caller }))
    )
    (asserts! (get is-active authority-data) err-authority-not-active)
    (asserts! (is-none existing-verification) err-already-exists)
    (asserts! (not (is-eq caller victim)) err-self-verification)
    
    (map-set verifications 
      { victim: victim, authority: caller }
      {
        verified-at: stacks-block-height,
        verification-notes: verification-notes
      }
    )
    
    (let
      (
        (new-verification-count (+ (get verification-count victim-data) u1))
        (new-status (if (>= new-verification-count (var-get required-verifications)) 
                      status-verified 
                      (get status victim-data)))
      )
      (map-set victims victim
        (merge victim-data {
          verification-count: new-verification-count,
          status: new-status,
          last-updated: stacks-block-height
        })
      )
      
      (map-set authorities caller
        (merge authority-data {
          verification-count: (+ (get verification-count authority-data) u1),
          reputation-score: (+ (get reputation-score authority-data) u1)
        })
      )
      
      (ok new-verification-count)
    )
  )
)

(define-public (update-victim-status (victim principal) (new-status uint))
  (let
    (
      (caller tx-sender)
      (authority-data (unwrap! (map-get? authorities caller) err-unauthorized))
      (victim-data (unwrap! (map-get? victims victim) err-not-found))
    )
    (asserts! (get is-active authority-data) err-authority-not-active)
    (asserts! (<= new-status status-deceased) err-invalid-status)
    (asserts! (>= new-status status-registered) err-invalid-status)
    
    (map-set victims victim
      (merge victim-data {
        status: new-status,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (update-emergency-contact (emergency-contact principal))
  (let
    (
      (caller tx-sender)
      (victim-data (unwrap! (map-get? victims caller) err-not-found))
    )
    (map-set victims caller
      (merge victim-data {
        emergency-contact: (some emergency-contact),
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Aid distribution
(define-public (record-aid-distribution
  (victim principal)
  (aid-type uint)
  (amount uint)
  (location (string-ascii 100))
  (notes (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (authority-data (unwrap! (map-get? authorities caller) err-unauthorized))
      (victim-data (unwrap! (map-get? victims victim) err-not-found))
      (new-distribution-id (+ (var-get aid-distribution-count) u1))
      (aid-tracking (default-to 
        { total-received: u0, last-received: u0, distribution-count: u0 }
        (map-get? victim-aid-tracking { victim: victim, aid-type: aid-type })
      ))
    )
    (asserts! (get is-active authority-data) err-authority-not-active)
    (asserts! (>= (get verification-count victim-data) (var-get required-verifications)) err-not-verified)
    (asserts! (<= aid-type aid-type-clothing) err-invalid-status)
    (asserts! (>= aid-type aid-type-food) err-invalid-status)
    
    (map-set aid-distributions new-distribution-id {
      distribution-id: new-distribution-id,
      victim: victim,
      aid-type: aid-type,
      amount: amount,
      distributed-by: caller,
      distribution-time: stacks-block-height,
      location: location,
      notes: notes
    })
    
    (map-set victim-aid-tracking 
      { victim: victim, aid-type: aid-type }
      {
        total-received: (+ (get total-received aid-tracking) amount),
        last-received: stacks-block-height,
        distribution-count: (+ (get distribution-count aid-tracking) u1)
      }
    )
    
    (var-set aid-distribution-count new-distribution-id)
    (ok new-distribution-id)
  )
)

(define-public (check-aid-eligibility (victim principal) (aid-type uint))
  (let
    (
      (victim-data (unwrap! (map-get? victims victim) err-not-found))
      (aid-tracking (map-get? victim-aid-tracking { victim: victim, aid-type: aid-type }))
    )
    (asserts! (>= (get verification-count victim-data) (var-get required-verifications)) err-not-verified)
    (ok {
      is-verified: true,
      last-aid-received: (match aid-tracking
        tracking-data (get last-received tracking-data)
        u0
      ),
      total-aid-received: (match aid-tracking
        tracking-data (get total-received tracking-data)
        u0
      )
    })
  )
)

;; Family reunification
(define-public (link-family-member (relative principal) (relationship (string-ascii 50)))
  (let
    (
      (caller tx-sender)
      (victim-data (unwrap! (map-get? victims caller) err-not-found))
      (relative-data (unwrap! (map-get? victims relative) err-not-found))
      (existing-link (map-get? family-links { victim1: caller, victim2: relative }))
      (reverse-link (map-get? family-links { victim1: relative, victim2: caller }))
    )
    (asserts! (is-none existing-link) err-family-link-exists)
    (asserts! (is-none reverse-link) err-family-link-exists)
    (asserts! (not (is-eq caller relative)) err-self-verification)
    
    (map-set family-links
      { victim1: caller, victim2: relative }
      {
        relationship: relationship,
        verified: false,
        linked-at: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (verify-family-link (victim1 principal) (victim2 principal))
  (let
    (
      (caller tx-sender)
      (authority-data (unwrap! (map-get? authorities caller) err-unauthorized))
      (link-data (unwrap! (map-get? family-links { victim1: victim1, victim2: victim2 }) err-not-found))
    )
    (asserts! (get is-active authority-data) err-authority-not-active)
    
    (map-set family-links
      { victim1: victim1, victim2: victim2 }
      (merge link-data { verified: true })
    )
    (ok true)
  )
)

;; Missing persons
(define-public (report-missing-person
  (victim principal)
  (last-known-location (string-ascii 100))
  (description (string-ascii 200)))
  (let
    (
      (caller tx-sender)
      (victim-data (unwrap! (map-get? victims victim) err-not-found))
    )
    (map-set missing-persons victim {
      reported-by: caller,
      reported-at: stacks-block-height,
      last-known-location: last-known-location,
      description: description
    })
    
    (map-set victims victim
      (merge victim-data {
        status: status-missing,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

(define-public (resolve-missing-person (victim principal) (found-status uint))
  (let
    (
      (caller tx-sender)
      (authority-data (unwrap! (map-get? authorities caller) err-unauthorized))
      (victim-data (unwrap! (map-get? victims victim) err-not-found))
      (missing-data (unwrap! (map-get? missing-persons victim) err-not-found))
    )
    (asserts! (get is-active authority-data) err-authority-not-active)
    (asserts! (is-eq (get status victim-data) status-missing) err-invalid-status)
    
    (map-set victims victim
      (merge victim-data {
        status: found-status,
        last-updated: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Administrative functions
(define-public (set-required-verifications (new-requirement uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (> new-requirement u0) err-invalid-status)
    (var-set required-verifications new-requirement)
    (ok true)
  )
)

;; title: victim-identity-system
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

