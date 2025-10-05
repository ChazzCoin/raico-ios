//
//  CurrentSession.swift
//  VSI
//
//  Created by Charles Romeo on 7/20/25.
//

import Foundation
import SwiftUI

public enum VsiTab: String, CaseIterable {
    case fleet = "Fleet"
    case parts = "Parts"
    case home = "Home"
    case workOrders = "Work Orders"
    case inspections = "Inspection Management"
    case past = "Past Inspections"
    
    public var icon: String {
        switch self {
            case .fleet: return "truck.box.fill"
            case .parts: return "book.and.wrench.fill"
            case .home: return "house.fill"
            case .workOrders: return "tray.full.fill"
            case .inspections: return "exclamationmark.triangle.fill"
            case .past: return "clock.arrow.circlepath"
        }
    }
}

class CurrentSession : ObservableObject {
    
    @Published var routes = NavigationPath()
    @AppStorage(VsiCoreName.AppStorage.System.routing_in_progress.key) var routingInProgress: Bool = false
    @Published var selectedTab: VsiTabs = .home
    
    @AppStorage(vsi_storage.has_loaded_data.key) var hasLoadedData: Bool = false
    @AppStorage(vsi_storage.is_first_time.key) var isFirstTime: Bool = true
    @AppStorage(vsi_storage.is_master.key) var isMaster: Bool = false
    @AppStorage("isAdmin") var isAdmin: Bool = false
    @AppStorage("userId") var userId: String = ""
    @AppStorage("userName") var userName: String = ""
    @AppStorage("userEmail") var userEmail: String = ""
    @AppStorage("userRole") var userRole: String = ""
    @AppStorage("userCountyId") var userCountyId: String = ""
    @AppStorage("userCountyName") var userCountyName: String = ""
    @AppStorage("userState") var userState: String = ""
    @AppStorage("currentState") var currentState: String = ""
    @AppStorage("currentCountyId") var currentCountyId: String = ""
    @AppStorage("currentCountyName") var currentCountyName: String = ""
    @AppStorage("currentAuth") var currentAuth: String = ""
    
    @AppStorage("needsAuthCheck") var needsAuthCheck: Bool = false
    @AppStorage("syncIsOn") var syncIsOn: Bool = false
    
    @Published var isLoading: Bool = false
    
    @Published var user: User = User()
    
    let group = DispatchGroup()
    let realmInstance = newRealm()
    let bgRealmInstance = newRealm()
    
    func hardRefresh() {
        print("Doing Hard Refresh")
        if self.currentState.isEmpty || self.currentCountyId.isEmpty || self.userId.isEmpty {
            return
        }
        self.userName = ""
        self.userEmail = ""
        self.currentAuth = ""
        self.userCountyId = ""
        self.userCountyName = ""
        self.userState = ""
        DataPuller.getUser(userId: userId, onSafeResult: { user in
            print("CurrentSession - Loading User from Firebase: \(user)")
            onMain {
                self.userId = user.id
                self.userName = user.name
                self.userEmail = user.email
                self.currentAuth = user.auth
                if user.auth == "admin" {
                    self.isAdmin = true
                }
                else if user.auth == "master" {
                    self.isMaster = true
                }
                self.userCountyId = user.countyId
                self.userCountyName = user.countyName
                self.userState = user.state
                if self.currentCountyId != user.countyId {
                    self.currentCountyId = user.countyId
                    self.currentCountyName = user.countyName
                    self.currentState = user.state
                }
                self.userRole = user.role.lowercased()
            }
            delayThenMain(5.0, mainBlock: {
                self.softRefresh()
                self.isFirstTime = false
                self.hasLoadedData = true
            })

        })
        print("Reloading Finished!")
    }
    func refreshUserData() {
        print("Refreshing User Data")
        if self.currentState.isEmpty || self.currentCountyId.isEmpty || self.userId.isEmpty {
            return
        }
        self.userName = ""
        self.userEmail = ""
        self.currentAuth = ""
        self.userCountyId = ""
        self.userCountyName = ""
        self.userState = ""
        DataPuller.getUser(userId: userId, onSafeResult: { user in
            print("CurrentSession - Loading User from Firebase: \(user)")
            onMain {
                self.userId = user.id
                self.userName = user.name
                self.userEmail = user.email
                self.currentAuth = user.auth
                if user.auth == "admin" {
                    self.isAdmin = true
                }
                else if user.auth == "master" {
                    self.isMaster = true
                }
                self.userCountyId = user.countyId
                self.userCountyName = user.countyName
                self.userState = user.state
                if self.currentCountyId != user.countyId {
                    self.currentCountyId = user.countyId
                    self.currentCountyName = user.countyName
                    self.currentState = user.state
                }
                self.userRole = user.role.lowercased()
            }
        })
        print("Reloading Finished!")
    }
    func softRefresh() {
        print("Doing Soft Refresh")
        if self.currentState.isEmpty || self.currentCountyId.isEmpty { return }
        self.loadAdminData()
        self.loadStateData()
        self.loadCountyData()
    }
    
    func loadAdminData() {
        if self.currentState.isEmpty || self.currentCountyId.isEmpty { return }
        if self.currentAuth == "admin" {
            self.isAdmin = true
            self.isMaster = false
            DataPuller.getAllUsers()
        } else if self.currentAuth == "master" {
            self.isMaster = true
            self.isAdmin = false
            DataPuller.getAllUsers()
        }
    }
    
    func loadStateData() {
        if self.currentState.isEmpty || self.currentCountyId.isEmpty { return }
        if self.userRole == "state" {
            DataPuller.getStateMechanics(state: self.currentState)
            DataPuller.getAllCountyProfiles(stateId: self.currentState)
        }
    }
    
    func loadCountyData() {
        print("Loading County Data.")
        if self.currentState.isEmpty || self.currentCountyId.isEmpty { return }
        DataPuller.getCountyProfile(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyMechanics(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyBusInventory(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyBusInspections(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyBusInspectionNotes(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyPartsInventory(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyWorkOrders(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyContacts(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
        DataPuller.getCountyContactRefs(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
    }
    
    func loadCountyPartsInventory() {
        DataPuller.getCountyPartsInventory(state: self.currentState, countyId: self.currentCountyId, realm: realmInstance)
    }
    
    func showLoadingView() {
        self.isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) {
            // Your delayed code here
            self.isLoading = false
            print("Delay complete")
        }
    }
    
}
