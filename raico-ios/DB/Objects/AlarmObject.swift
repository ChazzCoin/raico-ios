//
//  AlarmObject.swift
//  VSI
//
//  Created by Charles Romeo on 9/18/25.
//

import Foundation
import RealmSwift
import SwiftUI

class AlarmObject: ObservableObject {
    
    // MARK: - App Context
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    // MARK: - Persisted Fields (Published for UI)
    @Published var alarmId: String = ""
    @Published var dateCreated: String = DateTimeTools.currentTimestamp()
    @Published var dateUpdated: String = DateTimeTools.currentTimestamp()
    
    // Dynamic role info
    @Published var type: String = AlarmType.date.rawValue
    @Published var targetId: String = ""
    @Published var targetLimit: Int = 0
    @Published var targetDate: String = ""
    @Published var role: String = ""
    
    // Base
    @Published var createdBy: String = ""
    @Published var updatedBy: String = ""
    @Published var name: String = ""
    @Published var notes: String = ""
    @Published var status: String = ""
    @Published var isActive: Bool = true
    @Published var isDeleted: Bool = false
    
    // District / County
    @Published var state: String = ""
    @Published var countyName: String = ""
    @Published var countyId: String = ""
    
    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false
    
    // MARK: - Dependencies
    private let realm: Realm
    
    // MARK: - Init
    init(alarmUUID: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if alarmUUID == "new" {
            self.isEditMode = true
        } else {
            self.isEditMode = false
            self.loadAlarm(uuid: alarmUUID)
        }
    }
    
    // MARK: - Loading
    func loadAlarm(uuid: String) {
        guard let alarm = self.realm.findByField(Alarm.self, value: uuid) else { return }
        onMain {
            self.alarmId = alarm.id
            self.dateCreated = alarm.dateCreated
            self.dateUpdated = alarm.dateUpdated
            self.type = alarm.type
            self.targetId = alarm.targetId
            self.targetLimit = alarm.targetLimit
            self.targetDate = alarm.targetDate
            self.role = alarm.role
            self.createdBy = alarm.createdBy
            self.updatedBy = alarm.updatedBy
            self.name = alarm.name
            self.notes = alarm.notes
            self.status = alarm.status
            self.isActive = alarm.isActive
            self.isDeleted = alarm.isDeleted
            self.state = alarm.state
            self.countyName = alarm.countyName
            self.countyId = alarm.countyId
        }
    }
    
    // MARK: - Save
    func saveAlarm(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let alarm = Alarm()
                alarm.id = self.alarmId.isEmpty ? UUID().uuidString : self.alarmId
                alarm.dateCreated = self.dateCreated
                alarm.dateUpdated = DateTimeTools.currentTimestamp()
                alarm.type = self.type
                alarm.targetId = self.targetId
                alarm.targetLimit = self.targetLimit
                alarm.targetDate = self.targetDate
                alarm.role = self.role
                alarm.createdBy = self.createdBy
                alarm.updatedBy = self.updatedBy
                alarm.name = self.name
                alarm.notes = self.notes
                alarm.status = self.status
                alarm.isActive = self.isActive
                alarm.isDeleted = self.isDeleted
                alarm.state = self.currentState
                alarm.countyId = self.currentCountyId
                alarm.countyName = self.currentCountyName
                
                r.create(Alarm.self, value: alarm, update: .all)
                onMain {
                    self.saveAlarmToFirebase(alarm: alarm)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Helpers
    func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isLoading = false
            completion?()
        }
    }
    
    private func saveAlarmToFirebase(alarm: Alarm) {
        firebaseDatabase { db in
//            db.saveAlarm(obj: alarm) // Assuming you have a similar Firebase hook as Vehicle
        }
    }
}
