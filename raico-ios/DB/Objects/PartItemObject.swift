//
//  PartObservable.swift
//  VSI
//
//  Created by Charles Romeo on 7/28/25.
//

import SwiftUI
import RealmSwift
import Combine

class PartItemObject: ObservableObject {
    
    let vsiqueue: VsiQueue = VsiQueue()
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published var partItemId: String = ""
    @Published var partSku: String = ""
    @Published var partName: String = ""
    @Published var location: String = ""
    @Published var storageType: String = StorageType.warehouse.rawValue
    @Published var place: String = ""
    @Published var manufacturer: String = ""
    @Published var vendor: String = ""
    @Published var aisle: String = ""
    @Published var shelf: String = ""
    @Published var row: String = ""
    @Published var letter: String = ""
    @Published var quantity: Int = 0
    @Published var details: String = ""
    @Published var isStateLevel: Bool = false
    @Published var state: String = ""
    @Published var countyName: String = ""
    @Published var countyId: String = ""
    @Published var createdBy: String = ""
    @Published var updatedBy: String = ""
    @Published var price: String = ""
    @Published var amount: String = ""
    @Published var tag: String = ""
    @Published var img: String = ""
    
    @Published var isActive: Bool = false
    @Published var isDeleted: Bool = false
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false

    @Published var filteredSkus: [String] = []
    
    // Dependency injection for easier testing
    private let realm: Realm
    
    init(partUUID: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if partUUID == "new" {
            self.isEditMode = true
        } else {
            self.isEditMode = false
            self.loadPartItem(uuid: partUUID)
        }
//        self.filteredSkus = loadSkus()
    }
    
    func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.isLoading = false
            completion?()
        }
    }
    
    func loadSkus() -> [String] {
        let allPartItems = self.realm.objects(PartItem.self)
        var skus: [String] = []
        for item in allPartItems {
            let sku = item.partSku
            if !skus.contains(sku) {
                skus.append(sku)
            }
        }
        return skus
    }
    
    func loadPartItem(uuid: String) {
        guard let part = self.realm.findByField(PartItem.self, value: uuid) else {
            self.partSku = uuid
            self.isEditMode = true
            return
        }
        DispatchQueue.main.async {
            self.partItemId = part.id
            self.partSku = part.partSku
            self.partName = part.partName
            self.location = part.location
            self.details = part.details
            self.place = part.place
            self.manufacturer = part.manufacturer
            self.vendor = part.vendor
            self.price = part.price
            self.amount = part.amount
            self.aisle = part.aisle
            self.shelf = part.shelf
            self.row = part.row
            self.letter = part.letter
            self.quantity = part.quantity
            self.createdBy = part.createdBy
            self.updatedBy = part.updatedBy
            self.isStateLevel = part.isStateLevel
            self.state = part.state
            self.countyName = part.countyName
            self.countyId = part.countyId
            self.tag = part.tag
            self.isDeleted = part.isDeleted
            self.isActive = part.isActive
            self.img = part.img
        }
    }
    
    func savePartItem(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let partItem = PartItem()
                partItem.id = self.partItemId.isEmpty ? UUID().uuidString : self.partItemId
                partItem.partSku = self.partSku
                partItem.partName = self.partName
                partItem.location = self.location
                partItem.storageType = self.storageType
                partItem.place = self.place
                partItem.aisle = self.aisle
                partItem.shelf = self.shelf
                partItem.row = self.row
                partItem.letter = self.letter
                partItem.manufacturer = self.manufacturer
                partItem.vendor = self.vendor
                partItem.quantity = self.quantity
                partItem.details = self.details
                partItem.isStateLevel = self.isStateLevel
                partItem.updatedBy = self.updatedBy
                partItem.createdBy = self.createdBy
                partItem.amount = self.amount
                partItem.price = self.price
                partItem.tag = self.tag
                partItem.countyId = self.currentCountyId
                partItem.countyName = self.currentCountyName
                partItem.state = self.currentState
                partItem.isActive = self.isActive
                partItem.isDeleted = self.isDeleted
                partItem.img = self.img
                
                r.create(PartItem.self, value: partItem, update: .all)
                self.vsiqueue.syncPart(part: partItem)
                
            }
            dismiss()
        }
    }
    
    /// Exports a list of displayed items into a CSV file and returns the file URL
    func exportToCSV(items: [PartItemObject]) -> URL? {
        // 1. Define the headers (you can choose which fields to export)
        let headers = [
            "SKU", "Name", "Location", "Manufacturer",
            "Vendor", "Quantity", "Price", "Amount", "Tag"
        ]
        
        var csvString = headers.joined(separator: ",") + "\n"
        
        // 2. Append each row
        for item in items {
            let row = [
                item.partSku,
                item.partName,
                item.location,
                item.manufacturer,
                item.vendor,
                "\(item.quantity)",
                item.price,
                item.amount,
                item.tag
            ]
            .map { "\"\($0)\"" } // wrap in quotes for safety
            .joined(separator: ",")
            
            csvString.append(row + "\n")
        }
        
        // 3. Write to a temp file
        do {
            let fileName = "parts-\(UUID().uuidString.prefix(6)).csv"
            let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("❌ CSV writing error:", error)
            return nil
        }
    }
}
