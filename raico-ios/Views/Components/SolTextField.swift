//
//  ModernTextField.swift
//  Ludi Boards
//
//  Created by Charles Romeo on 1/12/24.
//

import Foundation
import SwiftUI
import RealmSwift

struct EditableTextField : View {
    @State var label: String
    @Binding var text: String
    @Binding var isEdit: Bool
    
    var body: some View {
        if !isEdit {
            TextLabel(label, text: text)
        } else {
            SolTextField(label, text: $text)
        }
    }
}
struct EditableNumberLetterPicker: View {
    @State var label: String
    @Binding var selection: String
    @Binding var isEdit: Bool
    
    // Generate an array of capitalized letters A to Z
    private let items: [String] = (65...90).map { String(UnicodeScalar($0)!) }

    var body: some View {
        if !isEdit {
            TextLabel(label, text: selection)
        } else {
            Picker(label, selection: $selection) {
                ForEach(items, id: \.self) { item in
                    Text(item).tag(item)
                }
            }
            .pickerStyle(MenuPickerStyle()) // Improve UI
        }
    }
}


struct EditableStoragePicker : View {
    @State var selection: String
    @Binding var isEdit: Bool
    
    var body: some View {
        if !isEdit {
            TextLabel("Storage Location", text: selection)
        } else {
            Picker("Storage Location", selection: $selection) {
                ForEach(StorageType.allCases, id: \.self) { type in
                    Text(type.rawValue.capitalized)
                }
            }
        }
    }
}

struct PartTypePicker : View {
    @Binding var selection: String
    @Binding var isEdit: Bool
    @State var label: String = "SKU"
    @ObservedResults(PartItem.self) var allPartItems

    
    var body: some View {
        if !isEdit {
            TextLabel(label, text: selection)
        } else {
            Picker(label, selection: $selection) {
                ForEach(loadSkus(), id: \.self) { item in
                    Text("\(item)").tag(item)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .onAppear() {
                
            }
        }
    }
    
    private func loadSkus() -> [String] {
        var skus: [String] = []
        for item in allPartItems {
            let sku = item.partSku
            if !skus.contains(sku) {
                skus.append(sku)
            }
        }
        return skus
    }
}


struct EditablePicker : View {
    @State var label: String
    @State var selection: String
    @State var items: [String]
    @Binding var isEdit: Bool
    
    var body: some View {
        if !isEdit {
            TextLabel(label, text: selection)
        } else {
            Picker(label, selection: $selection) {
                ForEach(items, id: \.self) { item in
                    Text("\(item)").tag(item)
                }
            }
        }
    }
}

struct TextLabel: View {
    var title: String
    var subtitle: String
    
    init(_ title: String, text: String) {
        self.title = title
        self.subtitle = text
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(title)
                .foregroundColor(.blue) 
                .padding(.trailing)
            Spacer()
            Text(subtitle)
        }
    }
}

struct TextLabelInput: View {
    var title: String
    var subtitle: String
    
    init(_ title: String, text: String) {
        self.title = title
        self.subtitle = text
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(title)
                .foregroundColor(.blue)
                .padding(.trailing)
            Spacer()
            Text(subtitle)
        }
    }
}

struct TextLabelToggle: View {
    var label: String
    var subtitle: String
    @Binding var isOn: Bool
    
    init(_ label: String, text: String, isOn: Binding<Bool>) {
        self.label = label
        self.subtitle = text
        self._isOn = isOn
    }
    
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Text(label)
                .padding(.trailing)
            Spacer()
            Text(subtitle)
            Toggle("", isOn: $isOn)
                .frame(width: 50)
        }
    }
}

struct SolTextField: View {
    var title: String
    @Binding var text: String
    var onChange: (String) -> Void
    @Binding var isEditable: Bool // Add this line to bind an external state for edit/view mode.
    @Environment(\.colorScheme) var colorScheme

    init(_ title: String, text: Binding<String>, isEditable: Binding<Bool>, onChange: @escaping (String) -> Void = { _ in }) {
        self.title = title
        self._text = text
        self._isEditable = isEditable // Initialize it here.
        self.onChange = onChange
    }
    
    init(_ title: String, text: Binding<String>, onChange: @escaping (String) -> Void = { _ in }) {
        self.title = title
        self._text = text
        self._isEditable = .constant(true) // Initialize it here.
        self.onChange = onChange
    }

    var body: some View {
        HStack {
            Text(title)
                .foregroundColor(.blue)
            Spacer().padding()
            Spacer().padding()
//            Spacer().padding()
//            NumberInputView(title, number: $text)
            TextField(title, text: $text)
//                .frame(maxWidth: 150)
        }
    }
}
struct NumberInputView: View {
    @State public var placeholder: String
    @Binding public var number: String
    public let numberFormatter: NumberFormatter
    
    
    init(_ placeholder: String, number: Binding<String>) {
        self.placeholder = placeholder
        self._number = number
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2  // Adjust based on your needs
        self.numberFormatter = formatter
    }

    var body: some View {
        TextField(placeholder, text: $number)
            .frame(maxWidth: 125)
            .keyboardType(.decimalPad)
            .onChange(of: number) { newValue in
                let filtered = newValue.filter { "0123456789.".contains($0) }
                if filtered != newValue {
                    self.number = filtered
                }
            }
//            .padding()
//            .overlay(
//                RoundedRectangle(cornerRadius: 10)
//                    .stroke(Color.gray, lineWidth: 1)
//            )
//            .padding(.horizontal, 20)
    }
}

