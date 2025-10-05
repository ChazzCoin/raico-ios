//
//  User.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/21/24.
//

import Foundation
import RealmSwift

class User: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id = UUID().uuidString
    @Persisted var dateCreated: String = DateTimeTools.currentTimestamp()
    @Persisted var dateUpdated: String = DateTimeTools.currentTimestamp()
    @Persisted var name: String = ""
    @Persisted var email: String = ""
    @Persisted var auth: String = ""
    @Persisted var state: String = ""
    @Persisted var countyId: String = ""
    @Persisted var countyName: String = ""
    @Persisted var role: String = ""
    @Persisted var img: String = ""
    
    convenience init(name: String, email: String) {
        self.init()
        self.name = name
        self.email = email
    }
}

