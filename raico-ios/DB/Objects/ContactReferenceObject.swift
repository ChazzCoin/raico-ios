//
//  ContactReferenceObject.swift
//  VSI
//
//  Created by Charles Romeo on 9/16/25.
//

import SwiftUI
import RealmSwift

class ContactReferenceObject: ObservableObject {
    // MARK: - App Context
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    // MARK: - Published Properties (match Realm model)
    @Published var id: String = UUID().uuidString
    @Published var contactId: String = ""
    @Published var targetType: String = ""   // e.g. "vehicle", "part"
    @Published var targetId: String = ""
    @Published var label: String = ""
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var state: String = ""
    @Published var countyName: String = ""
    @Published var countyId: String = ""
    
    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    
    // MARK: - Dependencies
    private let realm: Realm
    
    // MARK: - Init
    init(referenceId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if referenceId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
            self.state = currentState
            self.countyId = currentCountyId
            self.countyName = currentCountyName
        } else {
            self.isEditMode = false
            self.loadReference(id: referenceId)
        }
    }
    
    // MARK: - Loading
    func loadReference(id: String) {
        guard let reference = realm.findByField(ContactReference.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = reference.id
            self.contactId = reference.contactId
            self.targetType = reference.targetType
            self.targetId = reference.targetId
            self.label = reference.label
            self.dateCreated = reference.dateCreated
            self.state = reference.state
            self.countyName = reference.countyName
            self.countyId = reference.countyId
        }
    }
    
    // MARK: - Save
    func saveReference(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let reference = ContactReference()
                reference.id = self.id.isEmpty ? UUID().uuidString : self.id
                reference.contactId = self.contactId
                reference.targetType = self.targetType
                reference.targetId = self.targetId
                reference.label = self.label
                reference.dateCreated = self.dateCreated
                reference.state = self.currentState
                reference.countyId = self.currentCountyId
                reference.countyName = self.currentCountyName
                
                r.create(ContactReference.self, value: reference, update: .all)
                
                onMain {
                    self.saveReferenceToFirebase(reference: reference)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Loading UI Helper
    private func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isLoading = false
            completion?()
        }
    }
    
    // MARK: - Firebase Stub
    private func saveReferenceToFirebase(reference: ContactReference) {
        firebaseDatabase { db in
//            db.saveContactReference(obj: reference)
        }
    }
}
