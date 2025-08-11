;; EcoSphere - Environmental Impact Tracking System
;; A comprehensive environmental contribution tracking system for green DAOs on Stacks blockchain

(define-constant eco-admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-guardian-not-found (err u101))
(define-constant err-access-denied (err u102))
(define-constant err-invalid-impact (err u103))
(define-constant err-invalid-parameter (err u104))
(define-constant err-invalid-project-id (err u111))
(define-constant err-invalid-action (err u112))
(define-constant max-project-id u1000000)
(define-constant max-impact-points u1000)

;; Enhanced Data Maps
(define-map guardian-profile 
    principal 
    {
        impact-score: uint,
        projects-launched: uint,
        conservation-actions: uint,
        last-eco-activity: uint,
        green-missions: uint,
        successful-projects: uint,
        action-participation-rate: uint,
        community-endorsements: uint
    }
)

(define-map eco-action-rewards
    {action-type: (string-ascii 24)}
    {
        base-impact: uint,
        multiplier: uint,
        minimum-threshold: uint
    }
)

(define-map project-registry
    uint
    {
        creator: principal,
        status: (string-ascii 12),
        action-count: uint,
        created-at: uint
    }
)

;; Initialize eco-action rewards with enhanced parameters
(map-set eco-action-rewards 
    {action-type: "project"} 
    {
        base-impact: u10,
        multiplier: u2,
        minimum-threshold: u5
    }
)
(map-set eco-action-rewards 
    {action-type: "conservation"} 
    {
        base-impact: u5,
        multiplier: u1,
        minimum-threshold: u10
    }
)
(map-set eco-action-rewards 
    {action-type: "mission"} 
    {
        base-impact: u15,
        multiplier: u3,
        minimum-threshold: u3
    }
)

;; Input Validation Functions
(define-private (is-valid-project-id (project-id uint))
    (and 
        (> project-id u0)
        (<= project-id max-project-id)
    )
)

(define-private (is-valid-impact-points (points uint))
    (<= points max-impact-points)
)

(define-private (is-valid-eco-action (action-type (string-ascii 24)))
    (or 
        (is-eq action-type "project")
        (is-eq action-type "conservation")
        (is-eq action-type "mission")
    )
)

;; Enhanced Public Functions

(define-public (register-guardian)
    (begin
        (asserts! (is-none (get-guardian-profile tx-sender)) (err u105))
        (ok (map-set guardian-profile tx-sender {
            impact-score: u0,
            projects-launched: u0,
            conservation-actions: u0,
            last-eco-activity: stacks-block-height,
            green-missions: u0,
            successful-projects: u0,
            action-participation-rate: u0,
            community-endorsements: u0
        }))
    )
)

(define-public (launch-project (project-id uint))
    (begin
        (asserts! (is-valid-project-id project-id) err-invalid-project-id)
        (let (
            (guardian-data (unwrap! (get-guardian-profile tx-sender) (err u106)))
            (rewards-data (unwrap! (map-get? eco-action-rewards {action-type: "project"}) (err u107)))
            (new-impact (calculate-weighted-impact 
                (get base-impact rewards-data) 
                (get multiplier rewards-data) 
                (get projects-launched guardian-data)
            ))
        )
        (begin
            (asserts! (is-none (map-get? project-registry project-id)) err-invalid-parameter)
            (map-set project-registry project-id {
                creator: tx-sender,
                status: "active",
                action-count: u0,
                created-at: stacks-block-height
            })
            (ok (map-set guardian-profile tx-sender (merge guardian-data {
                impact-score: (+ (get impact-score guardian-data) new-impact),
                projects-launched: (+ (get projects-launched guardian-data) u1),
                last-eco-activity: stacks-block-height
            })))
        ))
    )
)

(define-public (record-conservation (project-id uint))
    (begin
        (asserts! (is-valid-project-id project-id) err-invalid-project-id)
        (let (
            (guardian-data (unwrap! (get-guardian-profile tx-sender) (err u106)))
            (rewards-data (unwrap! (map-get? eco-action-rewards {action-type: "conservation"}) (err u107)))
            (project-data (unwrap! (map-get? project-registry project-id) (err u108)))
            (new-impact (calculate-weighted-impact 
                (get base-impact rewards-data) 
                (get multiplier rewards-data) 
                (get conservation-actions guardian-data)
            ))
            (new-action-count (+ (get action-count project-data) u1))
        )
        (begin
            (asserts! (is-eq (get status project-data) "active") err-invalid-parameter)
            (map-set project-registry project-id 
                (merge project-data {action-count: new-action-count}))
            (ok (map-set guardian-profile tx-sender (merge guardian-data {
                impact-score: (+ (get impact-score guardian-data) new-impact),
                conservation-actions: (+ (get conservation-actions guardian-data) u1),
                action-participation-rate: (calculate-participation-rate 
                    (+ (get conservation-actions guardian-data) u1) 
                    (get projects-launched guardian-data)
                ),
                last-eco-activity: stacks-block-height
            })))
        ))
    )
)

