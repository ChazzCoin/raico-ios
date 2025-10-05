//
//  Untitled.swift
//  VSI
//
//  Created by Charles Romeo on 8/6/25.
//

import SwiftUI
import RealmSwift
import Combine

class NoteObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    @Published var id: String = UUID().uuidString
    @Published var parentId: String = ""
    @Published var parentType: String = ""
    @Published var userId: String = ""
    @Published var title: String = ""
    @Published var body: String = ""
    @Published var createdBy: String = ""
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Published var isActive: Bool = true
    @Published var isDeleted: Bool = true
    @Published var status: String = ""
    @Published var auth: String = ""

    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false
    
    // MARK: - Dependencies
    private let realm: Realm

    // MARK: - Init
    init(noteId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if noteId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
            self.dateCreated = DateTimeTools.currentTimestamp()
            self.dateUpdated = DateTimeTools.currentTimestamp()
        } else {
            self.isEditMode = false
            self.loadNote(id: noteId)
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
    
    func loadNote(id: String) {
        guard let note = self.realm.findByField(Note.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = note.id
            self.parentId = note.parentId
            self.parentType = note.parentType
            self.userId = note.userId
            self.title = note.title
            self.body = note.body
            self.createdBy = note.createdBy
            self.dateCreated = note.dateCreated
            self.dateUpdated = note.dateUpdated
            self.isActive = note.isActive
            self.isDeleted = note.isDeleted
            self.status = note.status
            self.auth = note.auth
        }
    }
    
    func saveNote(
        dismiss: @escaping () -> Void
    ) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let note = Note()
                note.id = self.id.isEmpty ? UUID().uuidString : self.id
                note.parentId = self.parentId
                note.parentType = self.parentType
                note.userId = self.userId
                note.title = self.title
                note.body = self.body
                note.createdBy = self.createdBy
                note.dateCreated = self.dateCreated
                note.dateUpdated = DateTimeTools.currentTimestamp()
                note.isActive = self.isActive
                note.isDeleted = self.isDeleted
                note.status = self.status
                note.auth = self.auth
                r.create(Note.self, value: note, update: .all)
                onMain {
                    self.saveNoteToFirebase(note: note)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Firebase Stub
    private func saveNoteToFirebase(note: Note) {
        firebaseDatabase { db in
//            db.saveNote(obj: note)
        }
    }
}
