//
//  Counter.swift
//  VSI
//
//  Created by Charles Romeo on 9/15/25.
//


import SwiftUI

struct QuantityCounter: View {
    @Binding var value: Int
    var range: ClosedRange<Int> = 0...99
    
    // Reuse one haptic generator
    private let feedback = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        HStack(spacing: 12) {
            
            // Decrement
            Image(systemName: "minus")
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color(.systemGray6)))
                .foregroundColor(.red)
                .onTapAnimation {
                    guard value > range.lowerBound else { return }
                    value -= 1
                    feedback.impactOccurred()
                }
            

            // Display
            Text("\(value)")
                .font(.system(size: 20, weight: .medium, design: .rounded))
                .frame(minWidth: 44)
                .padding(.horizontal, 6)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(Color(.systemGray6))
                )
                .overlay(
                    Capsule().stroke(Color(.systemGray3), lineWidth: 1)
                )
                .animation(.easeInOut(duration: 0.15), value: value) // smooth but non-blocking
            
            // Increment
            Image(systemName: "plus")
                .font(.system(size: 18, weight: .semibold))
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color(.systemGray6)))
                .foregroundColor(.green)
                .onTapAnimation {
                    guard value < range.upperBound else { return }
                    value += 1
                    feedback.impactOccurred()
                }

        }
        .padding(8)
        .background(
            Capsule()
                .fill(Color(.systemBackground))
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
        )
        .onAppear {
            feedback.prepare() // warm-up for smooth haptics
        }
    }
}
