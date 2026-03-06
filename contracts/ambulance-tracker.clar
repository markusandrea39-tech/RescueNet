;; RescueNet - On-Chain Ambulance Tracker Smart Contract
;; A comprehensive emergency response coordination system

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-AMBULANCE-NOT-FOUND (err u101))
(define-constant ERR-INCIDENT-NOT-FOUND (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-AMBULANCE-BUSY (err u104))
(define-constant ERR-INCIDENT-ALREADY-ASSIGNED (err u105))
(define-constant ERR-HOSPITAL-NOT-FOUND (err u106))
(define-constant ERR-INVALID-COORDINATES (err u107))
(define-constant ERR-AMBULANCE-ALREADY-EXISTS (err u108))
(define-constant ERR-INVALID-PRIORITY (err u109))
(define-constant ERR-INVALID-EQUIPMENT-LEVEL (err u110))

;; Status constants
(define-constant STATUS-AVAILABLE u0)
(define-constant STATUS-DISPATCHED u1)
(define-constant STATUS-BUSY u2)
(define-constant STATUS-MAINTENANCE u3)

;; Incident status constants
(define-constant INCIDENT-PENDING u0)
(define-constant INCIDENT-DISPATCHED u1)
(define-constant INCIDENT-IN-PROGRESS u2)
(define-constant INCIDENT-RESOLVED u3)
(define-constant INCIDENT-CANCELLED u4)

;; Priority levels
(define-constant PRIORITY-LOW u1)
(define-constant PRIORITY-MEDIUM u2)
(define-constant PRIORITY-HIGH u3)
(define-constant PRIORITY-CRITICAL u4)

;; Equipment levels
(define-constant EQUIPMENT-BASIC u1)
(define-constant EQUIPMENT-ADVANCED u2)
(define-constant EQUIPMENT-CRITICAL-CARE u3)

;; Contract owner
(define-data-var contract-owner principal tx-sender)

;; Emergency service providers (authorized to manage ambulances)
(define-map emergency-providers principal bool)

;; Ambulance data structure
(define-map ambulances
  { ambulance-id: (string-ascii 20) }
  {
    operator: principal,
    latitude: int,
    longitude: int,
    status: uint,
    equipment-level: uint,
    assigned-incident: (optional (string-ascii 30)),
    last-updated: uint,
    response-count: uint,
    total-response-time: uint
  }
)

;; Emergency incidents data structure
(define-map incidents
  { incident-id: (string-ascii 30) }
  {
    reporter: principal,
    latitude: int,
    longitude: int,
    priority: uint,
    emergency-type: (string-ascii 50),
    status: uint,
    assigned-ambulance: (optional (string-ascii 20)),
    created-at: uint,
    dispatch-time: (optional uint),
    resolution-time: (optional uint),
    description: (string-ascii 200)
  }
)

;; Hospital information
(define-map hospitals
  { hospital-id: (string-ascii 20) }
  {
    name: (string-ascii 100),
    latitude: int,
    longitude: int,
    capacity: uint,
    current-patients: uint,
    specializations: (list 10 (string-ascii 30))
  }
)

;; Response time tracking
(define-map response-metrics
  { date: uint }
  {
    total-incidents: uint,
    average-response-time: uint,
    resolved-incidents: uint
  }
)

;; Ambulance registration tracking
(define-data-var total-ambulances uint u0)
(define-data-var total-incidents uint u0)
(define-data-var total-hospitals uint u0)

;; Initialize contract owner as emergency provider
(map-set emergency-providers tx-sender true)

;; Authorization functions
(define-private (is-contract-owner (caller principal))
  (is-eq caller (var-get contract-owner)))

(define-private (is-emergency-provider (caller principal))
  (default-to false (map-get? emergency-providers caller)))

(define-private (is-authorized-for-ambulance (caller principal) (ambulance-id (string-ascii 20)))
  (match (map-get? ambulances { ambulance-id: ambulance-id })
    ambulance-data (or (is-eq caller (get operator ambulance-data)) (is-emergency-provider caller))
    false))

;; Administrative functions
(define-public (add-emergency-provider (provider principal))
  (begin
    (asserts! (is-contract-owner tx-sender) ERR-NOT-AUTHORIZED)
    (ok (map-set emergency-providers provider true))))

(define-public (remove-emergency-provider (provider principal))
  (begin
    (asserts! (is-contract-owner tx-sender) ERR-NOT-AUTHORIZED)
    (ok (map-delete emergency-providers provider))))

;; Ambulance management functions
(define-public (register-ambulance 
  (ambulance-id (string-ascii 20))
  (operator principal)
  (latitude int)
  (longitude int)
  (equipment-level uint))
  (begin
    (asserts! (is-emergency-provider tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? ambulances { ambulance-id: ambulance-id })) ERR-AMBULANCE-ALREADY-EXISTS)
    (asserts! (<= equipment-level EQUIPMENT-CRITICAL-CARE) ERR-INVALID-EQUIPMENT-LEVEL)
    (asserts! (and (<= latitude 90000000) (>= latitude -90000000)) ERR-INVALID-COORDINATES)
    (asserts! (and (<= longitude 180000000) (>= longitude -180000000)) ERR-INVALID-COORDINATES)
    
    (map-set ambulances
      { ambulance-id: ambulance-id }
      {
        operator: operator,
        latitude: latitude,
        longitude: longitude,
        status: STATUS-AVAILABLE,
        equipment-level: equipment-level,
        assigned-incident: none,
        last-updated: stacks-block-height,
        response-count: u0,
        total-response-time: u0
      })
    
    (var-set total-ambulances (+ (var-get total-ambulances) u1))
    (ok ambulance-id)))

