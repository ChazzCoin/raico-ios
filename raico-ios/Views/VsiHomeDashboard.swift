import SwiftUI
import RealmSwift
import FirebaseAnalytics

struct HomeDashboard: View {
    @Binding var selectedTab: VsiTabs
    @EnvironmentObject var CS: CurrentSession
    @EnvironmentObject var vsiqueue: VsiQueue
    
    var deviceType: DeviceType = DeviceType.current
    var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    var screenWidth: CGFloat { UIScreen.main.bounds.width }
    var screenHeight: CGFloat { UIScreen.main.bounds.height }
    

    let realmInstance: Realm = newRealm()
    
    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
    
    @AppStorage("isConnected") public var isConnected: Bool = false
    @AppStorage("syncIsOn") public var syncIsOn: Bool = false
    @AppStorage("currentState") private var currentState: String = ""
    @AppStorage("currentCountyId") private var currentCountyId: String = ""
    @AppStorage("currentCountyName") private var currentCountyName: String = ""
    
    @State private var showInspectionOverview: Bool = false
    @State public var currentMonthInspectionCount: Int = 0
    @State public var pendingWorkOrderCount: Int = 0
    
    
    var verticalPadding: CGFloat { 16  }
    var horizontalPadding: CGFloat { 16 }
    var iconSize: CGFloat { 24 }
    var cornerRadius: CGFloat { 16 }
    var lineWidth: CGFloat { 2.0 }
    
    @State var isLoading = false
    @State var resetView = false
    func doReset() {
        resetView = true
        resetView = false
    }
    var UserContent: some View {
        EmptyView()
    }
    var NavButtons: some View {
        EmptyView()
    }
    var body: some View {
        
        // Main Content and Sidebar
        ScrollView {
            
            if deviceType == .iPad {
                HStack {
                    DashboardWidget(title: "Control Panel") {
                        HStack {
                            Text("Welcome, \(CS.userName)")
                            Spacer()
                            if isConnected {
                                Image(systemName: "checkmark.icloud.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 25, height: 25)
                                    .foregroundColor(.green)
                                Text("Connected.")
                                    .foregroundColor(.green)
                                
                            } else {
                                Image(systemName: "exclamationmark.icloud.fill")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 25, height: 25)
                                    .foregroundColor(.red)
                                Text("OFFLINE.")
                                    .foregroundColor(.red)
                            }
                        }
//                        Label("Welcome, \(CS.userName)", systemImage: "person.crop.circle.fill")
//                            .padding()
//                        Label("Cloud Connection", systemImage: isConnected ? "checkmark.icloud.fill" : "exclamationmark.icloud.fill")
//                            .foregroundColor(isConnected ? .green : .red)
//                            .padding()
//                        Label("Real-Time Data is ON", systemImage: isConnected ? "arrow.trianglehead.2.clockwise.rotate.90.circle.fill" : "exclamationmark.arrow.trianglehead.2.clockwise.rotate.90")
//                            .padding()
                        EditableTextField(label: "County Name", text: $currentCountyName, isEdit: .constant(false))
                        EditableTextField(label: "State", text: $currentState, isEdit: .constant(false))
                    }
                    
                    DashboardWidget(title: "Tools") {
                        
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 24) {
                                VsiNavIcon(title: "Contacts", systemImage: "person.2.fill") {
                                    AnyView(EmptyView())
                                }
                                VsiNavIcon(title: "Queue", systemImage: "document.viewfinder.fill", navTo: {
                                    AnyView(VsiQueueListView().environmentObject(self.vsiqueue))
                                }, badgeValue: self.vsiqueue.getQueuedCount())
                            }
                            .padding()
                        }
                    }
              
                }
                .padding(.trailing)
            }
            else {
                DashboardWidget(title: "Control Panel") {
                    HStack {
                        Text("Welcome, \(CS.userName)")
                        Spacer()
                        if isConnected {
                            Image(systemName: "checkmark.icloud.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                                .foregroundColor(.green)
                            Text("Connected.")
                                .foregroundColor(.green)
                            
                        } else {
                            Image(systemName: "exclamationmark.icloud.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 25, height: 25)
                                .foregroundColor(.red)
                            Text("OFFLINE.")
                                .foregroundColor(.red)
                        }
                    }
                   
                    EditableTextField(label: "County Name", text: $currentCountyName, isEdit: .constant(false))
                    EditableTextField(label: "State", text: $currentState, isEdit: .constant(false))
                    
                }
                DashboardWidget(title: "Tools") {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 24) {
                            VsiNavIcon(title: "Contacts", systemImage: "person.2.fill") {
                                AnyView(EmptyView())
                            }
                            VsiNavIcon(title: "Queue", systemImage: "document.viewfinder.fill", navTo: {
                                AnyView(VsiQueueListView().environmentObject(self.vsiqueue))
                            }, badgeValue: self.vsiqueue.getQueuedCount())
                        }
                        .padding()
                    }.frame(minHeight: 120)
                }
                
            }
            Spacer().padding()
        }
        .task {
            self.vsiqueue.syncAllQueues()
        }
        .frame(width: screenWidth)
        .onAppear {
            if self.CS.isFirstTime && !self.CS.hasLoadedData {
                self.CS.showLoadingView()
                self.CS.hardRefresh()
                onMain {
                    self.CS.isFirstTime = false
                    self.CS.hasLoadedData = true
                }
            }
        }
    }
    
}

struct DashboardWidget<Content: View>: View {
    let title: String
    let content: () -> Content
    
    var deviceType: DeviceType = DeviceType.current
    var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    
    var verticalPadding: CGFloat { 16  }
    var horizontalPadding: CGFloat { 16 }
    var iconSize: CGFloat { 24 }
    var cornerRadius: CGFloat { 16 }
    var lineWidth: CGFloat { 2.0 }
    
    init(title: String,
         @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title
            HStack {
                Text(title)
                    .font(isPad ? .title3.weight(.bold) : .headline)
                    .foregroundColor(.accentColor)
                Spacer()
            }
            .padding(.leading)
            
            // Body content
            VStack {
                content()
            }
//            .frame(minHeight: 72, idealHeight: 120, maxHeight: 500, alignment: .leading)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.gray.opacity(0.13), lineWidth: lineWidth)
            )
            .shadow(color: .black.opacity(0.045), radius: deviceType == .iPad ? 7 : 4, x: 0, y: 2)
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
}
