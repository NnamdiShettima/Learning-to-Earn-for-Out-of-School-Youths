(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-TASK-EXISTS (err u101))
(define-constant ERR-TASK-NOT-FOUND (err u102))
(define-constant ERR-INVALID-SCORE (err u103))
(define-constant ERR-ALREADY-COMPLETED (err u104))
(define-constant ERR-NOT-ENOUGH-TOKENS (err u105))
(define-constant ERR-SKILL-NOT-FOUND (err u106))
(define-constant ERR-BADGE-ALREADY-EARNED (err u107))
(define-constant ERR-INVALID-RATING (err u108))
(define-constant ERR-REFERRAL-EXISTS (err u109))

(define-data-var admin principal tx-sender)
(define-data-var dao-treasury principal tx-sender)

(define-data-var token-uri (string-utf8 256) u"ipfs://QmXxxx")
(define-data-var min-pass-score uint u70)
(define-data-var skill-badge-threshold uint u3)

(define-non-fungible-token learning-certificate uint)
(define-non-fungible-token skill-badge uint)

(define-map tasks 
    { task-id: uint }
    {
        title: (string-utf8 100),
        description: (string-utf8 500),
        reward: uint,
        required-score: uint,
        skill-category: (string-utf8 50),
        is-active: bool
    }
)

(define-map user-progress
    { user: principal, task-id: uint }
    {
        completed: bool,
        score: uint,
        certificate-id: (optional uint)
    }
)

(define-map user-stats
    principal
    {
        total-completed: uint,
        total-rewards: uint,
        reputation-score: uint
    }
)

(define-map skill-progress
    { user: principal, skill: (string-utf8 50) }
    {
        completed-tasks: uint,
        badge-earned: bool
    }
)

(define-map skill-badges
    { user: principal, skill: (string-utf8 50) }
    {
        badge-id: uint,
        earned-at: uint
    }
)

(define-map referrals
    { referrer: principal, referee: principal }
    {
        bonus-reward: uint,
        claimed: bool
    }
)

(define-map task-ratings {task-id: uint, user: principal} {rating: uint})
(define-map task-rating-stats {task-id: uint} {total-rating: uint, rating-count: uint})

(define-map task-prerequisites {task-id: uint} {prerequisites: (list 10 uint)})

(define-data-var certificate-counter uint u0)
(define-data-var badge-counter uint u0)
(define-data-var referral-bonus uint u50)

(define-public (create-task (task-id uint) (title (string-utf8 100)) (description (string-utf8 500)) (reward uint) (required-score uint) (skill-category (string-utf8 50)))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
        (asserts! (is-none (map-get? tasks {task-id: task-id})) ERR-TASK-EXISTS)
        (ok (map-set tasks
            {task-id: task-id}
            {
                title: title,
                description: description,
                reward: reward,
                required-score: required-score,
                skill-category: skill-category,
                is-active: true
            }
        ))
    )
)

(define-public (set-task-prerequisites (task-id uint) (prerequisites (list 10 uint)))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? tasks {task-id: task-id})) ERR-TASK-NOT-FOUND)
        (ok (map-set task-prerequisites {task-id: task-id} {prerequisites: prerequisites}))
    )
)

(define-public (submit-task-completion (task-id uint) (score uint))
    (let (
        (task (unwrap! (map-get? tasks {task-id: task-id}) ERR-TASK-NOT-FOUND))
        (user-progress-data (default-to
            {completed: false, score: u0, certificate-id: none}
            (map-get? user-progress {user: tx-sender, task-id: task-id})))
        (prerequisites (default-to {prerequisites: (list)} (map-get? task-prerequisites {task-id: task-id})))
    )
        (asserts! (not (get completed user-progress-data)) ERR-ALREADY-COMPLETED)
        (asserts! (<= score u100) ERR-INVALID-SCORE)
        (asserts! (>= score (get required-score task)) ERR-INVALID-SCORE)
        (asserts! (check-prerequisites-met tx-sender (get prerequisites prerequisites)) ERR-NOT-AUTHORIZED)

        (let ((new-certificate-id (+ (var-get certificate-counter) u1)))
            (var-set certificate-counter new-certificate-id)
            (try! (nft-mint? learning-certificate new-certificate-id tx-sender))

            (map-set user-progress
                {user: tx-sender, task-id: task-id}
                {
                    completed: true,
                    score: score,
                    certificate-id: (some new-certificate-id)
                }
            )

            (update-user-stats tx-sender (get reward task))
            (try! (update-skill-progress tx-sender (get skill-category task)))
            (ok new-certificate-id)
        )
   )

)

(define-public (rate-task (task-id uint) (rating uint))
    (let (
        (user-progress-data (unwrap! (map-get? user-progress {user: tx-sender, task-id: task-id}) ERR-TASK-NOT-FOUND))
        (existing-rating (map-get? task-ratings {task-id: task-id, user: tx-sender}))
        (current-stats (default-to {total-rating: u0, rating-count: u0} (map-get? task-rating-stats {task-id: task-id})))
    )
        (asserts! (get completed user-progress-data) ERR-NOT-AUTHORIZED)
        (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-RATING)
        (if (is-some existing-rating)
            (let ((old-rating (get rating (unwrap-panic existing-rating)))
                  (new-total (+ (- (get total-rating current-stats) old-rating) rating)))
                (map-set task-rating-stats {task-id: task-id} {total-rating: new-total, rating-count: (get rating-count current-stats)})
            )
            (let ((new-total (+ (get total-rating current-stats) rating))
                  (new-count (+ (get rating-count current-stats) u1)))
                (map-set task-rating-stats {task-id: task-id} {total-rating: new-total, rating-count: new-count})
            )
        )
        (ok (map-set task-ratings {task-id: task-id, user: tx-sender} {rating: rating}))
    )
)

