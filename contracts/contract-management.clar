(define-map contracts
  { contract-id: uint }
  {
    vendor-principal: principal,
    healthcare-org: principal,
    contract-type: (string-ascii 50),
    start-date: uint,
    end-date: uint,
    contract-value: uint,
    status: (string-ascii 20)
  }
)

(define-map performance-metrics
  { metric-id: uint }
  {
    contract-id: uint,
    metric-name: (string-ascii 80),
    target-value: uint,
    actual-value: uint,
    measurement-date: uint,
    compliance-status: (string-ascii 20)
  }
)

(define-map compliance-monitoring
  { compliance-id: uint }
  {
    contract-id: uint,
    compliance-requirement: (string-ascii 100),
    due-date: uint,
    verification-date: uint,
    status: (string-ascii 20),
    documentation-provided: bool
  }
)

(define-map renewal-tracking
  { renewal-id: uint }
  {
    contract-id: uint,
    renewal-date: uint,
    notice-deadline: uint,
    decision-status: (string-ascii 20),
    renewal-terms: (string-ascii 150)
  }
)

(define-map vendor-performance
  { vendor-principal: principal }
  {
    active-contracts: uint,
    on-time-delivery-rate: uint,
    quality-score: uint,
    compliance-violations: uint,
    overall-rating: uint
  }
)

(define-map contract-amendments
  { amendment-id: uint }
  {
    contract-id: uint,
    amendment-type: (string-ascii 50),
    effective-date: uint,
    description: (string-ascii 150),
    approval-status: (string-ascii 20)
  }
)

(define-constant CONTRACT-STATUS-ACTIVE "active")
(define-constant CONTRACT-STATUS-EXPIRED "expired")
(define-constant CONTRACT-STATUS-PENDING-RENEWAL "pending-renewal")
(define-constant COMPLIANCE-STATUS-COMPLIANT "compliant")
(define-constant COMPLIANCE-STATUS-NON-COMPLIANT "non-compliant")

(define-public (register-contract
  (contract-id uint)
  (vendor-principal principal)
  (healthcare-org principal)
  (contract-type (string-ascii 50))
  (start-date uint)
  (end-date uint)
  (contract-value uint)
)
  (begin
    (map-set contracts
      { contract-id: contract-id }
      {
        vendor-principal: vendor-principal,
        healthcare-org: healthcare-org,
        contract-type: contract-type,
        start-date: start-date,
        end-date: end-date,
        contract-value: contract-value,
        status: CONTRACT-STATUS-ACTIVE
      }
    )
    (ok true)
  )
)

(define-public (record-performance-metric
  (metric-id uint)
  (contract-id uint)
  (metric-name (string-ascii 80))
  (target-value uint)
  (actual-value uint)
)
  (begin
    (map-set performance-metrics
      { metric-id: metric-id }
      {
        contract-id: contract-id,
        metric-name: metric-name,
        target-value: target-value,
        actual-value: actual-value,
        measurement-date: u0,
        compliance-status: "pending-review"
      }
    )
    (ok true)
  )
)

(define-public (update-compliance-requirement
  (compliance-id uint)
  (contract-id uint)
  (requirement (string-ascii 100))
  (due-date uint)
)
  (begin
    (map-set compliance-monitoring
      { compliance-id: compliance-id }
      {
        contract-id: contract-id,
        compliance-requirement: requirement,
        due-date: due-date,
        verification-date: u0,
        status: "pending",
        documentation-provided: false
      }
    )
    (ok true)
  )
)

(define-public (verify-compliance
  (compliance-id uint)
  (verification-date uint)
  (status (string-ascii 20))
)
  (let ((current-compliance (map-get? compliance-monitoring { compliance-id: compliance-id })))
    (match current-compliance
      compliance (begin
        (map-set compliance-monitoring
          { compliance-id: compliance-id }
          (merge compliance {
            verification-date: verification-date,
            status: status,
            documentation-provided: true
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (track-renewal
  (renewal-id uint)
  (contract-id uint)
  (renewal-date uint)
  (notice-deadline uint)
)
  (begin
    (map-set renewal-tracking
      { renewal-id: renewal-id }
      {
        contract-id: contract-id,
        renewal-date: renewal-date,
        notice-deadline: notice-deadline,
        decision-status: "pending-decision",
        renewal-terms: ""
      }
    )
    (ok true)
  )
)

(define-public (update-vendor-performance
  (vendor-principal principal)
  (active-contracts uint)
  (delivery-rate uint)
  (quality-score uint)
  (violations uint)
)
  (let ((overall-rating (/ (+ delivery-rate quality-score) u2)))
    (begin
      (map-set vendor-performance
        { vendor-principal: vendor-principal }
        {
          active-contracts: active-contracts,
          on-time-delivery-rate: delivery-rate,
          quality-score: quality-score,
          compliance-violations: violations,
          overall-rating: overall-rating
        }
      )
      (ok true)
    )
  )
)

(define-public (create-amendment
  (amendment-id uint)
  (contract-id uint)
  (amendment-type (string-ascii 50))
  (effective-date uint)
  (description (string-ascii 150))
)
  (begin
    (map-set contract-amendments
      { amendment-id: amendment-id }
      {
        contract-id: contract-id,
        amendment-type: amendment-type,
        effective-date: effective-date,
        description: description,
        approval-status: "pending-approval"
      }
    )
    (ok true)
  )
)

(define-read-only (get-contract (contract-id uint))
  (map-get? contracts { contract-id: contract-id })
)

(define-read-only (get-performance-metric (metric-id uint))
  (map-get? performance-metrics { metric-id: metric-id })
)

(define-read-only (get-compliance (compliance-id uint))
  (map-get? compliance-monitoring { compliance-id: compliance-id })
)

(define-read-only (get-renewal (renewal-id uint))
  (map-get? renewal-tracking { renewal-id: renewal-id })
)

(define-read-only (get-vendor-performance (vendor-principal principal))
  (map-get? vendor-performance { vendor-principal: vendor-principal })
)

(define-read-only (get-amendment (amendment-id uint))
  (map-get? contract-amendments { amendment-id: amendment-id })
)

