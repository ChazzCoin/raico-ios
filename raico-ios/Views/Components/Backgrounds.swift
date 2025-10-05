//
//  Backgrounds.swift
//  Ludi Boards
//
//  Created by Charles Romeo on 2/4/24.
//

import Foundation
import SwiftUI


extension View {
    func solBackground() -> some View {
        self.modifier(SOLBackgroundModifier())
    }
    func solBackgroundDark() -> some View {
        self.modifier(SOLBackgroundDarkModifier())
    }
    func solBackgroundPrimaryGradient() -> some View {
        self.modifier(SOLBackgroundPrimaryModifier())
    }
}


struct SOLBackgroundModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(getBackgroundColor(colorScheme))
                    .shadow(radius: 10)
            )
//            .overlay(
//               RoundedRectangle(cornerRadius: 15)
//                .stroke(getForegroundGradient(colorScheme), lineWidth: 0.5) // Adjust lineWidth as needed
//           )
    }
}
struct SOLBackgroundDarkModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(getBackgroundDarkGradient())
//                    .shadow(radius: 5)
            )
    }
}
struct SOLBackgroundPrimaryModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(getPrimaryGradient())
                    .shadow(radius: 5)
            )
    }
}


struct DashboardBackgroundView: View {
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.gray.opacity(0.5), Color.blue.opacity(0.5)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)
            
            // Abstract shapes
            GeometryReader { geometry in
                let width = geometry.size.width
                let height = geometry.size.height

                Path { path in
                    path.move(to: CGPoint(x: width * 0.1, y: height * 0.3))
                    path.addLine(to: CGPoint(x: width * 0.4, y: height * 0.1))
                    path.addLine(to: CGPoint(x: width * 0.7, y: height * 0.4))
                    path.addLine(to: CGPoint(x: width * 0.3, y: height * 0.7))
                    path.closeSubpath()
                }
                .fill(Color.white.opacity(0.1))
                .blur(radius: 10)

                Path { path in
                    path.move(to: CGPoint(x: width * 0.6, y: height * 0.8))
                    path.addLine(to: CGPoint(x: width * 0.9, y: height * 0.6))
                    path.addLine(to: CGPoint(x: width * 0.8, y: height * 0.9))
                    path.closeSubpath()
                }
                .stroke(Color.white.opacity(0.2), lineWidth: 2)
                .blur(radius: 5)
                
                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: width * 0.2, height: width * 0.2)
                    .position(x: width * 0.8, y: height * 0.2)
                    .blur(radius: 20)
            }
        }
    }
}


//struct C_Previews: PreviewProvider {
//    static var previews: some View {
//        DashboardBackgroundView()
//    }
//}
