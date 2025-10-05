//
//  VsiToggle.swift
//  VSI
//
//  Created by Charles Romeo on 9/16/25.
//

import SwiftUI

struct VsiToggleComplete: View {
    let label: String
    @Binding var isOn: Bool
    
    // MARK: - Device Detection
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    // MARK: - Dynamic Sizing
    var labelFont: Font { isIpad ? .title3.weight(.bold) : .headline }
    var toggleFont: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    var verticalPadding: CGFloat { isIpad ? 16 : 10 }
    var horizontalPadding: CGFloat { isIpad ? 16 : 10 }
    var cornerRadius: CGFloat { isIpad ? 16 : 10 }
    var lineWidth: CGFloat { isIpad ? 2.0 : 1.3 }
    
    @State private var isFocused: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 6) {
            Text(label)
                .font(labelFont)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)
                .accessibilityLabel(label)
            
            HStack {
                Text(isOn ? "Completed" : "Pending")
                    .font(toggleFont)
                    .foregroundColor(.primary)
                    .padding(.leading, horizontalPadding)
                
                Spacer()
                
                Toggle("", isOn: $isOn)
                    .labelsHidden()
                    .toggleStyle(SwitchToggleStyle(tint: .accentColor))
                    .padding(.trailing, horizontalPadding)
            }
            .padding(.vertical, verticalPadding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(isFocused ? Color.accentColor : Color.gray.opacity(0.13),
                            lineWidth: lineWidth)
            )
            .shadow(color: .black.opacity(0.045),
                    radius: isIpad ? 7 : 4, x: 0, y: 2)
            .animation(.easeOut(duration: 0.16), value: isFocused)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
    }
}
