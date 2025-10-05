

import SwiftUI

struct VsiAppIcon: View {
    let title: String
    let systemImage: String
    let action: () -> Void
    var badgeValue: Int? = nil  // nil = no badge
    
    // Device scaling
    private var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    private var iconSize: CGFloat { isIpad ? 56 : 44 }
    private var cornerRadius: CGFloat { isIpad ? 22 : 16 }
    private var labelFont: Font { isIpad ? .system(size: 18, weight: .semibold) : .system(size: 14, weight: .semibold) }
    
    var body: some View {
        VStack(spacing: 8) {
            Button(action: action) {
                ZStack {
                    // Background shape
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.accentColor.opacity(0.85), Color.accentColor.opacity(0.65)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 4)
                    
                    // Icon stays perfectly centered
                    Image(systemName: systemImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: iconSize * 0.55, height: iconSize * 0.55)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 1)
                }
                .overlay(
                    // 🔴 Badge overlay, pinned to top trailing
                    Group {
                        if let badgeValue, badgeValue > 0 {
                            ZStack {
                                Circle()
                                    .fill(Color.red)
                                Text("\(badgeValue)")
                                    .font(.system(size: isIpad ? 14 : 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                            }
                            .frame(width: isIpad ? 24 : 18, height: isIpad ? 24 : 18)
                            .offset(x: isIpad ? 10 : 8, y: isIpad ? -10 : -8)
                            .transition(.scale.combined(with: .opacity))
                        }
                    },
                    alignment: .topTrailing
                )
                .frame(width: iconSize, height: iconSize)
            }
            .buttonStyle(.plain)
            
            Text(title)
                .font(labelFont)
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(width: isIpad ? 100 : 80)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct VsiNavIcon: View {
    let title: String
    let systemImage: String
    let navTo: () -> AnyView
    var badgeValue: Int? = nil  // nil = no badge
    
    // Device scaling
    private var isIpad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    @State var isRoutingToNextScreen: Bool = false
    
    private var iconSize: CGFloat { isIpad ? 56 : 44 }
    private var cornerRadius: CGFloat { isIpad ? 22 : 16 }
    private var labelFont: Font { isIpad ? .system(size: 18, weight: .semibold) : .system(size: 14, weight: .semibold) }
    
    var body: some View {
        VStack(spacing: 8) {
            Button(action: {
                isRoutingToNextScreen = true
            }) {
                ZStack {
                    // Background shape
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.accentColor.opacity(0.85), Color.accentColor.opacity(0.65)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 4)
                    
                    // Icon stays perfectly centered
                    Image(systemName: systemImage)
                        .resizable()
                        .scaledToFit()
                        .frame(width: iconSize * 0.55, height: iconSize * 0.55)
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 1)
                }
                .overlay(
                    // 🔴 Badge overlay, pinned to top trailing
                    Group {
                        if let badgeValue, badgeValue > 0 {
                            ZStack {
                                Circle()
                                    .fill(Color.red)
                                Text("\(badgeValue)")
                                    .font(.system(size: isIpad ? 14 : 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.5)
                            }
                            .frame(width: isIpad ? 24 : 18, height: isIpad ? 24 : 18)
                            .offset(x: isIpad ? 10 : 8, y: isIpad ? -10 : -8)
                            .transition(.scale.combined(with: .opacity))
                        }
                    },
                    alignment: .topTrailing
                )
                .frame(width: iconSize, height: iconSize)
            }
            .buttonStyle(.plain)
            
            Text(title)
                .font(labelFont)
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(width: isIpad ? 100 : 80)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .navigationDestination(isPresented: $isRoutingToNextScreen, destination: {
            navTo()
        })
    }
}
