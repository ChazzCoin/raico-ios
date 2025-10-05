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


struct VsiQueueRowData: Identifiable {
    var id: String

}

struct VsiHeaderView: View {
    let rows: [RowOption]
    
    struct RowOption: Identifiable {
        let id = UUID()
        let label: String
        let data: String
        let icon: String
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(rows) { option in
                queueRow(option.label, data: option.data, icon: option.icon)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .cornerRadius(12)
        .padding(.top)
        .padding(.trailing)
    }
    private func queueRow(_ title: String, data: String, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .foregroundColor(.accentColor)
            
            Spacer()
            
            Text(data)
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Capsule().fill(Color.secondary.opacity(0.15)))
                .foregroundColor(Color.secondary)
        }
    }
}


struct VsiQueueListView: View {
    var deviceType: DeviceType { DeviceType.current }
    var screenWidth: CGFloat { UIScreen.main.bounds.width }
    @EnvironmentObject var vsiqueue: VsiQueue
    
    
    
    @StateObject var parts: PartsItemObservable = PartsItemObservable()
    
    
    
    func vehiclesCount() -> Int {
        return self.vsiqueue.queueCount(.vehicle)
    }
    func inspectionsCount() -> Int {
        return self.vsiqueue.queueCount(.inspections)
    }
    func partsCount() -> Int {
        return self.vsiqueue.queueCount(.parts)
    }
    func workOrdersCount() -> Int {
        return self.vsiqueue.queueCount(.work_orders)
    }
    func contactsCount() -> Int {
        return self.vsiqueue.queueCount(.contacts)
    }
    // MARK: - Queue Row
    private func queueRow(_ title: String, count: Int, icon: String, color: Color) -> some View {
        HStack {
            Label(title, systemImage: icon)
                .font(.subheadline)
                .foregroundColor(.primary)
            
            Spacer()
            
            Text("\(count)")
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Capsule().fill(color.opacity(0.15)))
                .foregroundColor(color)
        }
    }
    var body: some View {
        
        Form {
            
            Section {
                HStack(spacing: 0) {
                    // RIGHT SIDE: Queue Summary
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Queued Items")
                            .font(.headline)
                        
                        queueRow("Vehicles", count: vehiclesCount(), icon: "car.fill", color: .blue)
                        queueRow("Inspections", count: inspectionsCount(), icon: "checkmark.seal.fill", color: .green)
                        queueRow("Parts", count: partsCount(), icon: "wrench.fill", color: .orange)
                        queueRow("Work Orders", count: workOrdersCount(), icon: "doc.text.fill", color: .purple)
                        queueRow("Contacts", count: contactsCount(), icon: "person.fill", color: .pink)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .cornerRadius(12)
                    .padding()
                    .padding(.bottom)
                    .padding(.trailing)
                    
                    Divider().padding()
                    
                    VStack(spacing: 12) {
                        VStack {
                            Label("Start", systemImage: "play.fill")
                                .frame(width: 40, height: 40)
                                .disabled(self.vsiqueue.isRunning)
                                .buttonStyle(.borderedProminent)
                                .tint(.green)
                                .onTapAnimation {
                                    if !self.vsiqueue.isRunning {
                                        self.vsiqueue.syncAllQueues()
                                    }
                                }
                            
                            Label("Stop", systemImage: "stop.fill")
                                .frame(width: 40, height: 40)
                                .disabled(!self.vsiqueue.isRunning)
                                .buttonStyle(.borderedProminent)
                                .tint(.red)
                                .onTapAnimation {
                                    if self.vsiqueue.isRunning {
                                        self.vsiqueue.forceQuitQueue = true
                                    }
                                }
                        }
                        
                        Text(self.vsiqueue.isRunning ? "Running" : "Stopped")
                            .font(.caption)
                            .foregroundColor(self.vsiqueue.isRunning ? .green : .secondary)
                            .padding(.top, 4)
                    }
                    .frame(width: 50)
                    .padding()
//                    .background(.thinMaterial)
                    .cornerRadius(12)
                    
                }
                .frame(height: 180)
            }
            
            
            
            
            
        }
        .padding(.top)
        .if(deviceType == .iPad) { content in
            content.navigationBarTitle("Items Queued [ \(self.vsiqueue.getQueuedCount()) ]")
        }
        .background(Color(.systemBackground))
    }

}
