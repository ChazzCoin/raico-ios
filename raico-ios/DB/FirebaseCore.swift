//
//  FireCore.swift
//
//  Created by Charles Romeo on 11/13/23.
//  Copyright © 2023 Ludi Software. All rights reserved.
//

import Foundation
import RealmSwift
import FirebaseDatabase
import FirebaseAuth
import FirebaseCore

enum FirebaseEnvironment: String {
    case medical = "GoogleService-Info-medical"
}

func configureFirebase(for environment: FirebaseEnvironment) {
    // Get the path for the correct plist
    guard let filePath = Bundle.main.path(forResource: environment.rawValue, ofType: "plist"),
          let options = FirebaseOptions(contentsOfFile: filePath) else {
        fatalError("Could not find or load the plist for Firebase: \(environment.rawValue)")
    }

    // If you want to reconfigure, delete the existing app first (for hot switching in dev)
    if FirebaseApp.app() != nil {
        FirebaseApp.app()?.delete { _ in
            FirebaseApp.configure(options: options)
        }
    } else {
        FirebaseApp.configure(options: options)
    }
}

enum DatabasePaths: String {
    case state = "states"
    case users = "users"
    case county = "counties"
    //
    case profile = "profile"
//    case bus_inventory = "bus_inventory"
    case vehicle_inventory = "vehicle_inventory"
    case parts_inventory = "parts_inventory"
    case bus_inspections = "bus_inspections"
    case bus_inspection_notes = "bus_inspection_notes"
    case mechanics = "mechanics"
    case part_type = "partType"
    case part_item = "partItem"
    case work_order = "workOrder"
    case contact = "contacts"
    case contact_ref = "contact_refs"
}

func firebaseDatabase(block: @escaping (DatabaseReference) -> Void) {
    let reference = Database.database().reference()
    block(reference)
}

func firebaseDatabaseSET(obj: RealmSwift.Object, block: @escaping (DatabaseReference) -> DatabaseReference) {
    let reference = Database.database().reference()
    block(reference).setValue(obj.toDict()) { (error: Error?, ref: DatabaseReference) in
        if let error = error { print("Error updating Firebase: \(error)") }
    }
}

extension DatabaseReference {
    
    func saveUser(obj: User, completion: ((Error?) -> Void)? = nil) {
        self.child(DatabasePaths.users.rawValue)
            .child(obj.id)
            .setValue(obj.toDict()){ error, _ in
                if let error = error {
                    print("❌ Failed to save user \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved user \(obj.id)")
                    completion?(nil)
                }
            }
    }
    func saveState(obj: MsbState) {
        if obj.abbreviation.isEmpty {return}
        self.child(DatabasePaths.state.rawValue)
            .child(obj.abbreviation)
            .child(DatabasePaths.profile.rawValue)
            .setValue(obj.toDict())
    }
    func saveDistrict(obj: District) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.profile.rawValue)
            .setValue(obj.toDict())
    }
    func saveVehicle(obj: Vehicle, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.vehicle_inventory.rawValue)
            .child(obj.id).setValue(obj.toDict()){ error, _ in
                if let error = error {
                    print("❌ Failed to save vehicle \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved vehicle \(obj.id)")
                    completion?(nil)
                }
            }
    }
    func savePartItem(obj: PartItem, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.parts_inventory.rawValue)
            .child(obj.id).setValue(obj.toDict()){ error, _ in
                if let error = error {
                    print("❌ Failed to save part \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved part \(obj.id)")
                    completion?(nil)
                }
            }
    }
    func saveWorkOrder(obj: WorkOrder, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.work_order.rawValue)
            .child(obj.id).setValue(obj.toDict()){ error, _ in
                if let error = error {
                    print("❌ Failed to save Work Order \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved Work Order \(obj.id)")
                    completion?(nil)
                }
            }
    }
    func saveContact(obj: Contact, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.contact.rawValue)
            .child(obj.id).setValue(obj.toDict()) { error, _ in
                if let error = error {
                    print("❌ Failed to save contact \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved contact \(obj.id)")
                    completion?(nil)
                }
            }
    }
    
    func saveContactRef(obj: ContactReference, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.contact_ref.rawValue)
            .child(obj.id).setValue(obj.toDict())
    }
    
    func saveInspection(obj: BusInspectionForm, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty || obj.state.isEmpty {
            print("Denying Firebase Request due to Empty CountyId or State")
            return
        }
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.bus_inspections.rawValue)
            .child(obj.id)
            .setValue(obj.toDict()) { error, _ in
                if let error = error {
                    print("❌ Failed to save inspection \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved inspection \(obj.id)")
                    completion?(nil)
                }
            }
    }
    func saveInspectionNote(obj: BusInspectionNote, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty || obj.state.isEmpty {
            print("Denying Firebase Request due to Empty CountyId or State")
            return
        }
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.bus_inspection_notes.rawValue)
            .child(obj.id).setValue(obj.toDict()) { error, _ in
                if let error = error {
                    print("❌ Failed to save inspection note \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved inspection note \(obj.id)")
                    completion?(nil)
                }
            }
    }
    func saveMechanic(obj: Mechanic, completion: ((Error?) -> Void)? = nil) {
        if obj.countyId.isEmpty {return}
        self.child(DatabasePaths.county.rawValue)
            .child(obj.state)
            .child(obj.countyId)
            .child(DatabasePaths.mechanics.rawValue)
            .child(obj.id).setValue(obj.toDict()) { error, _ in
                if let error = error {
                    print("❌ Failed to save mechanic \(obj.id): \(error.localizedDescription)")
                    completion?(error)
                } else {
                    print("✅ Successfully saved mechanic \(obj.id)")
                    completion?(nil)
                }
            }
    }
}