(define-public (update-ambulance-status
  (ambulance-id (string-ascii 20))
  (latitude int)
  (longitude int)
  (status uint))
  (let ((ambulance (unwrap! (map-get? ambulances { ambulance-id: ambulance-id }) ERR-AMBULANCE-NOT-FOUND)))
    (begin
      (asserts! (is-authorized-for-ambulance tx-sender ambulance-id) ERR-NOT-AUTHORIZED)
      (asserts! (<= status STATUS-MAINTENANCE) ERR-INVALID-STATUS)
      (asserts! (and (<= latitude 90000000) (>= latitude -90000000)) ERR-INVALID-COORDINATES)
      (asserts! (and (<= longitude 180000000) (>= longitude -180000000)) ERR-INVALID-COORDINATES)
      
      (map-set ambulances
        { ambulance-id: ambulance-id }
        (merge ambulance {
          latitude: latitude,
          longitude: longitude,
          status: status,
          last-updated: stacks-block-height
        }))
      
      (ok true))))

;; Emergency incident management
(define-public (create-emergency-incident
  (incident-id (string-ascii 30))
  (latitude int)
  (longitude int)
  (priority uint)
  (emergency-type (string-ascii 50))
  (description (string-ascii 200)))
  (begin
    (asserts! (is-none (map-get? incidents { incident-id: incident-id })) ERR-INCIDENT-NOT-FOUND)
    (asserts! (and (>= priority PRIORITY-LOW) (<= priority PRIORITY-CRITICAL)) ERR-INVALID-PRIORITY)
    (asserts! (and (<= latitude 90000000) (>= latitude -90000000)) ERR-INVALID-COORDINATES)
    (asserts! (and (<= longitude 180000000) (>= longitude -180000000)) ERR-INVALID-COORDINATES)
    
    (map-set incidents
      { incident-id: incident-id }
      {
        reporter: tx-sender,
        latitude: latitude,
        longitude: longitude,
        priority: priority,
        emergency-type: emergency-type,
        status: INCIDENT-PENDING,
        assigned-ambulance: none,
        created-at: stacks-block-height,
        dispatch-time: none,
        resolution-time: none,
        description: description
      })
    
    (var-set total-incidents (+ (var-get total-incidents) u1))
    (ok incident-id)))

(define-public (assign-ambulance-to-incident
  (incident-id (string-ascii 30))
  (ambulance-id (string-ascii 20)))
  (let ((incident (unwrap! (map-get? incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND))
        (ambulance (unwrap! (map-get? ambulances { ambulance-id: ambulance-id }) ERR-AMBULANCE-NOT-FOUND)))
    (begin
      (asserts! (is-emergency-provider tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get status ambulance) STATUS-AVAILABLE) ERR-AMBULANCE-BUSY)
      (asserts! (is-none (get assigned-ambulance incident)) ERR-INCIDENT-ALREADY-ASSIGNED)
      
      ;; Update incident with assigned ambulance
      (map-set incidents
        { incident-id: incident-id }
        (merge incident {
          assigned-ambulance: (some ambulance-id),
          status: INCIDENT-DISPATCHED,
          dispatch-time: (some stacks-block-height)
        }))
      
      ;; Update ambulance status
      (map-set ambulances
        { ambulance-id: ambulance-id }
        (merge ambulance {
          status: STATUS-DISPATCHED,
          assigned-incident: (some incident-id),
          last-updated: stacks-block-height
        }))
      
      (ok true))))

