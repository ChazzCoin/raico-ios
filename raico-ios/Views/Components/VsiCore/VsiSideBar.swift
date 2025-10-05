//
//  VsiSideBar.swift
//  VSI
//
//  Created by Charles Romeo on 9/17/25.
//

import SwiftUI

struct SidebarMenuItem: Identifiable {
    let id = UUID()
    let label: String
    let icon: String
    let iconColor: Color
    let isActive: Bool
    let action: () -> Void
}

struct SidebarMenu: View {
    let title: String
    let systemImage: String
    let options: [SidebarMenuItem]
    
    var body: some View {
        Section {
            ForEach(options) { option in
                HStack {
                    Image(systemName: option.icon)
                        .foregroundColor(option.isActive ? option.iconColor : .gray)
                        .frame(width: 22)
                    
                    Text(option.label)
                        .foregroundColor(option.isActive ? .primary : .gray)
                    
                    Spacer()
                }
                .if(option.isActive) { content in
                    content.onTapAnimation {
                        option.action()
                    }
                }
                .contentShape(Rectangle())
                .padding(.vertical, 4)
            }
        } header: {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .foregroundStyle(title == "Connected" ? Color.green : Color.red)
                
        }
    }
}
