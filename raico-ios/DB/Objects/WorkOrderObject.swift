//
//  WorkOrderObject.swift
//  VSI
//
//  Created by Charles Romeo on 8/5/25.
//

import SwiftUI
import RealmSwift
import Combine
import FirebaseDatabase

class WorkOrderObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    let vsiqueue: VsiQueue = VsiQueue()
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    @AppStorage("userId") var userId: String = ""
    @AppStorage("userName") var userName: String = ""
    @AppStorage("userEmail") var userEmail: String = ""
    
    @Published var id: String = UUID().uuidString
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()
    
    @Published var state: String = ""
    @Published var countyName: String = ""
    @Published var countyId: String = ""
    @Published var status: String = ""
    @Published var isActive: Bool = true
    @Published var isDeleted: Bool = false
    @Published var vehicleId: String = ""
    @Published var partId: String = ""
    @Published var inspectionId: String = ""
    @Published var startTime: String = ""
    @Published var isCompleted: Bool = false
    @Published var completedBy: String = ""
    @Published var completeTime: String = ""
    @Published var problem: String = ""
    @Published var repair: String = ""
    @Published var name: String = ""
    @Published var details: String = ""
    @Published var category: String = ""
    @Published var createdBy: String = ""
    @Published var updatedBy: String = ""
    @Published var isStateLevel: Bool = false
    @Published var odometer: String = ""
    @Published var dateIn: String = ""
    @Published var dateOut: String = ""
    @Published var mechanicOne: String = ""
    @Published var mechanicTwo: String = ""
    @Published var totalParts: String = ""
    @Published var laborPerformed: String = ""
    @Published var totalCost: String = ""
    @Published var img: String = ""
    
    @Published var statusColor: Color = Color.red
    
    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false
    
    private var dbRef: DatabaseReference?
    
    // MARK: - Dependencies
    private let realm: Realm
    
    // MARK: - Init
    init(workOrderId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if workOrderId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
            self.dateUpdated = DateTimeTools.currentTimestamp()
        } else {
            self.isEditMode = false
            self.loadWorkOrder(id: workOrderId)
            self.observeWorkOrder(id: workOrderId)
        }
    }
    
    // MARK: - Loading & Saving Logic
    func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isLoading = false
            completion?()
        }
    }
    
    func markWorkOrderCompleted() {
        self.isCompleted = true
        self.completedBy = userName
        self.completeTime = DateTimeTools.currentTimestamp()
        
    }
    
    func loadWorkOrder(id: String) {
        guard let workOrder = self.realm.findByField(WorkOrder.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = workOrder.id
            self.dateCreated = workOrder.dateCreated
            self.dateUpdated = workOrder.dateUpdated
            self.state = workOrder.state
            self.countyName = workOrder.countyName
            self.countyId = workOrder.countyId
            self.status = workOrder.status
            self.isActive = workOrder.isActive
            self.isDeleted = workOrder.isDeleted
            self.vehicleId = workOrder.vehicleId
            self.partId = workOrder.partId
            self.inspectionId = workOrder.inspectionId
            self.startTime = workOrder.startTime
            self.isCompleted = workOrder.isCompleted
            self.completedBy = workOrder.completedBy
            self.completeTime = workOrder.completeTime
            self.problem = workOrder.problem
            self.repair = workOrder.repair
            self.name = workOrder.name
            self.details = workOrder.details
            self.category = workOrder.category
            self.createdBy = workOrder.createdBy
            self.updatedBy = workOrder.updatedBy
            self.isStateLevel = workOrder.isStateLevel
            self.odometer = workOrder.odometer
            self.dateIn = workOrder.dateIn
            self.dateOut = workOrder.dateOut
            self.mechanicOne = workOrder.mechanicOne
            self.mechanicTwo = workOrder.mechanicTwo
            self.totalParts = workOrder.totalParts
            self.laborPerformed = workOrder.laborPerformed
            self.updatedBy = workOrder.updatedBy
            self.totalCost = workOrder.totalCost
            self.img = workOrder.img
        }
    }
    
    func saveWorkOrder(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let workOrder = WorkOrder()
                workOrder.id = self.id.isEmpty ? UUID().uuidString : self.id
                workOrder.dateCreated = self.dateCreated
                workOrder.dateUpdated = DateTimeTools.currentTimestamp()
                workOrder.status = self.status
                workOrder.isActive = self.isActive
                workOrder.isDeleted = self.isDeleted
                workOrder.vehicleId = self.vehicleId
                workOrder.partId = self.partId
                workOrder.inspectionId = self.inspectionId
                workOrder.startTime = self.startTime
                workOrder.isCompleted = self.isCompleted
                workOrder.completedBy = self.completedBy
                workOrder.completeTime = self.completeTime
                workOrder.problem = self.problem
                workOrder.repair = self.repair
                workOrder.name = self.name
                workOrder.details = self.details
                workOrder.category = self.category
                workOrder.createdBy = self.createdBy
                workOrder.updatedBy = self.updatedBy
                workOrder.isStateLevel = self.isStateLevel
                workOrder.odometer = self.odometer
                workOrder.dateIn = self.dateIn
                workOrder.dateOut = self.dateOut
                workOrder.mechanicOne = self.mechanicOne
                workOrder.mechanicTwo = self.mechanicTwo
                workOrder.totalParts = self.totalParts
                workOrder.laborPerformed = self.laborPerformed
                workOrder.countyId = self.currentCountyId
                workOrder.countyName = self.currentCountyName
                workOrder.state = self.currentState
                workOrder.totalCost = self.totalCost
                workOrder.updatedBy = self.userId
                workOrder.img = self.img
                
                r.create(WorkOrder.self, value: workOrder, update: .all)
                self.vsiqueue.syncWorkOrder(wo: workOrder)
            }
            dismiss()
        }
    }
    
    // MARK: - Start observing a WorkOrder in Realtime Database
    func observeWorkOrder(id: String) {
        stopObserving()
        
        let ref = Database.database().reference()
        dbRef = ref
            .child(DatabasePaths.county.rawValue)
            .child(currentState)
            .child(currentCountyId)
            .child(DatabasePaths.work_order.rawValue)
            .child(id)
        
        dbRef?.observe(.value, with: { [weak self] snapshot in
            guard let self = self else { return }
            guard let data = snapshot.value as? [String: Any] else {
                print("⚠️ WorkOrder not found in Realtime DB")
                return
            }
            
            DispatchQueue.main.async {
                self.id = id
                self.dateCreated = data["dateCreated"] as? String ?? self.dateCreated
                self.dateUpdated = data["dateUpdated"] as? String ?? self.dateUpdated
                self.state = data["state"] as? String ?? ""
                self.countyName = data["countyName"] as? String ?? ""
                self.countyId = data["countyId"] as? String ?? ""
                self.status = data["status"] as? String ?? ""
                self.isActive = data["isActive"] as? Bool ?? true
                self.isDeleted = data["isDeleted"] as? Bool ?? false
                self.vehicleId = data["vehicleId"] as? String ?? ""
                self.partId = data["partId"] as? String ?? ""
                self.inspectionId = data["inspectionId"] as? String ?? ""
                self.startTime = data["startTime"] as? String ?? ""
                self.isCompleted = data["isCompleted"] as? Bool ?? false
                self.completedBy = data["completedBy"] as? String ?? ""
                self.completeTime = data["completeTime"] as? String ?? ""
                self.problem = data["problem"] as? String ?? ""
                self.repair = data["repair"] as? String ?? ""
                self.name = data["name"] as? String ?? ""
                self.details = data["details"] as? String ?? ""
                self.category = data["category"] as? String ?? ""
                self.createdBy = data["createdBy"] as? String ?? ""
                self.updatedBy = data["updatedBy"] as? String ?? ""
                self.isStateLevel = data["isStateLevel"] as? Bool ?? false
                self.odometer = data["odometer"] as? String ?? ""
                self.dateIn = data["dateIn"] as? String ?? ""
                self.dateOut = data["dateOut"] as? String ?? ""
                self.mechanicOne = data["mechanicOne"] as? String ?? ""
                self.mechanicTwo = data["mechanicTwo"] as? String ?? ""
                self.totalParts = data["totalParts"] as? String ?? ""
                self.laborPerformed = data["laborPerformed"] as? String ?? ""
                self.totalCost = data["totalCost"] as? String ?? ""
                self.img = data["img"] as? String ?? ""
                
                // 🎨 Auto-map status → color
                switch self.status.lowercased() {
                    case "completed": self.statusColor = .green
                    case "in-progress": self.statusColor = .yellow
                    case "error": self.statusColor = .red
                    default: self.statusColor = .gray
                }
            }
        })
    }
    
    // MARK: - Stop observing
    func stopObserving() {
        dbRef?.removeAllObservers()
        dbRef = nil
    }
    
    deinit {
        stopObserving()
    }
}
