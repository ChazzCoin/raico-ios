//
//  BusProfile.swift
//  CM Transportation
//
//  Created by Michael Cather on 2/11/24.
//

import Foundation
import SwiftUI
import RealmSwift

struct CountyListView: View {
    @Binding var isShowing: Bool
    @EnvironmentObject var CS: CurrentSession
    @ObservedResults(District.self) var allCounties
    
    var body: some View {
        
        Section(header: Text("Counties in \(self.CS.currentState)")) {
            ForEach(allCounties, id: \.self) { county in
                VStack(alignment: .leading) {
                    Text("Name: \(county.name)")
                        .font(.headline)
                    Text("ID: \(county.countyId)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical)
                .onTapAnimation {
                    CS.currentCountyId = county.countyId
                    CS.currentCountyName = county.name
                    isShowing = false
                }
            }

        }
    }
}
