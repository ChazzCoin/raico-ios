import SwiftUI
import RealmSwift

struct VsiPartProfile: View {
    @Binding var isShowing: Bool
    @StateObject private var viewModel: PartItemObject

    @AppStorage("debugModeIsOn") private var debugModeIsOn: Bool = false
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""

    private let quantities: [Int] = Array(0...1000)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @AppStorage("partQuantityAutoSave") var autoSaveIsOn: Bool = false
    @State var showToast: Bool = false
    
    private var isPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    private var isWide: Bool {
        horizontalSizeClass == .regular
    }

    // --- Custom initializer so we can inject UUID and bind
    init(partUUID: String = "new", isShowing: Binding<Bool>) {
        self._isShowing = isShowing
        self._viewModel = StateObject(wrappedValue: PartItemObject(partUUID: partUUID))
    }

    var body: some View {
        Form {
            Section(header: Text("Part Item Details").foregroundColor(self.viewModel.isEditMode ? .green : .LightCream)) {
                if viewModel.isLoading {
                    ZStack {
                        Color.black.opacity(0.28)
                            .ignoresSafeArea()
                            .transition(.opacity)
                        LoadingListView(message: "Loading…")
                            .zIndex(1)
                    }
                }
                
                AdaptivePartItemHeader(viewModel: viewModel, isPad: isPad, isWide: isWide, quantities: quantities)
                
                if self.viewModel.isEditMode {
                    HStack {
                        Spacer().padding()
                        QuantityCounter(value: $viewModel.quantity, range: 0...1000)
                            .disabled(!self.viewModel.isEditMode)
                    }
                }

            
                VsiDisclosureGroup(
                    title: "Storage: [ \(viewModel.storageType) ] - \(viewModel.place) - \(viewModel.aisle)",
                    icon: "archivebox.fill"
                ) {
                    VStack(alignment: .leading, spacing: 18) {
                        VsiPickerFieldString(
                            label: "Storage Type",
                            placeholder: "Where are you storing this?",
                            selection: $viewModel.storageType,
                            items: StorageType.toList,
                            leadingIcon: Image(systemName: "archivebox"),
                            isEditMode: viewModel.isEditMode
                        )
                        .padding(.horizontal)

                        VsiTextField(label: "Bin", placeholder: "Enter bin location", text: $viewModel.place, isEditable: $viewModel.isEditMode)
                            .disabled(!viewModel.isEditMode)
                        VsiTextField(label: "Aisle", placeholder: "Enter aisle location", text: $viewModel.aisle, isEditable: $viewModel.isEditMode)
                            .disabled(!viewModel.isEditMode)
                        VsiTextField(label: "Shelf", placeholder: "Enter shelf location", text: $viewModel.shelf, isEditable: $viewModel.isEditMode)
                            .disabled(!viewModel.isEditMode)
                        VsiTextField(label: "Row", placeholder: "Enter row location", text: $viewModel.row, isEditable: $viewModel.isEditMode)
                            .disabled(!viewModel.isEditMode)
                        VsiTextField(label: "Letter", placeholder: "Enter letter location", text: $viewModel.letter, isEditable: $viewModel.isEditMode)
                            .disabled(!viewModel.isEditMode)
                    }
                    .padding(.leading, 6)
                }

                VsiTextField(
                    label: "Manufacturer",
                    placeholder: "Enter manufacturer",
                    text: $viewModel.manufacturer, isEditable: $viewModel.isEditMode
                )
                
                VsiTextField(
                    label: "Primary Vendor",
                    placeholder: "Enter primary vendor",
                    text: $viewModel.vendor, isEditable: $viewModel.isEditMode
                )
                
                VsiTextField(label: "Details", placeholder: "Enter details", text: $viewModel.details, isEditable: $viewModel.isEditMode)
                    
            }
            
            Toggle("Is Active", isOn: $viewModel.isActive)
                .disabled(!self.viewModel.isEditMode)
            Toggle("Delete", isOn: $viewModel.isDeleted)
                .disabled(!self.viewModel.isEditMode)

            DisclosureGroup("System Info") {
                EditableTextField(label: "County Name", text: $currentCountyName, isEdit: .constant(false))
                EditableTextField(label: "County ID", text: $currentCountyId, isEdit: .constant(false))
                EditableTextField(label: "State", text: $currentState, isEdit: .constant(false))
            }

        }
        .toast(isPresented: $showToast, message: "Part Saved!")
        .navigationBarTitle("Part: \(viewModel.partName)")
        .navigationBarItems(trailing: HStack {
            VsiDropdownMenu(
                title: "More",
                systemImage: "ellipsis.circle",
                options: [
                    .init(
                        label: "New Part",
                        icon: "plus.circle.fill",
                        iconColor: Color.primary,
                        isActive: true,
                        action: {
                            
                        }),
                    .init(label: "Edit", icon: "plus.circle.fill", iconColor: .primary, isActive: !viewModel.isEditMode, action: {
                        hapticFeedback()
                        withAnimation {
                            viewModel.isEditMode = true
                        }
                    }),
                    .init(label: "Cancel", icon: "", iconColor: .primary, isActive: viewModel.isEditMode, action: {
                        hapticFeedback()
                        viewModel.isEditMode = false
                    }),
                    .init(label: "Save", icon: "", iconColor: .primary, isActive: viewModel.isEditMode, action: {
                        hapticFeedback()
                        viewModel.savePartItem() {
                            hapticFeedback()
                            showToast = true
                            self.viewModel.isEditMode = false
                        }
                    }),
                    .init(label: debugModeIsOn ? "DEBUG MODE IS ON" : "Cloud Connected", icon: debugModeIsOn ? "ladybug.fill" : "antenna.radiowaves.left.and.right", iconColor: debugModeIsOn ? .green : .SunsetOrange, isActive: debugModeIsOn, action: {
                    })
                    
                ]
            ).padding(.trailing)
        })
       
    }
}

