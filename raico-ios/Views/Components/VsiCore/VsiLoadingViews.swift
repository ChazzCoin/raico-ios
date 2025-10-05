//
//  LoadingView.swift
//  CM Transportation
//
//  Created by Charles Romeo on 3/6/24.
//

import Foundation
import SwiftUI

struct LoadingViewModifier: ViewModifier {
    @Binding var isShowing: Bool

    func body(content: Content) -> some View {
        ZStack {
            content
                .disabled(isShowing)
                .blur(radius: isShowing ? 3 : 0)

            if isShowing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(1.5, anchor: .center)
            }
        }
    }
}

extension View {
    func loading(isShowing: Binding<Bool>) -> some View {
        self.modifier(LoadingViewModifier(isShowing: isShowing))
    }
}

struct LoadingListView: View {
    var message: String = "Loading..."
        
    var body: some View {
        VStack(spacing: 15) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(1.3)

            Text(message)
                .foregroundColor(.gray)
                .font(.callout)
        }
        .padding(25)
        .background(Color.clear)
    }
}

// ActivityPlan View
struct LoadingForm<Content:View>: View {
    var content: (@escaping () -> Void) -> Content
    @Binding var isLoading: Bool
    @Binding var showCompletion: Bool
    
    init(isLoading: Binding<Bool> = .constant(false), showCompletion: Binding<Bool> = .constant(false), @ViewBuilder content: @escaping (@escaping () -> Void) -> Content) {
        self._isLoading = isLoading
        self._showCompletion = showCompletion
        self.content = content
    }
    
    var body: some View {
        ZStack {
            Form {
                content(runLoadingProcess)
            }
            .blur(radius: isLoading || showCompletion ? 3 : 0) // Optional: blur form when loading

            if isLoading || showCompletion {
                LoadingCompletionView(state: showCompletion ? .completed : .loading)
            }
        }
    }
    
    func runLoadingProcess() {
        isLoading = true
        // Simulate a network request or some processing
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isLoading = false
            showCompletion = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                showCompletion = false
            }
        }
    }
    
}

struct LoadingCompletionView: View {
    enum State {
        case loading, completed
    }

    var state: State
    var completionText: String = "Completed!"

    var body: some View {
        ZStack {
            Color.black.opacity(0.4).edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                if state == .loading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .scaleEffect(1.5)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: 50)
                        .foregroundColor(.green)
                    Text(completionText)
                        .font(.headline)
                        .foregroundColor(.black)
                }
            }
            .padding(40)
            .background(Color.white)
            .cornerRadius(15)
            .shadow(radius: 10)
        }
    }
}
