;; VirusNet - Blockchain Epidemic Tracker
;; A privacy-focused epidemic tracking system for monitoring disease outbreaks
;; Author: VirusNet Team
;; Version: 1.0.0

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-INVALID-LEVEL (err u104))
(define-constant ERR-UNAUTHORIZED (err u105))
(define-constant ERR-INVALID-DATA (err u106))
(define-constant ERR-LOCATION-NOT-FOUND (err u107))
(define-constant ERR-DUPLICATE-REPORT (err u108))

;; Status constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-CONTAINED u2)
(define-constant STATUS-RESOLVED u3)
(define-constant STATUS-MONITORING u4)

;; Alert level constants
(define-constant LEVEL-LOW u1)
(define-constant LEVEL-MEDIUM u2)
(define-constant LEVEL-HIGH u3)
(define-constant LEVEL-CRITICAL u4)

;; Data Variables
(define-data-var outbreak-counter uint u0)
(define-data-var report-counter uint u0)
(define-data-var location-counter uint u0)
(define-data-var authorized-reporters-count uint u0)

;; Maps for core data structures

;; Outbreak tracking
(define-map outbreaks
    { outbreak-id: uint }
    {
        disease-name: (string-ascii 64),
        location-id: uint,
        status: uint,
        alert-level: uint,
        reported-by: principal,
        created-at: uint,
        updated-at: uint,
        case-count: uint,
        recovery-count: uint,
        fatality-count: uint,
        description: (string-ascii 256)
    }
)

;; Location registry
(define-map locations
    { location-id: uint }
    {
        name: (string-ascii 64),
        region: (string-ascii 64),
        population: uint,
        risk-level: uint,
        active-outbreaks: uint,
        created-at: uint
    }
)

;; Privacy-focused case reports (anonymized)
(define-map case-reports
    { report-id: uint }
    {
        outbreak-id: uint,
        location-id: uint,
        age-group: uint, ;; 1=0-18, 2=19-35, 3=36-55, 4=56-75, 5=75+
        symptoms-hash: (buff 32), ;; Hash of symptoms for privacy
        severity: uint,
        outcome: uint, ;; 1=recovered, 2=active, 3=deceased
        reported-at: uint,
        reporter-hash: (buff 32) ;; Hashed reporter ID for privacy
    }
)

;; Authorized health authorities
(define-map authorized-reporters
    { reporter: principal }
    {
        name: (string-ascii 64),
        organization: (string-ascii 64),
        authorized-at: uint,
        active: bool
    }
)

;; Statistics tracking
(define-map location-stats
    { location-id: uint }
    {
        total-cases: uint,
        active-cases: uint,
        recovered-cases: uint,
        deaths: uint,
        last-updated: uint
    }
)

;; Disease information registry
(define-map disease-info
    { disease-name: (string-ascii 64) }
    {
        category: (string-ascii 32),
        transmission-type: uint, ;; 1=airborne, 2=contact, 3=vector, 4=other
        incubation-period: uint, ;; in days
        contagious-period: uint, ;; in days
        mortality-rate: uint, ;; percentage * 100
        registered-at: uint
    }
)

;; Read-only functions

;; Get outbreak details
(define-read-only (get-outbreak (outbreak-id uint))
    (map-get? outbreaks { outbreak-id: outbreak-id })
)

;; Get location information
(define-read-only (get-location (location-id uint))
    (map-get? locations { location-id: location-id })
)

;; Get case report (anonymized)
(define-read-only (get-case-report (report-id uint))
    (map-get? case-reports { report-id: report-id })
)

;; Get location statistics
(define-read-only (get-location-stats (location-id uint))
    (map-get? location-stats { location-id: location-id })
)

;; Get disease information
(define-read-only (get-disease-info (disease-name (string-ascii 64)))
    (map-get? disease-info { disease-name: disease-name })
)

;; Check if user is authorized reporter
(define-read-only (is-authorized-reporter (reporter principal))
    (match (map-get? authorized-reporters { reporter: reporter })
        auth-info (get active auth-info)
        false
    )
)

;; Get current outbreak count
(define-read-only (get-outbreak-count)
    (var-get outbreak-counter)
)

;; Get current report count
(define-read-only (get-report-count)
    (var-get report-counter)
)

;; Get location count
(define-read-only (get-location-count)
    (var-get location-counter)
)

;; Get authorized reporters count
(define-read-only (get-authorized-reporters-count)
    (var-get authorized-reporters-count)
)

;; Public functions

