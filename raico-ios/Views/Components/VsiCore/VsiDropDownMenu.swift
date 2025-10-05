//
//  VsiDropDownMenu.swift
//  VSI
//
//  Created by Charles Romeo on 9/15/25.
//

import SwiftUI

struct VsiIconButton: View {
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Label("", systemImage: systemImage)
            .font(.callout.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .foregroundColor(.green)
            .background(
                Capsule()
                    .fill(Color(.systemGray6))
            )
            .overlay(
                Capsule()
                    .strokeBorder(Color.gray.opacity(0.2), lineWidth: 1)
            )
            .onTapAnimation {
                action()
            }
    }
    
}

struct VsiDropdownMenu: View {
    let title: String
    let systemImage: String
    let options: [DropdownOption]
    let labelColor: Color? = nil
    let iconColor: Color? = nil
    
    struct DropdownOption: Identifiable {
        let id = UUID()
        let label: String
        let icon: String?
        let iconColor: Color
        let isActive: Bool
        let action: () -> Void
    }
    
    var body: some View {
        Menu {
            ForEach(options) { option in
                if option.isActive {
                    Button(action: option.action) {
                        if let icon = option.icon {
                            Label(option.label, systemImage: icon)
                        } else {
                            Text(option.label)
                        }
                    }
                } else {
                    if let icon = option.icon {
                        Label(option.label, systemImage: icon)
                    } else {
                        Text(option.label)
                    }
                }
            }
        } label: {
            Label(title, systemImage: systemImage)
                .font(.callout.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundColor(systemImage == "exclamationmark.icloud.fill" ? .red : .blue)
                .background(
                    Capsule()
                        .fill(Color(.systemGray6))
                )
                .overlay(
                    Capsule()
                        .strokeBorder(Color.gray.opacity(0.2), lineWidth: 1)
                )
        }
        .menuStyle(.automatic)
    }
}
