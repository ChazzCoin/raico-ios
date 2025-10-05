//
//  VsiTextField.swift
//  VSI
//
//  Created by Charles Romeo on 7/27/25.
//

import SwiftUI

struct VsiTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    @Binding var isEditable: Bool
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var isSecure: Bool = false
    var leadingIcon: Image? = nil
    var onCommit: (() -> Void)? = nil

    @FocusState private var isFocused: Bool
    
    // MARK: - Device Detection
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    var labelFont: Font { isIpad ? .title3.weight(.bold) : .headline }
    var fieldFont: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    var verticalPadding: CGFloat { isIpad ? 16 : 10 }
    var horizontalPadding: CGFloat { isIpad ? 16 : 10 }
    var iconSize: CGFloat { isIpad ? 24 : 18 }
    var cornerRadius: CGFloat { isIpad ? 16 : 10 }
    var lineWidth: CGFloat { isIpad ? 2.0 : 1.3 }

    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 6) {
            Text(label)
                .font(labelFont)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)
                .accessibilityLabel(label)

            HStack(spacing: 0) {
                if let icon = leadingIcon {
                    icon
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: iconSize, height: iconSize)
                        .foregroundColor(.gray)
                        .padding(.leading, horizontalPadding)
                        .padding(.trailing, 4)
                }
                Group {
                    if isSecure {
                        SecureField(placeholder, text: $text, onCommit: {
                            onCommit?()
                        })
                        .foregroundColor(.primary)
                        .textContentType(.password)
                    } else {
                        TextField(placeholder, text: $text, onCommit: {
                            onCommit?()
                        })
                        .foregroundColor(.primary)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                    }
                }
                .padding(.vertical, verticalPadding)
                .padding(.horizontal, horizontalPadding)
                .focused($isFocused)
                .disableAutocorrection(true)
                .font(fieldFont)
            }
            .disabled(!isEditable)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(isFocused ? Color.accentColor : Color.gray.opacity(0.13), lineWidth: lineWidth)
            )
            .shadow(color: .black.opacity(0.045), radius: isIpad ? 7 : 4, x: 0, y: 2)
            .animation(.easeOut(duration: 0.16), value: isFocused)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
    }
}
