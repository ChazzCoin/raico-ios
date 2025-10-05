//
//  CoreInputs.swift
//  CM Transportation
//
//  Created by Charles Romeo on 4/21/24.
//

import Foundation
import SwiftUI


// MASTER -> Toggle-able.
public struct CoreInputText : View {
    @State public var label: String = ""
    @Binding public var text: String
    @Binding public var isEdit: Bool
    
    public init(label: String, text: Binding<String>, isEdit: Binding<Bool>) {
        self.label = label
        self._text = text
        self._isEdit = isEdit
    }
    
    public var body: some View {
        if !isEdit {
            TextLabel(label, text: text)
        } else {
            CoreTextField(label, text: $text)
        }
    }
}

// Edit Mode.
public struct CoreTextField: View {
    @Binding var text: String
    var onChange: (String) -> Void
    var placeholder: String = ""
    @Binding var isEditable: Bool // Add this line to bind an external state for edit/view mode.
    @Environment(\.colorScheme) var colorScheme

    public init(_ placeholder: String, text: Binding<String>, isEditable: Binding<Bool>, onChange: @escaping (String) -> Void = { _ in }) {
        self._text = text
        self._isEditable = isEditable // Initialize it here.
        self.placeholder = placeholder
        self.onChange = onChange
    }
    
    public init(_ placeholder: String, text: Binding<String>, onChange: @escaping (String) -> Void = { _ in }) {
        self._text = text
        self._isEditable = .constant(true) // Initialize it here.
        self.placeholder = placeholder
        self.onChange = onChange
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            
            TextField("", text: $text)
                .font(.headline)
                .padding()
//                .background(Color.gray.opacity(0.2))
                .cornerRadius(10)
                .overlay(
                    HStack {
                        Spacer()
                        if !text.isEmpty && isEditable {
                            Image(systemName: "multiply.circle.fill")
                                .foregroundColor(.gray)
                                .padding(.trailing, 15)
                                .onTapGesture {
                                    self.text = ""
                                }.zIndex(10.0)
                        }
                    }
                )
                .transition(.scale)
                .animation(.easeInOut, value: text)
                .onChange(of: text) { newValue in
                    onChange(newValue) // Call onChange when text changes
                }
                
            
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(.gray)
                    .padding(.leading, 15)
                    .transition(.move(edge: .leading))
            }
        }
    }
}
