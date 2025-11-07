;; title: cost-estimator
;; version: 1.0.0
;; summary: Quantifies lost focus time and suggests shields
;; description: This contract analyzes interruption data to calculate productivity costs,
;;              estimate recovery times, and recommend protective strategies

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-INPUT (err u201))
(define-constant ERR-CALCULATION-ERROR (err u202))
(define-constant ERR-NO-DATA (err u203))
(define-constant ERR-SHIELD-NOT-FOUND (err u204))

;; Recovery time multipliers (in minutes)
(define-constant BASE-RECOVERY-TIME u23)  ;; Research-based average
(define-constant MEETING-MULTIPLIER u3)
(define-constant MESSAGE-MULTIPLIER u2)
(define-constant EMAIL-MULTIPLIER u2)
(define-constant ALERT-MULTIPLIER u1)
(define-constant PHONE-MULTIPLIER u4)
(define-constant TASK-SWITCH-MULTIPLIER u3)
(define-constant OTHER-MULTIPLIER u2)

;; Severity multipliers
(define-constant SEVERITY-LOW u1)
(define-constant SEVERITY-MEDIUM u2)
(define-constant SEVERITY-HIGH u3)
(define-constant SEVERITY-CRITICAL u4)
(define-constant SEVERITY-URGENT u5)

;; Shield recommendations (encoded as uint)
(define-constant SHIELD-DO-NOT-DISTURB u1)
(define-constant SHIELD-BLOCK-MEETINGS u2)
(define-constant SHIELD-MUTE-NOTIFICATIONS u3)
(define-constant SHIELD-SET-AUTO-REPLY u4)
(define-constant SHIELD-FOCUS-MODE u5)
(define-constant SHIELD-BATCH-COMMUNICATIONS u6)

;; Data Variables
(define-data-var total-cost-calculated uint u0)
(define-data-var total-shields-suggested uint u0)

;; Data Maps

;; Cost analysis results
(define-map interruption-costs
  { interruption-id: uint }
  {
    base-cost: uint,
    recovery-cost: uint,
    total-cost: uint,
    productivity-impact: uint,  ;; Percentage
    calculated-at: uint
  }
)

;; User productivity metrics
(define-map user-productivity-metrics
  { user: principal, period: uint }
  {
    total-interruptions: uint,
    total-cost-minutes: uint,
    average-recovery-time: uint,
    productivity-loss-percentage: uint,
    last-updated: uint
  }
)

;; Shield recommendations for users
(define-map user-shields
  { user: principal }
  {
    recommended-shields: (list 6 uint),
    priority-shield: uint,
    effectiveness-score: uint,
    last-suggested: uint
  }
)

;; Daily cost summaries
(define-map daily-costs
  { user: principal, day: uint }
  {
    total-interruptions: uint,
    total-cost-minutes: uint,
    highest-cost-interruption: uint,
    average-cost: uint
  }
)

;; Shield effectiveness tracking
(define-map shield-effectiveness
  { shield-type: uint }
  {
    times-recommended: uint,
    estimated-time-saved: uint,
    effectiveness-rating: uint  ;; 1-100
  }
)

;; Public Functions

;; Calculate recovery cost for an interruption
(define-public (calculate-recovery-cost
  (interruption-id uint)
  (interruption-type uint)
  (severity uint)
  (duration-minutes uint))
  (let
    (
      (type-multiplier (get-type-multiplier interruption-type))
      (severity-factor (get-severity-factor severity))
      (base-cost duration-minutes)
      (recovery-cost (* (* BASE-RECOVERY-TIME type-multiplier) severity-factor))
      (total-cost (+ base-cost recovery-cost))
      (impact-percentage (calculate-productivity-impact total-cost))
    )
    ;; Validate inputs
    (asserts! (> interruption-id u0) ERR-INVALID-INPUT)
    (asserts! (and (>= interruption-type u1) (<= interruption-type u7)) ERR-INVALID-INPUT)
    (asserts! (and (>= severity u1) (<= severity u5)) ERR-INVALID-INPUT)
    
    ;; Store cost analysis
    (map-set interruption-costs
      { interruption-id: interruption-id }
      {
        base-cost: base-cost,
        recovery-cost: recovery-cost,
        total-cost: total-cost,
        productivity-impact: impact-percentage,
        calculated-at: stacks-block-height
      }
    )
    
    ;; Update total calculations counter
    (var-set total-cost-calculated (+ (var-get total-cost-calculated) u1))
    
    (ok total-cost)
  )
)

