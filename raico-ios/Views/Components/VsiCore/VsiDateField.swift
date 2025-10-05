//
//  VsiDateField.swift
//  VSI
//
//  Created by Charles Romeo on 9/16/25.
//

import SwiftUI

struct VsiDateField: View {
    let label: String
    @Binding var text: String   // ISO8601 string
    @Binding var isEditable: Bool
    var leadingIcon: Image? = Image(systemName: "calendar")
    
    @FocusState private var isFocused: Bool
    @State private var showPicker = false
    @State private var selectedDate: Date = Date()
    
    // MARK: - Device Detection
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    // MARK: - Dynamic Sizing
    var labelFont: Font { isIpad ? .title3.weight(.bold) : .headline }
    var fieldFont: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    var verticalPadding: CGFloat { isIpad ? 16 : 10 }
    var horizontalPadding: CGFloat { isIpad ? 16 : 10 }
    var iconSize: CGFloat { isIpad ? 24 : 18 }
    var cornerRadius: CGFloat { isIpad ? 16 : 10 }
    var lineWidth: CGFloat { isIpad ? 2.0 : 1.3 }
    
    // MARK: - Helpers
    private var displayText: String {
        if let date = DateTimeTools.date(from: text) {
            return DateTimeTools.toDisplayText(fromTimestamp: text)
        } else {
            return "Select date"
        }
    }
    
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
                
                Text(displayText)
                    .foregroundColor(.primary)
                    .padding(.vertical, verticalPadding)
                    .padding(.horizontal, horizontalPadding)
                    .font(fieldFont)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onTapGesture {
                        if isEditable {
                            showPicker = true
                        }
                    }
                
                Spacer(minLength: 0)
                
                if isEditable {
                    Button {
                        showPicker = true
                    } label: {
                        Image(systemName: "chevron.down.circle.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: iconSize, height: iconSize)
                            .foregroundColor(.accentColor)
                            .padding(.trailing, horizontalPadding)
                    }
                    .buttonStyle(.plain)
                }
            }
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
                    radius: isIpad ? 7 : 4,
                    x: 0, y: 2)
            .animation(.easeOut(duration: 0.16), value: isFocused)
        }
        .padding(.vertical, isIpad ? 10 : 4)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
        .sheet(isPresented: $showPicker) {
            VStack {
                DatePicker(
                    "Select Date & Time",
                    selection: $selectedDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .datePickerStyle(.wheel)
                .labelsHidden()
                .padding()
                
                Button("Set Date") {
                    text = DateTimeTools.parse(date: selectedDate) // Save ISO8601 string
                    showPicker = false
                }
                .buttonStyle(.borderedProminent)
                .padding()
            }
            .presentationDetents([.fraction(0.4), .medium])
        }
        .onAppear {
            if let existingDate = DateTimeTools.date(from: text) {
                selectedDate = existingDate
            }
        }
    }
}
