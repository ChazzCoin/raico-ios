//
//
//  VSI Transportation
//
//  Created by Charles Romeo on 2/26/24.
//

import Foundation
import SwiftUI


// Custom Picker for Editable Selection
struct EditableBasePicker: View {
    @State var label: String
    @Binding var selection: String
    @Binding var isEdit: Bool
    var items: [String]

    var body: some View {
        if !isEdit {
            TextLabel(label, text: selection)
        } else {
            Picker(label, selection: $selection) {
                ForEach(items, id: \.self) { item in
                    Text(item).tag(item)
                }
            }
            .pickerStyle(MenuPickerStyle()) // Better UI experience
        }
    }
}
struct EditableBaseIntPicker: View {
    @State var label: String
    @Binding var selection: Int
    @Binding var isEdit: Bool
    var items: [Int]

    var body: some View {
        if !isEdit {
            TextLabel(label, text: String(selection))
        } else {
            Picker(label, selection: $selection) {
                ForEach(items, id: \.self) { item in
                    Text(String(item)).tag(item)
                }
            }
            .pickerStyle(MenuPickerStyle()) // Better UI experience
        }
    }
}
/// 1️⃣ **Custom Picker for Place** (Free-text Entry)
struct PlacePicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    var body: some View {
        EditableBasePicker(label: "Place", selection: $selection, isEdit: $isEdit, items: [])
    }
}

/// 2️⃣ **Custom Picker for Aisle** (Predefined Warehouse Aisles A-Z)
struct AislePicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    private let aisles: [String] = (65...90).map { String(UnicodeScalar($0)!) } // A-Z

    var body: some View {
        EditableBasePicker(label: "Aisle", selection: $selection, isEdit: $isEdit, items: aisles)
        
        
    }
}

/// 3️⃣ **Custom Picker for Shelf** (Numbered Shelves 1-100)
struct ShelfPicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    private let shelves: [String] = (1...100).map { String($0) } // 1 to 100

    var body: some View {
        EditableBasePicker(label: "Shelf", selection: $selection, isEdit: $isEdit, items: shelves)
    }
}

/// 4️⃣ **Custom Picker for Row** (Numbered Rows 1-50)
struct RowPicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    private let rows: [String] = (1...50).map { String($0) } // 1 to 50

    var body: some View {
        EditableBasePicker(label: "Row", selection: $selection, isEdit: $isEdit, items: rows)
    }
}

/// 5️⃣ **Custom Picker for Letter** (Capital Letters A-Z)
struct LetterPicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    private let letters: [String] = (65...90).map { String(UnicodeScalar($0)!) } // A-Z

    var body: some View {
        EditableBasePicker(label: "Letter", selection: $selection, isEdit: $isEdit, items: letters)
    }
}

/// 6️⃣ **Custom Picker for Quantity** (Number of Items in Stock, 0-1000)
struct QuantityPicker: View {
    @Binding var selection: Int
    @Binding var isEdit: Bool

    private let quantities: [Int] = (0...1000).map { $0 } // 0 to 1000

    var body: some View {
//        EditableBaseIntPicker(label: "Quantity", selection: $selection, isEdit: $isEdit, items: quantities)
        VsiPickerFieldInt(
            label: "Quantity",
            placeholder: "How many do you have?",
            selection: $selection,
            items: quantities,
            leadingIcon: Image(systemName: "number.circle"),
            isEditMode: isEdit
        )
        .padding(.horizontal)
    }
}

/// 7️⃣ **Custom Picker for Price** (Predefined Price Ranges or Custom Entry)
struct PricePicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    private let prices: [String] = ["$0.00", "$1.00", "$5.00", "$10.00", "$20.00", "$50.00", "$100.00", "$500.00", "$1000.00"]

    var body: some View {
        EditableBasePicker(label: "Price", selection: $selection, isEdit: $isEdit, items: prices)
    }
}

/// 8️⃣ **Custom Picker for Amount** (Custom Entry for Total Amount)
struct AmountPicker: View {
    @Binding var selection: String
    @Binding var isEdit: Bool

    var body: some View {
        EditableBasePicker(label: "Amount", selection: $selection, isEdit: $isEdit, items: [])
    }
}






