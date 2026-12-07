import SwiftUI

// The app targets iOS 18 / watchOS 11. System components (tab bar, lists,
// dialogs) pick up Liquid Glass on their own on 26+; only our custom glass
// needs gating, with the pre-26 look as the fallback.

extension View {
    /// Primary action: prominent glass on 26+, bordered prominent earlier.
    @ViewBuilder
    func primaryGlassButtonStyle() -> some View {
        if #available(iOS 26.0, watchOS 26.0, *) {
            buttonStyle(.glassProminent)
        } else {
            buttonStyle(.borderedProminent)
        }
    }

    /// Secondary action: glass on 26+, bordered earlier.
    @ViewBuilder
    func secondaryGlassButtonStyle() -> some View {
        if #available(iOS 26.0, watchOS 26.0, *) {
            buttonStyle(.glass)
        } else {
            buttonStyle(.bordered)
        }
    }
}

/// GlassEffectContainer on 26+, plain content earlier.
struct GlassGroup<Content: View>: View {
    var spacing: CGFloat? = nil
    @ViewBuilder var content: Content

    var body: some View {
        if #available(iOS 26.0, watchOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) { content }
        } else {
            content
        }
    }
}
