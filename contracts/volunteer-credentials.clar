;; title: ServeX Volunteer Credentialing System
;; version: 1.0.0
;; summary: Blockchain-based system for tracking and verifying volunteer service credentials
;; description: A comprehensive smart contract for managing volunteer registrations, 
;;              service logging, verification, and skill certification

;; ===========================================
;; CONSTANTS
;; ===========================================

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VOLUNTEER-NOT-FOUND (err u101))
(define-constant ERR-SERVICE-NOT-FOUND (err u102))
(define-constant ERR-ORGANIZATION-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-VERIFIED (err u104))
(define-constant ERR-INVALID-HOURS (err u105))
(define-constant ERR-INVALID-RATING (err u106))
(define-constant ERR-ORGANIZATION-NOT-VERIFIED (err u107))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u108))
(define-constant ERR-DUPLICATE-REGISTRATION (err u109))
(define-constant ERR-INVALID-DATE (err u110))

(define-constant MAX-RATING u5)
(define-constant MIN-RATING u1)
(define-constant MAX-HOURS-PER-SERVICE u1000)

;; ===========================================
;; DATA VARIABLES
;; ===========================================

(define-data-var next-volunteer-id uint u1)
(define-data-var next-service-id uint u1)
(define-data-var next-organization-id uint u1)
(define-data-var contract-active bool true)
(define-data-var total-volunteer-hours uint u0)

;; ===========================================
;; DATA MAPS
;; ===========================================

;; Organization registry
(define-map organizations
  { org-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    contact-info: (string-ascii 200),
    verified: bool,
    verification-date: uint,
    admin: principal,
    total-volunteers: uint,
    total-hours-recorded: uint,
    reputation-score: uint
  }
)

;; Volunteer profiles
(define-map volunteers
  { volunteer-id: uint }
  {
    wallet-address: principal,
    name: (string-ascii 100),
    email: (string-ascii 150),
    skills: (list 10 (string-ascii 50)),
    total-hours: uint,
    total-services: uint,
    average-rating: uint,
    registration-date: uint,
    verified: bool,
    reputation-points: uint
  }
)

;; Service records
(define-map service-records
  { service-id: uint }
  {
    volunteer-id: uint,
    organization-id: uint,
    service-type: (string-ascii 100),
    description: (string-ascii 500),
    hours-completed: uint,
    start-date: uint,
    end-date: uint,
    verified: bool,
    verification-date: uint,
    rating: uint,
    verifier: principal,
    skills-used: (list 5 (string-ascii 50))
  }
)

;; Volunteer wallet to ID mapping
(define-map volunteer-wallet-to-id
  { wallet: principal }
  { volunteer-id: uint }
)

;; Organization admin mapping
(define-map organization-admins
  { admin: principal }
  { org-id: uint }
)

;; Skill certifications
(define-map skill-certifications
  { volunteer-id: uint, skill: (string-ascii 50) }
  {
    certified: bool,
    certification-date: uint,
    certifying-org: uint,
    hours-in-skill: uint
  }
)

;; ===========================================
;; PRIVATE FUNCTIONS
;; ===========================================

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-organization-admin (org-id uint))
  (match (map-get? organizations { org-id: org-id })
    org-data (is-eq tx-sender (get admin org-data))
    false
  )
)

(define-private (get-volunteer-by-wallet (wallet principal))
  (map-get? volunteer-wallet-to-id { wallet: wallet })
)

(define-private (calculate-new-average-rating (current-avg uint) (current-count uint) (new-rating uint))
  (if (is-eq current-count u0)
    new-rating
    (/ (+ (* current-avg current-count) new-rating) (+ current-count u1))
  )
)

(define-private (update-volunteer-stats (volunteer-id uint) (hours uint) (rating uint))
  (match (map-get? volunteers { volunteer-id: volunteer-id })
    volunteer-data
    (let
      (
        (new-total-hours (+ (get total-hours volunteer-data) hours))
        (new-total-services (+ (get total-services volunteer-data) u1))
        (new-avg-rating (calculate-new-average-rating
          (get average-rating volunteer-data)
          (get total-services volunteer-data)
          rating
        ))
        (new-reputation (+ (get reputation-points volunteer-data) (* hours u2)))
      )
      (map-set volunteers
        { volunteer-id: volunteer-id }
        (merge volunteer-data {
          total-hours: new-total-hours,
          total-services: new-total-services,
          average-rating: new-avg-rating,
          reputation-points: new-reputation
        })
      )
      true
    )
    false
  )
)

