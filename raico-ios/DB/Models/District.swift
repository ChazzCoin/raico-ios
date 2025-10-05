//
//  Bus.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//

import Foundation
import RealmSwift

class District: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id = UUID().uuidString
    @Persisted var countyId: String = "" // AL-SHELBYC01
    @Persisted var name: String = "" // Shelby County
    @Persisted var state: String = "" // AL
    @Persisted var population: Int = 0
    @Persisted var isRural: Bool = false
    @Persisted var districtType: String = ""
}

