//
//  Untitled.swift
//  VSI
//
//  Created by Charles Romeo on 7/30/25.
//
import UIKit
import SwiftUI

enum DeviceType {
    case iPhone, iPad, mac

    static var current: DeviceType {
        #if targetEnvironment(macCatalyst)
        return .mac
        #else
        switch UIDevice.current.userInterfaceIdiom {
        case .pad: return .iPad
        case .phone: return .iPhone
        default: return .mac
        }
        #endif
    }
}

extension UIApplication {
    /// Dismiss keyboard globally
    func endEditing(_ force: Bool = true) {
        self.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
