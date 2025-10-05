//
//  Enums.swift
//  CM Transportation
//
//  Created by Michael Cather on 2/11/24.
//

import Foundation
import SwiftUI

enum MaintenanceStatus {
    case ok, fix, unchecked, not_applicable
}


enum ActiveSheet: Identifiable {
    case profile, addBus

    var id: Int {
        switch self {
            case .profile:
                return 0
            case .addBus:
                return 1
        }
    }
}

enum ModelType: String, CaseIterable {
    case state = "State"
    case county = "County"
    case bus = "Bus"
    case user = "User"
    case mechanic = "Mechanic"
    
    var displayName: String {
        self.rawValue
    }
}