extension DatabaseReference {
        
    func get(onSnapshot: @escaping (DataSnapshot) -> Void) {
        self.observeSingleEvent(of: .value) { snapshot, _ in
            onSnapshot(snapshot)
        }
    }
    
    func delete(id: String) {
        self.child(id).removeValue()
    }
    
    func save(obj: Object) {
        self.setValue(obj.toDict())
    }
    
    func save(id: String, obj: Object) {
        self.child(id).setValue(obj.toDict())
    }
    
    func save(collection: String, id: String, obj: Object) {
        self.child(collection).child(id).setValue(obj.toDict())
    }
    
}

class FirebaseObserver<T:Object>: ObservableObject {
    @Published var realmInstance: Realm = newRealm()
    @Published var reference: DatabaseReference = Database.database().reference()
    @Published var observerHandle: DatabaseHandle?
    @Published var observerChildAdded: DatabaseHandle?
    @Published var observerChildDeleted: DatabaseHandle?
    @Published var observerChildChanged: DatabaseHandle?
    @Published var isObserving = false
    @Published var isDeleted: Bool = false
    
    @Published var objects: [T] = []
    
    init(collection:String) {
        self.reference = self.reference.child(collection)
    }

    func startObserving(realm: Realm?=newRealm(), completion: @escaping (DataSnapshot) -> Void = { _ in }) {
        guard !isObserving else { return }
        
        observerHandle = self.reference.observe(.value, with: { snapshot in
            if let temp = snapshot.toMSBObjects(T.self, realm: realm) {
                self.objects.removeAll()
                self.objects = Array(temp)
                print("All objects: \(self.objects)")
            }
            completion(snapshot)
        })
        
        observerChildDeleted = self.reference.observe(.childRemoved, with: { snapshot in

            if snapshot.exists() {
                snapshot.parseSingleObject { obj in
                    if let objId = obj["id"] as? String {
                        
                        var temp = self.objects
                        for it in 0...temp.count {
                            if let t = temp[it]["id"] as? String {
                                if t == objId { temp.remove(at: it) }
                            }
                        }
                        
                        if let obj = self.realmInstance.findByField(T.self, value: objId) {
                            if obj.isInvalidated {return}
                            self.realmInstance.safeWrite { r in
                                r.delete(obj)
                            }
                        }
                        
                        self.objects = temp
                    }
                }
            }
        })
        
        isObserving = true
    }
    
    func startObserving(id: String, realm: Realm?=newRealm(), onDelete: @escaping () -> Void = { }, onChange: @escaping (T) -> Void = { _ in }) {
        guard !isObserving else { return }
        // On Changed
        observerChildChanged = self.reference.child(id).observe(.value, with: { snapshot in
            if let results = snapshot.toMSBObject(T.self, realm: realm) {
                onChange(results)
            }
        })
        
        // On Delete
        observerChildDeleted = self.reference.observe(.childRemoved, with: { snapshot in
            if snapshot.exists() {
                if let obj = self.realmInstance.findByField(T.self, value: id) {
                    self.isDeleted = true
                    if obj.isInvalidated {return}
                    self.realmInstance.safeWrite { r in
                        r.delete(obj)
                    }
                }
                onDelete()
            }
        })
        isObserving = true
    }

    func stopObserving() {
        guard isObserving, let handle = observerHandle, let handle2 = observerChildDeleted, let handle3 = observerChildChanged else { return }
        reference.removeObserver(withHandle: handle)
        reference.removeObserver(withHandle: handle2)
        reference.removeObserver(withHandle: handle3)
        isObserving = false
        observerHandle = nil
    }
}
