//
//  ObjectPickers.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/22/24.
//

import Foundation
import SwiftUI
import RealmSwift


// State
struct MsbStatePicker: View {
    @Binding var selectedState: MsbState?
    @ObservedResults(MsbState.self) var objs
    var body: some View {
        Picker("Select State", selection: $selectedState) {
            ForEach(objs) { state in
                Text(state.name).tag(state as MsbState?)
            }
        }
    }
}

// County
struct CurrentCountyPicker: View {
    @ObservedResults(District.self) var objs
    @AppStorage("currentCountyId") var currentCountyId: String = ""
    @AppStorage("currentCountyName") var currentCountyName: String = ""
    @AppStorage("hasLoadedData") var hasLoadedData: Bool = false
    var body: some View {
        Picker("Choose County", selection: $currentCountyName) {
            ForEach(objs) { obj in
                Text(obj.name).tag(obj.name)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.trailing)
        .onChange(of: currentCountyName, perform: { value in
            if let temp = newRealm().findByField(District.self, field: "name", value: value) {
                self.currentCountyId = temp.countyId
                self.hasLoadedData = false
            }
        })
    }
}

struct CountyMechanicPicker: View {
    @Binding var selectedName: String
    
    @ObservedResults(Mechanic.self, where: { $0.auth == "county" }) var countyMechanics
    
    var body: some View {
        Picker("Local Inspector", selection: $selectedName) {
            ForEach(countyMechanics) { obj in
                Text("\(obj.firstName) \(obj.lastName)")
                    .tag("\(obj.firstName) \(obj.lastName)")
                    .onTap {
                        selectedName = "\(obj.firstName) \(obj.lastName)"
                    }
            }
        }
        .foregroundColor(.blue)
    }
}
// Mechanic
struct MsbMechanicPicker<T: Mechanic>: View {
    @State var title: String = "Select Mechanic"
    @State var isStateLevel: Bool
    @Binding var selectedObj: T?
    @AppStorage("currentCountyId") var currentCountyId = ""
    @AppStorage("currentState") var currentState = ""
    @ObservedResults(T.self, where: { $0.auth == "state" }) var stateMechanics
    @ObservedResults(T.self, where: { $0.auth == "county" }) var countyMechanics
    
    var currentStateMechanics : Results<T> {
        return stateMechanics.filter("state == %@", currentState)
    }
    var currentCountyMechanics : Results<T> {
        return countyMechanics.filter("countyId == %@", currentCountyId)
    }
    var body: some View {
        Picker(title, selection: $selectedObj) {
            ForEach(isStateLevel ? currentStateMechanics : currentCountyMechanics) { obj in
                Text("\(obj.firstName) \(obj.lastName)")
                    .tag(obj as T?)
                    .frame(minWidth: 150, minHeight: 50)
            }
        }
        .foregroundColor(.blue)
        .onAppear() {
            let first = isStateLevel ? currentStateMechanics.first : currentCountyMechanics.first
            self.selectedObj = first
        }
    }
}

// SKU
struct VsiSkuPicker: View {
    @Binding var selectedName: String
    @ObservedResults(PartType.self) var partTypes
    
    var body: some View {
        Picker("Part SKUs", selection: $selectedName) {
            ForEach(partTypes) { obj in
                Text("\(obj.sku) \(obj.name)")
                    .tag("\(obj.sku) \(obj.id)")
                    .onTap {
                        selectedName = "\(obj.sku) \(obj.name)"
                    }
            }
        }
        .foregroundColor(.blue)
    }
}

// User
struct MsbUserPicker<T: User>: View {
    @State var title: String = "Select User"
    @Binding var selectedObj: T?
    @ObservedResults(T.self) var objs
    var body: some View {
        Picker(title, selection: $selectedObj) {
            ForEach(objs) { obj in
                Text(obj.name).tag(obj as T?)
            }
        }
    }
}