(define-public (update-project-status (project-id uint) (new-status (string-ascii 12)))
    (begin
        (asserts! (is-valid-project-id project-id) err-invalid-project-id)
        (let (
            (project-data (unwrap! (map-get? project-registry project-id) (err u108)))
            (creator-data (unwrap! (get-guardian-profile (get creator project-data)) (err u109)))
        )
        (begin
            (asserts! (is-eq tx-sender eco-admin) err-admin-only)
            (asserts! (or (is-eq new-status "successful") (is-eq new-status "failed")) err-invalid-parameter)
            (if (is-eq new-status "successful")
                (map-set guardian-profile (get creator project-data) 
                    (merge creator-data {
                        successful-projects: (+ (get successful-projects creator-data) u1),
                        impact-score: (+ (get impact-score creator-data) u50)
                    })
                )
                true
            )
            (ok (map-set project-registry project-id 
                (merge project-data {status: new-status})))
        ))
    )
)

(define-public (endorse-guardian (guardian principal))
    (let (
        (recipient-data (unwrap! (get-guardian-profile guardian) (err u110)))
    )
    (begin
        (asserts! (not (is-eq tx-sender guardian)) err-access-denied)
        (ok (map-set guardian-profile guardian (merge recipient-data {
            community-endorsements: (+ (get community-endorsements recipient-data) u1),
            impact-score: (+ (get impact-score recipient-data) u5)
        })))
    ))
)

;; Enhanced Private Functions

(define-private (calculate-weighted-impact (base uint) (multiplier uint) (count uint))
    (let (
        (activity-bonus (if (> count u10) u2 u1))
    )
    (* base (* multiplier activity-bonus))
    )
)

(define-private (calculate-participation-rate (actions uint) (total-projects uint))
    (if (> total-projects u0)
        (* (/ actions total-projects) u100)
        u0
    )
)

(define-private (calculate-decay (initial-impact uint) (blocks-elapsed uint))
    (let (
        (decay-rate (/ blocks-elapsed u1000))
        (minimum-impact (/ initial-impact u10))
        (decayed-impact (if (> decay-rate u0)
            (/ initial-impact decay-rate)
            initial-impact))
    )
    (if (< decayed-impact minimum-impact)
        minimum-impact
        decayed-impact)
    )
)

;; Enhanced Read-only Functions

(define-read-only (get-guardian-profile (guardian principal))
    (map-get? guardian-profile guardian)
)

(define-read-only (get-project-data (project-id uint))
    (map-get? project-registry project-id)
)

(define-read-only (get-action-rewards (action-type (string-ascii 24)))
    (map-get? eco-action-rewards {action-type: action-type})
)

(define-read-only (get-current-impact (guardian principal))
    (let (
        (guardian-data (unwrap! (get-guardian-profile guardian) err-guardian-not-found))
        (blocks-inactive (- stacks-block-height (get last-eco-activity guardian-data)))
        (base-impact (get impact-score guardian-data))
        (participation-bonus (if (> (get action-participation-rate guardian-data) u75) u50 u0))
        (success-bonus (* (get successful-projects guardian-data) u25))
    )
    (ok (+ 
        (+ (calculate-decay base-impact blocks-inactive) participation-bonus)
        success-bonus
    )))
)

;; Administrative Functions

(define-public (adjust-reward-parameters 
    (action-type (string-ascii 24)) 
    (base-impact uint) 
    (multiplier uint) 
    (minimum-threshold uint)
)
    (begin
        (asserts! (is-eq tx-sender eco-admin) err-admin-only)
        (asserts! (is-valid-eco-action action-type) err-invalid-action)
        (asserts! (is-valid-impact-points base-impact) err-invalid-parameter)
        (asserts! (is-valid-impact-points multiplier) err-invalid-parameter)
        (asserts! (is-valid-impact-points minimum-threshold) err-invalid-parameter)
        (ok (map-set eco-action-rewards 
            {action-type: action-type} 
            {
                base-impact: base-impact,
                multiplier: multiplier,
                minimum-threshold: minimum-threshold
            }
        ))
    )
)