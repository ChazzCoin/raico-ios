//
//  Button.swift
//  CM Transportation
//
//  Created by Charles Romeo on 3/13/24.
//

import Foundation
import SwiftUI

struct Btn: View {
    @State var title: String
    var onClick: () -> Void
    var backgroundColor: Color = Color.blue
    var textColor: Color = Color.white
    
    init(_ title: String, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
    }
    
    init(_ title: String, bgColor: Color, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
        self.backgroundColor = bgColor
    }
    
    init(_ title: String, bgColor: Color, textColor: Color, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
        self.backgroundColor = bgColor
        self.textColor = textColor
    }
    
    var body: some View {
        Button(action: { onClick() }) {
            Label(title, systemImage: "plus.rectangle.on.rectangle")
                .foregroundColor(textColor)
                .padding()
                .background(backgroundColor)
                .cornerRadius(10)
                .listRowBackground(Color.clear)
//                .onTapAnimation {
//                   onClick()
//                }
        }
    }
}

struct DashBtn: View {
    @State var title: String
    var onClick: () -> Void
    var backgroundColor: LinearGradient = LinearGradient.softGray
    var textColor: Color = Color.white
    
    init(_ title: String, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
    }
    
    init(_ title: String, bgColor: LinearGradient, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
        self.backgroundColor = bgColor
    }
    
    init(_ title: String, bgColor: LinearGradient, textColor: Color, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
        self.backgroundColor = bgColor
        self.textColor = textColor
    }
    
    var body: some View {
        Button(action: { onClick() }) {
            
            ZStack {
                Text(title)
                    .foregroundColor(Color.black)
            }
            .frame(minWidth: 72, idealWidth: 72, maxWidth: 120, minHeight: 72, idealHeight: 72, maxHeight: 120, alignment: .center)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(backgroundColor.opacity(0.25))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.gray.opacity(0.13), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.045), radius: 7, x: 0, y: 2)
        }
    }
}

struct BtnCompete: View {
    @State var title: String
    var onClick: () -> Void
    var backgroundColor: Color = Color.yellow
    var textColor: Color = Color.black
    @Binding var isComplete: Bool
    @State private var animateConfirmation = false
    @State private var animationIcon = "xmark.circle.fill"
    @State private var animationIconIsSaved = "checkmark.circle.fill"
    @State private var animationIconNotSaved = "xmark.circle.fill"
    
    init(_ title: String, isComplete: Binding<Bool>, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
        self._isComplete = isComplete
    }
    
    var body: some View {
        
        HStack {
//            Spacer().padding()
            Text(title)
                .frame(alignment: .center)
                .foregroundColor(textColor)
            Image(systemName: animationIcon)
                .frame(alignment: .center)
                .foregroundColor(animationIcon == animationIconIsSaved ? .green : .red)
                .onChange(of: self.isComplete, perform: { newValue in
                    if newValue {
                        withAnimation {
                            animationIcon = animationIconIsSaved
                            title = "Saved!"
                        }
                    }
                })
//            Spacer().padding()
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(backgroundColor)
        .cornerRadius(10)
        .listRowBackground(Color.clear)
        .onTapAnimation {
           onClick()
        }
        
    }
}
struct TextBtn: View {
    @State var title: String
    var onClick: () -> Void
    
    @State var textColor: Color = Color.blue
    
    init(_ title: String, onClick: @escaping () -> Void) {
        self.title = title
        self.onClick = onClick
    }
    
    var body: some View {
        
        Text(title)
            .frame(maxWidth: .infinity, alignment: .center)
            .foregroundColor(textColor)
            .padding()
            .onTapAnimation {
               onClick()
            }
    }
}
