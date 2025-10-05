//
//  Untitled.swift
//  VSI
//
//  Created by Charles Romeo on 8/6/25.
//

import SwiftUI
import RealmSwift
import Combine

class AuditLogObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    @Published var id: String = UUID().uuidString
    @Published var parentId: String = ""
    @Published var parentType: String = ""
    @Published var action: String = ""
    @Published var userId: String = ""
    @Published var username: String = ""
    @Published var details: String = ""
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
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
    init(auditLogId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if auditLogId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
        } else {
            self.isEditMode = false
            self.loadAuditLog(id: auditLogId)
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
    
    func loadAuditLog(id: String) {
        guard let log = self.realm.findByField(AuditLog.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = log.id
            self.parentId = log.parentId
            self.parentType = log.parentType
            self.action = log.action
            self.userId = log.userId
            self.username = log.username
            self.details = log.details
            self.dateCreated = log.dateCreated
            self.status = log.status
            self.isActive = log.isActive
            self.isDeleted = log.isDeleted
        }
    }
    
    func saveAuditLog(
        dismiss: @escaping () -> Void
    ) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let log = AuditLog()
                log.id = self.id.isEmpty ? UUID().uuidString : self.id
                log.parentId = self.parentId
                log.parentType = self.parentType
                log.action = self.action
                log.userId = self.userId
                log.username = self.username
                log.details = self.details
                log.dateCreated = self.dateCreated
                log.status = self.status
                log.isActive = self.isActive
                log.isDeleted = self.isDeleted
                r.create(AuditLog.self, value: log, update: .all)
                onMain {
                    self.saveAuditLogToFirebase(log: log)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Firebase Stub
    private func saveAuditLogToFirebase(log: AuditLog) {
        firebaseDatabase { db in
//            db.saveAuditLog(obj: log)
        }
    }
}