;; Estimate daily impact for a user
(define-public (estimate-daily-impact
  (user principal)
  (day uint)
  (interruption-count uint)
  (total-recovery-time uint))
  (let
    (
      (avg-recovery (if (> interruption-count u0)
                       (/ total-recovery-time interruption-count)
                       u0))
      (total-cost total-recovery-time)
      (productivity-loss (calculate-productivity-impact total-cost))
    )
    ;; Store productivity metrics
    (map-set user-productivity-metrics
      { user: user, period: day }
      {
        total-interruptions: interruption-count,
        total-cost-minutes: total-cost,
        average-recovery-time: avg-recovery,
        productivity-loss-percentage: productivity-loss,
        last-updated: stacks-block-height
      }
    )
    
    ;; Store daily cost summary
    (map-set daily-costs
      { user: user, day: day }
      {
        total-interruptions: interruption-count,
        total-cost-minutes: total-cost,
        highest-cost-interruption: u0,
        average-cost: (if (> interruption-count u0)
                        (/ total-cost interruption-count)
                        u0)
      }
    )
    
    (ok {
      total-cost: total-cost,
      productivity-loss: productivity-loss,
      avg-recovery: avg-recovery
    })
  )
)

;; Suggest shields based on interruption patterns
(define-public (suggest-shields
  (user principal)
  (interruption-count uint)
  (dominant-type uint))
  (let
    (
      (shields (generate-shield-list interruption-count dominant-type))
      (priority (determine-priority-shield dominant-type))
      (effectiveness (calculate-shield-effectiveness interruption-count))
    )
    ;; Store shield recommendations
    (map-set user-shields
      { user: user }
      {
        recommended-shields: shields,
        priority-shield: priority,
        effectiveness-score: effectiveness,
        last-suggested: stacks-block-height
      }
    )
    
    ;; Update shields suggested counter
    (var-set total-shields-suggested (+ (var-get total-shields-suggested) u1))
    
    ;; Update shield effectiveness tracking
    (update-shield-effectiveness priority effectiveness)
    
    (ok {
      shields: shields,
      priority: priority,
      effectiveness: effectiveness
    })
  )
)

;; Read-Only Functions

;; Get interruption cost analysis
(define-read-only (get-interruption-cost (interruption-id uint))
  (map-get? interruption-costs { interruption-id: interruption-id })
)

;; Get user productivity metrics
(define-read-only (get-user-productivity-metrics (user principal) (period uint))
  (default-to
    {
      total-interruptions: u0,
      total-cost-minutes: u0,
      average-recovery-time: u0,
      productivity-loss-percentage: u0,
      last-updated: u0
    }
    (map-get? user-productivity-metrics { user: user, period: period })
  )
)

;; Get shield recommendations
(define-read-only (get-user-shields (user principal))
  (map-get? user-shields { user: user })
)

;; Get daily cost summary
(define-read-only (get-daily-costs (user principal) (day uint))
  (default-to
    {
      total-interruptions: u0,
      total-cost-minutes: u0,
      highest-cost-interruption: u0,
      average-cost: u0
    }
    (map-get? daily-costs { user: user, day: day })
  )
)

;; Get shield effectiveness
(define-read-only (get-shield-effectiveness (shield-type uint))
  (default-to
    {
      times-recommended: u0,
      estimated-time-saved: u0,
      effectiveness-rating: u0
    }
    (map-get? shield-effectiveness { shield-type: shield-type })
  )
)

;; Get total calculations performed
(define-read-only (get-total-calculations)
  (ok (var-get total-cost-calculated))
)

