//
//  VsiObjectLoader.swift
//  VSI
//
//  Created by Charles Romeo on 9/18/25.
//

import Foundation
import SwiftUI
import RealmSwift

/// A standard protocol for observable Realm-backed objects
/// that also sync with Firebase or other services.
protocol VsiObjectLoader: ObservableObject {
    associatedtype RealmModel: Object
    
    // MARK: - Core Identity
    var id: String { get set }
    var dateCreated: String { get set }
    var dateUpdated: String { get set }
    
    // MARK: - Base Status
    var isActive: Bool { get set }
    var isDeleted: Bool { get set }
    var status: String { get set }
    
    // MARK: - Metadata
    var createdBy: String { get set }
    var updatedBy: String { get set }
    var state: String { get set }
    var countyId: String { get set }
    var countyName: String { get set }
    
    // MARK: - UI State
    var isLoading: Bool { get set }
    var isEditMode: Bool { get set }
    var isExpanded: Bool { get set }
    
    // MARK: - Required Functions
    init(uuid: String, realm: Realm)
    
    func load(id: String)
    func save(dismiss: @escaping () -> Void)
    func showLoadingView(completion: (() -> Void)?)
}
