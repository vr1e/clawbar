import AppKit
import Observation
import Testing
@testable import ClawBar
import ClawBarCard
import ClawBarShared

/// The laid-out card driven as the app drives it: the engine touched, a sync, SwiftUI's layout, a refresh.
@MainActor
@Suite struct LaidOutCardTests {
    @Test func underTheHaywireEveryReaderButTheDrawingTakesThePresentedViewState() throws {
        func chart(_ c: inout SnapshotCase) {
            c.config.expanded = true
            c.config.showHistory = true
            c.data.history = Samples.history
            c.data.projects = Samples.projects
        }
        let card = try HostedCard(case: "scene-cyberpunk-relic", edit: chart)
        var c = try #require(SnapshotCases.all().first { $0.name == "scene-cyberpunk-relic" })
        chart(&c)
        SnapshotMode.settle(card.engine, c, measure: card.laidOut.measure)
        card.laidOut.sync()
        card.relayout()
        // The same data through an engine that never went haywire.
        let plain = SnapshotMode.engine(for: c, lang: .en)
        #expect(card.laidOut.drawn == card.engine.shown && card.laidOut.drawn != plain.presented)

        let regions = card.regions
        let version = try card.center(.version)
        #expect(regions.click(at: version) == CardClick.on(.version, in: plain.presented))
        let explained = plain.presented.parts.filter { !$0.tooltip.isEmpty }
        #expect(explained.count > 5)
        for part in explained {
            #expect(card.tooltips.contains { $0.id == .part(part.id) }, "\(part.id)")
            #expect(card.laidOut.tooltip(.part(part.id), now: Samples.now, timeZone: Samples.timeZone) == part.tooltip, "\(part.id)")
        }

        let p = try card.center(.history)
        card.laidOut.pointerMoved(to: p)
        plain.hover(chartX: try #require(regions.chartX(at: p)))
        #expect(card.engine.historyHover != nil && card.engine.historyHover == plain.historyHover)
    }

    @Test func aSyncReportsMovedWheneverTheTooltipRegionsDifferAfterwards() throws {
        let cases = SnapshotCases.all().filter(\.card)
        let card = try HostedCard(case: cases[0].name)
        var differed = 0, heartsCameBack = 0
        /// The engine touched and synced: a change in the regions comes with a "moved", and so does one layout brings.
        func afterSync(_ what: String, _ touch: () throws -> Void) rethrows {
            let before = card.regions.tooltips, moves = card.moves
            try touch()
            if card.regions.tooltips != before {
                differed += 1
                #expect(card.moves > moves, "\(what)")
            }
            card.relayout()
            #expect(card.tooltips == card.regions.tooltips, "\(what)")
        }
        for c in cases.dropFirst() {
            try afterSync("\(c.name) presented") { try card.present(case: c.name) }
            let hearts = card.laidOut.hearts.visible
            afterSync("\(c.name) ticked") { card.tick() }
            // Hearts back at a rect published earlier: no layout reports them, so the sync has to.
            if !hearts, card.laidOut.hearts.visible, card.laidOut.rects[.hearts] != nil { heartsCameBack += 1 }
        }
        #expect(differed > 20 && heartsCameBack > 0)
    }

    /// The triggers a changed view state or a new rect hides in the walk above, each on its own.
    @Test func theScaleAndWhatShowsEachReportMovedOnTheirOwn() throws {
        let card = try HostedCard()
        card.tick()
        card.relayout()

        // A new scale moves the sky's regions before SwiftUI has laid anything out again.
        var before = card.regions.tooltips, moves = card.moves
        card.laidOut.scale = 2
        #expect(card.regions.tooltips != before && card.moves > moves)
        #expect(card.tooltips == card.regions.tooltips)
        card.relayout()

        // The sky switched off leaves the view state and every rect as they were.
        let presented = card.engine.presented
        before = card.regions.tooltips
        moves = card.moves
        try card.present { $0.config.showSky = false }
        #expect(card.engine.presented == presented)
        #expect(!before.filter { $0.id == .sky }.isEmpty && !card.regions.tooltips.contains { $0.id == .sky })
        #expect(card.moves > moves && card.tooltips == card.regions.tooltips)

        // Clawd hiding with no sky and no hearts changes no tooltip region. It still reports, so the hearts' tooltip
        // never leans on the engine blanking them as he hides.
        let quiet = try HostedCard(case: "loading") { $0.config.showSky = false }
        quiet.tick()
        #expect(!quiet.laidOut.hearts.visible)
        let loading = quiet.engine.presented
        moves = quiet.moves
        try quiet.present(case: "loading") {
            $0.config.showSky = false
            $0.config.showMascot = false
        }
        #expect(quiet.engine.presented == loading && quiet.regions.rects(.sprite).isEmpty)
        #expect(quiet.moves > moves)
    }

    @Test func aRestingPointerGetsTheReadoutOnTheRefreshAfterLayoutAndLosesItWhenTheChartCloses() throws {
        let chart = try HostedCard(case: "history").center(.history)
        // A card that never laid a chart out, with the pointer resting where one will open.
        let card = try HostedCard()
        card.laidOut.pointerMoved(to: chart)
        #expect(card.engine.historyHover == nil)
        try card.present(case: "history")
        // The refresh a sync asks for comes before SwiftUI has published the chart's rect.
        #expect(card.laidOut.rects[.history] == nil && card.engine.historyHover == nil)
        card.relayout()
        #expect(abs(try #require(card.engine.historyHover).x - 118) < 0.01)
        // The rect stays published where it was, so only the view state says the chart is gone.
        try card.present(case: "sample")
        #expect(card.laidOut.rects[.history] != nil && card.engine.historyHover == nil)
    }

    @Test func aSyncThatChangedOnlyClawdLeavesTheHeartsModelUntouched() throws {
        let card = try HostedCard()
        card.tick()
        #expect(card.laidOut.hearts.visible)
        nonisolated(unsafe) var heartsWritten = false
        withObservationTracking { _ = card.laidOut.hearts } onChange: { heartsWritten = true }
        let clawd = card.engine.frame.clawd
        card.tick()
        #expect(card.engine.frame.clawd != clawd && card.engine.frame.clawd.hearts == clawd.hearts)
        #expect(!heartsWritten)
        // The tracking is live: a tick that changes the hearts writes them.
        card.engine.perform(.hearts(1))
        card.tick()
        #expect(heartsWritten)
    }
}
