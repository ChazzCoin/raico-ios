//
//  OrientationObserver.swift
//  VSI
//
//  Created by Charles Romeo on 7/17/25.
//

import Foundation
import SwiftUI
import Combine

extension UIDeviceOrientation {
    var isPortrait: Bool { self == .portrait || self == .portraitUpsideDown }
    var isLandscape: Bool { self == .landscapeLeft || self == .landscapeRight }
}

enum Orientation {
    case portrait, landscape, unknown
}

extension View {
    func onOrientationChange(_ action: @escaping (Orientation) -> Void) -> some View {
        self.modifier(OnOrientationChangeModifier(action: action))
    }
    func onRotate(perform action: @escaping (UIDeviceOrientation) -> Void) -> some View {
        self.modifier(OrientationModifier(action: action))
    }
}

// MARK: - Orientation Change Helper
struct OrientationModifier: ViewModifier {
    let action: (UIDeviceOrientation) -> Void
    func body(content: Content) -> some View {
        content
            .onAppear()
            .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
                action(UIDevice.current.orientation)
            }
    }
}


struct OnOrientationChangeModifier: ViewModifier {
    @StateObject private var observer = OrientationObserve()
    var action: (Orientation) -> Void

    func body(content: Content) -> some View {
        content
            .onReceive(observer.$orientation.removeDuplicates()) { newOrientation in
                action(newOrientation)
            }
    }
}


class OrientationObserve: ObservableObject {
    
    @Published var currentOrientation: UIDeviceOrientation = .portrait

    @Published var orientation: Orientation = .unknown
    private var cancellable: AnyCancellable?
    
    init() {
        updateOrientation()
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        cancellable = NotificationCenter.default
            .publisher(for: UIDevice.orientationDidChangeNotification)
            .sink { [weak self] _ in self?.updateOrientation() }
    }
    deinit {
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
        cancellable?.cancel()
    }
    private func updateOrientation() {
        let newValue: Orientation
        switch UIDevice.current.orientation {
        case .landscapeLeft, .landscapeRight:
            newValue = .landscape
        case .portrait, .portraitUpsideDown:
            newValue = .portrait
        default:
            newValue = .unknown
        }
        if orientation != newValue {
            orientation = newValue
        }
    }
}



@propertyWrapper
public struct AppOrientation: DynamicProperty {
    @ObservedObject public var orientationInfo: OrientationInfo = OrientationInfo()

    public var wrappedValue: UIDeviceOrientation {
        get { orientationInfo.orientation }
        set { orientationInfo.orientation = newValue }
    }

    public var projectedValue: OrientationInfo {
        return orientationInfo
    }

    public init() {
        // No explicit action needed, OrientationInfo starts observing immediately
    }
}

public class OrientationInfo: ObservableObject {
    @Published public var orientation: UIDeviceOrientation = .unknown

    public init() {
        NotificationCenter.default.addObserver(self, selector: #selector(orientationChanged), name: UIDevice.orientationDidChangeNotification, object: nil)
    }

    @objc public func orientationChanged() {
        orientation = UIDevice.current.orientation
    }
}