;; Get total shields suggested
(define-read-only (get-total-shields-suggested)
  (ok (var-get total-shields-suggested))
)

;; Private Functions

;; Get type multiplier
(define-private (get-type-multiplier (interruption-type uint))
  (if (is-eq interruption-type u1) MEETING-MULTIPLIER
  (if (is-eq interruption-type u2) MESSAGE-MULTIPLIER
  (if (is-eq interruption-type u3) EMAIL-MULTIPLIER
  (if (is-eq interruption-type u4) ALERT-MULTIPLIER
  (if (is-eq interruption-type u5) PHONE-MULTIPLIER
  (if (is-eq interruption-type u6) TASK-SWITCH-MULTIPLIER
  OTHER-MULTIPLIER))))))
)

;; Get severity factor
(define-private (get-severity-factor (severity uint))
  (if (is-eq severity u1) SEVERITY-LOW
  (if (is-eq severity u2) SEVERITY-MEDIUM
  (if (is-eq severity u3) SEVERITY-HIGH
  (if (is-eq severity u4) SEVERITY-CRITICAL
  SEVERITY-URGENT))))
)

;; Calculate productivity impact percentage
(define-private (calculate-productivity-impact (total-cost uint))
  (let
    (
      (daily-minutes u480)  ;; 8-hour workday
      (impact-percentage (/ (* total-cost u100) daily-minutes))
    )
    (if (> impact-percentage u100) u100 impact-percentage)
  )
)

;; Generate shield list based on patterns
(define-private (generate-shield-list (interruption-count uint) (dominant-type uint))
  (if (>= interruption-count u10)
    (list SHIELD-DO-NOT-DISTURB SHIELD-FOCUS-MODE SHIELD-MUTE-NOTIFICATIONS 
          SHIELD-SET-AUTO-REPLY SHIELD-BATCH-COMMUNICATIONS SHIELD-BLOCK-MEETINGS)
  (if (>= interruption-count u5)
    (list SHIELD-FOCUS-MODE SHIELD-MUTE-NOTIFICATIONS SHIELD-BATCH-COMMUNICATIONS 
          SHIELD-DO-NOT-DISTURB SHIELD-SET-AUTO-REPLY SHIELD-BLOCK-MEETINGS)
    (list SHIELD-MUTE-NOTIFICATIONS SHIELD-BATCH-COMMUNICATIONS SHIELD-FOCUS-MODE 
          SHIELD-DO-NOT-DISTURB SHIELD-SET-AUTO-REPLY SHIELD-BLOCK-MEETINGS)
  ))
)

;; Determine priority shield
(define-private (determine-priority-shield (dominant-type uint))
  (if (is-eq dominant-type u1) SHIELD-BLOCK-MEETINGS
  (if (is-eq dominant-type u2) SHIELD-MUTE-NOTIFICATIONS
  (if (is-eq dominant-type u5) SHIELD-DO-NOT-DISTURB
  SHIELD-FOCUS-MODE)))
)

;; Calculate shield effectiveness score
(define-private (calculate-shield-effectiveness (interruption-count uint))
  (let
    (
      (base-score u50)
      (count-bonus (* interruption-count u5))
      (total-score (+ base-score count-bonus))
    )
    (if (> total-score u100) u100 total-score)
  )
)

;; Update shield effectiveness tracking
(define-private (update-shield-effectiveness (shield-type uint) (effectiveness uint))
  (match (map-get? shield-effectiveness { shield-type: shield-type })
    existing-data
      (map-set shield-effectiveness
        { shield-type: shield-type }
        {
          times-recommended: (+ (get times-recommended existing-data) u1),
          estimated-time-saved: (+ (get estimated-time-saved existing-data) u23),
          effectiveness-rating: (/ (+ (get effectiveness-rating existing-data) effectiveness) u2)
        }
      )
    (map-set shield-effectiveness
      { shield-type: shield-type }
      {
        times-recommended: u1,
        estimated-time-saved: u23,
        effectiveness-rating: effectiveness
      }
    )
  )
)

