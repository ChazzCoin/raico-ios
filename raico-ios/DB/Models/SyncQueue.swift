//
//  SyncQueue.swift
//  VSI
//
//  Created by Charles Romeo on 9/18/25.
//

import RealmSwift
import Foundation

class SyncQueue: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var id: String = UUID().uuidString
    
    // The contact this reference belongs to
    @Persisted var vehicles: List<String> = List<String>()
    @Persisted var inspections: List<String> = List<String>()
    @Persisted var inspection_notes: List<String> = List<String>()
    @Persisted var parts: List<String> = List<String>()
    @Persisted var work_orders: List<String> = List<String>()
    @Persisted var contacts: List<String> = List<String>()
    
    // Optional: any metadata you want to store (labels, roles, tags, etc.)
    @Persisted var label: String = ""
    @Persisted var lastDateRun: String = DateTimeTools.currentTimestamp()
    
    @Persisted var state: String = ""
    @Persisted var countyName: String = ""
    @Persisted var countyId: String = ""
    @Persisted var status: String = ""
    @Persisted var isActive: Bool = true
    
}
