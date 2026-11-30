import AppKit
import SwiftUI

enum TextleyTheme {
    static let accent = Color.white
    static let canvas = Color.black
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
                buttonStyle(.glassProminent).foregroundStyle(.black)
            } else {
                buttonStyle(.glass).tint(nil)
            }
        } else if prominent {
            buttonStyle(.borderedProminent).foregroundStyle(.black)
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
