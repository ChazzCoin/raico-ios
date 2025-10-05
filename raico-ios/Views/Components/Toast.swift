//
//  Toast.swift
//  VSI
//
//  Created by Charles Romeo on 9/17/25.
//

import SwiftUI

// MARK: - Toast Style
struct ToastStyle {
    var backgroundColor: Color = Color(.systemGray6)
    var textColor: Color = .primary
    var cornerRadius: CGFloat = 12
    var padding: EdgeInsets = EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16)
    var shadow: Color = .black.opacity(0.15)
}

// MARK: - Toast ViewModifier
struct ToastModifier: ViewModifier {
    @Binding var isPresented: Bool
    let message: String
    let duration: TimeInterval
    let style: ToastStyle
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if isPresented {
                VStack {
                    Spacer()
                    Text(message)
                        .font(.callout)
                        .foregroundColor(style.textColor)
                        .padding(style.padding)
                        .background(style.backgroundColor)
                        .cornerRadius(style.cornerRadius)
                        .shadow(color: style.shadow, radius: 4, x: 0, y: 2)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 40)
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                                withAnimation {
                                    isPresented = false
                                }
                            }
                        }
                }
                .animation(.easeInOut(duration: 0.3), value: isPresented)
            }
        }
    }
}

// MARK: - View Extension
extension View {
    func toast(isPresented: Binding<Bool>,
               message: String,
               duration: TimeInterval = 5,
               style: ToastStyle = ToastStyle()) -> some View {
        self.modifier(ToastModifier(isPresented: isPresented,
                                    message: message,
                                    duration: duration,
                                    style: style))
    }
}
