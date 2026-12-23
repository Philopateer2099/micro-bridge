import AppKit
import SwiftUI

/// The window's own colors, one set for the dark and one for the light.
enum Theme {
    private static func pair(dark: UInt32, light: UInt32) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let rgb = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light
            return NSColor(srgbRed: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255,
                           blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
        })
    }

    static let window = pair(dark: 0x181818, light: 0xFFFFFF)
    static let sidebar = pair(dark: 0x1D1D1D, light: 0xF7F7F8)
    static let card = pair(dark: 0x232323, light: 0xF7F7F8)
    /// A line between two things, and around a card.
    static let line = pair(dark: 0x2D2D2D, light: 0xE4E4E7)
    /// What the sidebar and the lists put behind the thing that is chosen.
    static let chosen = pair(dark: 0x2F2F2F, light: 0xE9E9EC)
    /// A dialog over the window.
    static let dialog = pair(dark: 0x2C2C2C, light: 0xFFFFFF)
}

/// The wide card with the pad in the middle of it.
struct PadCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .continuous)
        VStack(spacing: 14) { content }
            .padding(.vertical, 20)
            .frame(maxWidth: .infinity)
            .background(shape.fill(Theme.card))
            .overlay(shape.strokeBorder(Theme.line))
    }
}

/// A small rounded label: a fact about the pad, or a mark on a setting.
struct Chip: View {
    var symbol: String?
    var text: String
    var tint: Color?

    init(_ text: String, symbol: String? = nil, tint: Color? = nil) {
        self.text = text
        self.symbol = symbol
        self.tint = tint
    }

    var body: some View {
        HStack(spacing: 5) {
            if let symbol { Image(systemName: symbol).font(.system(size: 10, weight: .semibold)) }
            Text(text).font(.system(size: 11.5, weight: .medium)).lineLimit(1)
        }
        .foregroundStyle(tint ?? Color.primary.opacity(0.8))
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill((tint ?? Color.primary).opacity(0.1)))
        .overlay(Capsule().strokeBorder((tint ?? Color.primary).opacity(0.14)))
        .fixedSize()
    }
}

/// The app's icon very small, beside the app's name: six lit keys in a case, like icon/32.png.
struct PadMark: View {
    var side: CGFloat

    private static let lights: [[UInt32]] = [[0x4D68FF, 0xFF7A1A, 0x1EFF62], [0xFFFFFF, 0xFF2450, 0x4D68FF]]

    var body: some View {
        let unit = side / 32
        ZStack {
            RoundedRectangle(cornerRadius: 7 * unit, style: .continuous).fill(Color(rgb: 0xCED3DD))
            VStack(spacing: 2 * unit) {
                ForEach(Self.lights, id: \.self) { row in
                    HStack(spacing: 2 * unit) {
                        ForEach(row, id: \.self) { rgb in
                            RoundedRectangle(cornerRadius: 2 * unit, style: .continuous).fill(Color(rgb: rgb))
                                .frame(width: 8 * unit, height: 8 * unit)
                        }
                    }
                }
            }
        }
        .frame(width: side, height: side)
    }
}
