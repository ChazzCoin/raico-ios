//
//  raico_iosApp.swift
//  raico-ios
//
//  Created by Charles Romeo on 9/30/25.
//

import Foundation
import SwiftUI
import RealmSwift
import Firebase
import FirebaseCrashlytics
import FirebaseAuth

@main
struct raico_iosApp: SwiftUI.App {
    
    @AppStorage("userId") var userId: String = ""
    @State var isAuthenticating: Bool = true
    @State var isUserAuthenticated: Bool = false
    @State var wasSuccessfulLogin: Bool = false
    @State var selectedTab: VsiTabs = VsiTabs.home
    @StateObject var CS: CurrentSession = CurrentSession()
    @StateObject var vsiqueue: VsiQueue = VsiQueue()
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var locationManager = LocationManager()
    
    @State private var isLaunching = true
    
    init() {
        let realmConfiguration = Realm.Configuration(deleteRealmIfMigrationNeeded: true)
        Realm.Configuration.defaultConfiguration = realmConfiguration
        Crashlytics.crashlytics().setCrashlyticsCollectionEnabled(true)
        Analytics.setAnalyticsCollectionEnabled(true)
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                NavStackWindow(
                    viewBuilder: {
                        if isAuthenticating || CS.needsAuthCheck {
                            AnyView(LoginView(wasSuccessful: $wasSuccessfulLogin)
                                .environmentObject(self.CS)
                            )
                        } else {
                            AnyView(VsiTabBarView()
                                .environmentObject(self.CS)
                                .environmentObject(self.vsiqueue)
                            )
                        }
                    }
                )
                .environmentObject(self.CS)
                .environmentObject(self.vsiqueue)
                .sheetLoader(isLoading: $isAuthenticating, message: "Authenticating Account.")
                .onChange(of: wasSuccessfulLogin, perform: { i in
                    if wasSuccessfulLogin {
                        self.CS.needsAuthCheck = false
                        self.isAuthenticating = false
                    } else {
                        self.CS.needsAuthCheck = true
                    }
                })
                .onAppear {
                    if !self.CS.userId.isEmpty {
                        onMain {
                            self.CS.needsAuthCheck = false
                            self.isAuthenticating = false
                        }
                        return
                    }
                    self.isUserAuthenticated = FirebaseAuth.Auth.auth().currentUser != nil
                    if isUserAuthenticated && !userId.isEmpty {
                        onMain {
                            self.CS.needsAuthCheck = false
                            self.isAuthenticating = false
                        }
                    } else {
                        onMain {
                            self.CS.needsAuthCheck = true
                            self.isAuthenticating = false
                        }
                    }
                    print("\(String(describing: Auth.auth().currentUser))")
                    print(userId)
                    NotificationCenter.default.addObserver(forName: NSNotification.Name("AuthChange"), object: nil, queue: .main) { _ in
                        self.isUserAuthenticated = Auth.auth().currentUser != nil
                        self.isAuthenticating = false
                        print("User Id: \(Auth.auth().currentUser?.uid)")
                    }
                    
                }
            }
        }
    }
}
