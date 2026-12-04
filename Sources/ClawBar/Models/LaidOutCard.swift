import CoreGraphics
import Foundation
import SwiftUI
import ClawBarCard
import ClawBarShared

/// The card engine's output put into the card's views and measured. Its driver made the engine and keeps calling it,
/// then syncs; the widget panel, the offscreen renderer and the tests each host `view`.
final class LaidOutCard {
    private let engine: CardEngine
    /// Only this type and the card's views touch the observed models.
    private let app = AppModel()
    private let animation = AnimationModel()
    private let layout = LayoutModel()
    /// False for the recorder, whose GIFs leave the developer caption out.
    private let developerCaption: Bool
    /// Card space, while the pointer is over the card.
    private var pointer: CGPoint?
    /// The presented view state as of the last sync, to tell when it changed; the regions read the engine's own.
    private var synced: WidgetViewState

    /// The regions may have moved: a sync changed the presented view state, what shows or the scale, or SwiftUI
    /// published a new rect. The driver answers with `refresh`, once SwiftUI has laid the change out.
    var onRegionsMoved: (() -> Void)?
    /// The card's `size` changed, during SwiftUI's layout pass.
    var onResize: (() -> Void)?

    init(_ engine: CardEngine, scale: Double, developerCaption: Bool = true) {
        self.engine = engine
        self.developerCaption = developerCaption
        synced = engine.presented
        app.scale = scale
        layout.onRectsChange = { [weak self] in self?.onRegionsMoved?() }
        layout.onCardSize = { [weak self] _ in self?.onResize?() }
        sync()
    }

    /// The card at its own size, for the driver to host.
    var view: LaidOutCardView { LaidOutCardView(app: app, animation: animation, layout: layout) }

    /// The global scale k.
    var scale: Double {
        get { app.scale }
        set {
            guard newValue != app.scale else { return }
            app.scale = newValue
            onRegionsMoved?()
        }
    }

    /// What the engine has now, into the models the views observe; each is written only when it changed, so the
    /// hearts view sleeps through Clawd's ticks. The driver calls it after touching the engine.
    func sync() {
        var moved = false
        if app.mascotVisible != engine.mascotVisible {
            app.mascotVisible = engine.mascotVisible
            moved = true
        }
        if app.skyVisible != engine.skyVisible {
            app.skyVisible = engine.skyVisible
            moved = true
        }
        let heartsVisible = animation.hearts.visible
        animation.publish(developerCaption ? engine.frame : Self.captionless(engine.frame))
        if animation.hearts.visible != heartsVisible { moved = true }
        if app.view != engine.shown { app.view = engine.shown }
        if app.historyHover != engine.historyHover { app.historyHover = engine.historyHover }
        if synced != engine.presented {
            synced = engine.presented
            moved = true
        }
        if moved { onRegionsMoved?() }
    }

    private static func captionless(_ frame: AnimationFrame) -> AnimationFrame {
        var frame = frame
        frame.clawd.devCaption = ""
        return frame
    }

    // MARK: What the card measured

    /// What the engine's step reads of the layout.
    var measure: CardMeasure { layout.measure(scale: app.scale) }

    /// Zero before the first layout.
    var size: CGSize { layout.cardSize }

    /// The rects the card published, in card space; a hidden part's stays where it last was.
    var rects: [CardRectID: CGRect] { layout.rects }

    /// What the views draw: the shown view state as of the last sync.
    var drawn: WidgetViewState { app.view }

    /// The hearts as of the last sync.
    var hearts: HeartsFrame { animation.hearts }

    // MARK: Regions

    /// From the presented view state and what the views show now; derived on every call, never kept.
    var regions: CardRegions {
        .make(
            view: engine.presented, scale: app.scale, mascotVisible: app.mascotVisible, skyVisible: app.skyVisible,
            sprite: animation.clawd.spriteRect, heartsVisible: animation.hearts.visible, rects: layout.rects,
            numberWidth: layout.numberWidth
        )
    }

    /// What a tooltip says when it shows; the driver brings the clock for the sky's.
    func tooltip(_ id: TooltipID, now: Date, timeZone: TimeZone) -> String {
        CardRegions.text(id, view: engine.presented, hearts: animation.hearts) {
            engine.skyTooltip(now: now, timeZone: timeZone)
        }
    }

    /// The driver's answer to `onRegionsMoved`: the tooltip regions to register, and the chart's readout read again,
    /// since the chart can move or close under a resting pointer.
    func refresh() -> [TooltipRegion] {
        let regions = regions
        readOut(regions)
        return regions.tooltips
    }

    // MARK: Pointer

    /// The pointer moved over the card, in card space. Returns the regions it was read against, for the cursor.
    @discardableResult
    func pointerMoved(to p: CGPoint) -> CardRegions {
        pointer = p
        let regions = regions
        readOut(regions)
        return regions
    }

    func pointerLeft() {
        pointer = nil
        engine.hover(chartX: nil)
        sync()
    }

    /// The chart's readout under the pointer, or the legend again once it is off the chart.
    private func readOut(_ regions: CardRegions) {
        engine.hover(chartX: pointer.flatMap { regions.chartX(at: $0) })
        sync()
    }
}

/// The card at scale k and its own size, on a laid-out card's models.
struct LaidOutCardView: View {
    fileprivate let app: AppModel
    fileprivate let animation: AnimationModel
    fileprivate let layout: LayoutModel

    var body: some View {
        CardView(app: app, animation: animation, layout: layout)
            .environment(\.uiScale, app.scale)
            .fixedSize()
    }
}
