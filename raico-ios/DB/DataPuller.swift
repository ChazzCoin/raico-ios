//
//  DataPuller.swift
//  VSI
//
//  Created by Charles Romeo on 7/20/25.
//

import RealmSwift
import FirebaseDatabase
import FirebaseAuth
import FirebaseCore

class DataPuller {
    
    static func getUser(userId:String, realm: Realm?=newRealm(), onSafeResult: @escaping (User) -> Void) {
        firebaseDatabase { ref in
            ref.child(DatabasePaths.users.rawValue)
                .child(userId)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    print("User SnapShot: \(snapshot)")
                    let user = snapshot.toMSBObject(User.self, realm: realm)
                    if let user = user {
                        print("We have a user: \(user)")
                        onSafeResult(user)
                    }
                }
        }
    }
    
    static func getAllUsers(realm: Realm?=newRealm()) {
        firebaseDatabase { ref in
            ref.child(DatabasePaths.users.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    print("Users SnapShot: \(snapshot)")
                    let _ = snapshot.toMSBObjects(User.self, realm: realm)
                }
        }
    }
    
    static func getAllCountyProfiles(stateId:String, realm: Realm?=newRealm()) {
        if stateId.isEmpty {return}
        print("Loading County Profiles for State: \(stateId)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(stateId)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    
                    var allCounties = snapshot.toHashMap()
                    
                    for (_,v) in allCounties {
                        if let allCountyData = v as? [String:Any] {
                            for (dataName,dataValue) in allCountyData {
                                
                                // Parse Profile
                                if dataName == DatabasePaths.profile.rawValue {
                                    if let obj = dataValue as? [String:Any] {
                                        print("TESTING profile: \(obj)")
                                        let _ = obj.toRealmObject(District.self)
                                    }
                                }
                                
                                // Parse Bus Inventory
                                if dataName == DatabasePaths.vehicle_inventory.rawValue {
                                    if let obj = dataValue as? [String:Any] {
                                        print("TESTING Bus Inventory: \(obj)")
                                        for (_,bus) in obj {
                                            let _ = (bus as? [String:Any])?.toRealmObject(Vehicle.self)
                                        }
                                    }
                                }
                                
                            }
                        }
                    }
                    
//                    print("TESTING snapshot: \(snapshot)")
//                    print("TESTING temp: \(temp)")
//                    print("TESTING countyOne: \(String(describing: countyOne))")
//                    var _ = snapshot.toMSBObject(County.self, realm: realm)
                }
        }
    }
    
    static func getCountyProfile(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Profile \(countyId)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.profile.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObject(District.self, realm: realm)
                }
        }
    }
    static func getCountyBusInventory(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Bus Inventory \(countyId)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.vehicle_inventory.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(Vehicle.self, realm: realm)
                }
        }
    }
    static func getCountyPartsInventory(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Parts Inventory \(countyId)")
        print(state)
        print(DatabasePaths.county.rawValue)
        print(DatabasePaths.parts_inventory.rawValue)
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.parts_inventory.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(PartItem.self, realm: realm)
                }
        }
    }
    static func getCountyWorkOrders(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Work Orders \(countyId)")
        print(state)
        print(DatabasePaths.county.rawValue)
        print(DatabasePaths.work_order.rawValue)
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.work_order.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(WorkOrder.self, realm: realm)
                }
        }
    }
    static func getCountyContacts(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Contacts \(countyId)")
        print(state)
        print(DatabasePaths.county.rawValue)
        print(DatabasePaths.contact.rawValue)
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.contact.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(Contact.self, realm: realm)
                }
        }
    }
    static func getCountyContactRefs(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Contact Refs \(countyId)")
        print(state)
        print(DatabasePaths.county.rawValue)
        print(DatabasePaths.contact_ref.rawValue)
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.contact_ref.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(ContactReference.self, realm: realm)
                }
        }
    }
    static func getCountyMechanics(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Mechanics \(countyId)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.mechanics.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(Mechanic.self, realm: realm)
                }
        }
    }
    static func getStateMechanics(state: String, realm: Realm?=newRealm()) {
        if state.isEmpty {return}
        print("Loading State Mechanics \(state)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(DatabasePaths.mechanics.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(Mechanic.self, realm: realm)
                }
        }
    }
    static func getCountyBusInspections(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Bus Inspections \(countyId)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.bus_inspections.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(BusInspectionForm.self, realm: realm)
                }
        }
    }
    static func getCountyBusInspectionNotes(state: String, countyId:String, realm: Realm?=newRealm()) {
        if countyId.isEmpty {return}
        print("Loading County Bus Inspection Notes \(countyId)")
        firebaseDatabase { ref in
            ref.child(DatabasePaths.county.rawValue)
                .child(state)
                .child(countyId)
                .child(DatabasePaths.bus_inspection_notes.rawValue)
                .observeSingleEvent(of: .value) { snapshot, _ in
                    var _ = snapshot.toMSBObjects(BusInspectionNote.self, realm: realm)
                }
        }
    }
    static func ifUserDoesNotExistThenCreateOne(fireUser: FirebaseAuth.User) {
        checkUserExistsById(fireUser.uid, completion: { result in
            if !result {
                onMain {
                    print("User Does Not Exist, Saving New User Record to Firebase.")
                    let newUser = User()
                    newUser.id = fireUser.uid
                    newUser.email = fireUser.email ?? ""
                    newUser.name = fireUser.displayName ?? "new"
                    newUser.auth = "new"
                    newRealm().create(User.self, value: newUser, update: .all)
                    saveUser(user: newUser, onComplete: { innerResult in
                        print("Saved New User to Firebase: \(innerResult)")
                    })
                }
               
            } else {
                print("User Already Exist. Moving On.")
            }
        })
    }
    
    static func saveUser(user: User, onComplete: @escaping (Bool) -> Void) {
        print("Save New User")
        if user.id.isEmpty {return}
        firebaseDatabase { ref in
            ref.child(DatabasePaths.users.rawValue)
                .child(user.id)
                .updateChildValues(user.toDict()) { error, _ in
                    if let error = error {
                        // Handle any errors here
                        print("Error writing document: \(error)")
                        onComplete(false)
                    } else {
                        // Data successfully written
                        print("Data successfully written!")
                        onComplete(true)
                    }
                }
        }
    }
    
    static func checkUserExistsById(_ id: String, completion: @escaping (Bool) -> Void) {
        print("checkUserExistsById")
        if id.isEmpty {return}
        let dbRef = Database.database().reference()
        let usersRef = dbRef.child(DatabasePaths.users.rawValue)
        usersRef
            .child(id)
            .observeSingleEvent(of: .value) { snapshot in
                if snapshot.exists() {
                    print("User Does Exist.")
                    completion(true)
                } else {
                    print("User Does Not Exist.")
                    completion(false)
                }
            }
    }
}
