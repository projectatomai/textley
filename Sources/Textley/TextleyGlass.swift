import AppKit
import SwiftUI

enum TextleyTheme {
    static let accent = Color(nsColor: NSColor(name: nil) { appearance in
        if appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua {
            return NSColor(srgbRed: 198 / 255, green: 178 / 255, blue: 250 / 255, alpha: 1)
        }
        return NSColor(srgbRed: 101 / 255, green: 69 / 255, blue: 168 / 255, alpha: 1)
    })
}

struct TextleyGlassGroup<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        if #available(macOS 26, *) {
            GlassEffectContainer(spacing: spacing, content: content)
        } else {
            content()
        }
    }
}

extension View {
    @ViewBuilder
    func textleyGlassButton(prominent: Bool = false) -> some View {
        if #available(macOS 26, *) {
            if prominent {
                buttonStyle(.glassProminent)
            } else {
                buttonStyle(.glass).tint(nil)
            }
        } else if prominent {
            buttonStyle(.borderedProminent)
        } else {
            buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    func textleyGlassSurface<S: Shape>(_ shape: S, tint: Color? = nil, interactive: Bool = false) -> some View {
        if #available(macOS 26, *) {
            glassEffect(.regular.tint(tint).interactive(interactive), in: shape)
        } else {
            background {
                shape
                    .fill(.regularMaterial)
                    .overlay { shape.fill(tint ?? .clear) }
                    .overlay { shape.stroke(Color.primary.opacity(0.12), lineWidth: 1) }
            }
        }
    }
}
