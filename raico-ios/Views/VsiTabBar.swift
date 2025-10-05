//
//  VsiTabBar.swift
//  VSI
//
//  Created by Charles Romeo on 7/28/25.
//

import SwiftUI



enum VsiTabs: String, CaseIterable {
    case parts = "Parts"
    case home = "Home"

    var icon: String {
        switch self {
            case .parts: return "book.and.wrench.fill"
            case .home: return "house.fill"
        }
    }
}


struct VsiTabBarView: View {
    @EnvironmentObject var CS: CurrentSession
    @EnvironmentObject var vsiqueue: VsiQueue
    var deviceType: DeviceType = DeviceType.current
    private var visibleTabs: [VsiTabs] = [.home, .parts]

    var body: some View {
        NavigationStack {
            ZStack {
                // Background fills everything
                DashboardBackgroundView()
                
                // Main Content
                Group {
                    switch self.CS.selectedTab {
                        case .parts: AllParts().environmentObject(CS)
                        case .home: HomeDashboard(selectedTab: $CS.selectedTab).environmentObject(CS).environmentObject(self.vsiqueue)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.clear)
                .ignoresSafeArea(.keyboard)
                .padding(.top, 3)

                VStack {
                    Spacer()
                    VsiTabBar(
                        selected: $CS.selectedTab,
                        tabs: visibleTabs,
                        deviceType: deviceType
                    )
                }
                .background(.clear)
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }
            .background(.clear)
        }
    }
}



struct VsiTabBar: View {
    @Binding var selected: VsiTabs
    var tabs: [VsiTabs]
    var deviceType: DeviceType
    @Namespace private var tabBarNamespace

    var body: some View {
        HStack(spacing: deviceType == .iPhone ? 0 : 24) {
            ForEach(tabs, id: \.self) { tab in
                Button(action: {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                        selected = tab
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }) {
                    VStack(spacing: deviceType == .iPhone ? 1 : 6) {
                        ZStack {
                            if selected == tab {
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: deviceType == .iPhone ? 22 : 20, weight: .bold))
                                .foregroundColor(selected == tab ? .accentColor : .gray.opacity(0.72))
                        }
                        .frame(width: deviceType == .iPhone ? 50 : 40, height: deviceType == .iPhone ? 36 : 40)
                        .contentShape(Rectangle())

                        if deviceType == .iPhone {
                            Text(selected == tab ? tab.rawValue : "")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.accentColor)
                                .frame(height: selected == tab ? 16 : 0)
                                .opacity(selected == tab ? 1 : 0)
                                .animation(.easeOut(duration: 0.25), value: selected)
                        } else {
                            Text(tab.rawValue)
                                .font(.footnote.weight(selected == tab ? .bold : .regular))
                                .foregroundColor(selected == tab ? .accentColor : Color.secondary)
                                .opacity(selected == tab ? 1 : 0.75)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, deviceType == .iPhone ? 7 : 3)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, deviceType == .iPhone ? 8 : 16)
        .padding(.top, deviceType == .iPhone ? 7 : 10)
        .background(
            BlurView(style: .systemUltraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: deviceType == .iPhone ? 32 : 28, style: .continuous))
                .shadow(color: .black.opacity(0.09), radius: 18, x: 0, y: -5)
        )
        .padding(.horizontal, deviceType == .iPhone ? 28 : 8)
        .transition(.move(edge: .bottom))
        .animation(.spring(), value: selected)
    }
}
// Glassmorphism blur background helper
struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style = .systemMaterial
    func makeUIView(context: Context) -> UIVisualEffectView {
        UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}
