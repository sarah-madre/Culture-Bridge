;; Culture Bridge - Cross-cultural Exchange with Language Learning
;; A platform for connecting language learners and cultural exchange

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-payment (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-session-expired (err u105))
(define-constant err-invalid-rating (err u106))

;; Data Variables
(define-data-var platform-fee uint u1000000) ;; 1 STX in microSTX
(define-data-var next-user-id uint u1)
(define-data-var next-session-id uint u1)

;; Data Maps

;; User profiles
(define-map users
  { user-id: uint }
  {
    wallet: principal,
    name: (string-ascii 50),
    native-language: (string-ascii 20),
    learning-languages: (list 5 (string-ascii 20)),
    cultural-background: (string-ascii 50),
    interests: (list 10 (string-ascii 30)),
    rating: uint,
    total-sessions: uint,
    reputation-score: uint,
    created-at: uint
  }
)

;; User wallet to ID mapping
(define-map user-wallet-to-id
  { wallet: principal }
  { user-id: uint }
)

;; Exchange sessions
(define-map sessions
  { session-id: uint }
  {
    teacher-id: uint,
    learner-id: uint,
    language: (string-ascii 20),
    topic: (string-ascii 100),
    duration-minutes: uint,
    price: uint,
    status: (string-ascii 20), ;; "pending", "active", "completed", "cancelled"
    scheduled-time: uint,
    created-at: uint,
    completed-at: (optional uint)
  }
)

;; Session ratings and reviews
(define-map session-reviews
  { session-id: uint, reviewer-id: uint }
  {
    rating: uint, ;; 1-5 stars
    review: (string-ascii 500),
    cultural-exchange-rating: uint,
    language-help-rating: uint,
    created-at: uint
  }
)

;; Language exchange matches
(define-map language-matches
  { teacher-id: uint, learner-id: uint }
  {
    common-interests: (list 5 (string-ascii 30)),
    compatibility-score: uint,
    created-at: uint
  }
)

;; Cultural sharing posts
(define-map cultural-posts
  { post-id: uint }
  {
    author-id: uint,
    title: (string-ascii 100),
    content: (string-ascii 1000),
    cultural-topic: (string-ascii 50),
    language: (string-ascii 20),
    likes: uint,
    created-at: uint
  }
)

(define-data-var next-post-id uint u1)

;; Post likes tracking
(define-map post-likes
  { post-id: uint, user-id: uint }
  { liked: bool }
)

;; Read-only functions

;; Get user by ID
(define-read-only (get-user (user-id uint))
  (map-get? users { user-id: user-id })
)

;; Get user ID by wallet
(define-read-only (get-user-id (wallet principal))
  (map-get? user-wallet-to-id { wallet: wallet })
)

;; Get session details
(define-read-only (get-session (session-id uint))
  (map-get? sessions { session-id: session-id })
)

;; Get session review
(define-read-only (get-session-review (session-id uint) (reviewer-id uint))
  (map-get? session-reviews { session-id: session-id, reviewer-id: reviewer-id })
)

;; Get cultural post
(define-read-only (get-cultural-post (post-id uint))
  (map-get? cultural-posts { post-id: post-id })
)

;; Check if user liked a post
(define-read-only (has-user-liked-post (post-id uint) (user-id uint))
  (default-to false (get liked (map-get? post-likes { post-id: post-id, user-id: user-id })))
)

;; Get platform fee
(define-read-only (get-platform-fee)
  (var-get platform-fee)
)

;; Public functions

;; Register a new user
(define-public (register-user 
  (name (string-ascii 50))
  (native-language (string-ascii 20))
  (learning-languages (list 5 (string-ascii 20)))
  (cultural-background (string-ascii 50))
  (interests (list 10 (string-ascii 30))))
  (let ((user-id (var-get next-user-id)))
    ;; Check if user already exists
    (asserts! (is-none (get-user-id tx-sender)) err-already-exists)
    
    ;; Create user profile
    (map-set users
      { user-id: user-id }
      {
        wallet: tx-sender,
        name: name,
        native-language: native-language,
        learning-languages: learning-languages,
        cultural-background: cultural-background,
        interests: interests,
        rating: u50, ;; Start with neutral rating (5.0 * 10)
        total-sessions: u0,
        reputation-score: u100,
        created-at: stacks-block-height
      }
    )
    
    ;; Map wallet to user ID
    (map-set user-wallet-to-id
      { wallet: tx-sender }
      { user-id: user-id }
    )
    
    ;; Increment user ID counter
    (var-set next-user-id (+ user-id u1))
    (ok user-id)
  )
)

