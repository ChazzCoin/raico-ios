//
//  UserAuth.swift
//  CM Transportation
//
//  Created by Michael Cather on 2/22/24.
//

import Foundation
import SwiftUI
import FirebaseAuth

struct UserAuth: View {
    @AppStorage("userId") var userId: String = ""
    @State var isUserAuthenticated: Bool = false
    @State var selectedTab: VsiTabs = VsiTabs.home
    @StateObject var CS: CurrentSession = CurrentSession()
    
    var body: some View {
        VStack {
            if isUserAuthenticated && !userId.isEmpty {
                NavStackWindow(
                    viewBuilder: {
                        AnyView(
                            VsiTabBarView().environmentObject(self.CS)
//                            VsiHomeDashboard(selectedTab: $selectedTab)
                        )
                    }
                )
            } else {
//                LoginView()
            }
        }
        .onAppear {
            self.isUserAuthenticated = FirebaseAuth.Auth.auth().currentUser != nil
            print("\(String(describing: Auth.auth().currentUser))")
            print(userId)
            NotificationCenter.default.addObserver(forName: NSNotification.Name("AuthChange"), object: nil, queue: .main) { _ in
                self.isUserAuthenticated = Auth.auth().currentUser != nil
                print(userId)
            }
        }
    }
}