/// Adaptive header for icon + main fields, horizontal for iPad/wide, vertical for iPhone
private struct AdaptivePartItemHeader: View {
    @ObservedObject var viewModel: PartItemObject
    var isPad: Bool
    var isWide: Bool
    let quantities: [Int]
    var body: some View {
        if isPad || isWide {
            VStack(spacing: 18) {
                HStack(alignment: .center) {
                    Image(systemName: "wrench")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                        .foregroundColor(.accentColor)
                        .padding(8)
                    Spacer()
                    VsiHeaderView(rows: [
                        .init(label: "Name", data: self.viewModel.partName, icon: "wrench.adjustable.fill"),
                        .init(label: "Part Number", data: self.viewModel.partSku, icon: "number.circle"),
                        .init(label: "Quantity", data: "\(self.viewModel.quantity)", icon: "list.number"),
                    ])
                }
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.accentColor.opacity(0.18), lineWidth: 1)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                )
                .padding(.vertical, 8)
                
                VStack(spacing: 8) {
                    AdaptiveFieldRow(
                        isPad: isPad,
                        isWide: isWide,
                        fields: [
                            AnyView(VsiTextField(
                                label: "Part #",
                                placeholder: "Part #",
                                text: $viewModel.partSku, isEditable: $viewModel.isEditMode,
                                keyboardType: .namePhonePad,
                                autocapitalization: .words,
                                leadingIcon: Image(systemName: "wrench")
                            )),
                            AnyView(VsiTextField(
                                label: "Name",
                                placeholder: "Enter a Name",
                                text: $viewModel.partName, isEditable: $viewModel.isEditMode
                            ))
                            
                        ]
                    )
                    VsiTextField(
                        label: "Details",
                        placeholder: "Details",
                        text: $viewModel.details, isEditable: $viewModel.isEditMode,
                        keyboardType: .namePhonePad,
                        autocapitalization: .words,
                        leadingIcon: Image(systemName: "person")
                    )
                    AdaptiveFieldRow(
                        isPad: isPad,
                        isWide: isWide,
                        fields: [
                           AnyView(VsiTextField(
                                label: "Price",
                                placeholder: "Enter price",
                                text: $viewModel.price, isEditable: $viewModel.isEditMode,
                                keyboardType: .decimalPad
                            )),
                            AnyView(VsiPickerFieldInt(
                                label: "Quantity",
                                placeholder: "How many do you have?",
                                selection: $viewModel.quantity,
                                items: quantities,
                                leadingIcon: Image(systemName: "number.circle"),
                                isEditMode: viewModel.isEditMode
                            ))
                        ]
                    )
                }
                .padding(.top, 6)
                .padding(.horizontal, 4)
            }
            .padding(.vertical, 2)
        } else {
            VStack(spacing: 10) {
                HStack {
                    Spacer()
                    Image(systemName: "wrench")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.accentColor)
                        .padding(4)
                    Spacer()
                    VsiHeaderView(rows: [
                        .init(label: "Name", data: self.viewModel.partName, icon: "wrench.adjustable.fill"),
                        .init(label: "Part No", data: self.viewModel.partSku, icon: "number.circle"),
                        .init(label: "Quantity", data: "\(self.viewModel.quantity)", icon: "list.number"),
                    ])
                }
                AdaptiveFieldRow(
                    isPad: isPad,
                    isWide: isWide,
                    fields: [
                        AnyView(VsiTextField(
                            label: "Part #",
                            placeholder: "Part #",
                            text: $viewModel.partSku, isEditable: $viewModel.isEditMode,
                            keyboardType: .namePhonePad,
                            autocapitalization: .words,
                            leadingIcon: Image(systemName: "wrench")
                        )),
                        AnyView(VsiTextField(
                            label: "Name",
                            placeholder: "Enter a Name",
                            text: $viewModel.partName, isEditable: $viewModel.isEditMode
                        ))
                        
                    ]
                )
                VsiTextField(
                    label: "Details",
                    placeholder: "Details",
                    text: $viewModel.details, isEditable: $viewModel.isEditMode,
                    keyboardType: .namePhonePad,
                    autocapitalization: .words,
                    leadingIcon: Image(systemName: "person")
                )
                AdaptiveFieldRow(
                    isPad: isPad,
                    isWide: isWide,
                    fields: [
                        AnyView(VsiTextField(
                            label: "Price",
                            placeholder: "Enter price",
                            text: $viewModel.price, isEditable: $viewModel.isEditMode,
                            keyboardType: .decimalPad
                        )),
                        AnyView(VsiPickerFieldInt(
                            label: "Quantity",
                            placeholder: "How many do you have?",
                            selection: $viewModel.quantity,
                            items: quantities,
                            leadingIcon: Image(systemName: "number.circle"),
                            isEditMode: viewModel.isEditMode
                        )),
                        AnyView(VsiTextField(label: "Full Amount", placeholder: "Enter full amount", text: $viewModel.amount, isEditable: $viewModel.isEditMode, keyboardType: .decimalPad))
                    ]
                )
            }
            .padding(.top, 0)
        }
    }
}

/// The same adaptive row layout helper as before
public struct AdaptiveFieldRow: View {
    public var isPad: Bool
    public var isWide: Bool
    public let fields: [AnyView]
    public init(isPad: Bool, isWide: Bool, fields: [AnyView]) {
        self.isPad = isPad
        self.isWide = isWide
        self.fields = fields
    }

    public var body: some View {
        if isPad || isWide {
            HStack(spacing: 16) {
                ForEach(Array(fields.enumerated()), id: \.offset) { $0.element }
            }
        } else {
            VStack(spacing: 8) {
                ForEach(Array(fields.enumerated()), id: \.offset) { $0.element }
            }
        }
    }
}
