;; title: interrupt-capture
;; version: 1.0.0
;; summary: Captures context switch events from tools and tracks interruptions
;; description: This contract records interruption events with timestamps, categorizes
;;              interruption types, tracks sources, and maintains user-specific histories

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INTERRUPTION (err u101))
(define-constant ERR-INTERRUPTION-NOT-FOUND (err u102))
(define-constant ERR-INVALID-TYPE (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))

;; Interruption type codes
(define-constant TYPE-MEETING u1)
(define-constant TYPE-MESSAGE u2)
(define-constant TYPE-EMAIL u3)
(define-constant TYPE-ALERT u4)
(define-constant TYPE-PHONE-CALL u5)
(define-constant TYPE-TASK-SWITCH u6)
(define-constant TYPE-OTHER u7)

;; Data Variables
(define-data-var interruption-counter uint u0)
(define-data-var total-interruptions uint u0)

;; Data Maps

;; Main interruption storage
(define-map interruptions
  { interruption-id: uint }
  {
    user: principal,
    timestamp: uint,
    block-height: uint,
    interruption-type: uint,
    source: (string-ascii 100),
    duration-minutes: uint,
    recovery-time-minutes: uint,
    context-data: (string-ascii 200),
    severity: uint  ;; 1-5 scale
  }
)

;; User interruption tracking
(define-map user-interruption-count
  { user: principal }
  { count: uint, last-interruption-id: uint }
)

;; Daily interruption counter per user
(define-map daily-interruptions
  { user: principal, day: uint }
  { count: uint, total-recovery-time: uint }
)

;; Type-based interruption statistics
(define-map type-statistics
  { interruption-type: uint }
  { total-count: uint, total-recovery-time: uint }
)

;; User interruption list (last 10 IDs)
(define-map user-recent-interruptions
  { user: principal, index: uint }
  { interruption-id: uint }
)

;; Public Functions

;; Log a new interruption event
(define-public (log-interruption
  (interruption-type uint)
  (source (string-ascii 100))
  (duration-minutes uint)
  (recovery-time-minutes uint)
  (context-data (string-ascii 200))
  (severity uint))
  (let
    (
      (new-id (+ (var-get interruption-counter) u1))
      (caller tx-sender)
      (current-block stacks-block-height)
      (current-day (/ current-block u144))  ;; ~144 blocks per day
    )
    ;; Validate interruption type
    (asserts! (and (>= interruption-type u1) (<= interruption-type u7)) ERR-INVALID-TYPE)
    ;; Validate severity
    (asserts! (and (>= severity u1) (<= severity u5)) ERR-INVALID-INTERRUPTION)
    
    ;; Store interruption
    (map-set interruptions
      { interruption-id: new-id }
      {
        user: caller,
        timestamp: stacks-block-height,
        block-height: current-block,
        interruption-type: interruption-type,
        source: source,
        duration-minutes: duration-minutes,
        recovery-time-minutes: recovery-time-minutes,
        context-data: context-data,
        severity: severity
      }
    )
    
    ;; Update counters
    (var-set interruption-counter new-id)
    (var-set total-interruptions (+ (var-get total-interruptions) u1))
    
    ;; Update user statistics
    (match (map-get? user-interruption-count { user: caller })
      existing-count
        (map-set user-interruption-count
          { user: caller }
          { count: (+ (get count existing-count) u1), last-interruption-id: new-id }
        )
      (map-set user-interruption-count
        { user: caller }
        { count: u1, last-interruption-id: new-id }
      )
    )
    
    ;; Update daily statistics
    (match (map-get? daily-interruptions { user: caller, day: current-day })
      daily-data
        (map-set daily-interruptions
          { user: caller, day: current-day }
          {
            count: (+ (get count daily-data) u1),
            total-recovery-time: (+ (get total-recovery-time daily-data) recovery-time-minutes)
          }
        )
      (map-set daily-interruptions
        { user: caller, day: current-day }
        { count: u1, total-recovery-time: recovery-time-minutes }
      )
    )
    
    ;; Update type statistics
    (match (map-get? type-statistics { interruption-type: interruption-type })
      type-data
        (map-set type-statistics
          { interruption-type: interruption-type }
          {
            total-count: (+ (get total-count type-data) u1),
            total-recovery-time: (+ (get total-recovery-time type-data) recovery-time-minutes)
          }
        )
      (map-set type-statistics
        { interruption-type: interruption-type }
        { total-count: u1, total-recovery-time: recovery-time-minutes }
      )
    )
    
    (ok new-id)
  )
)

;; Read-Only Functions

;; Get specific interruption details
(define-read-only (get-interruption (interruption-id uint))
  (map-get? interruptions { interruption-id: interruption-id })
)

;; Get user interruption count
(define-read-only (get-user-interruption-count (user principal))
  (default-to { count: u0, last-interruption-id: u0 }
    (map-get? user-interruption-count { user: user })
  )
)

;; Get daily interruption data
(define-read-only (get-daily-interruptions (user principal) (day uint))
  (default-to { count: u0, total-recovery-time: u0 }
    (map-get? daily-interruptions { user: user, day: day })
  )
)

;; Get current day based on block height
(define-read-only (get-current-day)
  (ok (/ stacks-block-height u144))
)

;; Get type statistics
(define-read-only (get-type-statistics (interruption-type uint))
  (default-to { total-count: u0, total-recovery-time: u0 }
    (map-get? type-statistics { interruption-type: interruption-type })
  )
)

;; Get total interruptions in system
(define-read-only (get-total-interruptions)
  (ok (var-get total-interruptions))
)

;; Get interruption counter
(define-read-only (get-interruption-counter)
  (ok (var-get interruption-counter))
)

;; Check if interruption exists
(define-read-only (interruption-exists (interruption-id uint))
  (ok (is-some (map-get? interruptions { interruption-id: interruption-id })))
)

;; Get interruption severity
(define-read-only (get-interruption-severity (interruption-id uint))
  (match (map-get? interruptions { interruption-id: interruption-id })
    interruption-data (ok (get severity interruption-data))
    ERR-INTERRUPTION-NOT-FOUND
  )
)

;; Get interruption recovery time
(define-read-only (get-interruption-recovery-time (interruption-id uint))
  (match (map-get? interruptions { interruption-id: interruption-id })
    interruption-data (ok (get recovery-time-minutes interruption-data))
    ERR-INTERRUPTION-NOT-FOUND
  )
)

