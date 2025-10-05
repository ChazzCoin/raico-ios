//
//  File.swift
//  
//
//  Created by Charles Romeo on 4/14/24.
//

import Foundation
import SwiftUI


public class ManagedViewRegistry: ObservableObject {
    
    @Published public var id: String
    public var mainBuilder: () -> AnyView
    public var sidebarBuilder: () -> AnyView
    @Published public var boardId: String = ""
    @Published public var title: String = "Core Window"
    @Published public var windowId: String = "Core Window"
    
    @Published public var windowLevel: WindowLevel = .closed
    @Published public var isMinimized: Bool = false
    @Published public var isFullScreen: Bool = true
    @Published public var isGlobalWindow: Bool = false
    
    public init<V: View, S: View>(id: String, mainBuilder: @escaping () -> V, sidebarBuilder: @escaping () -> S = {EmptyView()}) {
        self.id = id
        self.mainBuilder = { AnyView(mainBuilder()) }
        self.sidebarBuilder = { AnyView(sidebarBuilder()) }
    }
    
    @ViewBuilder
    public func getMainView() -> some View {
        mainBuilder()
    }
    @ViewBuilder
    public func getSidebarView() -> some View {
        sidebarBuilder()
    }

    public func toggleMinimized() { isMinimized = !isMinimized }
    public func toggleFullScreen() { isFullScreen = !isFullScreen }
}

public enum NavStackState: String, CaseIterable {
    case open = "open"
    case closed = "closed"

    
    @available(iOS 16.0, *)
    public var sidebar: NavigationSplitViewVisibility {
        switch self {
            case .open: return .doubleColumn
            case .closed: return .detailOnly
        }
    }
    
    public var main: Bool {
        switch self {
            case .open: return true
            case .closed: return false
        }
    }
    
}

public enum NavStackSize: String, CaseIterable {
    case full = "fullscreen"
    case full_menu_bar = "fullscreen_menu_bar"
    case half = "half"
    case floatable_large = "floatable_large"
    case floatable_medium = "floatable_medium"
    case floatable_small = "floatable_small"
    
    public var height: Double {
        switch self {
            case .full: return UIScreen.main.bounds.height
            case .full_menu_bar: return UIScreen.main.bounds.height
            case .half: return UIScreen.main.bounds.height * 0.5
            case .floatable_large: return UIScreen.main.bounds.height * 0.6
            case .floatable_medium: return UIScreen.main.bounds.height * 0.5
            case .floatable_small: return UIScreen.main.bounds.height * 0.4
        }
    }
    
    public var width: Double {
        switch self {
            case .full: return UIScreen.main.bounds.width
            case .full_menu_bar: return UIScreen.main.bounds.width * 0.9
            case .half: return UIScreen.main.bounds.width * 0.5
            case .floatable_large: return UIScreen.main.bounds.width * 0.6
            case .floatable_medium: return UIScreen.main.bounds.width * 0.5
            case .floatable_small: return UIScreen.main.bounds.width * 0.4
        }
    }
}

public class ViewFactory {
    public static func HoldView<C: View>(_ view: C) -> () -> C { return { view } }
    public static func HoldView<C: View>(_ view: C) -> C { return view }
    public static func HoldView<C: View>(_ view: C) -> () -> AnyView { return { AnyView(view) } }
    public static func HoldView<C: View>(_ view: C) -> AnyView { return AnyView(view) }
}


public enum WindowProvider: String, CaseIterable {
    case master = "master"
    case home = "home"
    case signup = "signup"
    case chat = "chat"
    case profile = "profile"
    case dashboard = "dashboard"
    case settings = "settings"
    
    public var view: () -> AnyView {
        switch self {
            case .home: return ViewFactory.HoldView(EmptyView())
            case .signup: return ViewFactory.HoldView(EmptyView())
            case .chat: return ViewFactory.HoldView(EmptyView())
            default: return ViewFactory.HoldView(EmptyView())
        }
    }
    
    public static func parseToWindow(windowId: String) -> WindowProvider? {
        for item in WindowProvider.allCases {
            if item.rawValue.lowercased() == windowId.lowercased() {
                return item
            }
        }
        return nil
    }
}

public enum WindowAction: String, CaseIterable {
    case close = "close"
    case open = "open"
    case toggle = "toggle"
    case back = "back"
    case remove = "remove"
    case toGlobal = "toGlobal"
    case toCanvas = "toCanvas"
}

public enum WindowLevel: String, CaseIterable {
    case closed = "closed"
    case main = "global"
    case sidebar = "canvas"
    case fullscreen = "fullscreen"
}

public enum CanvasAction: String, CaseIterable {
    case refresh = "refresh"
    case closeWindows = "close_windows"
}
