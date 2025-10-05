//
//  VsiScannerField.swift
//  VSI
//
//  Created by Charles Romeo on 9/15/25.
//

import SwiftUI

struct VsiTextFieldWithScanner: View {
    let label: String
    @Binding var text: String
    var minHeight: CGFloat = 44
    var maxHeight: CGFloat = 150
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var leadingIcon: Image? = nil

    @FocusState private var isFocused: Bool
    @State private var isPresentingSheet = false
    @State private var dynamicHeight: CGFloat = 44
    @State private var copied: Bool = false
    
    // MARK: - Device Adaptation
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    var actionButtonSize: CGFloat { isIpad ? 36 : 28 }
    var actionIconSize: CGFloat { isIpad ? 20 : 16 }
    var trailingPadding: CGFloat { isIpad ? 12 : 6 }
    var font: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 6) {
            // Label
            Text(label)
                .font(isIpad ? .title3.weight(.bold) : .headline)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)

            HStack(alignment: .top, spacing: 0) {
                if let icon = leadingIcon {
                    icon
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: isIpad ? 24 : 18, height: isIpad ? 24 : 18)
                        .foregroundColor(.gray)
                        .padding(.leading, isIpad ? 16 : 10)
                        .padding(.trailing, 4)
                }
                
                // Expandable TextEditor
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $text)
                        .frame(height: dynamicHeight)
                        .scrollContentBackground(.hidden)
                        .padding(.vertical, isIpad ? 14 : 10)
                        .padding(.horizontal, isIpad ? 14 : 10)
                        .focused($isFocused)
                        .disableAutocorrection(true)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                        .font(font)
                        .background(GeometryReader { _ in
                            Color.clear.onChange(of: text) { _ in
                                recalcHeight()
                            }
                        })
                    
                    if text.isEmpty {
                        Text("Enter text…")
                            .foregroundColor(.gray)
                            .padding(.horizontal, isIpad ? 20 : 14)
                            .padding(.vertical, isIpad ? 18 : 12)
                            .allowsHitTesting(false)
                    }
                }

                Spacer(minLength: 0)

                // Vertical stack of action buttons (Scanner + Copy)
                VStack(spacing: 8) {
                    // Scanner button
                    Button {
                        isFocused = false
                        isPresentingSheet = true
                    } label: {
                        actionCircle(systemName: "text.viewfinder")
                    }

                    // Copy button
                    Button {
                        if !text.isEmpty {
                            UIPasteboard.general.string = text
                            withAnimation {
                                copied = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                withAnimation { copied = false }
                            }
                        }
                    } label: {
                        actionCircle(systemName: "doc.on.doc")
                    }
                }
                .padding(.top)
                .padding(.bottom)
                .padding(.trailing, trailingPadding)
            }
            .background(
                RoundedRectangle(cornerRadius: isIpad ? 16 : 10, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: isIpad ? 16 : 10, style: .continuous)
                    .stroke(isFocused ? Color.accentColor : Color.gray.opacity(0.13),
                            lineWidth: isIpad ? 2.0 : 1.3)
            )
            .shadow(color: .black.opacity(0.045),
                    radius: isIpad ? 7 : 4, x: 0, y: 2)
            .animation(.easeOut(duration: 0.16), value: isFocused)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .overlay(alignment: .bottomTrailing) {
            if copied {
                Text("Copied ✅")
                    .font(.caption2)
                    .padding(6)
                    .background(.ultraThinMaterial)
                    .cornerRadius(8)
                    .padding(.trailing, trailingPadding + 4)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .sheet(isPresented: $isPresentingSheet) {
            VStack {
                TextScannerView { scanned in
                    self.text = scanned
                    recalcHeight()
                    self.isPresentingSheet = false
                }
            }
            .presentationDetents([.fraction(1)])
        }
        .onAppear { recalcHeight() }
    }
    
    // MARK: - Action Circle Button Style
    private func actionCircle(systemName: String) -> some View {
        ZStack {
            Circle()
                .fill(Color.accentColor.opacity(0.12))
                .frame(width: actionButtonSize, height: actionButtonSize)
            Image(systemName: systemName)
                .resizable()
                .scaledToFit()
                .frame(width: actionIconSize, height: actionIconSize)
                .foregroundColor(.accentColor)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Dynamic Height Calculation
    private func recalcHeight() {
        let uiFont = isIpad ? UIFont.systemFont(ofSize: 22, weight: .medium)
                            : UIFont.systemFont(ofSize: 16, weight: .medium)
        let attributes = [NSAttributedString.Key.font: uiFont]
        let bounding = NSString(string: text.isEmpty ? " " : text)
            .boundingRect(
                with: CGSize(width: UIScreen.main.bounds.width * 0.7,
                             height: .greatestFiniteMagnitude),
                options: .usesLineFragmentOrigin,
                attributes: attributes,
                context: nil
            )
        let newHeight = min(max(minHeight, bounding.height + 28), maxHeight)
        if abs(newHeight - dynamicHeight) > 1 {
            dynamicHeight = newHeight
        }
    }
}

struct VsiTextFieldWithScanner2: View {
    let label: String
    @Binding var text: String
    var minHeight: CGFloat = 44
    var maxHeight: CGFloat = 150
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .sentences
    var leadingIcon: Image? = nil

    @FocusState private var isFocused: Bool
    @State private var isPresentingSheet = false
    @State private var dynamicHeight: CGFloat = 44
    
    // MARK: - Device Adaptation
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    var scanButtonSize: CGFloat { isIpad ? 36 : 28 }
    var scanIconSize: CGFloat { isIpad ? 20 : 16 }
    var trailingPadding: CGFloat { isIpad ? 12 : 6 }
    var font: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 6) {
            // Label
            Text(label)
                .font(isIpad ? .title3.weight(.bold) : .headline)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)

            HStack(alignment: .top, spacing: 0) {
                if let icon = leadingIcon {
                    icon
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: isIpad ? 24 : 18, height: isIpad ? 24 : 18)
                        .foregroundColor(.gray)
                        .padding(.leading, isIpad ? 16 : 10)
                        .padding(.trailing, 4)
                }
                
                // Expandable TextEditor
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $text)
                        .frame(height: dynamicHeight)
                        .scrollContentBackground(.hidden)
                        .padding(.vertical, isIpad ? 14 : 10)
                        .padding(.horizontal, isIpad ? 14 : 10)
                        .focused($isFocused)
                        .disableAutocorrection(true)
                        .keyboardType(keyboardType)
                        .textInputAutocapitalization(autocapitalization)
                        .font(font)
                        .background(GeometryReader { proxy in
                            Color.clear.onChange(of: text) { _ in
                                recalcHeight()
                            }
                        })
                    
                    if text.isEmpty {
                        Text("Enter text...")
                            .foregroundColor(.gray)
                            .padding(.horizontal, isIpad ? 20 : 14)
                            .padding(.vertical, isIpad ? 18 : 12)
                            .allowsHitTesting(false)
                    }
                }

                Spacer(minLength: 0)

                // Scanner button
                Button {
                    isFocused = false
                    isPresentingSheet = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color.accentColor.opacity(0.12))
                            .frame(width: scanButtonSize, height: scanButtonSize)
                        Image(systemName: "text.viewfinder")
                            .resizable()
                            .scaledToFit()
                            .frame(width: scanIconSize, height: scanIconSize)
                            .foregroundColor(.accentColor)
                    }.padding()
                }
                .buttonStyle(.plain)
                .padding(.trailing, trailingPadding)
            }
            .background(
                RoundedRectangle(cornerRadius: isIpad ? 16 : 10, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: isIpad ? 16 : 10, style: .continuous)
                    .stroke(isFocused ? Color.accentColor : Color.gray.opacity(0.13),
                            lineWidth: isIpad ? 2.0 : 1.3)
            )
            .shadow(color: .black.opacity(0.045),
                    radius: isIpad ? 7 : 4, x: 0, y: 2)
            .animation(.easeOut(duration: 0.16), value: isFocused)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .sheet(isPresented: $isPresentingSheet) {
            VStack {
                TextScannerView { scanned in
                    self.text = scanned
                    recalcHeight()
                    self.isPresentingSheet = false
                }
            }
            .presentationDetents([.fraction(1)])
        }
        .onAppear { recalcHeight() }
    }
    
    // MARK: - Dynamic Height Calculation
    private func recalcHeight() {
        let uiFont = isIpad ? UIFont.systemFont(ofSize: 22, weight: .medium)
                            : UIFont.systemFont(ofSize: 16, weight: .medium)
        let attributes = [NSAttributedString.Key.font: uiFont]
        let bounding = NSString(string: text.isEmpty ? " " : text)
            .boundingRect(
                with: CGSize(width: UIScreen.main.bounds.width * 0.7,
                             height: .greatestFiniteMagnitude),
                options: .usesLineFragmentOrigin,
                attributes: attributes,
                context: nil
            )
        let newHeight = min(max(minHeight, bounding.height + 28), maxHeight) // padding added
        if abs(newHeight - dynamicHeight) > 1 {
            dynamicHeight = newHeight
        }
    }
}