;; ===========================================
;; READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-volunteer-info (volunteer-id uint))
  (map-get? volunteers { volunteer-id: volunteer-id })
)

(define-read-only (get-organization-info (org-id uint))
  (map-get? organizations { org-id: org-id })
)

(define-read-only (get-service-record (service-id uint))
  (map-get? service-records { service-id: service-id })
)

(define-read-only (get-volunteer-by-wallet-address (wallet principal))
  (match (get-volunteer-by-wallet wallet)
    volunteer-mapping (get-volunteer-info (get volunteer-id volunteer-mapping))
    none
  )
)

(define-read-only (get-total-volunteer-hours)
  (var-get total-volunteer-hours)
)

(define-read-only (get-skill-certification (volunteer-id uint) (skill (string-ascii 50)))
  (map-get? skill-certifications { volunteer-id: volunteer-id, skill: skill })
)

(define-read-only (is-contract-active)
  (var-get contract-active)
)

(define-read-only (get-contract-stats)
  (ok {
    total-volunteers: (- (var-get next-volunteer-id) u1),
    total-organizations: (- (var-get next-organization-id) u1),
    total-services: (- (var-get next-service-id) u1),
    total-hours: (var-get total-volunteer-hours),
    contract-active: (var-get contract-active)
  })
)

;; ===========================================
;; PUBLIC FUNCTIONS
;; ===========================================

;; Register a new volunteer
(define-public (register-volunteer (name (string-ascii 100)) (email (string-ascii 150)) (skills (list 10 (string-ascii 50))))
  (let
    (
      (volunteer-id (var-get next-volunteer-id))
      (current-block-height stacks-block-height)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (get-volunteer-by-wallet tx-sender)) ERR-DUPLICATE-REGISTRATION)
    
    (map-set volunteers
      { volunteer-id: volunteer-id }
      {
        wallet-address: tx-sender,
        name: name,
        email: email,
        skills: skills,
        total-hours: u0,
        total-services: u0,
        average-rating: u0,
        registration-date: current-block-height,
        verified: false,
        reputation-points: u0
      }
    )
    
    (map-set volunteer-wallet-to-id
      { wallet: tx-sender }
      { volunteer-id: volunteer-id }
    )
    
    (var-set next-volunteer-id (+ volunteer-id u1))
    (ok volunteer-id)
  )
)

