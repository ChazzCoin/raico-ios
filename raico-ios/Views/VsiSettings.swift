//
//  InventoryList.swift
//  VSI
//
//  Created by Charles Romeo on 5/17/24.
//

import Foundation
import SwiftUI
import RealmSwift
import Combine

struct VsiSettingsView: View {
    var deviceType: DeviceType { DeviceType.current }
    var screenWidth: CGFloat { UIScreen.main.bounds.width }
    @EnvironmentObject var vsiqueue: VsiQueue
    
    
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    @AppStorage("userId") var userId: String = ""
    @AppStorage("userName") var userName: String = ""
    @AppStorage("userEmail") var userEmail: String = ""
    
    @AppStorage("isConnected") public var isConnected: Bool = false
    @AppStorage("syncIsOn") public var syncIsOn: Bool = false
    @AppStorage("debugModeIsOn") public var debugModeIsOn: Bool = false
    
    var body: some View {
        
        Form {
            
            Section {
                
                SettingToggleRow(title: "Debug Mode", description: "All Data will be: \(debugModeIsOn ? "Queued For Later" : "Uploaded Immediately")", isOn: $debugModeIsOn)
                SettingToggleRow(title: "Real-time Sync", description: "Automatic Data Updates are: \(syncIsOn ? "ON" : "OFF")", isOn: $syncIsOn)
                
            }
            .listRowSeparator(.hidden)
            .clearSectionBackground()

            
        }
        .padding(.top)
        .if(deviceType == .iPad) { content in
            content.navigationBarTitle("Items Queued [ \(self.vsiqueue.getQueuedCount()) ]")
        }
        .background(Color(.systemBackground))
    }

}


struct SettingToggleRow: View {
    let title: String
    let description: String
    @Binding var isOn: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold, design: .default))
                    .foregroundColor(isOn ? .green : .red)
                
                Spacer()
                
                Toggle("", isOn: $isOn)
                    .labelsHidden()
            }
            
            Text("\(description): \(isOn ? "ON" : "OFF")")
                .font(.footnote)
                .foregroundColor(.secondary)
                .padding(.leading, 2)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.secondarySystemFill))
                .shadow(color: Color(.secondarySystemBackground).opacity(0.05), radius: 3, x: 0, y: 1)
        )
        .padding(.horizontal)
    }
}
