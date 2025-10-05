//
//  AuditLog.swift
//  VSI
//
//  Created by Charles Romeo on 8/5/25.
//

import RealmSwift
import Foundation


class AuditLog: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var parentId: String = ""        // ID of affected object, if any
    @Persisted var parentType: String = ""      // Optional: e.g., "PartItem", "WorkOrder"
    @Persisted var action: String = ""          // e.g., "Created", "Updated", "Deleted", "CheckedIn", etc.
    @Persisted var userId: String = ""          // Who did it
    @Persisted var username: String = ""        // Who did it (username, optional for quick reference)
    @Persisted var details: String = ""         // Optional: JSON string or freeform text with details/field changes/etc.
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var status: String = ""
    @Persisted var isActive: Bool = true       // Soft delete or status
    @Persisted var isDeleted: Bool = false

    override class func indexedProperties() -> [String] {
        return ["parentId", "action", "userId", "parentType"]
    }
}
