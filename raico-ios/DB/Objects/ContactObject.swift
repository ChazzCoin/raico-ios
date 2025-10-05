//
//  ContactObject.swift
//  VSI
//
//  Created by Charles Romeo on 9/14/25.
//

import Foundation
import RealmSwift
import SwiftUI

extension ContactObject {
    func references(for type: String) -> [ContactReference] {
        let realm = try! Realm()
        return Array(realm.objects(ContactReference.self)
            .filter("contactId == %@ AND targetType == %@", self.id, type))
    }
    
    func addReference(_ ref: ContactReference) {
        let realm = try! Realm()
        try! realm.write {
            realm.add(ref, update: .all)
        }
        objectWillChange.send() // Refresh SwiftUI
    }
}

enum ContactType: String, CaseIterable {
    case individual = "Individual"
    case employee = "Employee"
    case driver = "Driver"
    case vendor = "Vendor"
    
}


class ContactObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    let vsiqueue: VsiQueue = VsiQueue()
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published var id: String = UUID().uuidString
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()

    // --- Base Info ---
    @Published var name: String = ""
    @Published var contactName: String = ""
    @Published var phone: String = ""
    @Published var email: String = ""
    @Published var website: String = ""
    @Published var address: String = ""
    @Published var notes: String = ""
    @Published var img: String = ""

    // --- Dynamic Role Info ---
    @Published var type: String = ContactType.individual.rawValue
    @Published var role: String = ""

    // --- Driver-specific ---
    @Published var licenseNumber: String = ""
    @Published var licenseExpiry: String = ""
    @Published var certificationDate: String = ""
    @Published var physicalStatus: String = ""
    @Published var employeeId: String = ""

    // --- Vendor-specific ---
    @Published var taxId: String = ""
    @Published var paymentTerms: String = ""
    @Published var preferredCurrency: String = "USD"

    // --- Status ---
    @Published var status: String = ""
    @Published var isActive: Bool = true
    @Published var isDeleted: Bool = false

    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false

    // MARK: - Dependencies
    private let realm: Realm

    // MARK: - Init
    init(contactId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if contactId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
            self.dateUpdated = DateTimeTools.currentTimestamp()
        } else {
            self.isEditMode = false
            self.loadContact(id: contactId)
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

    func loadContact(id: String) {
        guard let contact = self.realm.findByField(Contact.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = contact.id
            self.dateCreated = contact.dateCreated
            self.dateUpdated = contact.dateUpdated
            self.name = contact.name
            self.contactName = contact.contactName
            self.phone = contact.phone
            self.email = contact.email
            self.website = contact.website
            self.address = contact.address
            self.notes = contact.notes
            self.img = contact.img
            self.type = contact.type
            self.role = contact.role
            self.licenseNumber = contact.licenseNumber
            self.licenseExpiry = contact.licenseExpiry
            self.certificationDate = contact.certificationDate
            self.physicalStatus = contact.physicalStatus
            self.employeeId = contact.employeeId
            self.taxId = contact.taxId
            self.paymentTerms = contact.paymentTerms
            self.preferredCurrency = contact.preferredCurrency
            self.status = contact.status
            self.isActive = contact.isActive
            self.isDeleted = contact.isDeleted
        }
    }

    func saveContact(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let contact = Contact()
                contact.id = self.id.isEmpty ? UUID().uuidString : self.id
                contact.dateCreated = self.dateCreated
                contact.dateUpdated = DateTimeTools.currentTimestamp()
                contact.name = self.name
                contact.contactName = self.contactName
                contact.phone = self.phone
                contact.email = self.email
                contact.website = self.website
                contact.address = self.address
                contact.notes = self.notes
                contact.img = self.img
                contact.type = self.type
                contact.role = self.role
                contact.licenseNumber = self.licenseNumber
                contact.licenseExpiry = self.licenseExpiry
                contact.certificationDate = self.certificationDate
                contact.physicalStatus = self.physicalStatus
                contact.employeeId = self.employeeId
                contact.taxId = self.taxId
                contact.paymentTerms = self.paymentTerms
                contact.preferredCurrency = self.preferredCurrency
                contact.status = self.status
                contact.isActive = self.isActive
                contact.isDeleted = self.isDeleted
                contact.countyId = self.currentCountyId
                contact.countyName = self.currentCountyName
                contact.state = self.currentState

                r.create(Contact.self, value: contact, update: .all)
                self.vsiqueue.syncContact(contact: contact)
            }
            dismiss()
        }
    }

    // MARK: - Firebase Stub
    private func saveContactToFirebase(contact: Contact) {
        firebaseDatabase { db in
            db.saveContact(obj: contact)
        }
    }
}
