;; MusicRoyalty - Music Rights & Streaming Royalty Distribution
;; Track plays, distribute royalties, and manage collaborative rights

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-split (err u103))

(define-data-var next-track-id uint u1)
(define-data-var next-stream-id uint u1)
(define-data-var total-streams uint u0)
(define-data-var royalty-pool uint u0)

(define-map tracks
  uint
  {
    title: (string-ascii 128),
    artist: principal,
    ipfs-hash: (string-ascii 64),
    duration: uint,
    release-date: uint,
    total-streams: uint,
    total-earnings: uint,
    active: bool
  }
)

(define-map collaborators
  {track-id: uint, collaborator: principal}
  {
    role: (string-ascii 32),
    royalty-split: uint,
    earnings: uint
  }
)

(define-map streams
  uint
  {
    track-id: uint,
    listener: principal,
    timestamp: uint,
    royalty-paid: uint
  }
)

(define-map artist-stats
  principal
  {
    total-tracks: uint,
    total-streams: uint,
    total-earned: uint
  }
)

(define-public (register-track
    (title (string-ascii 128))
    (ipfs-hash (string-ascii 64))
    (duration uint)
    (collaborator-list (list 10 {addr: principal, role: (string-ascii 32), split: uint})))
  (let ((track-id (var-get next-track-id)))

    (map-set tracks track-id {
      title: title,
      artist: tx-sender,
      ipfs-hash: ipfs-hash,
      duration: duration,
      release-date: block-height,
      total-streams: u0,
      total-earnings: u0,
      active: true
    })

    (var-set next-track-id (+ track-id u1))
    (print {event: "track-registered", track-id: track-id, artist: tx-sender})
    (ok track-id)
  )
)

(define-public (stream-track (track-id uint))
  (let (
    (track (unwrap! (map-get? tracks track-id) err-not-found))
    (stream-id (var-get next-stream-id))
    (royalty-amount u1000)
  )
    (asserts! (get active track) err-unauthorized)

    (map-set streams stream-id {
      track-id: track-id,
      listener: tx-sender,
      timestamp: block-height,
      royalty-paid: royalty-amount
    })

    (map-set tracks track-id
      (merge track {
        total-streams: (+ (get total-streams track) u1),
        total-earnings: (+ (get total-earnings track) royalty-amount)
      }))

    (var-set next-stream-id (+ stream-id u1))
    (var-set total-streams (+ (var-get total-streams) u1))
    (var-set royalty-pool (+ (var-get royalty-pool) royalty-amount))

    (print {event: "track-streamed", track-id: track-id, listener: tx-sender})
    (ok stream-id)
  )
)

(define-public (add-collaborator (track-id uint) (collaborator principal) (role (string-ascii 32)) (split uint))
  (let ((track (unwrap! (map-get? tracks track-id) err-not-found)))
    (asserts! (is-eq (get artist track) tx-sender) err-unauthorized)
    (asserts! (<= split u100) err-invalid-split)

    (map-set collaborators {track-id: track-id, collaborator: collaborator} {
      role: role,
      royalty-split: split,
      earnings: u0
    })

    (print {event: "collaborator-added", track-id: track-id, collaborator: collaborator})
    (ok true)
  )
)

(define-public (claim-royalties (track-id uint))
  (let (
    (track (unwrap! (map-get? tracks track-id) err-not-found))
    (collab (map-get? collaborators {track-id: track-id, collaborator: tx-sender}))
  )
    (print {event: "royalties-claimed", track-id: track-id, artist: tx-sender})
    (ok true)
  )
)

(define-read-only (get-track (track-id uint))
  (map-get? tracks track-id)
)

(define-read-only (get-artist-stats (artist principal))
  (map-get? artist-stats artist)
)

(define-read-only (get-collaborator (track-id uint) (collaborator principal))
  (map-get? collaborators {track-id: track-id, collaborator: collaborator})
)

(define-read-only (get-platform-stats)
  (ok {
    total-streams: (var-get total-streams),
    royalty-pool: (var-get royalty-pool)
  })
)

(define-public (update-track-status (track-id uint) (active bool))
  (let ((track (unwrap! (map-get? tracks track-id) err-not-found)))
    (asserts! (is-eq (get artist track) tx-sender) err-unauthorized)

    (map-set tracks track-id (merge track {active: active}))

    (print {event: "track-status-updated", track-id: track-id, active: active})
    (ok true)
  )
)

(define-public (remove-collaborator (track-id uint) (collaborator principal))
  (let ((track (unwrap! (map-get? tracks track-id) err-not-found)))
    (asserts! (is-eq (get artist track) tx-sender) err-unauthorized)

    (map-delete collaborators {track-id: track-id, collaborator: collaborator})

    (print {event: "collaborator-removed", track-id: track-id, collaborator: collaborator})
    (ok true)
  )
)

(define-public (update-royalty-split (track-id uint) (collaborator principal) (new-split uint))
  (let (
    (track (unwrap! (map-get? tracks track-id) err-not-found))
    (collab (unwrap! (map-get? collaborators {track-id: track-id, collaborator: collaborator}) err-not-found))
  )
    (asserts! (is-eq (get artist track) tx-sender) err-unauthorized)
    (asserts! (<= new-split u100) err-invalid-split)

    (map-set collaborators {track-id: track-id, collaborator: collaborator}
      (merge collab {royalty-split: new-split}))

    (print {event: "royalty-split-updated", track-id: track-id, collaborator: collaborator, new-split: new-split})
    (ok true)
  )
)

(define-public (distribute-stream-royalty (stream-id uint))
  (let (
    (stream (unwrap! (map-get? streams stream-id) err-not-found))
    (track (unwrap! (map-get? tracks (get track-id stream)) err-not-found))
  )
    (let ((artist (get artist track)))
      (match (map-get? artist-stats artist)
        stats (map-set artist-stats artist
          (merge stats {
            total-earned: (+ (get total-earned stats) (get royalty-paid stream))
          }))
        (map-set artist-stats artist {
          total-tracks: u1,
          total-streams: u1,
          total-earned: (get royalty-paid stream)
        })
      )
    )

    (print {event: "royalties-distributed", stream-id: stream-id, track-id: (get track-id stream)})
    (ok true)
  )
)

(define-read-only (get-stream (stream-id uint))
  (map-get? streams stream-id)
)

(define-read-only (calculate-artist-share (track-id uint))
  (let ((track (unwrap! (map-get? tracks track-id) err-not-found)))
    (ok {
      total-earnings: (get total-earnings track),
      total-streams: (get total-streams track)
    })
  )
)

(define-read-only (get-track-revenue (track-id uint))
  (match (map-get? tracks track-id)
    track (ok (get total-earnings track))
    err-not-found
  )
)
