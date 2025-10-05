//
//  AniConButton.swift
//  CM Transportation
//
//  Created by Charles Romeo on 2/26/24.
//

import Foundation
import SwiftUI

struct AnimatedConfirmationButton: View {
    // State to control the animation
    @State private var animateConfirmation = false
    
    var body: some View {
        
        // Button content: Label + Icon
        HStack {
            Text("")
                .onTapAnimation {
                    // Trigger the confirmation animation
                    withAnimation(.easeInOut(duration: 0.5)) {
                        self.animateConfirmation.toggle()
                    }
                    // Reset the animation state after it completes
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.animateConfirmation.toggle()
                    }
                    
                    // Perform your action here
                    print("Button tapped")
                }
            
            
        }
        .padding()
        .background(Color.blue)
        .cornerRadius(8)
        .shadow(radius: 10)
    }
}
