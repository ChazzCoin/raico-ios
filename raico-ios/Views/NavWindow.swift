//
//  NavWindow.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/9/24.
//
import Foundation
import SwiftUI

struct DrawerContainer<Content: View, Sidebar: View>: View {
    @Binding var isSidebarVisible: Bool
    let sidebar: Sidebar
    let content: Content
    
    init(isSidebarVisible: Binding<Bool>,
         @ViewBuilder sidebar: () -> Sidebar,
         @ViewBuilder content: () -> Content) {
        self._isSidebarVisible = isSidebarVisible
        self.sidebar = sidebar()
        self.content = content()
    }
    
    var body: some View {
        ZStack(alignment: .leading) {
            content
                .disabled(isSidebarVisible) // prevent interaction
            
            if isSidebarVisible {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture { withAnimation { isSidebarVisible = false } }
            }
            
            sidebar
                .frame(width: 280)
                .background(.ultraThinMaterial)
                .offset(x: isSidebarVisible ? 0 : -300)
                .animation(.easeInOut, value: isSidebarVisible)
        }
    }
}


struct NavStackWindow : View {
    var viewBuilder: () -> AnyView
    
    init<V: View>(viewBuilder: @escaping () -> V) {
        self.viewBuilder = { AnyView(viewBuilder()) }
    }
    var deviceType: DeviceType { DeviceType.current }
    @AppStorage("isConnected") public var isConnected: Bool = false
    @AppStorage("queueEval") public var queueEval: Bool = false
    @AppStorage("queueCount") public var queueCount: Int = 0
    @StateObject public var networkMonitor: NetworkMonitor = NetworkMonitor()
    @StateObject public var busQueue: BusInspectionQueue = BusInspectionQueue()
    @EnvironmentObject var CS: CurrentSession
    @EnvironmentObject var vsiqueue: VsiQueue
    @State var showAlert: Bool = false
    @State var showAdminConsole: Bool = false
    @State var visibility: NavigationSplitViewVisibility = .detailOnly
    @State var masterResetNavWindow = false
    @State private var showSidebar = false
    
    @State private var showOfflineQueue = false
    @State private var showSettings = false
    @State private var showUserMgnt = false
    @State private var showUserProfile = false
    @State private var showMap = false
    
    func masterResetTheWindow() {
        self.masterResetNavWindow = true
        self.masterResetNavWindow = false
    }
    
    func evaluateQueueCount() {
        onMain {
            withAnimation {
                self.queueCount = self.busQueue.queueCount()
            }
            if self.queueEval {
                self.queueEval = false
            }
        }
        
    }
    var body: some View {
        if deviceType == .iPad {
            ipad()
        } else {
            iphone()
        }
    }
    