struct SolNumberField: View {
    @Binding var number: Double
    var placeholder: String
    var formatter: NumberFormatter
    var onChange: (Double) -> Void

    init(_ placeholder: String, number: Binding<Double>, formatter: NumberFormatter = NumberFormatter(), onChange: @escaping (Double) -> Void = { _ in }) {
        self._number = number
        self.placeholder = placeholder
        self.formatter = formatter
        self.onChange = onChange

        // Configure the number formatter as needed (e.g., for decimal numbers, currency, etc.)
        self.formatter.numberStyle = .decimal
        self.formatter.minimumFractionDigits = 0 // Adjust as needed
        self.formatter.maximumFractionDigits = 2 // Adjust as needed
    }

    var body: some View {
        ZStack(alignment: .leading) {
            TextField("", value: $number, formatter: formatter)
                .padding(15)
                .background(Color.black)
                .foregroundColor(.white)
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.4), radius: 5, x: 0, y: 2)
                .keyboardType(.decimalPad)
                .overlay(
                    HStack {
                        Spacer()
                        if number != 0 {
                            Image(systemName: "multiply.circle.fill")
                                .foregroundColor(.gray)
                                .padding(.trailing, 15)
                                .onTapGesture {
                                    self.number = 0
                                }
                                .zIndex(10.0)
                        }
                    }
                )
                .transition(.scale)
                .animation(.easeInOut, value: number)
                .onChange(of: number) { newValue in
                    self.onChange(newValue)
                }

            if number == 0 {
                Text(placeholder)
                    .foregroundColor(.gray)
                    .padding(.leading, 15)
                    .transition(.move(edge: .leading))
            }
        }
    }
}

struct VsiTextEditor: View {
    @Binding var text: String
    var placeholder: String
    var title: String
    var color: Color
    @Binding var isEdit: Bool
    @Binding var border: Color
    @Environment(\.colorScheme) var colorScheme
    
    init(_ placeholder: String, text: Binding<String>, color: Color = .white) {
        self._text = text
        self.placeholder = placeholder
        self.title = placeholder
        self.color = color
        self._isEdit = .constant(false)
        self._border = .constant(.gray)
    }
    
    init(_ placeholder: String, text: Binding<String>, color: Color = .white, isEdit: Binding<Bool>) {
        self._text = text
        self.placeholder = placeholder
        self.title = placeholder
        self.color = color
        self._isEdit = isEdit
        self._border = .constant(.gray)
    }
    
    init(_ placeholder: String, text: Binding<String>, color: Color = .white, isEdit: Binding<Bool>, border: Binding<Color>) {
        self._text = text
        self.placeholder = placeholder
        self.title = placeholder
        self.color = color
        self._isEdit = isEdit
        self._border = border
    }

    var body: some View {
        
        if !isEdit {
            TextLabel(self.title, text: text)
        } else {
            VStack {
                
                AlignLeft {
                    Text(placeholder)
                        .foregroundColor(.blue)
                }
               
                ZStack(alignment: .topLeading) {
                    
                    TextEditor(text: $text)
                        .padding(10)
                        .animation(.easeInOut, value: text)
                    
                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.gray)
                            .padding(.top, 15)
                            .padding(.leading, 20)
                            .transition(.move(edge: .leading))
                    }

                }
                .border(self.border, width: 2)
                .overlay(
                   RoundedRectangle(cornerRadius: 10)
                    .stroke(getForegroundGradient(colorScheme), lineWidth: 1)
                )
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.5), radius: 3, x: 0, y: 0)
            }
            .frame(minHeight: 125)
            .padding(.top)
            
        }
        
        
    }
}

struct MsbTextEditor: View {
    @Binding var text: String
    var placeholder: String
    var title: String
    var color: Color
    @Binding var isEdit: Bool
    @Environment(\.colorScheme) var colorScheme
    
    

    init(_ placeholder: String, text: Binding<String>, color: Color = .white) {
        self._text = text
        self.placeholder = placeholder
        self.title = placeholder
        self.color = color
        self._isEdit = .constant(false)
    }
    
    init(_ placeholder: String, text: Binding<String>, color: Color = .white, isEdit: Binding<Bool>) {
        self._text = text
        self.placeholder = placeholder
        self.title = placeholder
        self.color = color
        self._isEdit = isEdit
    }

    var body: some View {
        
        if !isEdit {
            TextLabel(self.title, text: text)
        } else {
            VStack {
                
                AlignLeft {
                    Text(placeholder)
                        .foregroundColor(.blue)
                }
               
                ZStack(alignment: .topLeading) {
                    
                    TextEditor(text: $text)
                        .padding(10)
                        .animation(.easeInOut, value: text)
                        
                    
                    if text.isEmpty {
                        Text(placeholder)
                            .foregroundColor(.gray)
                            .padding(.top, 15)
                            .padding(.leading, 20)
                            .transition(.move(edge: .leading))
                    }

                }
                .border(.red, width: 2)
                .overlay(
                   RoundedRectangle(cornerRadius: 10)
                    .stroke(getForegroundGradient(colorScheme), lineWidth: 1)
                )
                .cornerRadius(10)
                .shadow(color: .gray.opacity(0.5), radius: 3, x: 0, y: 0)
            }
            .frame(minHeight: 125)
            .padding(.top)
            
        }
        
        
    }
}
struct AlignLeft<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        HStack {
            content()
            Spacer()
        }
    }
}

struct AlignRight<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        HStack {
            Spacer()
            content()
        }
    }
}

struct AlignCenter<Content: View>: View {
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        HStack {
            Spacer()
            content()
            Spacer()
        }
    }
}
