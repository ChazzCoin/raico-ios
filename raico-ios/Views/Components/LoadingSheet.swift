//
//  LoadingSheet.swift
//  VSI
//
//  Created by Charles Romeo on 5/21/25.
//

import SwiftUI

struct LoadingView: View {
    var message: String = "Loading..."
    @State private var scale: CGFloat = 0.8
    @State private var glowRadius: CGFloat = 0.0
    @State private var opacity: Double = 1.0
    
    var screenWidth: CGFloat {
        UIScreen.main.bounds.width
    }
    var screenHeight: CGFloat {
        UIScreen.main.bounds.height
    }
    
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Spacer()
                
                Image("LaunchLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: screenWidth / 2, height: screenWidth / 2)
                    .clipShape(Circle())
                    .shadow(color: Color(.gray).opacity(0.9),
                            radius: glowRadius, x: 0, y: 0)
                    .scaleEffect(scale)
                    .opacity(opacity)
                    .onAppear {
                        let pulsate = Animation.easeInOut(duration: 2.5).repeatForever(autoreverses: true)
                        withAnimation(pulsate) {
                            scale = 1.0
                            glowRadius = 250
                        }
                    }
                
                Text(message)
                    .frame(width: screenWidth * 0.75, alignment: .center)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .font(.title3)
                
                Text("Hang Tight!")
                    .frame(width: screenWidth * 0.75, alignment: .center)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .font(.title)
                
                Text("We're getting your data loaded and ready.")
                    .frame(width: screenWidth * 0.75, alignment: .center)
                    .multilineTextAlignment(.center)
                    .padding()
                    .foregroundColor(.gray)
                    .font(.title)
            
                
                Text("Thank you for your patience.")
                    .frame(width: screenWidth * 0.75, alignment: .center)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .font(.title2)
                
                Spacer()
                
            }
        }
        
    }
}

struct SheetLoaderModifier: ViewModifier {
    @Binding var isLoading: Bool
    var message: String
    
    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isLoading) {
                LoadingView(message: message)
                    .interactiveDismissDisabled(true)
            }
    }
}

extension View {
    func sheetLoader(isLoading: Binding<Bool>, message: String = "Loading...") -> some View {
        self.modifier(SheetLoaderModifier(isLoading: isLoading, message: message))
    }
}
