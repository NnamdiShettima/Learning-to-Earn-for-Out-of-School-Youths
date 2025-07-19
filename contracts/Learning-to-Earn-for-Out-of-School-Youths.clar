(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-TASK-EXISTS (err u101))
(define-constant ERR-TASK-NOT-FOUND (err u102))
(define-constant ERR-INVALID-SCORE (err u103))
(define-constant ERR-ALREADY-COMPLETED (err u104))
(define-constant ERR-NOT-ENOUGH-TOKENS (err u105))

(define-data-var admin principal tx-sender)
(define-data-var dao-treasury principal tx-sender)

(define-data-var token-uri (string-utf8 256) u"ipfs://QmXxxx")
(define-data-var min-pass-score uint u70)

(define-non-fungible-token learning-certificate uint)

(define-map tasks 
    { task-id: uint }
    {
        title: (string-utf8 100),
        description: (string-utf8 500),
        reward: uint,
        required-score: uint,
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

(define-data-var certificate-counter uint u0)

(define-public (create-task (task-id uint) (title (string-utf8 100)) (description (string-utf8 500)) (reward uint) (required-score uint))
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
                is-active: true
            }
        ))
    )
)

(define-public (submit-task-completion (task-id uint) (score uint))
    (let (
        (task (unwrap! (map-get? tasks {task-id: task-id}) ERR-TASK-NOT-FOUND))
        (user-progress-data (default-to 
            {completed: false, score: u0, certificate-id: none}
            (map-get? user-progress {user: tx-sender, task-id: task-id})))
    )
        (asserts! (not (get completed user-progress-data)) ERR-ALREADY-COMPLETED)
        (asserts! (<= score u100) ERR-INVALID-SCORE)
        (asserts! (>= score (get required-score task)) ERR-INVALID-SCORE)
        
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
            (ok new-certificate-id)
        )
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

(define-read-only (get-task (task-id uint))
    (map-get? tasks {task-id: task-id})
)

(define-read-only (get-user-progress (user principal) (task-id uint))
    (map-get? user-progress {user: user, task-id: task-id})
)

(define-read-only (get-user-stats (user principal))
    (map-get? user-stats user)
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