;; Register a new organization
(define-public (register-organization (name (string-ascii 100)) (description (string-ascii 500)) (contact-info (string-ascii 200)))
  (let
    (
      (org-id (var-get next-organization-id))
      (current-block-height stacks-block-height)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    
    (map-set organizations
      { org-id: org-id }
      {
        name: name,
        description: description,
        contact-info: contact-info,
        verified: false,
        verification-date: u0,
        admin: tx-sender,
        total-volunteers: u0,
        total-hours-recorded: u0,
        reputation-score: u0
      }
    )
    
    (map-set organization-admins
      { admin: tx-sender }
      { org-id: org-id }
    )
    
    (var-set next-organization-id (+ org-id u1))
    (ok org-id)
  )
)

;; Log volunteer service
(define-public (log-volunteer-service 
  (volunteer-id uint) 
  (organization-id uint)
  (service-type (string-ascii 100))
  (description (string-ascii 500))
  (hours-completed uint)
  (start-date uint)
  (end-date uint)
  (skills-used (list 5 (string-ascii 50)))
)
  (let
    (
      (service-id (var-get next-service-id))
      (current-block-height stacks-block-height)
    )
    (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
    (asserts! (> hours-completed u0) ERR-INVALID-HOURS)
    (asserts! (<= hours-completed MAX-HOURS-PER-SERVICE) ERR-INVALID-HOURS)
    (asserts! (<= start-date end-date) ERR-INVALID-DATE)
    (asserts! (is-some (get-volunteer-info volunteer-id)) ERR-VOLUNTEER-NOT-FOUND)
    (asserts! (is-some (get-organization-info organization-id)) ERR-ORGANIZATION-NOT-FOUND)
    
    (map-set service-records
      { service-id: service-id }
      {
        volunteer-id: volunteer-id,
        organization-id: organization-id,
        service-type: service-type,
        description: description,
        hours-completed: hours-completed,
        start-date: start-date,
        end-date: end-date,
        verified: false,
        verification-date: u0,
        rating: u0,
        verifier: tx-sender,
        skills-used: skills-used
      }
    )
    
    (var-set next-service-id (+ service-id u1))
    (ok service-id)
  )
)

;; Verify volunteer service (organization admin only)
(define-public (verify-service (service-id uint) (rating uint))
  (match (get-service-record service-id)
    service-data
    (let
      (
        (org-id (get organization-id service-data))
        (volunteer-id (get volunteer-id service-data))
        (hours (get hours-completed service-data))
      )
      (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
      (asserts! (not (get verified service-data)) ERR-ALREADY-VERIFIED)
      (asserts! (is-organization-admin org-id) ERR-INSUFFICIENT-PERMISSIONS)
      (asserts! (and (>= rating MIN-RATING) (<= rating MAX-RATING)) ERR-INVALID-RATING)
      
      (map-set service-records
        { service-id: service-id }
        (merge service-data {
          verified: true,
          verification-date: stacks-block-height,
          rating: rating,
          verifier: tx-sender
        })
      )
      
      (update-volunteer-stats volunteer-id hours rating)
      (var-set total-volunteer-hours (+ (var-get total-volunteer-hours) hours))
      
      (ok true)
    )
    ERR-SERVICE-NOT-FOUND
  )
)

;; Verify organization (contract owner only)
(define-public (verify-organization (org-id uint))
  (match (get-organization-info org-id)
    org-data
    (begin
      (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
      (asserts! (not (get verified org-data)) ERR-ALREADY-VERIFIED)
      
      (map-set organizations
        { org-id: org-id }
        (merge org-data {
          verified: true,
          verification-date: stacks-block-height
        })
      )
      
      (ok true)
    )
    ERR-ORGANIZATION-NOT-FOUND
  )
)

;; Certify volunteer skill (verified organization admin only)
(define-public (certify-volunteer-skill (volunteer-id uint) (skill (string-ascii 50)) (hours-in-skill uint))
  (match (map-get? organization-admins { admin: tx-sender })
    org-mapping
    (let
      (
        (org-id (get org-id org-mapping))
      )
      (match (get-organization-info org-id)
        org-data
        (begin
          (asserts! (var-get contract-active) ERR-NOT-AUTHORIZED)
          (asserts! (get verified org-data) ERR-ORGANIZATION-NOT-VERIFIED)
          (asserts! (is-some (get-volunteer-info volunteer-id)) ERR-VOLUNTEER-NOT-FOUND)
          
          (map-set skill-certifications
            { volunteer-id: volunteer-id, skill: skill }
            {
              certified: true,
              certification-date: stacks-block-height,
              certifying-org: org-id,
              hours-in-skill: hours-in-skill
            }
          )
          
          (ok true)
        )
        ERR-ORGANIZATION-NOT-FOUND
      )
    )
    ERR-INSUFFICIENT-PERMISSIONS
  )
)

;; Verify volunteer profile (contract owner only)
(define-public (verify-volunteer (volunteer-id uint))
  (match (get-volunteer-info volunteer-id)
    volunteer-data
    (begin
      (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
      (asserts! (not (get verified volunteer-data)) ERR-ALREADY-VERIFIED)
      
      (map-set volunteers
        { volunteer-id: volunteer-id }
        (merge volunteer-data {
          verified: true
        })
      )
      
      (ok true)
    )
    ERR-VOLUNTEER-NOT-FOUND
  )
)

;; Emergency pause contract (contract owner only)
(define-public (toggle-contract-status)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (var-set contract-active (not (var-get contract-active)))
    (ok (var-get contract-active))
  )
)
