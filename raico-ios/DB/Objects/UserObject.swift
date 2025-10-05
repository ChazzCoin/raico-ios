//
//  Untitled.swift
//  VSI
//
//  Created by Charles Romeo on 8/6/25.
//

import SwiftUI
import RealmSwift
import Combine

class UserObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published var id: String = UUID().uuidString
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var auth: String = ""
    @Published var state: String = ""
    @Published var countyId: String = ""
    @Published var countyName: String = ""
    @Published var role: String = ""
    @Published var img: String = ""
    
    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false
    
    // MARK: - Dependencies
    private let realm: Realm

    // MARK: - Init
    init(userId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if userId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
            self.dateUpdated = DateTimeTools.currentTimestamp()
        } else {
            self.isEditMode = false
            self.loadUser(id: userId)
        }
    }
    
    // MARK: - Loading & Saving Logic
    func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isLoading = false
            completion?()
        }
    }
    
    func loadUser(id: String) {
        guard let user = self.realm.findByField(User.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = user.id
            self.dateCreated = user.dateCreated
            self.dateUpdated = user.dateUpdated
            self.name = user.name
            self.email = user.email
            self.auth = user.auth
            self.state = user.state
            self.countyId = user.countyId
            self.countyName = user.countyName
            self.role = user.role
            self.img = user.img
        }
    }
    
    func saveUser(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let user = User()
                user.id = self.id.isEmpty ? UUID().uuidString : self.id
                user.dateCreated = self.dateCreated
                user.dateUpdated = DateTimeTools.currentTimestamp()
                user.name = self.name
                user.email = self.email
                user.auth = self.auth
                user.state = self.state
                user.countyId = self.countyId
                user.countyName = self.countyName
                user.role = self.role
                user.img = self.img
                r.create(User.self, value: user, update: .all)
                onMain {
                    self.saveUserToFirebase(user: user)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Firebase Stub
    private func saveUserToFirebase(user: User) {
        firebaseDatabase { db in
            db.saveUser(obj: user)
        }
    }
}
