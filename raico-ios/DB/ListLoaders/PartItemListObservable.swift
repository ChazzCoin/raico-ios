import Foundation
import RealmSwift
import Combine
import FirebaseDatabase
import SwiftUI

struct PartItemRowData: Identifiable {
    let id: String
    let partSku: String
    let place: String
    let quantity: Int
    let details: String
    let isActive: Bool
    let partName: String
}

class PartsItemObservable: VsiListLoader {
    
    typealias RowData = PartItemRowData
    @ObservedResults(PartItem.self) var items
    
    @Published var isExporting: Bool = false

    private var dbRef: DatabaseReference?
    @AppStorage("syncIsOn") public var syncIsOn: Bool = false
    @AppStorage("isConnected") public var isConnected: Bool = false
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published public var isLoading: Bool = false
    @Published public var count: Int = 0
    @Published public var displayedItems: [PartItemRowData] = []
    
    @Published public var isActiveOption: String = "1"
    @Published public var filterby: String = ""
    @Published public var searchText: String = ""
    
    @Published public var hasReloaded: Bool = true
    @Published public var numberSortAscend: Bool = true
    
    let pageSize: Int = 200
    @Published public var currentPage: Int = 1
    
    var columns: [TableColumn<PartItemRowData>] = [
        TableColumn(title: "Part #", filter: "partNo", minWidth: 90, alignment: .center) { row in
            AnyView(Text(row.partSku).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Name", filter: "partName", minWidth: 120, alignment: .center) { row in
            AnyView(Text(row.partName).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Location", filter: "location", minWidth: 90, alignment: .center) { row in
            AnyView(Text(row.place).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Quantity", filter: "quantity", minWidth: 40, alignment: .center) { row in
            AnyView(Text("\(row.quantity)").font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Status", filter: "isActive", minWidth: 70, alignment: .center) { row in
            let active = row.isActive
            return AnyView(
                Text(active ? "Active" : "Archived")
                    .fontWeight(.semibold)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(active ? Color.green : Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .frame(maxWidth: .infinity, alignment: .center)
            )
        }
    ]
    
    var columns_iPhone: [TableColumn<PartItemRowData>] = [
        TableColumn(title: "Part Name", filter: "partName", minWidth: 150, alignment: .center) { row in
            AnyView(Text(row.partName)
                .font(.system(size: 15))
                .foregroundColor(.primary)
            )
        },
        TableColumn(title: "Quantity", filter: "quantity", minWidth: 150, alignment: .center) { row in
            AnyView(Text("\(row.quantity)")
                .font(.system(size: 15))
                .foregroundColor(.primary)
            )
        }
    ]


    // Calculates the total number of pages (ceil)
    public var pageCount: Int {
        (self.items.count + pageSize - 1) / pageSize
    }

    // The items for the current page
    public var pagedItems: Array<PartItem> {
        let start = currentPage * pageSize
        let end = min(start + pageSize, items.count)
        return Array(items[start..<end])
    }
    
    public func getPagedItems(items: Results<PartItem>) -> [PartItem] {
        let start = currentPage * pageSize
        let end = min(start + pageSize, items.count)
        guard start < end else {
            return []
        }
        return Array(items[start..<end])
    }

    func reload() {
        self.displayedItems = []
        self.count = 0
        self.loadPage(page: 1)
    }
    
    func loadPage(page: Int = 1, all: Bool = true) {
        
        self.currentPage = page
        if self.currentPage < 1 { self.currentPage = self.pageCount }
        if self.currentPage > self.pageCount { self.currentPage = 1 }
        self.isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async {

            let realm = try! Realm()
            var tempItems = realm.objects(PartItem.self)
            
//            // 🔍 Apply search filter
//            if !self.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//                tempItems = tempItems.searchParts(searchText: self.searchText)
//            }

            // Sort
            if self.filterby.count > 0 {
                tempItems = tempItems.sorted(byKeyPath: self.filterby, ascending: self.numberSortAscend)
            }
            
            var tempResults: [PartItem] = []
            
            if all {
                tempResults = Array(tempItems)
            } else {
                tempResults = self.getPagedItems(items: tempItems)
            }
            
            
            var temp: [PartItemRowData] = []
            
            tempResults.prefix(self.pageSize).forEach {
                
                temp.append(
                    PartItemRowData(
                        id: $0.id,
                        partSku: $0.partSku,
                        place: $0.place,
                        quantity: $0.quantity,
                        details: $0.details,
                        isActive: $0.isActive,
                        partName: $0.partName
                    ))

            }
            
            onMain {
                print("Loaded Page: \(page)")
                self.displayedItems = temp
                self.count = temp.count
                self.isLoading = false
            }

        }
    }
    
    func loadAll() {
        self.isLoading = true

        DispatchQueue.global(qos: .userInitiated).async {
            let realm = try! Realm()
            var tempItems = realm.objects(PartItem.self)

            // 🔍 Apply search filter
//            if !self.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
//                tempItems = tempItems.searchParts(searchText: self.searchText)
//            }

            // Sort
            if self.filterby.count > 0 {
                tempItems = tempItems.sorted(byKeyPath: self.filterby, ascending: self.numberSortAscend)
            }

            // Grab ALL (no paging!)
            let allResults: [PartItem] = Array(tempItems)

            // Map to your row view models
            let allRows: [PartItemRowData] = allResults.map {
                PartItemRowData(
                    id: $0.id,
                    partSku: $0.partSku,
                    place: $0.place,
                    quantity: $0.quantity,
                    details: $0.details,
                    isActive: $0.isActive,
                    partName: $0.partName
                )
            }

            onMain {
                self.displayedItems = allRows
                self.count = allRows.count
                self.isLoading = false
            }
        }
    }
    func loadIds(ids: [String]) {
        self.isLoading = true

        DispatchQueue.global(qos: .userInitiated).async {
            let realm = try! Realm()
            var tempItems = realm.objects(PartItem.self)

            // Sort
            if self.filterby.count > 0 {
                tempItems = tempItems.sorted(byKeyPath: self.filterby, ascending: self.numberSortAscend)
            }

            // Grab ALL (no paging!)
            let allResults: [PartItem] = Array(tempItems)

            // Map to your row view models
            let allRows: [PartItemRowData] = allResults.map {
                PartItemRowData(
                    id: $0.id,
                    partSku: $0.partSku,
                    place: $0.place,
                    quantity: $0.quantity,
                    details: $0.details,
                    isActive: $0.isActive,
                    partName: $0.partName
                )
            }

            onMain {
                self.displayedItems = allRows
                self.count = allRows.count
                self.isLoading = false
            }
        }
    }
    // MARK: - Start observing a WorkOrder in Realtime Database
    func observeParts() {
        if !self.isConnected || !self.syncIsOn { return }
        self.stopObserving()
        
        let ref = Database.database().reference()
        self.dbRef = ref
            .child(DatabasePaths.county.rawValue)
            .child(self.currentState)
            .child(self.currentCountyId)
            .child(DatabasePaths.parts_inventory.rawValue)
        
        self.dbRef?.observeSingleEvent(of: .value) { snapshot, _ in
            var _ = snapshot.toMSBObjects(PartItem.self)
            onMain {
                self.reload()
            }
        }
        
        print("Observing Parts Inventory...")
        self.dbRef?.observe(.value, with: { [weak self] snapshot in
            guard let self = self else { return }
            if !self.syncIsOn { self.stopObserving(); return }
            guard let data = snapshot.value as? [String: Any] else {
                print("⚠️ WorkOrder not found in Realtime DB")
                return
            }
            snapshot.toMSBObjects(PartItem.self)
            onMain {
                self.reload()
            }
        })
        
    }
    
    // MARK: - Stop observing
    func stopObserving() {
        dbRef?.removeAllObservers()
        dbRef = nil
    }
    
    deinit {
        stopObserving()
    }
    
    func exportDisplayedItemsToCSV() -> URL? {
        isExporting = true
        defer { isExporting = false } // ensures flag resets even if error occurs
        
        guard !displayedItems.isEmpty else { return nil }
        
        let headers = ["ID", "PartSku", "Name", "Location", "Quantity", "Details", "Status"]
        var csvString = headers.joined(separator: ",") + "\n"
        
        for row in displayedItems {
            let rowArray: [String] = [
                row.id,
                row.partSku,
                row.partName,
                row.place,
                "\(row.quantity)",
                row.details,
                row.isActive ? "Active" : "Archived"
            ]
            let safeRow = rowArray.map { "\"\($0.replacingOccurrences(of: "\"", with: "\"\""))\"" }
            csvString.append(safeRow.joined(separator: ",") + "\n")
        }
        
        do {
            let fileName = "VSI-Parts-Inventory-\(DateTimeTools.currentTimestamp()).csv"
            let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
            try csvString.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("❌ CSV export error:", error)
            return nil
        }
    }

}

