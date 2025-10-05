//
//  Badge.swift
//  VSI
//
//  Created by Charles Romeo on 5/21/24.
//

import Foundation
import SwiftUI

struct BadgeModifier: ViewModifier {
    var count: Int
    var badgeSize: CGFloat = 20
    var badgeColor: Color = .red
    var textColor: Color = .white

    func body(content: Content) -> some View {
        content
            .overlay(
                ZStack {
                    if count > 0 {
                        Circle()
                            .fill(badgeColor)
                            .frame(width: badgeSize, height: badgeSize)
                            .overlay(
                                Text("\(count)")
                                    .foregroundColor(textColor)
                                    .font(.system(size: badgeSize * 0.5))
                            )
                            .offset(x: badgeSize / 2, y: -badgeSize / 2)
                    }
                },
                alignment: .topTrailing
            )
    }
}

extension View {
    func badge(count: Int, badgeSize: CGFloat = 20, badgeColor: Color = .red, textColor: Color = .white) -> some View {
        self.modifier(BadgeModifier(count: count, badgeSize: badgeSize, badgeColor: badgeColor, textColor: textColor))
    }
}
