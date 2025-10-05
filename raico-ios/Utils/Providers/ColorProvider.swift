//
//  ColorProvider.swift
//  Ludi Boards
//
//  Created by Charles Romeo on 11/15/23.
//

import Foundation
import SwiftUI
import UIKit

extension Color {
    static let SunshineYellow = Color(red: 253 / 255, green: 184 / 255, blue: 39 / 255) // A vibrant, warm yellow
    static let SunsetOrange = Color(red: 246 / 255, green: 105 / 255, blue: 0 / 255) // A deep, welcoming orange
    static let SoftYellow = Color(red: 255 / 255, green: 241 / 255, blue: 184 / 255)
    static let LightCream = Color(red: 255 / 255, green: 250 / 255, blue: 240 / 255)
    static let SlateGray = Color(red: 38 / 255, green: 50 / 255, blue: 56 / 255)
    static let DeepNightBlue = Color(red: 10 / 255, green: 25 / 255, blue: 49 / 255) // Rich, deep blue
    static let offWhite = Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255)
}

func getBackgroundColor(_ scheme: ColorScheme) -> Color {
    switch scheme {
        case .light:
            // Use a color suitable for light mode
            return Color.white.opacity(0.8)
        case .dark:
            // Use a color suitable for dark mode
            return Color.black.opacity(0.8)
        @unknown default:
            // Fallback for future color schemes
            return Color.gray.opacity(0.8)
        }
}

func getTextColor(_ scheme: ColorScheme) -> Color {
    switch scheme {
        case .dark:
            // Use a color suitable for light mode
            return .black
        case .light:
            // Use a color suitable for dark mode
            return .white
        @unknown default:
            // Fallback for future color schemes
            return Color.black
    }
}

func getTextColorOnBackground(_ scheme: ColorScheme) -> Color {
    switch scheme {
        case .light:
            // Use a color suitable for light mode
            return .black
        case .dark:
            // Use a color suitable for dark mode
            return .white
        @unknown default:
            // Fallback for future color schemes
            return Color.black
    }
}

func getForegroundGradient(_ scheme: ColorScheme) -> LinearGradient {
    switch scheme {
        case .dark:
            // Use a color suitable for light mode
        return getBackgroundLightGradient()
        case .light:
            // Use a color suitable for dark mode
            return getBackgroundDarkGradient()
        @unknown default:
            // Fallback for future color schemes
            return LinearGradient(gradient: Gradient(colors: [Color(hex: "#D7E8FA"), Color(hex: "#EAD1DC")]), startPoint: .topLeading, endPoint: .bottomTrailing)
        }
}

func getBackgroundGradient(_ scheme: ColorScheme) -> LinearGradient {
    switch scheme {
        case .light:
            // Use a color suitable for light mode
        return getBackgroundLightGradient()
        case .dark:
            // Use a color suitable for dark mode
            return getBackgroundDarkGradient()
        @unknown default:
            // Fallback for future color schemes
            return LinearGradient(gradient: Gradient(colors: [Color(hex: "#D7E8FA"), Color(hex: "#EAD1DC")]), startPoint: .topLeading, endPoint: .bottomTrailing)
        }
}

func getPrimaryGradient() -> LinearGradient {
    return LinearGradient(gradient: Gradient(colors: [Color(hex: "#3E7167"), Color(hex: "#5A8D80"), Color(hex: "#48756E")]), startPoint: .topLeading, endPoint: .bottomTrailing)
}

