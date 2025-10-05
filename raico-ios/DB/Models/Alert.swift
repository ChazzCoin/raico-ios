//
//  Contact.swift
//  VSI
//
//  Created by Charles Romeo on 9/14/25.
//

import RealmSwift
import Foundation

enum AlarmType: String, CaseIterable {
    case date = "date"
    case quantity = "quantity"
    case cost = "cost"
}

class Alarm: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()

    // --- Dynamic Role Info ---
    @Persisted var type: String = AlarmType.date.rawValue
    @Persisted var targetId: String = ""
    @Persisted var targetLimit: Int = 0
    @Persisted var targetDate: String = ""
    @Persisted var role: String = ""
    
    // --- Base ---
    @Persisted var createdBy: String = ""
    @Persisted var updatedBy: String = ""
    @Persisted var name: String = ""
    @Persisted var notes: String = ""
    @Persisted var status: String = ""
    @Persisted var isActive: Bool = true
    @Persisted var isDeleted: Bool = false
    // District/County
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""

    // --- Indexing ---
    override class func indexedProperties() -> [String] {
        return ["type", "targetId", "targetLimit", "targetDate"]
    }
}

