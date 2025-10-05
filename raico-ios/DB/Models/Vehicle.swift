//
//  Bus.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//

import Foundation
import RealmSwift

// TODO: Archive functionality

class Vehicle: Object, ObjectKeyIdentifiable {
    
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var state: String = ""
    @Persisted var imgUrl: String = ""
    
    @Persisted var isDeleted: Bool = false
    @Persisted var isActive: Bool = true
    @Persisted var outOfService: Bool = false
    @Persisted var outOfFleet: Bool = true

    // From Shelby County
    @Persisted var vehicleId: String = ""
    @Persisted var capacity: String = ""
    @Persisted var vin: String = ""
    @Persisted var licensePlate: String = ""
    @Persisted var yearMade: String = ""
    @Persisted var makeBody: String = ""
    @Persisted var makeChassis: String = ""
    @Persisted var model: String = ""
    @Persisted var bodyType: String = ""
    @Persisted var breakType: String = ""
    @Persisted var purchaseDate: String = ""
    @Persisted var location: String = ""
    @Persisted var milage: String = ""
    @Persisted var vehicleType: String = "bus"
    @Persisted var isSpecialNeeds: Bool = false
}
