//
//  Untitled.swift
//  VSI
//
//  Created by Charles Romeo on 8/7/25.
//

import Foundation
import RealmSwift
import SwiftUI

class VehicleObject: ObservableObject {
    
    let vsiqueue: VsiQueue = VsiQueue()
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published var vehicleObjectId: String = ""
    @Published var vehicleId: String = ""
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Published var countyName: String = ""
    @Published var countyId: String = ""
    @Published var state: String = ""
    @Published var imgUrl: String = ""
    @Published var isActive: Bool = true
    @Published var outOfService: Bool = false
    @Published var outOfFleet: Bool = true

    @Published var capacity: String = ""
    @Published var vin: String = ""
    @Published var licensePlate: String = ""
    @Published var yearMade: String = ""
    @Published var makeBody: String = ""
    @Published var makeChassis: String = ""
    @Published var model: String = ""
    @Published var bodyType: String = ""
    @Published var breakType: String = ""
    @Published var purchaseDate: String = ""
    @Published var location: String = ""
    @Published var milage: String = ""
    @Published var vehicleType: String = "bus"
    @Published var isSpecialNeeds: Bool = false
    
    @Published var isDeleted: Bool = false

    // UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false

    // Dependency injection for easier testing
    private let realm: Realm

    init(vehicleUUID: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if vehicleUUID == "new" {
            self.isEditMode = true
        } else {
            self.isEditMode = false
            self.loadVehicle(uuid: vehicleUUID)
        }
    }

    func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isLoading = false
            completion?()
        }
    }

    func loadVehicle(uuid: String) {
        guard let vehicle = self.realm.findByField(Vehicle.self, value: uuid) else { return }
        onMain {
            self.vehicleObjectId = vehicle.id
            self.vehicleId = vehicle.vehicleId
            self.dateCreated = vehicle.dateCreated
            self.dateUpdated = vehicle.dateUpdated
            self.countyName = vehicle.countyName
            self.countyId = vehicle.countyId
            self.state = vehicle.state
            self.imgUrl = vehicle.imgUrl
            self.isActive = vehicle.isActive
            self.outOfService = vehicle.outOfService
            self.outOfFleet = vehicle.outOfFleet
            self.capacity = vehicle.capacity
            self.vin = vehicle.vin
            self.licensePlate = vehicle.licensePlate
            self.yearMade = vehicle.yearMade
            self.makeBody = vehicle.makeBody
            self.makeChassis = vehicle.makeChassis
            self.model = vehicle.model
            self.bodyType = vehicle.bodyType
            self.breakType = vehicle.breakType
            self.purchaseDate = vehicle.purchaseDate
            self.location = vehicle.location
            self.milage = vehicle.milage
            self.vehicleType = vehicle.vehicleType
            self.isSpecialNeeds = vehicle.isSpecialNeeds
            self.isDeleted = vehicle.isDeleted
        }
    }

    func saveVehicle(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let vehicle = Vehicle()
                vehicle.id = self.vehicleObjectId.isEmpty ? UUID().uuidString : self.vehicleObjectId
                vehicle.vehicleId = self.vehicleId
                vehicle.dateCreated = self.dateCreated
                vehicle.dateUpdated = DateTimeTools.currentTimestamp()
                vehicle.imgUrl = self.imgUrl
                vehicle.isActive = self.isActive
                vehicle.outOfService = self.outOfService
                vehicle.outOfFleet = self.outOfFleet
                vehicle.capacity = self.capacity
                vehicle.vin = self.vin
                vehicle.licensePlate = self.licensePlate
                vehicle.yearMade = self.yearMade
                vehicle.makeBody = self.makeBody
                vehicle.makeChassis = self.makeChassis
                vehicle.model = self.model
                vehicle.bodyType = self.bodyType
                vehicle.breakType = self.breakType
                vehicle.purchaseDate = self.purchaseDate
                vehicle.location = self.location
                vehicle.milage = self.milage
                vehicle.vehicleType = self.vehicleType
                vehicle.isSpecialNeeds = self.isSpecialNeeds
                vehicle.countyId = self.currentCountyId
                vehicle.countyName = self.currentCountyName
                vehicle.state = self.currentState
                vehicle.isDeleted = self.isDeleted

                r.create(Vehicle.self, value: vehicle, update: .all)
                self.vsiqueue.safeSaveVehicle(vehicle: vehicle)

            }
            dismiss()
        }
    }

}