func getBackgroundLightGradientOriginal() -> LinearGradient {
    return LinearGradient(
        gradient: Gradient(colors: [
            Color(hex: "#F0F0F0").opacity(0.75),
            Color(hex: "#F0F0F0"),
            Color(hex: "#F0F0F0").opacity(0.75)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}


func getBackgroundLightGradient() -> LinearGradient {
    return LinearGradient(
        gradient: Gradient(colors: [
            Color.white,
            Color("OffWhite")]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
func getBackgroundDarkGradient() -> LinearGradient {
    return LinearGradient(
        gradient: Gradient(colors: [
            Color.black,
            Color.black.opacity(0.75),
            Color.black
        ]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing)
}



func getForegroundColor(_ scheme: ColorScheme) -> Color {
    switch scheme {
        case .dark:
            // Use a color suitable for light mode
            return Color.white.opacity(0.8)
        case .light:
            // Use a color suitable for dark mode
            return Color.black.opacity(0.8)
        @unknown default:
            // Fallback for future color schemes
            return Color.gray.opacity(0.8)
        }
}

func getFontColor(_ scheme: ColorScheme) -> Color {
    switch scheme {
        case .dark:
            // Use a color suitable for light mode
            return Color.white
        case .light:
            // Use a color suitable for dark mode
            return Color.black
        @unknown default:
            // Fallback for future color schemes
            return Color.gray
        }
}



extension UIColor {
    func isEqualToColor(_ color: UIColor) -> Bool {
        var red1: CGFloat = 0
        var green1: CGFloat = 0
        var blue1: CGFloat = 0
        var alpha1: CGFloat = 0
        self.getRed(&red1, green: &green1, blue: &blue1, alpha: &alpha1)

        var red2: CGFloat = 0
        var green2: CGFloat = 0
        var blue2: CGFloat = 0
        var alpha2: CGFloat = 0
        color.getRed(&red2, green: &green2, blue: &blue2, alpha: &alpha2)

        return red1 == red2 && green1 == green2 && blue1 == blue2 && alpha1 == alpha2
    }
}

extension ColorProvider {
    static func fromColor(_ color: Color) -> ColorProvider {
        let uiColor = color.uiColor
        for case let candidate in ColorProvider.allCases {
            if uiColor.isEqualToColor(candidate.colorValue.uiColor) {
                return candidate
            }
        }
        return .black
    }
}

func colorFromRGBA(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) -> Color {
    return Color(red: red, green: green, blue: blue, opacity: alpha)
}


extension Color {
    
    var uiColor: UIColor {
        UIColor(self)
    }
    
    func toRGBA() -> (red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat)? {
        // Convert Color to UIColor
        let uiColor = UIColor(self)

        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0

        // Extract RGBA components
        guard uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
        
        return (red, green, blue, alpha)
    }
}


struct ColorPro {
    let title: String
    let color: Color
}

func colorDict() -> [String: Color] {
    var colorDict = [String: Color]()

    for colorCase in ColorProvider.allCases {
        colorDict[colorCase.rawValue] = colorCase.colorValue
    }

    return colorDict
}

enum ColorProvider: String, CaseIterable {
    case black = "Black"
    case red = "Red"
    case green = "Green"
    case blue = "Blue"
    case yellow = "Yellow"
    case cyan = "Cyan"
    case magenta = "Magenta"
    case orange = "Orange"
    case purple = "Purple"
    case brown = "Brown"
    case pink = "Pink"
    case lime = "Lime"
    case teal = "Teal"
    case coral = "Coral"
    case olive = "Olive"
    case maroon = "Maroon"
    case navy = "Navy"
    case silver = "Silver"
    case gray = "Gray"
    case gold = "Gold"
    case peach = "Peach"
    case lavender = "Lavender"
    case khaki = "Khaki"
    case mint = "Mint"
    case beige = "Beige"
    case ivory = "Ivory"
    case indigo = "Indigo"
    case violet = "Violet"
    case plum = "Plum"
    case tan = "Tan"

    var colorValue: Color {
        switch self {
            case .black: return Color(red: 0.0, green: 0.0, blue: 0.0)
            case .red: return Color(red: 1.0, green: 0.0, blue: 0.0)
            case .green: return Color(red: 0.0, green: 0.5, blue: 0.0)
            case .blue: return Color(red: 0.0, green: 0.0, blue: 1.0)
            case .yellow: return Color(red: 1.0, green: 1.0, blue: 0.0)
            case .cyan: return Color(red: 0.0, green: 1.0, blue: 1.0)
            case .magenta: return Color(red: 1.0, green: 0.0, blue: 1.0)
            case .orange: return Color(red: 1.0, green: 0.65, blue: 0.0)
            case .purple: return Color(red: 0.5, green: 0.0, blue: 0.5)
            case .brown: return Color(red: 0.65, green: 0.16, blue: 0.16)
            case .pink: return Color(red: 1.0, green: 0.75, blue: 0.79)
            case .lime: return Color(red: 0.0, green: 1.0, blue: 0.0)
            case .teal: return Color(red: 0.0, green: 0.5, blue: 0.5)
            case .coral: return Color(red: 1.0, green: 0.5, blue: 0.31)
            case .olive: return Color(red: 0.5, green: 0.5, blue: 0.0)
            case .maroon: return Color(red: 0.5, green: 0.0, blue: 0.0)
            case .navy: return Color(red: 0.0, green: 0.0, blue: 0.5)
            case .silver: return Color(red: 0.75, green: 0.75, blue: 0.75)
            case .gray: return Color(red: 0.5, green: 0.5, blue: 0.5)
            case .gold: return Color(red: 1.0, green: 0.84, blue: 0.0)
            case .peach: return Color(red: 1.0, green: 0.89, blue: 0.71)
            case .lavender: return Color(red: 0.9, green: 0.9, blue: 0.98)
            case .khaki: return Color(red: 0.94, green: 0.9, blue: 0.55)
            case .mint: return Color(red: 0.6, green: 1.0, blue: 0.6)
            case .beige: return Color(red: 0.96, green: 0.96, blue: 0.86)
            case .ivory: return Color(red: 1.0, green: 1.0, blue: 0.94)
            case .indigo: return Color(red: 0.29, green: 0.0, blue: 0.51)
            case .violet: return Color(red: 0.93, green: 0.51, blue: 0.93)
            case .plum: return Color(red: 0.87, green: 0.63, blue: 0.87)
            case .tan: return Color(red: 0.82, green: 0.71, blue: 0.55)
        }
    }
    
    func toColorPro() -> ColorPro {
        return ColorPro(title: self.rawValue, color: self.colorValue)
    }

    static func fromColorName(colorName: String) -> ColorProvider {
        return ColorProvider(rawValue: colorName) ?? .black
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int = UInt64()
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue:  Double(b) / 255, opacity: Double(a) / 255)
    }
}

// MARK: - Gradient Presets
extension LinearGradient {
    
    static var softRed: LinearGradient {
        LinearGradient(
            colors: [
                Color.red.opacity(0.85),
                Color.red.opacity(0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var softBlue: LinearGradient {
        LinearGradient(
            colors: [
                Color.blue.opacity(0.85),
                Color.blue.opacity(0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var softGreen: LinearGradient {
        LinearGradient(
            colors: [
                Color.green.opacity(0.8),
                Color.green.opacity(0.5)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var softYellow: LinearGradient {
        LinearGradient(
            colors: [
                Color.yellow.opacity(0.9),
                Color.orange.opacity(0.6)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var softBlack: LinearGradient {
        LinearGradient(
            colors: [
                Color.black.opacity(0.85),
                Color.gray.opacity(0.55)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static var softGray: LinearGradient {
        LinearGradient(
            colors: [
                Color.gray.opacity(0.6),
                Color.gray.opacity(0.3)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
