import SwiftUI


struct VsiPickerFieldString: View {
    let label: String
    let placeholder: String
    @Binding var selection: String
    var items: [String]
    var leadingIcon: Image? = nil
    var isEditMode: Bool = true
    var unsetValue: String = "" // or "--Select--" if that's your "no selection"
    
    // Device detection
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    // Dynamic sizing
    var labelFont: Font { isIpad ? .title3.weight(.bold) : .headline }
    var fieldFont: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    var verticalPadding: CGFloat { isIpad ? 16 : 10 }
    var horizontalPadding: CGFloat { isIpad ? 16 : 10 }
    var iconSize: CGFloat { isIpad ? 24 : 18 }
    var cornerRadius: CGFloat { isIpad ? 16 : 10 }
    var lineWidth: CGFloat { isIpad ? 2.0 : 1.3 }
    
    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 7) {
            Text(label)
                .font(labelFont)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)
            
            if isEditMode {
                Menu {
                    ForEach(items, id: \.self) { item in
                        Button(action: { selection = item }) {
                            Text(item)
                            if item == selection {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                } label: {
                    HStack {
                        if let icon = leadingIcon {
                            icon
                                .resizable()
                                .frame(width: iconSize, height: iconSize)
                                .foregroundColor(.gray)
                                .padding(.leading, horizontalPadding)
                                .padding(.trailing, 4)
                        }
                        Text(
                            selection.isEmpty || selection == unsetValue
                                ? placeholder
                                : selection
                        )
                        .foregroundColor((selection.isEmpty || selection == unsetValue) ? .gray.opacity(0.7) : .primary)
                        .padding(.vertical, verticalPadding)
                        .padding(.horizontal, horizontalPadding)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(.gray)
                            .padding(.trailing, horizontalPadding)
                    }
                    .font(fieldFont)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.gray.opacity(0.12), lineWidth: lineWidth)
                    )
                    .shadow(color: .black.opacity(0.03), radius: isIpad ? 7 : 4, x: 0, y: 2)
                }
            } else {
                HStack {
                    if let icon = leadingIcon {
                        icon
                            .resizable()
                            .frame(width: iconSize, height: iconSize)
                            .foregroundColor(.gray)
                            .padding(.leading, horizontalPadding)
                            .padding(.trailing, 4)
                    }
                    Text(
                        selection.isEmpty || selection == unsetValue
                            ? placeholder
                            : selection
                    )
                    .foregroundColor((selection.isEmpty || selection == unsetValue) ? .gray.opacity(0.7) : .primary)
                    .padding(.vertical, verticalPadding)
                    .padding(.horizontal, horizontalPadding)
                    Spacer()
                }
                .font(fieldFont)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.gray.opacity(0.12), lineWidth: lineWidth)
                )
                .shadow(color: .black.opacity(0.03), radius: isIpad ? 7 : 4, x: 0, y: 2)
            }
        }
        .padding(.vertical, isIpad ? 10 : 6)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
    }
}




struct VsiPickerFieldInt: View {
    let label: String
    let placeholder: String
    @Binding var selection: Int
    var items: [Int]
    var leadingIcon: Image? = nil
    var isEditMode: Bool = true
    var unsetValue: Int = 0 // Or -1 if that's your "no selection"
    
    // Device detection
    var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    // Dynamic sizing
    var labelFont: Font { isIpad ? .title3.weight(.bold) : .headline }
    var fieldFont: Font { isIpad ? .system(size: 22, weight: .medium) : .system(size: 16, weight: .medium) }
    var verticalPadding: CGFloat { isIpad ? 16 : 10 }
    var horizontalPadding: CGFloat { isIpad ? 16 : 10 }
    var iconSize: CGFloat { isIpad ? 24 : 18 }
    var cornerRadius: CGFloat { isIpad ? 16 : 10 }
    var lineWidth: CGFloat { isIpad ? 2.0 : 1.3 }
    
    var body: some View {
        VStack(alignment: .leading, spacing: isIpad ? 10 : 7) {
            Text(label)
                .font(labelFont)
                .foregroundColor(.accentColor)
                .padding(.leading, 2)
            
            if isEditMode {
                Menu {
                    ForEach(items, id: \.self) { item in
                        Button(action: { selection = item }) {
                            Text(String(item))
                            if item == selection {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                } label: {
                    HStack {
                        if let icon = leadingIcon {
                            icon
                                .resizable()
                                .frame(width: iconSize, height: iconSize)
                                .foregroundColor(.gray)
                                .padding(.leading, horizontalPadding)
                                .padding(.trailing, 4)
                        }
                        Text(
                            selection == unsetValue
                                ? placeholder
                                : String(selection)
                        )
                        .foregroundColor(selection == unsetValue ? .gray.opacity(0.7) : .primary)
                        .padding(.vertical, verticalPadding)
                        .padding(.horizontal, horizontalPadding)
                        Spacer()
                        Image(systemName: "chevron.down")
                            .foregroundColor(.gray)
                            .padding(.trailing, horizontalPadding)
                    }
                    .font(fieldFont)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .fill(Color(.secondarySystemBackground))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.gray.opacity(0.12), lineWidth: lineWidth)
                    )
                    .shadow(color: .black.opacity(0.03), radius: isIpad ? 7 : 4, x: 0, y: 2)
                }
            } else {
                HStack {
                    if let icon = leadingIcon {
                        icon
                            .resizable()
                            .frame(width: iconSize, height: iconSize)
                            .foregroundColor(.gray)
                            .padding(.leading, horizontalPadding)
                            .padding(.trailing, 4)
                    }
                    Text(
                        selection == unsetValue
                            ? placeholder
                            : String(selection)
                    )
                    .foregroundColor(selection == unsetValue ? .gray.opacity(0.7) : .primary)
                    .padding(.vertical, verticalPadding)
                    .padding(.horizontal, horizontalPadding)
                    Spacer()
                }
                .font(fieldFont)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(Color.gray.opacity(0.12), lineWidth: lineWidth)
                )
                .shadow(color: .black.opacity(0.03), radius: isIpad ? 7 : 4, x: 0, y: 2)
            }
        }
        .padding(.vertical, isIpad ? 10 : 6)
        .padding(.horizontal, 0)
        .accessibilityElement(children: .combine)
    }
}
