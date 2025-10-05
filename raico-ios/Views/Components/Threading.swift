//
//  Threading.swift
//  VSI
//
//  Created by Charles Romeo on 5/21/25.
//

import Foundation

public func onMain(_ mainBlock: @escaping () -> Void) {
    DispatchQueue.main.async {
        mainBlock()
    }
}

public func onBackground(_ backgroundBlock: @escaping () -> Void) {
    DispatchQueue.global(qos: .utility).async {
        backgroundBlock()
    }
}

public func delayThenMain(_ delay: TimeInterval, mainBlock: @escaping () -> Void) {
    DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + delay) {
        DispatchQueue.main.async {
            mainBlock()
        }
    }
}

public func delayOnBackground(_ delay: TimeInterval, bgBlock: @escaping () -> Void) {
    DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + delay) {
        bgBlock()
    }
}

public func onBackgroundThenMain(_ backgroundBlock: @escaping () -> Void, mainBlock: @escaping () -> Void) {
    DispatchQueue.global(qos: .utility).async {
        
        backgroundBlock()
        
        DispatchQueue.main.async {
            mainBlock()
        }
    }
}
