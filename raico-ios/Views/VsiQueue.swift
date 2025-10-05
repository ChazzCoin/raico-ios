//
//  FusedQueue.swift
//  VSI
//
//  Created by Charles Romeo on 5/15/24.
//

import Foundation
import RealmSwift
import FirebaseDatabase
import SwiftUI

class BusInspectionQueue: ObservableObject {
    
    private let realm = newRealm()
    private let queueKey = "BusInspectionFormQueue"
    @AppStorage("queueEval") public var queueEval: Bool = false
    @AppStorage("currentCountyId") var currentCountyId: String = ""
    @AppStorage("currentCountyName") var currentCountyName: String = ""
    @AppStorage("currentState") var currentState: String = ""
    
    func saveInspection(form: BusInspectionForm) {
        
        NetworkMonitor.checkInternetConnection { isConnected in
            
            if !isConnected {
                print("Queuing Inspection Form")
                self.addToQueue(form.id)
                return
            }
            print("Saving Inspection Form To Firebase.")
            firebaseDatabase { db in
                db.saveInspection(obj: form)
            }
            self.saveAllNotesToFirebase(id: form.id)
        }
        
    }
    
    func addToQueue(_ primaryKey: String) {
        var queue = getQueue()
        queue.append(primaryKey)
        UserDefaults.standard.set(queue, forKey: queueKey)
    }
    
    func getQueue() -> [String] { return UserDefaults.standard.stringArray(forKey: queueKey) ?? [] }
    func isQueueEmpty() -> Bool { return getQueue().isEmpty }
    func queueCount() -> Int { return getQueue().count }
    
    // Function to process the queue
    func processQueue() {
        
        NetworkMonitor.checkInternetConnection { isConnected in
            
            if !isConnected {
                print("No Internet. Aborting Inspection Queue.")
                return
            }
            
            var wasSuccessful = true
            let queue = self.getQueue()
            print("Processing Inspection Queue")
            for primaryKey in queue {
                if let form = self.realm.object(ofType: BusInspectionForm.self, forPrimaryKey: primaryKey) {
                    print("Processing form with ID: \(form.id)")
                    
                    if form.countyId.isEmpty {
                        self.realm.safeWrite { r in
                            form.countyId = self.currentCountyId
                        }
                    }
                    
                    if form.state.isEmpty {
                        self.realm.safeWrite { r in
                            form.state = self.currentState
                        }
                    }
                    
                    firebaseDatabase { db in
                        db.saveInspection(obj: form)
                    }
                    self.saveAllNotesToFirebase(id: form.id)
                } else {
                    wasSuccessful = false
                }
            }
            if wasSuccessful {
                self.clearQueue()
                onMain {
                    self.queueEval = true
                }
            }
        }
        
    }
    
    func saveAllNotesToFirebase(id: String) {
        print("Saving Notes to Firebase")
        if let notes = realm.findAllByField(BusInspectionNote.self, field: "inspectionFormId", value: id) {
            firebaseDatabase { db in
                for record in notes { db.saveInspectionNote(obj: record) }
            }
        }
    }
    
    func clearQueue() { UserDefaults.standard.removeObject(forKey: queueKey) }
}


enum QueueKeys: String, CaseIterable {
    case vehicle = "vehicles"
    case inspections = "inspections"
    case inspections_notes = "inspection_notes"
    case parts = "parts"
    case work_orders = "work_orders"
    case contacts = "contacts"
}

class VsiQueue: ObservableObject {
    
    private let realm = newRealm()
    @AppStorage("debugModeIsOn") public var debugModeIsOn: Bool = false
    @AppStorage("queueEval") public var queueEval: Bool = false
    @AppStorage("currentCountyId") var currentCountyId: String = ""
    @AppStorage("currentCountyName") var currentCountyName: String = ""
    @AppStorage("currentState") var currentState: String = ""
    @AppStorage("queueIsRunning") var isRunning: Bool = false
    @Published var forceQuitQueue: Bool = false