;; Create a language exchange session
(define-public (create-session
  (learner-wallet principal)
  (language (string-ascii 20))
  (topic (string-ascii 100))
  (duration-minutes uint)
  (price uint)
  (scheduled-time uint))
  (let ((session-id (var-get next-session-id))
        (teacher-info (get-user-id tx-sender))
        (learner-info (get-user-id learner-wallet)))
    
    ;; Verify both users exist
    (asserts! (is-some teacher-info) err-not-found)
    (asserts! (is-some learner-info) err-not-found)
    
    (let ((teacher-id (get user-id (unwrap-panic teacher-info)))
          (learner-id (get user-id (unwrap-panic learner-info))))
      
      ;; Create session
      (map-set sessions
        { session-id: session-id }
        {
          teacher-id: teacher-id,
          learner-id: learner-id,
          language: language,
          topic: topic,
          duration-minutes: duration-minutes,
          price: price,
          status: "pending",
          scheduled-time: scheduled-time,
          created-at: stacks-block-height,
          completed-at: none
        }
      )
      
      ;; Increment session ID counter
      (var-set next-session-id (+ session-id u1))
      (ok session-id)
    )
  )
)

;; Accept and pay for a session
(define-public (accept-session (session-id uint))
  (let ((session-info (get-session session-id)))
    (asserts! (is-some session-info) err-not-found)
    
    (let ((session (unwrap-panic session-info))
          (user-info (get-user-id tx-sender)))
      
      (asserts! (is-some user-info) err-not-found)
      (let ((user-id (get user-id (unwrap-panic user-info))))
        ;; Verify caller is the learner
        (asserts! (is-eq user-id (get learner-id session)) err-unauthorized)
        ;; Verify session is pending
        (asserts! (is-eq (get status session) "pending") err-unauthorized)
        
        ;; Transfer payment (session price + platform fee)
        (let ((total-cost (+ (get price session) (var-get platform-fee))))
          (try! (stx-transfer? total-cost tx-sender contract-owner))
          
          ;; Update session status
          (map-set sessions
            { session-id: session-id }
            (merge session { status: "active" })
          )
          (ok true)
        )
      )
    )
  )
)

;; Complete a session
(define-public (complete-session (session-id uint))
  (let ((session-info (get-session session-id)))
    (asserts! (is-some session-info) err-not-found)
    
    (let ((session (unwrap-panic session-info))
          (user-info (get-user-id tx-sender)))
      
      (asserts! (is-some user-info) err-not-found)
      (let ((user-id (get user-id (unwrap-panic user-info))))
        ;; Verify caller is either teacher or learner
        (asserts! 
          (or 
            (is-eq user-id (get teacher-id session))
            (is-eq user-id (get learner-id session))
          ) 
          err-unauthorized
        )
        ;; Verify session is active
        (asserts! (is-eq (get status session) "active") err-unauthorized)
        
        ;; Update session status
        (map-set sessions
          { session-id: session-id }
          (merge session { 
            status: "completed",
            completed-at: (some stacks-block-height)
          })
        )
        
        ;; Transfer payment to teacher (minus platform fee)
        (let ((teacher-user (get-user (get teacher-id session))))
          (asserts! (is-some teacher-user) err-not-found)
          (let ((teacher-wallet (get wallet (unwrap-panic teacher-user))))
            (try! (stx-transfer? (get price session) contract-owner teacher-wallet))
            (ok true)
          )
        )
      )
    )
  )
)

