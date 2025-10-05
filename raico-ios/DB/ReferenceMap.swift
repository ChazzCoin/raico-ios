//
//  ReferenceMap.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/22/24.
//

import Foundation


/*
 
 STATE
    COUNTY
        USERS
        INSPECTIONS
            inspection data
        BUSES
        MECHANICS
 
 */


enum DatabasePath {
    case save
    case delete
    case load
    case share
    case add
    
    
    var icon: String {
        switch self {
            case .save: return "square.and.arrow.down"
            case .delete: return "trash"
            case .load: return "arrow.down.doc"
            case .share: return "square.and.arrow.up"
            case .add: return "plus.circle"
        }
    }
}