    func getQueue(_ key: QueueKeys) -> [String] { return UserDefaults.standard.stringArray(forKey: key.rawValue) ?? [] }
    func isQueueEmpty(_ key: QueueKeys) -> Bool { return getQueue(key).isEmpty }
    func queueCount(_ key: QueueKeys) -> Int { return getQueue(key).count }
    func addToQueue(_ primaryKey: String, _ key: QueueKeys) {
        var queue = getQueue(key)
        queue.append(primaryKey)
        UserDefaults.standard.set(queue, forKey: key.rawValue)
    }
    func getQueuedCount() -> Int {
        var count = 0
        count += self.getQueue(.inspections).count
        count += self.getQueue(.inspections_notes).count
        count += self.getQueue(.vehicle).count
        count += self.getQueue(.work_orders).count
        count += self.getQueue(.contacts).count
        count += self.getQueue(.parts).count
        return count
    }

    func syncAllQueues() {
        self.isRunning = true
        self.processVehicleQueue()
        self.processInspectionFormQueue()
        self.processWorkOrderQueue()
        self.processPartQueue()
        self.processContactQueue()
        self.isRunning = false
        self.forceQuitQueue = false
    }
    
    /*
     Parts
     */
    func syncPart(part: PartItem) {
        if self.debugModeIsOn {
            print("Queuing Part")
            self.addToQueue(part.id, .parts)
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("Queuing Part")
                self.addToQueue(part.id, .parts)
                return
            }
            print("Saving Part To Firebase.")
            firebaseDatabase { db in
                db.savePartItem(obj: part) { i in
                    if i == nil {
                        print("Successfully Uploaded Part")
                    } else {
                        print("Error: \(String(describing: i))")
                        self.addToQueue(part.id, .parts)
                    }
                }
            }
        }
    }
    func processPartQueue() {
        if self.debugModeIsOn || self.forceQuitQueue {
            print("Debug/Force Quit Mode. Aborting Part Queue.")
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("No Internet. Aborting Part Queue.")
                return
            }
            var failed: [String] = []
            var wasSuccessful = true
            let queue = self.getQueue(.parts)
            if queue.isEmpty {
                print("Part Queue is Empty. Nothing to Process.")
                return
            }
            print("Processing Part Queue")
            for primaryKey in queue {
                if let part = self.realm.object(ofType: PartItem.self, forPrimaryKey: primaryKey) {
                    print("Processing Part with ID: \(part.id)")
                    firebaseDatabase { db in
                        db.savePartItem(obj: part) { i in
                            if i == nil {
                                print("Success")
                            } else {
                                print("Error: \(String(describing: i))")
                                failed.append(primaryKey)
                            }
                        }
                    }
                } else {
                    wasSuccessful = false
                }
            }
            if wasSuccessful {
                self.clearQueue(.parts)
                onMain {
                    self.queueEval = true
                }
            }
            for f in failed {
                self.addToQueue(f, .parts)
            }
        }

    }

    /*
     Work Orders
     */
    func syncWorkOrder(wo: WorkOrder) {
        if self.debugModeIsOn {
            print("Queuing Work Order")
            self.addToQueue(wo.id, .work_orders)
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("Queuing Work Order")
                self.addToQueue(wo.id, .work_orders)
                return
            }
            print("Saving Work Order To Firebase.")
            firebaseDatabase { db in
                db.saveWorkOrder(obj: wo) { i in
                    if i == nil {
                        print("Successfully Uploaded Work Order")
                    } else {
                        print("Error: \(String(describing: i))")
                        self.addToQueue(wo.id, .work_orders)
                    }
                }
            }
        }
    }
    func processWorkOrderQueue() {
        if self.debugModeIsOn || self.forceQuitQueue {
            print("Debug/Force Quit Mode. Aborting Work Order Queue.")
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("No Internet. Aborting Work Order Queue.")
                return
            }
            var failed: [String] = []
            var wasSuccessful = true
            let queue = self.getQueue(.work_orders)
            if queue.isEmpty {
                print("Work Order Queue is Empty. Nothing to Process.")
                return
            }
            print("Processing Work Order Queue")
            for primaryKey in queue {
                if let wo = self.realm.object(ofType: WorkOrder.self, forPrimaryKey: primaryKey) {
                    print("Processing Work Order with ID: \(wo.id)")
                    firebaseDatabase { db in
                        db.saveWorkOrder(obj: wo) { i in
                            if i == nil {
                                print("Success")
                            } else {
                                print("Error: \(String(describing: i))")
                                failed.append(primaryKey)
                            }
                        }
                    }
                } else {
                    wasSuccessful = false
                }
            }
            if wasSuccessful {
                self.clearQueue(.work_orders)
                onMain {
                    self.queueEval = true
                }
            }
            for f in failed {
                self.addToQueue(f, .work_orders)
            }
        }

    }
    /*
     Contacts
     */
    func syncContact(contact: Contact) {
        if self.debugModeIsOn {
            print("Queuing Contact")
            self.addToQueue(contact.id, .contacts)
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("Queuing Contact")
                self.addToQueue(contact.id, .contacts)
                return
            }
            print("Saving Contact To Firebase.")
            firebaseDatabase { db in
                db.saveContact(obj: contact) { i in
                    if i == nil {
                        print("Successfully Uploaded Contact")
                    } else {
                        print("Error: \(String(describing: i))")
                        self.addToQueue(contact.id, .contacts)
                    }
                }
            }
        }
    }
    func processContactQueue() {
        if self.debugModeIsOn || self.forceQuitQueue {
            print("Debug/Force Quit Mode.Aborting Contact Queue.")
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("No Internet. Aborting Contact Queue.")
                return
            }
            var failed: [String] = []
            var wasSuccessful = true
            let queue = self.getQueue(.contacts)
            if queue.isEmpty {
                print("Contact Queue is Empty. Nothing to Process.")
                return
            }
            print("Processing Contact Queue")
            for primaryKey in queue {
                if let contact = self.realm.object(ofType: Contact.self, forPrimaryKey: primaryKey) {
                    print("Processing Contact with ID: \(contact.id)")
                    firebaseDatabase { db in
                        db.saveContact(obj: contact) { i in
                            if i == nil {
                                print("Success")
                            } else {
                                print("Error: \(String(describing: i))")
                                failed.append(primaryKey)
                            }
                        }
                    }
                } else {
                    wasSuccessful = false
                }
            }
            if wasSuccessful {
                self.clearQueue(.contacts)
                onMain {
                    self.queueEval = true
                }
            }
            for f in failed {
                self.addToQueue(f, .contacts)
            }
        }

    }
    /*
     Vehicles
     */
    // Attempt to Save Now or Add to Queue
    func safeSaveVehicle(vehicle: Vehicle) {
        if self.debugModeIsOn {
            print("Queuing Vehicle")
            self.addToQueue(vehicle.id, .vehicle)
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("Queuing Vehicle")
                self.addToQueue(vehicle.id, .vehicle)
                return
            }
            print("Saving Vehicle To Firebase.")
            firebaseDatabase { db in
                db.saveVehicle(obj: vehicle) { i in
                    if i == nil {
                        print("Successfully Uploaded Vehicle")
                    } else {
                        print("Error: \(String(describing: i))")
                        self.addToQueue(vehicle.id, .vehicle)
                    }
                }
            }
        }
    }
    // Process Later from Queue.
    func processVehicleQueue() {
        if self.debugModeIsOn || self.forceQuitQueue {
            print("Debug/Force Quit Mode. Aborting Vehicle Queue.")
            return
        }
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("No Internet. Aborting Vehicle Queue.")
                return
            }
            var failed: [String] = []
            var wasSuccessful = true
            let queue = self.getQueue(.vehicle)
            if queue.isEmpty {
                print("Vehicle Queue is Empty. Nothing to Process.")
                return
            }
            print("Processing Vehicle Queue")
            for primaryKey in queue {
                if let vehicle = self.realm.object(ofType: Vehicle.self, forPrimaryKey: primaryKey) {
                    print("Processing Vehicle with ID: \(vehicle.id)")
                    firebaseDatabase { db in
                        db.saveVehicle(obj: vehicle) { i in
                            if i == nil {
                                print("Success")
                            } else {
                                print("Error: \(String(describing: i))")
                                failed.append(primaryKey)
                            }
                        }
                    }
                } else {
                    wasSuccessful = false
                }
            }
            if wasSuccessful {
                self.clearQueue(.vehicle)
                onMain {
                    self.queueEval = true
                }
            }
            for f in failed {
                self.addToQueue(f, .vehicle)
            }
        }

    }
    /*
     Inspections
     */
    // Attempt to Save Now or Add to Queue
    func safeSaveInspectionForm(form: BusInspectionForm) {
        NetworkMonitor.checkInternetConnection { isConnected in
            if !isConnected {
                print("Queuing Inspection Form")
                self.addToQueue(form.id, .inspections)
                return
            }
            print("Saving Inspection Form To Firebase.")
            firebaseDatabase { db in
                db.saveInspection(obj: form) { i in
                    if i == nil {
                        print("Successfully Uploaded Inspection Form")
                        self.saveFormNotesToFirebase(id: form.id)
                    } else {
                        print("Error: \(String(describing: i))")
                        self.addToQueue(form.id, .inspections)
                    }
                }
            }
        }
        
    }
    // Process Later from Queue.
    func processInspectionFormQueue() {
        
        NetworkMonitor.checkInternetConnection { isConnected in
            
            if !isConnected {
                print("No Internet. Aborting Inspection Queue.")
                return
            }
            var failed: [String] = []
            var wasSuccessful = true
            let queue = self.getQueue(.inspections)
            if queue.isEmpty {
                print("Inspection Queue is Empty. Nothing to Process.")
                return
            }
            print("Processing Inspection Queue")
            for primaryKey in queue {
                if let form = self.realm.object(ofType: BusInspectionForm.self, forPrimaryKey: primaryKey) {
                    print("Processing form with ID: \(form.id)")
                    
                    if form.countyId.isEmpty {
                        self.realm.safeWrite { r in
                            form.countyId = self.currentCountyId
                        }
                    }
                    
                    if form.state.isEmpty {
                        self.realm.safeWrite { r in
                            form.state = self.currentState
                        }
                    }
                    
                    firebaseDatabase { db in
                        db.saveInspection(obj: form) { i in
                            if i == nil {
                                print("Success")
                            } else {
                                print("Error: \(String(describing: i))")
                                failed.append(primaryKey)
                            }
                        }
                    }
                    self.saveFormNotesToFirebase(id: form.id)
                } else {
                    wasSuccessful = false
                }
            }
            if wasSuccessful {
                self.clearQueue(.inspections)
                onMain {
                    self.queueEval = true
                }
            }
            for f in failed {
                self.addToQueue(f, .inspections)
            }
        }

    }
    func saveQueueNotesToFirebase(id: String) {
        print("Saving Queued Notes to Firebase")
        let queue = self.getQueue(.inspections_notes)
        for id in queue {
            if let note = realm.findByField(BusInspectionNote.self, field: "id", value: id) {
                firebaseDatabase { db in
                    db.saveInspectionNote(obj: note) { i in
                        if i == nil {
                            print("Successfully Uploaded Inspection Note")
                        } else {
                            print("Error: \(String(describing: i))")
                            self.addToQueue(note.id, .inspections_notes)
                        }
                    }
                }
            }
        }
        
    }
    func saveFormNotesToFirebase(id: String) {
        print("Saving Form Notes to Firebase")
        if let notes = realm.findAllByField(BusInspectionNote.self, field: "inspectionFormId", value: id) {
            firebaseDatabase { db in
                for record in notes {
                    db.saveInspectionNote(obj: record) { i in
                        if i == nil {
                            print("Successfully Uploaded Inspection Note")
                        } else {
                            print("Error: \(String(describing: i))")
                            self.addToQueue(record.id, .inspections_notes)
                        }
                    }
                }
            }
        }
    }
    
    func clearQueue(_ key: QueueKeys) { UserDefaults.standard.removeObject(forKey: key.rawValue) }
}

