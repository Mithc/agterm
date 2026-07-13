import SwiftUI

/// The hovered-link URL banner shown at the bottom of the detail area while a link is ⌘-hovered
/// (`Session.hoverUrl`), matching Ghostty.app's behavior. Bottom-leading by default; when the pointer
/// reaches the banner itself it flips to the trailing side (two mirrored copies swapped by opacity —
/// Ghostty's trick), so the banner never sits in the way of what you're pointing at. The flip relies on
/// the surface's NSTrackingArea being GEOMETRIC: a hit-testable banner above the terminal does not steal
/// `mouseMoved`/`mouseExited` from the surface, so hovering the banner can't clear the link state that
/// shows it.
struct URLHoverBanner: View {
    let url: String
    /// The terminal theme's foreground, like `TerminalSearchBar`.
    let chromeText: Color
    /// The terminal theme's background — an opaque backing so the text stays readable over any content.
    let terminalColor: Color

    /// The pointer is over the banner's default (leading) position, so the visible copy is the trailing one.
    @State private var hoveringLeading = false

    var body: some View {
        ZStack {
            HStack {
                banner
                    .opacity(hoveringLeading ? 0 : 1)
                    .onHover { hoveringLeading = $0 }
                Spacer(minLength: 0)
            }
            HStack {
                Spacer(minLength: 0)
                banner.opacity(hoveringLeading ? 1 : 0)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("hover-url-banner")
        .accessibilityLabel(url)
    }

    private var banner: some View {
        Text(verbatim: url)
            .font(.system(size: 11))
            .lineLimit(1)
            .truncationMode(.middle)
            .foregroundStyle(chromeText)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(terminalColor, in: RoundedRectangle(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(chromeText.opacity(0.18)))
    }
}
