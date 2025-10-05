//
//  Bus.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//

import Foundation
import RealmSwift


// Enum for location granularity
enum StorageType: String, PersistableEnum, CaseIterable {
    case warehouse, shelf, bin, other
}
extension StorageType {
    static var toList: [String] {
        Self.allCases.map { $0.rawValue }
    }
}

extension Realm {
    
    func getAllPartItemsDictionary() -> [String: String] {
        var partItemsDictionary: [String: String] = [:]
        let partItems = self.objects(PartType.self)
        for part in partItems {
            partItemsDictionary[part.name] = part.sku
        }
        return partItemsDictionary
    }

}


class PartType: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var sku: String = ""
    @Persisted var name: String = ""
    @Persisted var details: String = "" // Optional detailed description of the part
    @Persisted var category: String = "" // Category for organizational grouping
    @Persisted var createdBy: String = "" // User who created the record
    @Persisted var updatedBy: String = "" // User who last updated the record
    @Persisted var isStateLevel: Bool = false
    @Persisted var isActive: Bool = true
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    
    // Index important fields
    override class func indexedProperties() -> [String] {
        return ["sku", "name", "category"]
    }
    
    // Utility method to update audit fields
    func updateMetadata(by user: String) {
        self.dateUpdated = DateTimeTools.currentTimestamp()
        self.updatedBy = user
    }
}
class WorkOrderPart: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var workOrderId: String // Reference back to the parent WorkOrder
    @Persisted var partId: String

    @Persisted var notes: String?
    @Persisted var status: String?
    
    @Persisted var partName: String = "" // Name reference to PartType
    @Persisted var location: String = "" // Physical location or warehouse
    @Persisted var manufacturer: String = ""
    @Persisted var vendor: String = ""
    
    @Persisted var quantity: Int = 0 // Stock quantity
    @Persisted var price: String = ""
    @Persisted var amount: String = ""
    @Persisted var isActive: Bool = true
    @Persisted var isDeleted: Bool = false

}

class PartItem: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var partSku: String = "" // SKU reference to PartType
    @Persisted var partNo: String = ""
    @Persisted var partName: String = "" // Name reference to PartType
    @Persisted var location: String = "" // Physical location or warehouse
    @Persisted var manufacturer: String = ""
    @Persisted var vendor: String = ""
    @Persisted var img: String = ""
    
    @Persisted var storageType: String = StorageType.warehouse.rawValue // Enum for granular storage type
    @Persisted var place: String = "" // custom to whatever the user wants...
    @Persisted var aisle: String = "" // Aisle in the warehouse
    @Persisted var shelf: String = "" // Shelf number
    @Persisted var row: String = "" // Row number
    @Persisted var letter: String = "" // Bin or specific identifier
    @Persisted var quantity: Int = 0 // Stock quantity
    @Persisted var price: String = ""
    @Persisted var amount: String = ""
    
    @Persisted var createdBy: String = "" // User who created the record
    @Persisted var updatedBy: String = "" // User who last updated the record
    @Persisted var details: String = "" // Optional detailed description of the part
    @Persisted var tag: String = "" // Optional detailed description of the part
    
    @Persisted var isStateLevel: Bool = false
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var isActive: Bool = true
    @Persisted var isDeleted: Bool = false
    
    // Index searchable fields
    override class func indexedProperties() -> [String] {
        return ["partSku", "location", "aisle"]
    }
    

}