;; Rate and review a completed session
(define-public (rate-session
  (session-id uint)
  (rating uint)
  (review (string-ascii 500))
  (cultural-exchange-rating uint)
  (language-help-rating uint))
  (let ((session-info (get-session session-id))
        (user-info (get-user-id tx-sender)))
    
    (asserts! (is-some session-info) err-not-found)
    (asserts! (is-some user-info) err-not-found)
    
    (let ((session (unwrap-panic session-info))
          (reviewer-id (get user-id (unwrap-panic user-info))))
      
      ;; Verify caller participated in the session
      (asserts! 
        (or 
          (is-eq reviewer-id (get teacher-id session))
          (is-eq reviewer-id (get learner-id session))
        ) 
        err-unauthorized
      )
      
      ;; Verify session is completed
      (asserts! (is-eq (get status session) "completed") err-unauthorized)
      
      ;; Verify rating is valid (1-5 stars, stored as 10-50)
      (asserts! (and (>= rating u10) (<= rating u50)) err-invalid-rating)
      (asserts! (and (>= cultural-exchange-rating u10) (<= cultural-exchange-rating u50)) err-invalid-rating)
      (asserts! (and (>= language-help-rating u10) (<= language-help-rating u50)) err-invalid-rating)
      
      ;; Create review
      (map-set session-reviews
        { session-id: session-id, reviewer-id: reviewer-id }
        {
          rating: rating,
          review: review,
          cultural-exchange-rating: cultural-exchange-rating,
          language-help-rating: language-help-rating,
          created-at: stacks-block-height
        }
      )
      
      ;; Update the rated user's stats
      (let ((rated-user-id (if (is-eq reviewer-id (get teacher-id session))
                              (get learner-id session)
                              (get teacher-id session))))
        (try! (update-user-rating rated-user-id rating))
        (ok true)
      )
    )
  )
)

;; Create a cultural sharing post
(define-public (create-cultural-post
  (title (string-ascii 100))
  (content (string-ascii 1000))
  (cultural-topic (string-ascii 50))
  (language (string-ascii 20)))
  (let ((post-id (var-get next-post-id))
        (user-info (get-user-id tx-sender)))
    
    (asserts! (is-some user-info) err-not-found)
    (let ((author-id (get user-id (unwrap-panic user-info))))
      
      ;; Create post
      (map-set cultural-posts
        { post-id: post-id }
        {
          author-id: author-id,
          title: title,
          content: content,
          cultural-topic: cultural-topic,
          language: language,
          likes: u0,
          created-at: stacks-block-height
        }
      )
      
      ;; Increment post ID counter
      (var-set next-post-id (+ post-id u1))
      (ok post-id)
    )
  )
)

;; Like/unlike a cultural post
(define-public (toggle-post-like (post-id uint))
  (let ((post-info (get-cultural-post post-id))
        (user-info (get-user-id tx-sender)))
    
    (asserts! (is-some post-info) err-not-found)
    (asserts! (is-some user-info) err-not-found)
    
    (let ((post (unwrap-panic post-info))
          (user-id (get user-id (unwrap-panic user-info)))
          (currently-liked (has-user-liked-post post-id user-id)))
      
      (if currently-liked
        ;; Unlike the post
        (begin
          (map-delete post-likes { post-id: post-id, user-id: user-id })
          (map-set cultural-posts
            { post-id: post-id }
            (merge post { likes: (- (get likes post) u1) })
          )
          (ok false)
        )
        ;; Like the post
        (begin
          (map-set post-likes
            { post-id: post-id, user-id: user-id }
            { liked: true }
          )
          (map-set cultural-posts
            { post-id: post-id }
            (merge post { likes: (+ (get likes post) u1) })
          )
          (ok true)
        )
      )
    )
  )
)

;; Private functions

;; Update user rating after receiving a review
(define-private (update-user-rating (user-id uint) (new-rating uint))
  (let ((user-info (get-user user-id)))
    (asserts! (is-some user-info) err-not-found)
    
    (let ((user (unwrap-panic user-info))
          (current-rating (get rating user))
          (total-sessions (get total-sessions user))
          (new-total-sessions (+ total-sessions u1)))
      
      ;; Calculate weighted average rating
      (let ((updated-rating (/ (+ (* current-rating total-sessions) new-rating) new-total-sessions)))
        (map-set users
          { user-id: user-id }
          (merge user {
            rating: updated-rating,
            total-sessions: new-total-sessions,
            reputation-score: (+ (get reputation-score user) u10)
          })
        )
        (ok true)
      )
    )
  )
)

;; Admin functions (owner only)

;; Update platform fee
(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set platform-fee new-fee)
    (ok true)
  )
)

;; Emergency session cancellation
(define-public (admin-cancel-session (session-id uint))
  (let ((session-info (get-session session-id)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some session-info) err-not-found)
    
    (let ((session (unwrap-panic session-info)))
      (map-set sessions
        { session-id: session-id }
        (merge session { status: "cancelled" })
      )
      (ok true)
    )
  )
)