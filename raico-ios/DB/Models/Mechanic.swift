//
//  Mechanic.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/21/24.
//

import Foundation
import RealmSwift

// Assuming the User class is defined as before
class Mechanic: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var userId: String = "null"
    @Persisted var mechanicId: String = "null"
    @Persisted var firstName: String = ""
    @Persisted var lastName: String = ""
    @Persisted var phoneNumber: String = ""
    @Persisted var auth: String = ""
    @Persisted var state: String = ""
    @Persisted var countyId: String = ""
    @Persisted var countyName: String = ""
    @Persisted var specialty: String = ""
    @Persisted var yearsOfExperience: Int = 0
    @Persisted var isDeleted: Bool = false
    @Persisted var img: String = ""
    
    func fullName() -> String {
        return "\(firstName) \(lastName)"
    }
}
