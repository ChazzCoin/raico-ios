//
//  UsersListObservable.swift
//  VSI
//
//  Created by Charles Romeo on 9/22/25.
//

import Foundation
import RealmSwift
import Combine
import FirebaseDatabase
import SwiftUI

struct UserItemRowData: Identifiable {
    let id: String
    let name: String
    let email: String
    let role: String
    let state: String
    let countyName: String
    let isActive: Bool
}

class UsersObservable: VsiListLoader {
    
    typealias RowData = UserItemRowData
    @ObservedResults(User.self) var items
    
    private var dbRef: DatabaseReference?
    @AppStorage("isConnected") public var isConnected: Bool = false
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published public var isLoading: Bool = false
    @Published public var count: Int = 0
    @Published public var displayedItems: [UserItemRowData] = []
    
    @Published public var isActiveOption: String = "1"
    @Published public var filterby: String = ""
    @Published public var searchText: String = ""
    
    @Published public var hasReloaded: Bool = true
    @Published public var numberSortAscend: Bool = true
    
    let pageSize: Int = 200
    @Published public var currentPage: Int = 1
    
    // MARK: - Table Columns
    var columns: [TableColumn<UserItemRowData>] = [
        TableColumn(title: "Name", filter: "name", minWidth: 120, alignment: .center) { row in
            AnyView(Text(row.name).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Email", filter: "email", minWidth: 150, alignment: .center) { row in
            AnyView(Text(row.email).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Role", filter: "role", minWidth: 90, alignment: .center) { row in
            AnyView(Text(row.role).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "County", filter: "countyName", minWidth: 120, alignment: .center) { row in
            AnyView(Text(row.countyName).font(.subheadline).frame(maxWidth: .infinity, alignment: .center))
        },
        TableColumn(title: "Status", filter: "isActive", minWidth: 80, alignment: .center) { row in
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
    
    var columns_iPhone: [TableColumn<UserItemRowData>] = [
        TableColumn(title: "User", filter: "name", minWidth: 150, alignment: .leading) { row in
            AnyView(VStack(alignment: .leading) {
                Text(row.name).font(.system(size: 15)).foregroundColor(.primary)
                Text(row.email).font(.caption).foregroundColor(.secondary)
            })
        },
        TableColumn(title: "Role", filter: "role", minWidth: 100, alignment: .center) { row in
            AnyView(Text(row.role).font(.system(size: 15)).foregroundColor(.primary))
        }
    ]
    
    // MARK: - Paging Helpers
    public var pageCount: Int {
        (self.items.count + pageSize - 1) / pageSize
    }
    
    public func getPagedItems(items: Results<User>) -> [User] {
        let start = currentPage * pageSize
        let end = min(start + pageSize, items.count)
        guard start < end else { return [] }
        return Array(items[start..<end])
    }
    
    // MARK: - Core Loading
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
            var tempItems = realm.objects(User.self)
            
            // Search filter
            if !self.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                tempItems = tempItems.filter("name CONTAINS[c] %@ OR email CONTAINS[c] %@", self.searchText, self.searchText)
            }
            
            // Sorting
            if !self.filterby.isEmpty {
                tempItems = tempItems.sorted(byKeyPath: self.filterby, ascending: self.numberSortAscend)
            }
            
            let results: [User] = all ? Array(tempItems) : self.getPagedItems(items: tempItems)
            
            let mapped: [UserItemRowData] = results.map {
                UserItemRowData(
                    id: $0.id,
                    name: $0.name,
                    email: $0.email,
                    role: $0.role,
                    state: $0.state,
                    countyName: $0.countyName,
                    isActive: true
                )
            }
            
            onMain {
                self.displayedItems = mapped
                self.count = mapped.count
                self.isLoading = false
            }
        }
    }
    
    // MARK: - Firebase Sync
    func observeUsers() {
        if !self.isConnected { return }
        self.stopObserving()
        
        let ref = Database.database().reference()
        self.dbRef = ref
            .child(DatabasePaths.county.rawValue)
            .child(self.currentState)
            .child(self.currentCountyId)
            .child(DatabasePaths.users.rawValue)
        
        self.dbRef?.observeSingleEvent(of: .value) { snapshot, _ in
            _ = snapshot.toMSBObjects(User.self)
            onMain { self.reload() }
        }
        
        print("Observing Users...")
        self.dbRef?.observe(.value, with: { [weak self] snapshot in
            guard let self else { return }
            guard snapshot.value as? [String: Any] != nil else {
                print("⚠️ User data not found in Realtime DB")
                return
            }
            snapshot.toMSBObjects(User.self)
            onMain { self.reload() }
        })
    }
    
    func stopObserving() {
        dbRef?.removeAllObservers()
        dbRef = nil
    }
    
    deinit {
        stopObserving()
    }
}
