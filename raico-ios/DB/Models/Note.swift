//
//  Note.swift
//  VSI
//
//  Created by Charles Romeo on 8/5/25.
//

import RealmSwift
import Foundation

class Note: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var parentId: String = ""        // ID of parent object (e.g., PartItem, Vendor, WorkOrder)
    @Persisted var parentType: String = ""      // Optional: e.g., "PartItem", "Vendor", etc. (handy for clarity, querying, migration)
    @Persisted var userId: String = ""
    @Persisted var title: String = ""
    @Persisted var body: String = ""            // Note content
    @Persisted var createdBy: String = ""       // User who created note
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var isActive: Bool = true
    @Persisted var isDeleted: Bool = true
    @Persisted var status: String = ""
    @Persisted var auth: String = ""
    @Persisted var img: String = ""

    
    override class func indexedProperties() -> [String] {
        return ["parentId", "parentType"]
    }
}
