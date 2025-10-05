//
//  Untitled.swift
//  VSI
//
//  Created by Charles Romeo on 8/6/25.
//

import SwiftUI
import RealmSwift
import Combine

class MechanicObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published var id: String = UUID().uuidString
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Published var userId: String = "null"
    @Published var mechanicId: String = "null"
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var phoneNumber: String = ""
    @Published var auth: String = ""
    @Published var state: String = ""
    @Published var countyId: String = ""
    @Published var countyName: String = ""
    @Published var specialty: String = ""
    @Published var yearsOfExperience: Int = 0
    @Published var img: String = ""
    
    // MARK: - Computed Properties
    var fullName: String {
        "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
    }
    
    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false
    
    // MARK: - Dependencies
    private let realm: Realm

    // MARK: - Init
    init(mechanicId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if mechanicId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
            self.dateUpdated = DateTimeTools.currentTimestamp()
        } else {
            self.isEditMode = false
            self.loadMechanic(id: mechanicId)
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
    
    func loadMechanic(id: String) {
        guard let mechanic = self.realm.findByField(Mechanic.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = mechanic.id
            self.dateCreated = mechanic.dateCreated
            self.dateUpdated = mechanic.dateUpdated
            self.userId = mechanic.userId
            self.mechanicId = mechanic.mechanicId
            self.firstName = mechanic.firstName
            self.lastName = mechanic.lastName
            self.phoneNumber = mechanic.phoneNumber
            self.auth = mechanic.auth
            self.state = mechanic.state
            self.countyId = mechanic.countyId
            self.countyName = mechanic.countyName
            self.specialty = mechanic.specialty
            self.yearsOfExperience = mechanic.yearsOfExperience
            self.img = mechanic.img
        }
    }
    
    func saveMechanic(
        dismiss: @escaping () -> Void
    ) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let mechanic = Mechanic()
                mechanic.id = self.id.isEmpty ? UUID().uuidString : self.id
                mechanic.dateCreated = self.dateCreated
                mechanic.dateUpdated = DateTimeTools.currentTimestamp()
                mechanic.userId = self.userId
                mechanic.mechanicId = self.mechanicId
                mechanic.firstName = self.firstName
                mechanic.lastName = self.lastName
                mechanic.phoneNumber = self.phoneNumber
                mechanic.auth = self.auth
                mechanic.state = self.state
                mechanic.countyId = self.countyId
                mechanic.countyName = self.countyName
                mechanic.specialty = self.specialty
                mechanic.yearsOfExperience = self.yearsOfExperience
                mechanic.img = self.img
                r.create(Mechanic.self, value: mechanic, update: .all)
                onMain {
                    self.saveMechanicToFirebase(mechanic: mechanic)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Firebase Stub
    private func saveMechanicToFirebase(mechanic: Mechanic) {
        firebaseDatabase { db in
            db.saveMechanic(obj: mechanic)
        }
    }
}