;; Register a new location
(define-public (register-location (name (string-ascii 64)) (region (string-ascii 64)) (population uint))
    (let 
        (
            (new-location-id (+ (var-get location-counter) u1))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> (len name) u0) ERR-INVALID-DATA)
        (asserts! (> population u0) ERR-INVALID-DATA)
        
        (map-set locations 
            { location-id: new-location-id }
            {
                name: name,
                region: region,
                population: population,
                risk-level: LEVEL-LOW,
                active-outbreaks: u0,
                created-at: stacks-block-height
            }
        )
        
        ;; Initialize location stats
        (map-set location-stats
            { location-id: new-location-id }
            {
                total-cases: u0,
                active-cases: u0,
                recovered-cases: u0,
                deaths: u0,
                last-updated: stacks-block-height
            }
        )
        
        (var-set location-counter new-location-id)
        (ok new-location-id)
    )
)

;; Authorize a health reporter
(define-public (authorize-reporter (reporter principal) (name (string-ascii 64)) (organization (string-ascii 64)))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> (len name) u0) ERR-INVALID-DATA)
        (asserts! (> (len organization) u0) ERR-INVALID-DATA)
        
        (map-set authorized-reporters
            { reporter: reporter }
            {
                name: name,
                organization: organization,
                authorized-at: stacks-block-height,
                active: true
            }
        )
        
        (var-set authorized-reporters-count (+ (var-get authorized-reporters-count) u1))
        (ok true)
    )
)

;; Register disease information
(define-public (register-disease (disease-name (string-ascii 64)) (category (string-ascii 32)) 
                                (transmission-type uint) (incubation-period uint) 
                                (contagious-period uint) (mortality-rate uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> (len disease-name) u0) ERR-INVALID-DATA)
        (asserts! (<= transmission-type u4) ERR-INVALID-DATA)
        (asserts! (<= mortality-rate u10000) ERR-INVALID-DATA) ;; Max 100.00%
        
        (map-set disease-info
            { disease-name: disease-name }
            {
                category: category,
                transmission-type: transmission-type,
                incubation-period: incubation-period,
                contagious-period: contagious-period,
                mortality-rate: mortality-rate,
                registered-at: stacks-block-height
            }
        )
        (ok true)
    )
)

;; Report a new outbreak
(define-public (report-outbreak (disease-name (string-ascii 64)) (location-id uint) 
                               (alert-level uint) (description (string-ascii 256)))
    (let 
        (
            (new-outbreak-id (+ (var-get outbreak-counter) u1))
            (location-exists (is-some (map-get? locations { location-id: location-id })))
        )
        (asserts! (is-authorized-reporter tx-sender) ERR-UNAUTHORIZED)
        (asserts! location-exists ERR-LOCATION-NOT-FOUND)
        (asserts! (> (len disease-name) u0) ERR-INVALID-DATA)
        (asserts! (<= alert-level LEVEL-CRITICAL) ERR-INVALID-LEVEL)
        (asserts! (>= alert-level LEVEL-LOW) ERR-INVALID-LEVEL)
        
        (map-set outbreaks
            { outbreak-id: new-outbreak-id }
            {
                disease-name: disease-name,
                location-id: location-id,
                status: STATUS-ACTIVE,
                alert-level: alert-level,
                reported-by: tx-sender,
                created-at: stacks-block-height,
                updated-at: stacks-block-height,
                case-count: u0,
                recovery-count: u0,
                fatality-count: u0,
                description: description
            }
        )
        
        ;; Update location active outbreaks count
        (match (map-get? locations { location-id: location-id })
            location-data
            (map-set locations
                { location-id: location-id }
                (merge location-data { 
                    active-outbreaks: (+ (get active-outbreaks location-data) u1),
                    risk-level: (if (> alert-level (get risk-level location-data)) alert-level (get risk-level location-data))
                })
            )
            false
        )
        
        (var-set outbreak-counter new-outbreak-id)
        (ok new-outbreak-id)
    )
)

;; Report a case (privacy-focused with hashing)
(define-public (report-case (outbreak-id uint) (location-id uint) (age-group uint) 
                           (symptoms-hash (buff 32)) (severity uint) (reporter-hash (buff 32)))
    (let 
        (
            (new-report-id (+ (var-get report-counter) u1))
            (outbreak-exists (is-some (map-get? outbreaks { outbreak-id: outbreak-id })))
            (location-exists (is-some (map-get? locations { location-id: location-id })))
        )
        (asserts! (is-authorized-reporter tx-sender) ERR-UNAUTHORIZED)
        (asserts! outbreak-exists ERR-NOT-FOUND)
        (asserts! location-exists ERR-LOCATION-NOT-FOUND)
        (asserts! (<= age-group u5) ERR-INVALID-DATA)
        (asserts! (>= age-group u1) ERR-INVALID-DATA)
        (asserts! (<= severity u5) ERR-INVALID-DATA)
        (asserts! (>= severity u1) ERR-INVALID-DATA)
        
        (map-set case-reports
            { report-id: new-report-id }
            {
                outbreak-id: outbreak-id,
                location-id: location-id,
                age-group: age-group,
                symptoms-hash: symptoms-hash,
                severity: severity,
                outcome: u2, ;; active by default
                reported-at: stacks-block-height,
                reporter-hash: reporter-hash
            }
        )
        
        ;; Update outbreak case count
        (match (map-get? outbreaks { outbreak-id: outbreak-id })
            outbreak-data
            (map-set outbreaks
                { outbreak-id: outbreak-id }
                (merge outbreak-data { 
                    case-count: (+ (get case-count outbreak-data) u1),
                    updated-at: stacks-block-height
                })
            )
            false
        )
        
        ;; Update location statistics
        (match (map-get? location-stats { location-id: location-id })
            stats
            (map-set location-stats
                { location-id: location-id }
                (merge stats {
                    total-cases: (+ (get total-cases stats) u1),
                    active-cases: (+ (get active-cases stats) u1),
                    last-updated: stacks-block-height
                })
            )
            false
        )
        
        (var-set report-counter new-report-id)
        (ok new-report-id)
    )
)

