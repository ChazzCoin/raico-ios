//
//  Bus.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//

import Foundation
import RealmSwift

class MsbState: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id = "AL"
    @Persisted var auth: String = "AL"
    @Persisted var name: String = ""
    @Persisted var abbreviation: String = ""
    @Persisted var population: Int = 0
//    @Persisted(originProperty: "state") var counties: LinkingObjects<County>
    
    convenience init(name: String, abbreviation: String, population: Int) {
        self.init()
        self.name = name
        self.abbreviation = abbreviation
        self.population = population
    }
}
