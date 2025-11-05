(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))

(define-map infrastructure-assets
  uint
  {
    asset-name: (string-ascii 150),
    asset-type: (string-ascii 50),
    location: (string-ascii 200),
    acquisition-date: uint,
    acquisition-cost: uint,
    current-value: uint,
    department: (string-ascii 100)
  }
)

(define-map condition-assessments
  { asset-id: uint, assessment-id: uint }
  {
    assessment-date: uint,
    condition-rating: uint,
    inspector: (string-ascii 100),
    findings: (string-ascii 300),
    recommended-actions: (string-ascii 250)
  }
)

(define-map lifecycle-plans
  uint
  {
    expected-lifespan: uint,
    remaining-years: uint,
    replacement-cost: uint,
    maintenance-schedule: (string-ascii 200),
    last-updated: uint
  }
)

(define-map investment-priorities
  uint
  {
    priority-level: uint,
    risk-score: uint,
    benefit-score: uint,
    estimated-investment: uint,
    justification: (string-ascii 300)
  }
)

(define-data-var asset-counter uint u0)

(define-public (register-asset
  (asset-name (string-ascii 150))
  (asset-type (string-ascii 50))
  (location (string-ascii 200))
  (acquisition-date uint)
  (acquisition-cost uint)
  (current-value uint)
  (department (string-ascii 100)))
  (let ((asset-id (+ (var-get asset-counter) u1)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set infrastructure-assets asset-id {
      asset-name: asset-name,
      asset-type: asset-type,
      location: location,
      acquisition-date: acquisition-date,
      acquisition-cost: acquisition-cost,
      current-value: current-value,
      department: department
    })
    (var-set asset-counter asset-id)
    (ok asset-id)
  )
)

(define-public (record-condition-assessment
  (asset-id uint)
  (assessment-id uint)
  (assessment-date uint)
  (rating uint)
  (inspector (string-ascii 100))
  (findings (string-ascii 300))
  (actions (string-ascii 250)))
  (let ((asset (unwrap! (map-get? infrastructure-assets asset-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set condition-assessments
      { asset-id: asset-id, assessment-id: assessment-id }
      {
        assessment-date: assessment-date,
        condition-rating: rating,
        inspector: inspector,
        findings: findings,
        recommended-actions: actions
      }
    ))
  )
)

(define-public (set-lifecycle-plan
  (asset-id uint)
  (expected-life uint)
  (remaining uint)
  (replacement-cost uint)
  (maintenance-sched (string-ascii 200))
  (updated-date uint))
  (let ((asset (unwrap! (map-get? infrastructure-assets asset-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set lifecycle-plans asset-id {
      expected-lifespan: expected-life,
      remaining-years: remaining,
      replacement-cost: replacement-cost,
      maintenance-schedule: maintenance-sched,
      last-updated: updated-date
    }))
  )
)

(define-public (set-investment-priority
  (asset-id uint)
  (priority uint)
  (risk uint)
  (benefit uint)
  (investment uint)
  (justification (string-ascii 300)))
  (let ((asset (unwrap! (map-get? infrastructure-assets asset-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set investment-priorities asset-id {
      priority-level: priority,
      risk-score: risk,
      benefit-score: benefit,
      estimated-investment: investment,
      justification: justification
    }))
  )
)

(define-public (update-asset-value
  (asset-id uint)
  (new-value uint))
  (let ((asset (unwrap! (map-get? infrastructure-assets asset-id) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set infrastructure-assets asset-id
      (merge asset { current-value: new-value })
    ))
  )
)

(define-read-only (get-asset (asset-id uint))
  (map-get? infrastructure-assets asset-id)
)

(define-read-only (get-condition-assessment (asset-id uint) (assessment-id uint))
  (map-get? condition-assessments { asset-id: asset-id, assessment-id: assessment-id })
)

(define-read-only (get-lifecycle-plan (asset-id uint))
  (map-get? lifecycle-plans asset-id)
)

(define-read-only (get-investment-priority (asset-id uint))
  (map-get? investment-priorities asset-id)
)