;; Update case outcome (recovery or fatality)
(define-public (update-case-outcome (report-id uint) (outcome uint))
    (let 
        (
            (case-report (unwrap! (map-get? case-reports { report-id: report-id }) ERR-NOT-FOUND))
            (current-outcome (get outcome case-report))
            (location-id (get location-id case-report))
            (outbreak-id (get outbreak-id case-report))
        )
        (asserts! (is-authorized-reporter tx-sender) ERR-UNAUTHORIZED)
        (asserts! (<= outcome u3) ERR-INVALID-DATA)
        (asserts! (>= outcome u1) ERR-INVALID-DATA)
        (asserts! (is-eq current-outcome u2) ERR-INVALID-STATUS) ;; Can only update active cases
        
        ;; Update case report
        (map-set case-reports
            { report-id: report-id }
            (merge case-report { outcome: outcome })
        )
        
        ;; Update outbreak statistics
        (match (map-get? outbreaks { outbreak-id: outbreak-id })
            outbreak-data
            (map-set outbreaks
                { outbreak-id: outbreak-id }
                (merge outbreak-data {
                    recovery-count: (if (is-eq outcome u1) (+ (get recovery-count outbreak-data) u1) (get recovery-count outbreak-data)),
                    fatality-count: (if (is-eq outcome u3) (+ (get fatality-count outbreak-data) u1) (get fatality-count outbreak-data)),
                    updated-at: stacks-block-height
                })
            )
            false
        )
        
        ;; Update location statistics
        (match (map-get? location-stats { location-id: location-id })
            stats
            (map-set location-stats
                { location-id: location-id }
                (merge stats {
                    active-cases: (- (get active-cases stats) u1),
                    recovered-cases: (if (is-eq outcome u1) (+ (get recovered-cases stats) u1) (get recovered-cases stats)),
                    deaths: (if (is-eq outcome u3) (+ (get deaths stats) u1) (get deaths stats)),
                    last-updated: stacks-block-height
                })
            )
            false
        )
        
        (ok true)
    )
)

;; Update outbreak status
(define-public (update-outbreak-status (outbreak-id uint) (new-status uint))
    (let 
        (
            (outbreak-data (unwrap! (map-get? outbreaks { outbreak-id: outbreak-id }) ERR-NOT-FOUND))
            (location-id (get location-id outbreak-data))
        )
        (asserts! (is-authorized-reporter tx-sender) ERR-UNAUTHORIZED)
        (asserts! (<= new-status STATUS-MONITORING) ERR-INVALID-STATUS)
        (asserts! (>= new-status STATUS-ACTIVE) ERR-INVALID-STATUS)
        
        (map-set outbreaks
            { outbreak-id: outbreak-id }
            (merge outbreak-data { 
                status: new-status,
                updated-at: stacks-block-height
            })
        )
        
        ;; If outbreak is resolved, decrease active outbreaks count for location
        (if (is-eq new-status STATUS-RESOLVED)
            (match (map-get? locations { location-id: location-id })
                location-data
                (map-set locations
                    { location-id: location-id }
                    (merge location-data { 
                        active-outbreaks: (if (> (get active-outbreaks location-data) u0) 
                                            (- (get active-outbreaks location-data) u1) 
                                            u0)
                    })
                )
                false
            )
            true
        )
        
        (ok true)
    )
)

;; Emergency alert function - only owner can trigger
(define-public (trigger-emergency-alert (outbreak-id uint) (alert-message (string-ascii 256)))
    (let 
        (
            (outbreak-data (unwrap! (map-get? outbreaks { outbreak-id: outbreak-id }) ERR-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
        (asserts! (> (len alert-message) u0) ERR-INVALID-DATA)
        
        (map-set outbreaks
            { outbreak-id: outbreak-id }
            (merge outbreak-data { 
                alert-level: LEVEL-CRITICAL,
                updated-at: stacks-block-height
            })
        )
        
        (ok alert-message)
    )
)

