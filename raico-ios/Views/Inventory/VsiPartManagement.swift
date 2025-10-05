import SwiftUI
import RealmSwift


struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.6)
                Text("Preparing CSV…")
                    .foregroundColor(.white)
                    .font(.headline)
            }
            .padding(30)
            .background(Color.gray.opacity(0.8))
            .cornerRadius(16)
            .shadow(radius: 8)
        }
        .transition(.opacity.combined(with: .scale))
        .animation(.easeInOut, value: UUID())
    }
}




struct AllParts: View {
    @EnvironmentObject var CS: CurrentSession
    @StateObject var partsVM = PartsItemObservable()
    var deviceType: DeviceType { DeviceType.current }
    
    @State private var shareURL: URL?
    @State private var showShareSheet = false
    
    @State private var scannedCode: String = ""
    @State private var showScanner = false
    
    @State private var openPartItemPage: Bool = false // 1=Items, 2=Types
    @State private var openPartItemId: String = "" // 1=Items, 2=Types

    var body: some View {
        
        VStack {
            VsiLoaderTableView(
                loader: partsVM,
                onTap: { id in
                    self.openPartItemId = id
                    delayThenMain(0.2, mainBlock: { self.openPartItemPage = true })
                },
                onColumnTap: { filter in
                    self.partsVM.filterby = filter
                    self.partsVM.loadPage(page: self.partsVM.currentPage)
                },
                detailContentBuilder: { row in
                    AnyView(EmptyView())
                }
            )
            .navigationDestination(isPresented: $openPartItemPage, destination: {
                VsiPartProfile(partUUID: self.openPartItemId, isShowing: $openPartItemPage).environmentObject(CS)
            })
            
        }
        .padding(.top)
        .if(deviceType == .iPad) { content in
            content.navigationBarTitle("Parts Inventory [ \(partsVM.items.count) ]")
        }
        .navigationBarItems(
            leading: HStack{}, trailing:
                HStack {
                    VsiDropdownMenu(
                        title: "More",
                        systemImage: "ellipsis.circle",
                        options: [
                            .init(label: "Total Parts: \(self.partsVM.count)", icon: "book.pages.fill", iconColor: Color.primary, isActive: false, action: {}),
                            .init(label: "Current Page: \(self.partsVM.currentPage) / \(partsVM.pageCount)", icon: "text.page.fill", iconColor: Color.primary, isActive: false, action: {}),
                            
                            .init(label: "Next Page", icon: "arrowshape.turn.up.right.fill", iconColor: Color.primary, isActive: true, action: {
                                self.partsVM.loadPage(page: partsVM.currentPage + 1, all: false)
                            }),
                            .init(label: "Previous Page", icon: "arrowshape.turn.up.left.fill", iconColor: Color.primary, isActive: true, action: {
                                self.partsVM.loadPage(page: partsVM.currentPage - 1, all: false)
                            }),
                            .init(label: "New Part", icon: "plus.circle.fill", iconColor: Color.primary, isActive: true, action: {
                                openPartItemId = "new"
                                openPartItemPage = true
                            }),
                            .init(label: "Barcode Scanner", icon: "barcode.viewfinder", iconColor: Color.primary, isActive: true, action: { showScanner = true }),
                            .init(label: "Text Scanner", icon: "document.viewfinder.fill", iconColor: Color.primary, isActive: false, action: { print("Text Scanner tapped") }),
                            .init(label: "Export To CSV", icon: "square.and.arrow.up.fill", iconColor: Color.primary, isActive: true, action: {
                                if let url = self.partsVM.exportDisplayedItemsToCSV() {
                                    shareURL = url
                                    showShareSheet = true
                                }
                            })
                        ]
                    )
                    VsiIconButton(systemImage: "barcode.viewfinder") {
                        showScanner = true
                    }.padding(.trailing)
                    
                }
        )
        .sheetLoader(isLoading: $partsVM.isExporting, message: "Preparing your CSV File...")
        .sheet(isPresented: $showShareSheet) {
            if let shareURL = shareURL {
                VsiShareSheet(activityItems: [shareURL])
            }
        }
        .fullScreenCover(isPresented: $showScanner) {
            VsiBarcodeScanner(
                onResult: { code in
                    print("Scanned barcode: \(code)")
                    self.scannedCode = code
                    self.showScanner = false
                    if let part = self.CS.realmInstance.objects(PartItem.self).first {
                        
                        print("We have found the Part with Sku: \(code)")
                        onMain {
                            self.openPartItemId = part.id
                            self.openPartItemPage = true
                        }
                        return
                    }
                    print("No part found for sku: \(code)")
                    onMain {
                        self.openPartItemId = code
                        self.openPartItemPage = true
                    }
                }, onClose: {
                    showScanner = false
                })
        }
    }
    
}


struct PartsListHeader: View {
    @ObservedObject var partsVM: PartsItemObservable
    @Binding var showPartItem: Bool
    @Binding var showWorkOrder: Bool

    var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    var body: some View {
        VStack {
            HStack(alignment: .center) {
                HStack(alignment: .firstTextBaseline, spacing: isPad ? 18 : 10) {
                    Label {
                        Text("Items Shown: \(partsVM.count)")
                            .font(isPad ? .title3 : .headline)
                    } icon: {
                        Image(systemName: "list.bullet.rectangle")
                            .foregroundColor(.accentColor)
                    }
                    .padding(.trailing, isPad ? 8 : 4)
                    
                    Label {
                        Text("Page: \(partsVM.currentPage)/\(partsVM.pageCount)")
                            .font(isPad ? .title3 : .headline)
                    } icon: {
                        Image(systemName: "doc.on.doc")
                            .foregroundColor(.accentColor)
                    }
                    .padding(.trailing, isPad ? 8 : 4)
                }
                .padding(.bottom, isPad ? 4 : 0)

                HStack(spacing: isPad ? 16 : 8) {
                    Button(action: {
                        withAnimation { partsVM.loadPage(page: partsVM.currentPage - 1, all: false) }
                    }) {
                        Label("Prev", systemImage: "chevron.left")
                            .font(isPad ? .body.weight(.semibold) : .callout)
                            .padding(.horizontal, isPad ? 16 : 10)
                            .padding(.vertical, isPad ? 10 : 6)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(Capsule())
                    }
                    .disabled(partsVM.currentPage <= 1)
                    .foregroundColor(partsVM.currentPage <= 1 ? .gray : .accentColor)

                    Button(action: {
                        withAnimation { partsVM.loadPage(page: partsVM.currentPage + 1, all: false) }
                    }) {
                        Label("Next", systemImage: "chevron.right")
                            .font(isPad ? .body.weight(.semibold) : .callout)
                            .padding(.horizontal, isPad ? 16 : 10)
                            .padding(.vertical, isPad ? 10 : 6)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(Capsule())
                    }
                    .disabled(partsVM.currentPage >= partsVM.pageCount)
                    .foregroundColor(partsVM.currentPage >= partsVM.pageCount ? .gray : .accentColor)
                }
            }

            
        }
        .padding(isPad ? 24 : 12)
        .background(
            RoundedRectangle(cornerRadius: isPad ? 26 : 18, style: .continuous)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: .black.opacity(0.10), radius: isPad ? 10 : 5, x: 0, y: 3)
        )
        .padding(.horizontal, isPad ? 30 : 8)
    }
}
