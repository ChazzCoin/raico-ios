//
//  Bus.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//

import Foundation
import RealmSwift

class WorkOrder: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var status: String = ""
    
    @Persisted var isActive: Bool = true
    @Persisted var isDeleted: Bool = false
    @Persisted var vehicleId: String = ""
    @Persisted var partId: String = ""
    @Persisted var inspectionId: String = ""
    @Persisted var img: String = ""
    
    @Persisted var startTime: String = ""
    @Persisted var isCompleted: Bool = false
    @Persisted var completedBy: String = ""
    @Persisted var completeTime: String = ""
    @Persisted var problem: String = ""
    @Persisted var repair: String = ""
    
    @Persisted var name: String = ""
    @Persisted var details: String = "" // Optional detailed description of the part
    @Persisted var category: String = "" // Category for organizational grouping
    @Persisted var createdBy: String = "" // User who created the record
    @Persisted var updatedBy: String = "" // User who last updated the record
    @Persisted var isStateLevel: Bool = false
    
    @Persisted var odometer: String = ""
    @Persisted var dateIn: String = ""
    
    @Persisted var dateOut: String = ""
    @Persisted var mechanicOne: String = ""
    @Persisted var mechanicTwo: String = ""
    @Persisted var totalParts: String = ""
    @Persisted var totalCost: String = ""
    @Persisted var laborPerformed: String = ""
    
}

