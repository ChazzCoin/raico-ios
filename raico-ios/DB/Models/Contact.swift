//
//  Contact.swift
//  VSI
//
//  Created by Charles Romeo on 9/14/25.
//

import RealmSwift
import Foundation

class Contact: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()

    // --- Base Info ---
    @Persisted var name: String = ""           // Company name OR person name
    @Persisted var contactName: String = ""    // Main person at a vendor, or "self" for a driver
    @Persisted var phone: String = ""
    @Persisted var email: String = ""
    @Persisted var website: String = ""
    @Persisted var address: String = ""        // Street, city, state, zip
    @Persisted var notes: String = ""
    @Persisted var img: String = ""

    // --- Dynamic Role Info ---
    @Persisted var type: String = "generic"    // Primary type: vendor, driver, mechanic, etc.
    @Persisted var role: String = ""       // Secondary/multi roles (["vendor","driver"])
    
    // --- Driver-specific ---
    @Persisted var licenseNumber: String = ""
    @Persisted var licenseExpiry: String = ""
    @Persisted var certificationDate: String = ""
    @Persisted var physicalStatus: String = ""
    @Persisted var employeeId: String = ""
    
    // --- Vendor-specific ---
    @Persisted var taxId: String = ""
    @Persisted var paymentTerms: String = ""   // e.g. Net30
    @Persisted var preferredCurrency: String = "USD"

    // --- Status ---
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var status: String = ""
    @Persisted var isActive: Bool = true
    @Persisted var isDeleted: Bool = false

    // --- Indexing ---
    override class func indexedProperties() -> [String] {
        return ["name", "phone", "email", "type"]
    }
}

class ContactReference: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    // The contact this reference belongs to
    @Persisted var contactId: String = ""
    // What type of object this reference points to (vehicle, part, etc.)
    @Persisted var targetType: String = ""   // e.g. "vehicle", "part"
    // The actual object ID in its collection
    @Persisted var targetId: String = ""
    // Optional: any metadata you want to store (labels, roles, tags, etc.)
    @Persisted var label: String = ""
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var isDeleted: Bool = false
    @Persisted var status: String = ""
    @Persisted var isActive: Bool = true
    
}