(define-public (update-incident-status
  (incident-id (string-ascii 30))
  (new-status uint))
  (let ((incident (unwrap! (map-get? incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND)))
    (begin
      (asserts! (is-emergency-provider tx-sender) ERR-NOT-AUTHORIZED)
      (asserts! (<= new-status INCIDENT-CANCELLED) ERR-INVALID-STATUS)
      
      (if (is-eq new-status INCIDENT-RESOLVED)
        (begin
          ;; Mark incident as resolved and free up ambulance
          (map-set incidents
            { incident-id: incident-id }
            (merge incident {
              status: new-status,
              resolution-time: (some stacks-block-height)
            }))
          
          ;; Free up assigned ambulance
          (match (get assigned-ambulance incident)
            ambulance-id (let ((ambulance-data (unwrap! (map-get? ambulances { ambulance-id: ambulance-id }) ERR-AMBULANCE-NOT-FOUND)))
              (map-set ambulances
                { ambulance-id: ambulance-id }
                (merge ambulance-data {
                  status: STATUS-AVAILABLE,
                  assigned-incident: none,
                  response-count: (+ (get response-count ambulance-data) u1),
                  total-response-time: (+ (get total-response-time ambulance-data) 
                                        (match (get dispatch-time incident) 
                                          some-time (- stacks-block-height some-time)
                                          u0))
                })))
            true))
        
        ;; Just update status for other statuses
        (map-set incidents
          { incident-id: incident-id }
          (merge incident { status: new-status })))
      
      (ok true))))

;; Hospital management
(define-public (register-hospital
  (hospital-id (string-ascii 20))
  (name (string-ascii 100))
  (latitude int)
  (longitude int)
  (capacity uint)
  (specializations (list 10 (string-ascii 30))))
  (begin
    (asserts! (is-emergency-provider tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? hospitals { hospital-id: hospital-id })) ERR-HOSPITAL-NOT-FOUND)
    (asserts! (and (<= latitude 90000000) (>= latitude -90000000)) ERR-INVALID-COORDINATES)
    (asserts! (and (<= longitude 180000000) (>= longitude -180000000)) ERR-INVALID-COORDINATES)
    
    (map-set hospitals
      { hospital-id: hospital-id }
      {
        name: name,
        latitude: latitude,
        longitude: longitude,
        capacity: capacity,
        current-patients: u0,
        specializations: specializations
      })
    
    (var-set total-hospitals (+ (var-get total-hospitals) u1))
    (ok hospital-id)))

;; Read-only functions for data retrieval
(define-read-only (get-ambulance-info (ambulance-id (string-ascii 20)))
  (map-get? ambulances { ambulance-id: ambulance-id }))

(define-read-only (get-incident-details (incident-id (string-ascii 30)))
  (map-get? incidents { incident-id: incident-id }))

(define-read-only (get-hospital-info (hospital-id (string-ascii 20)))
  (map-get? hospitals { hospital-id: hospital-id }))

(define-read-only (is-ambulance-available (ambulance-id (string-ascii 20)))
  (match (map-get? ambulances { ambulance-id: ambulance-id })
    ambulance-data (is-eq (get status ambulance-data) STATUS-AVAILABLE)
    false))

(define-read-only (get-ambulance-location (ambulance-id (string-ascii 20)))
  (match (map-get? ambulances { ambulance-id: ambulance-id })
    ambulance-data (some { latitude: (get latitude ambulance-data), longitude: (get longitude ambulance-data) })
    none))

(define-read-only (calculate-distance (lat1 int) (lon1 int) (lat2 int) (lon2 int))
  (let ((lat-diff (if (> lat1 lat2) (- lat1 lat2) (- lat2 lat1)))
        (lon-diff (if (> lon1 lon2) (- lon1 lon2) (- lon2 lon1))))
    (+ (* lat-diff lat-diff) (* lon-diff lon-diff))))

(define-read-only (get-contract-stats)
  {
    total-ambulances: (var-get total-ambulances),
    total-incidents: (var-get total-incidents),
    total-hospitals: (var-get total-hospitals)
  })

(define-read-only (calculate-response-time (incident-id (string-ascii 30)))
  (match (map-get? incidents { incident-id: incident-id })
    incident-data
      (match (get dispatch-time incident-data)
        dispatch-time
          (match (get resolution-time incident-data)
            resolution-time (some (- resolution-time dispatch-time))
            none)
        none)
    none))

(define-read-only (get-ambulance-performance (ambulance-id (string-ascii 20)))
  (match (map-get? ambulances { ambulance-id: ambulance-id })
    ambulance-data
      (let ((response-count (get response-count ambulance-data))
            (total-time (get total-response-time ambulance-data)))
        (if (> response-count u0)
          (some { 
            response-count: response-count,
            average-response-time: (/ total-time response-count)
          })
          (some { response-count: u0, average-response-time: u0 })))
    none))

;; title: ambulance-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

