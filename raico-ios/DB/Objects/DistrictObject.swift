//
//  DistrictObject.swift
//  VSI
//
//  Created by Charles Romeo on 8/6/25.
//

import SwiftUI
import RealmSwift
import Combine

class DistrictObject: ObservableObject {
    // MARK: - Published Properties (Match Realm Model)
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @Published var id: String = UUID().uuidString
    @Published var countyId: String = ""
    @Published var name: String = ""
    @Published var state: String = ""
    @Published var population: Int = 0
    @Published var isRural: Bool = false
    @Published var districtType: String = ""
    
    // MARK: - UI State
    @Published var isLoading: Bool = false
    @Published var isEditMode: Bool = false
    @Published var isExpanded: Bool = false

    // MARK: - Dependencies
    private let realm: Realm

    // MARK: - Init
    init(districtId: String = "new", realm: Realm = newRealm()) {
        self.realm = realm
        if districtId == "new" {
            self.isEditMode = true
            self.id = UUID().uuidString
        } else {
            self.isEditMode = false
            self.loadDistrict(id: districtId)
        }
    }
    
    // MARK: - Loading & Saving Logic
    func showLoadingView(completion: (() -> Void)? = nil) {
        isLoading = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            self.isLoading = false
            completion?()
        }
    }
    
    func loadDistrict(id: String) {
        guard let district = self.realm.findByField(District.self, value: id) else { return }
        DispatchQueue.main.async {
            self.id = district.id
            self.countyId = district.countyId
            self.name = district.name
            self.state = district.state
            self.population = district.population
            self.isRural = district.isRural
            self.districtType = district.districtType
        }
    }
    
    func saveDistrict(dismiss: @escaping () -> Void) {
        self.showLoadingView {
            self.realm.safeWrite { r in
                let district = District()
                district.id = self.id.isEmpty ? UUID().uuidString : self.id
                district.countyId = self.countyId
                district.name = self.name
                district.state = self.state
                district.population = self.population
                district.isRural = self.isRural
                district.districtType = self.districtType
                r.create(District.self, value: district, update: .all)
                onMain {
                    self.saveDistrictToFirebase(district: district)
                }
            }
            dismiss()
        }
    }
    
    // MARK: - Firebase Stub
    private func saveDistrictToFirebase(district: District) {
        firebaseDatabase { db in
            db.saveDistrict(obj: district)
        }
    }
}
