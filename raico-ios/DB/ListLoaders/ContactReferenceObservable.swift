//
//  ContactReferenceObservable.swift
//  VSI
//
//  Created by Charles Romeo on 9/16/25.
//

import SwiftUI
import RealmSwift

/// Row view model for a ContactReference
struct ContactReferenceRowData: Identifiable {
    var id: String
    var contactId: String
    var targetType: String
    var targetId: String
    var label: String
    var dateCreated: String
    var state: String
    var countyName: String
    var countyId: String
}

/// Observable list loader for ContactReference
class ContactReferenceObservable: VsiListLoader {
    
    typealias RowData = ContactReferenceRowData
    
    var isActiveOption: String = ""
    
    @ObservedResults(ContactReference.self) var items
    
    @Published public var displayedItems: [ContactReferenceRowData] = []
    
    @Published public var vendorsOnly: [ContactReferenceRowData] = []
    @Published public var driversOnly: [ContactReferenceRowData] = []
    
    @Published public var isLoading: Bool = false
    @Published public var referenceCount: Int = 0
    
    // Filtering & sorting
    @Published public var searchText: String = ""
    @Published public var filterBy: String = ""
    @Published public var numberSortAscend: Bool = true
    
    // Paging
    let pageSize: Int = 100
    @Published public var currentPage: Int = 1
    
    // MARK: - Contact Table Columns (Default Compact Layout)
    var columns: [TableColumn<ContactReferenceRowData>] = [
        TableColumn(title: "Name", filter: "name", minWidth: 120, alignment: .center) { row in
            AnyView(Text(row.targetId)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .center))
        }
        
    ]

    // MARK: - Contact Table Columns (iPhone)
    var columns_iPhone: [TableColumn<ContactReferenceRowData>] = [
        TableColumn(title: "Name", filter: "name", minWidth: 160, alignment: .center) { row in
            AnyView(Text(row.contactId)
                .font(.system(size: 17, weight: .medium, design: .rounded)))
        }
    ]
    
    public var pageCount: Int {
        (items.count + pageSize - 1) / pageSize
    }
    
    private func getPagedItems(from items: Results<ContactReference>) -> [ContactReference] {
        let start = currentPage * pageSize
        let end = min(start + pageSize, items.count)
        guard start < end else { return [] }
        return Array(items[start..<end])
    }
    
    private func mapReferences(_ refs: [ContactReference]) -> [ContactReferenceRowData] {
        refs.map {
            ContactReferenceRowData(
                id: $0.id,
                contactId: $0.contactId,
                targetType: $0.targetType,
                targetId: $0.targetId,
                label: $0.label,
                dateCreated: $0.dateCreated,
                state: $0.state,
                countyName: $0.countyName,
                countyId: $0.countyId
            )
        }
    }
    
    // MARK: - API
    func reload() {
        displayedItems = []
        referenceCount = 0
        loadPage(page: 1)
    }
    
    func loadDrivers(vehicleUUID: String) {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let realm = try! Realm()
            var query = realm.objects(ContactReference.self)
            
            query = query.filter(
                "targetId == %@",
                vehicleUUID
            )
            
            let results: [ContactReference] = Array(query)
            let rows = self.mapReferences(results)
            
            onMain {
                self.displayedItems = rows
                self.referenceCount = rows.count
                self.isLoading = false
            }
        }
    }
    
    func loadPage(page: Int = 1, all: Bool = false) {
        currentPage = page
        if currentPage < 1 { currentPage = pageCount }
        if currentPage > pageCount { currentPage = 1 }
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let realm = try! Realm()
            var query = realm.objects(ContactReference.self)
            
            // Search
            if !self.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                query = query.filter(
                    "label CONTAINS[c] %@ OR targetType CONTAINS[c] %@ OR targetId CONTAINS[c] %@",
                    self.searchText, self.searchText, self.searchText
                )
            }
            
            // Sorting
            if !self.filterBy.isEmpty {
                query = query.sorted(byKeyPath: self.filterBy, ascending: self.numberSortAscend)
            }
            
            let results: [ContactReference] = all ? Array(query) : self.getPagedItems(from: query)
            let rows = self.mapReferences(results)
            
            onMain {
                self.displayedItems = rows
                self.referenceCount = rows.count
                self.isLoading = false
            }
        }
    }
    
    func loadAll() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async {
            let realm = try! Realm()
            var query = realm.objects(ContactReference.self)
            
            // Search
            if !self.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                query = query.filter(
                    "label CONTAINS[c] %@ OR targetType CONTAINS[c] %@ OR targetId CONTAINS[c] %@",
                    self.searchText, self.searchText, self.searchText
                )
            }
            
            // Sorting
            if !self.filterBy.isEmpty {
                query = query.sorted(byKeyPath: self.filterBy, ascending: self.numberSortAscend)
            }
            
            let allRefs: [ContactReference] = Array(query)
            let rows = self.mapReferences(allRefs)
            
            onMain {
                self.displayedItems = rows
                self.referenceCount = rows.count
                self.isLoading = false
            }
        }
    }
}
