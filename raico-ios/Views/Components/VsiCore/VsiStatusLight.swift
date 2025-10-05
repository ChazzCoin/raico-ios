//
//  VsiStatusLight.swift
//  VSI
//
//  Created by Charles Romeo on 9/16/25.
//

import SwiftUI

struct VsiStatusLight: View {
    let label: String
    @Binding var statusColor: Color
    var statusText: String? = nil
    
    // MARK: - Device Detection
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    // MARK: - Dynamic Sizing
    var labelFont: Font { isIpad ? .title3.weight(.bold) : .headline }
    var statusFont: Font { isIpad ? .system(size: 20, weight: .medium) : .system(size: 14, weight: .medium) }
    var verticalPadding: CGFloat { isIpad ? 16 : 10 }
    var horizontalPadding: CGFloat { isIpad ? 16 : 10 }
    var cornerRadius: CGFloat { isIpad ? 16 : 10 }
    var lineWidth: CGFloat { isIpad ? 2.0 : 1.3 }
    var lightSize: CGFloat { isIpad ? 22 : 16 }
    
    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 6) {
            // Label
            Text(label)
                .font(labelFont)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)
                .accessibilityLabel(label)
            
            HStack {
                if let text = statusText {
                    Text(text)
                        .font(statusFont)
                        .foregroundColor(.primary)
                        .padding(.leading, 6)
                }
                
                Spacer()
                
                Circle()
                    .fill(statusColor)
                    .frame(width: lightSize, height: lightSize)
                    .overlay(
                        Circle()
                            .stroke(Color.gray.opacity(0.25), lineWidth: 1)
                    )
                    .shadow(color: statusColor.opacity(0.4), radius: 3, x: 0, y: 1)
                    .padding(.leading, horizontalPadding)
                    .padding(.trailing, horizontalPadding)
            }
            .padding(.vertical, verticalPadding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.gray.opacity(0.13), lineWidth: lineWidth)
            )
            .shadow(color: .black.opacity(0.045),
                    radius: isIpad ? 7 : 4, x: 0, y: 2)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
    }
}