    @ViewBuilder
    func iphone() -> some View {
        DrawerContainer(isSidebarVisible: $showSidebar) {
            SideBarContent()
        } content: {
            NavigationStack {
                MainContent()
            }
            
        }
    }
    @ViewBuilder
    func ipad() -> some View {
        if !masterResetNavWindow {
            NavigationSplitView(columnVisibility: $visibility) {
                SideBarContent()
            }
            detail: {
                NavigationStack {
                    MainContent()
                }
            }
        }
    }
    @ViewBuilder
    func MainContent() -> some View {
        viewBuilder()
            .environmentObject(self.vsiqueue)
            .environmentObject(self.CS)
            .onChange(of: queueEval, perform: { new in
                self.evaluateQueueCount()
            })

            .navigationDestination(isPresented: $showOfflineQueue, destination: {
                VsiQueueListView().environmentObject(self.vsiqueue)
            })
            .navigationDestination(isPresented: $showSettings, destination: {
                VsiSettingsView().environmentObject(self.vsiqueue)
            })
            .alert(isPresented: $showAlert) {
                Alert(
                    title: Text("Pending Inspections"),
                    message: Text("You have unsaved inspections. They are pending an internet connection and will be deleted if you press OKAY."),
                    primaryButton: .destructive(Text("Yes")) {
                        newRealm().safeWrite { r in
                            r.deleteAll()
                            busQueue.clearQueue()
                        }
                        self.CS.showLoadingView()
                        self.CS.hardRefresh()
                        self.masterResetTheWindow()
                    },
                    secondaryButton: .cancel()
                )
            }
            .sheetLoader(isLoading: $CS.isLoading, message: "Loading data...")

            .onChange(of: networkMonitor.isConnected) { value in
                if value { self.vsiqueue.syncAllQueues() }
            }
            .navigationBarItems(
                leading: HStack {
                    if deviceType == .iPhone {
                        Button(action: {
                            hapticFeedback()
                            self.showSidebar.toggle()
                        }, label: {
                            Image(systemName: "sidebar.left")
                                .resizable()
                                .frame(width: 25, height: 25)
                                .foregroundColor(.LightCream)
                        })
                        .frame(width: 30, height: 30)
                        
                    }
                },
                trailing: HStack {
                    
                    if deviceType == .iPad {
                        Text(CS.currentCountyName)
                            .bold()
                        Text("|")
                        Text("Welcome, \(CS.userName)")
                            .font(.subheadline)
                        Text("|")
                    }
                    
                    VsiDropdownMenu(
                        title: "More",
                        systemImage: isConnected ? "checkmark.icloud.fill" : "exclamationmark.icloud.fill",
                        options: [
                            .init(
                                label: CS.userName,
                                icon: "person.crop.circle.fill",
                                iconColor: Color.green,
                                isActive: false,
                                action: {
                                    
                                }),
                            .init(
                                label: CS.currentCountyName,
                                icon: "mappin.and.ellipse",
                                iconColor: Color.green,
                                isActive: false,
                                action: {
                                    
                                }),
                            .init(
                                label: isConnected ? "Connected" : "Offline",
                                icon: isConnected ? "checkmark.icloud.fill" : "exclamationmark.icloud.fill",
                                iconColor: Color.green,
                                isActive: false,
                                action: {
                                    
                                }),
                            .init(
                                label: "Reload Data",
                                icon: "arrow.triangle.2.circlepath",
                                iconColor: Color.green,
                                isActive: true,
                                action: {
                                    if busQueue.isQueueEmpty() {
                                        newRealm().safeWrite { r in
                                            r.deleteAll()
                                            try! r.commitWrite()
                                        }
                                        self.CS.showLoadingView()
                                        
                                        onMain {
                                            self.CS.hardRefresh()
                                            self.masterResetTheWindow()
                                        }
                                        
                                    } else {
                                        showAlert = true
                                    }
                                }),
                            .init(
                                label: "Upload Offline Work",
                                icon: "square.and.arrow.up.trianglebadge.exclamationmark",
                                iconColor: Color.green,
                                isActive: busQueue.isQueueEmpty() ? false : true,
                                action: {
                                    busQueue.processQueue()
                                }),
                            .init(label: "Dismiss Keyboard", icon: "", iconColor: .primary, isActive: true, action: {
                                UIApplication.shared.endEditing()
                            })
                            
                        ]
                    )
                }
                    .padding()
                
            )
    }
    @ViewBuilder
    func SideBarContent() -> some View {
        List {
            SidebarMenu(
                title: isConnected ? "Connected" : "Offline",
                systemImage: isConnected ? "checkmark.icloud.fill" : "exclamationmark.icloud.fill",
                options: [
                    SidebarMenuItem(
                        label: "Profile",
                        icon: "person.crop.circle.fill",
                        iconColor: .blue,
                        isActive: true,
                        action: {
                            hapticFeedback()
                            self.showUserProfile = true
                            self.showSidebar = false
                            self.visibility = .detailOnly
                        }
                    ),
                    SidebarMenuItem(
                        label: "Users",
                        icon: "person.crop.rectangle.stack",
                        iconColor: .blue,
                        isActive: self.CS.isMaster ? true : false,
                        action: {
                            hapticFeedback()
                            self.showUserMgnt = true
                            self.showSidebar = false
                            self.visibility = .detailOnly
                        }
                    ),
                    SidebarMenuItem(
                        label: "Mechanics",
                        icon: "hat.cap.fill",
                        iconColor: .blue,
                        isActive: false,
                        action: {
                            
                        }
                    ),
                    SidebarMenuItem(
                        label: "Navigator",
                        icon: "map.fill",
                        iconColor: .blue,
                        isActive: self.CS.isMaster ? true : false,   
                        action: {
                            hapticFeedback()
                            self.showSidebar = false
                            self.visibility = .detailOnly
                            self.showMap = true
                        }
                    ),
                    SidebarMenuItem(
                        label: "Offline Queue",
                        icon: "arrow.trianglehead.2.clockwise.rotate.90.circle.fill",
                        iconColor: .blue,
                        isActive: true,
                        action: {
                            hapticFeedback()
                            self.showOfflineQueue = true
                            self.showSidebar = false
                            self.visibility = .detailOnly
                        }
                    ),
                    SidebarMenuItem(
                        label: "Settings",
                        icon: "gear",
                        iconColor: .blue,
                        isActive: true,
                        action: {
                            hapticFeedback()
                            self.showSettings = true
                            self.showSidebar = false
                            self.visibility = .detailOnly
                        }
                    )
                ]
            )
        }
        .listStyle(.sidebar)
        .navigationTitle("Settings")
        
    }
    
    
}


// Define your generic sidebar content
struct SidebarWindow<Content: View>: View {
    let content: Content
    @Environment(\.colorScheme) var colorScheme
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack {
            content
                .padding()
        }
        .frame(
            width: sidebarWidth,
            height: UIScreen.main.bounds.height
        )
        .background(
            Color(.systemBackground)
        )
    }
    
    private var sidebarWidth: CGFloat {
        switch DeviceType.current {
        case .iPad:
            return 300
        case .iPhone:
            return UIScreen.main.bounds.width * 0.6
        case .mac:
            return 300
        }
    }
}

