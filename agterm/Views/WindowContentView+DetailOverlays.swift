import agtermCore
import SwiftUI

extension WindowContentView {
    /// The terminal search bar, attached as a top-aligned `.overlay` on `detailPane` — NOT inside any
    /// session's `sessionDetail`/HSplitView ZStack, so toggling it never perturbs the split and overruns the
    /// NSSplitView into the titlebar. Shown only while zoom is off and the active session's `searchActive`
    /// is set; the needle binding drives the query through `actions.updateSearchNeedle`.
    @ViewBuilder var searchBarLayer: some View {
        if terminalZoom.target == nil, let session = store.activeSession, session.searchActive {
            TerminalSearchBar(
                needle: Binding(
                    get: { session.searchNeedle },
                    // updateSearchNeedle is the single writer of the active session's searchNeedle.
                    set: { actions.updateSearchNeedle($0) }
                ),
                displayText: session.searchDisplayText,
                onNext: { actions.navigateSearch(.next) },
                onPrevious: { actions.navigateSearch(.previous) },
                onClose: { actions.endSearch() },
                chromeText: chromeText,
                terminalColor: terminalColor
            )
            .padding(.top, 8)
            .padding(.trailing, 8)
        }
    }

    /// The hovered-link URL banner, attached as a bottom-aligned `.overlay` on `detailPane` — the same
    /// out-of-`sessionDetail` placement as the search bar above, so showing/hiding it never perturbs the
    /// HSplitView. One layer per window reading the ACTIVE session's `hoverUrl` (whichever of its surfaces
    /// the pointer is over writes it), composited above the whole deck — pane(s), scratch, and overlay
    /// alike. Hidden while zoom or the dashboard is up (their layers cover the deck; the dashboard's
    /// view-only cells never set `hoverUrl` anyway — `deckVisible: false`).
    @ViewBuilder var hoverUrlLayer: some View {
        if terminalZoom.target == nil, !dashboard.isOpen,
           let session = store.activeSession, let url = session.hoverUrl {
            URLHoverBanner(url: url, chromeText: chromeText, terminalColor: terminalColor)
                .padding(.horizontal, 8)
                .padding(.bottom, 8)
        }
    }
}