(define-private (update-user-stats (user principal) (reward uint))
    (let (
        (current-stats (default-to
            {total-completed: u0, total-rewards: u0, reputation-score: u0}
            (map-get? user-stats user)))
    )
        (map-set user-stats
            user
            {
                total-completed: (+ (get total-completed current-stats) u1),
                total-rewards: (+ (get total-rewards current-stats) reward),
                reputation-score: (+ (get reputation-score current-stats) u10)
            }
        )
    )
)

(define-private (update-skill-progress (user principal) (skill (string-utf8 50)))
    (let (
        (current-progress (default-to
            {completed-tasks: u0, badge-earned: false}
            (map-get? skill-progress {user: user, skill: skill})))
        (new-completed (+ (get completed-tasks current-progress) u1))
    )
        (map-set skill-progress
            {user: user, skill: skill}
            {
                completed-tasks: new-completed,
                badge-earned: (get badge-earned current-progress)
            }
        )
        (if (and
                (>= new-completed (var-get skill-badge-threshold))
                (not (get badge-earned current-progress)))
            (mint-skill-badge user skill)
            (ok true)
        )
    )
)

(define-private (check-prerequisites-met (user principal) (prerequisites (list 10 uint)))
    (is-eq (len (filter is-prerequisite-completed prerequisites)) (len prerequisites))
)

(define-private (is-prerequisite-completed (prereq-task-id uint))
    (get completed (default-to {completed: false, score: u0, certificate-id: none} (map-get? user-progress {user: tx-sender, task-id: prereq-task-id})))
)

(define-private (mint-skill-badge (user principal) (skill (string-utf8 50)))
    (let ((new-badge-id (+ (var-get badge-counter) u1)))
        (var-set badge-counter new-badge-id)
        (try! (nft-mint? skill-badge new-badge-id user))
        (map-set skill-badges
            {user: user, skill: skill}
            {
                badge-id: new-badge-id,
                earned-at: stacks-block-height
            }
        )
        (map-set skill-progress
            {user: user, skill: skill}
            {
                completed-tasks: (default-to u0 (get completed-tasks (map-get? skill-progress {user: user, skill: skill}))),
                badge-earned: true
            }
        )
        (ok true)
    )
)

(define-read-only (get-task (task-id uint))
    (map-get? tasks {task-id: task-id})
)

(define-read-only (get-user-progress (user principal) (task-id uint))
    (map-get? user-progress {user: user, task-id: task-id})
)

(define-read-only (get-task-average-rating (task-id uint))
    (let ((stats (default-to {total-rating: u0, rating-count: u0} (map-get? task-rating-stats {task-id: task-id}))))
        (if (is-eq (get rating-count stats) u0)
            u0
            (/ (get total-rating stats) (get rating-count stats))
        )
    )
)

(define-read-only (get-user-stats (user principal))
    (map-get? user-stats user)
)

(define-read-only (get-skill-progress (user principal) (skill (string-utf8 50)))
    (map-get? skill-progress {user: user, skill: skill})
)

(define-read-only (get-skill-badge (user principal) (skill (string-utf8 50)))
    (map-get? skill-badges {user: user, skill: skill})
)

(define-read-only (get-task-prerequisites (task-id uint))
    (map-get? task-prerequisites {task-id: task-id})
)

(define-public (refer-user (referee principal))
    (let (
        (existing-referral (map-get? referrals {referrer: tx-sender, referee: referee}))
    )
        (asserts! (is-none existing-referral) ERR-REFERRAL-EXISTS)
        (ok (map-set referrals
            {referrer: tx-sender, referee: referee}
            {
                bonus-reward: (var-get referral-bonus),
                claimed: false
            }
        ))
    )
)

(define-public (claim-referral-bonus (referee principal))
    (let (
        (referral (unwrap! (map-get? referrals {referrer: tx-sender, referee: referee}) ERR-NOT-AUTHORIZED))
        (referee-stats (unwrap! (map-get? user-stats referee) ERR-NOT-AUTHORIZED))
    )
        (asserts! (not (get claimed referral)) ERR-ALREADY-COMPLETED)
        (asserts! (>= (get total-completed referee-stats) u1) ERR-NOT-AUTHORIZED)
        (map-set referrals
            {referrer: tx-sender, referee: referee}
            {
                bonus-reward: (get bonus-reward referral),
                claimed: true
            }
        )
        (update-user-stats tx-sender (get bonus-reward referral))
        (ok true)
    )
)

(define-public (set-admin (new-admin principal))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
        (ok (var-set admin new-admin))
    )
)

(define-public (set-dao-treasury (new-treasury principal))
    (begin
        (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
        (ok (var-set dao-treasury new-treasury))
    )
)