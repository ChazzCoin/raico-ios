//
//  Extensions.swift
//  CM Transportation
//
//  Created by Michael Cather on 2/11/24.
//

import Foundation
import SwiftUI

// DateFormatter+Extensions.swift
extension DateFormatter {
    static let itemFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()
}

extension String {
    func isStateLevel() -> Bool {
        return self.lowercased() == "state"
    }
}

extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}
