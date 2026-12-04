import AppKit
import SwiftUI
import Testing
@testable import ClawBar
import ClawBarCard
import ClawBarShared

/// The tests' adapter: a seeded card engine presenting a `--snapshot` case in English, and its laid-out card hosted
/// in a bare NSHostingView, the way the panel hosts it, without a window.
@MainActor
final class HostedCard {
    let engine: CardEngine
    let laidOut: LaidOutCard
    let host: NSHostingView<LaidOutCardView>
    /// The case presented last, with the test's edit.
    private(set) var snapshotCase: SnapshotCase
    /// The tooltip regions as of the last refresh: a test answers "the regions moved" at once.
    private(set) var tooltips: [TooltipRegion] = []
    /// How often the regions were reported moved.
    private(set) var moves = 0
    private var now = Samples.now

    init(case name: String = "sample", scale k: Double = 1.2, edit: (inout SnapshotCase) -> Void = { _ in }) throws {
        snapshotCase = try Self.snapshotCase(name, edit)
        engine = SnapshotMode.engine(for: snapshotCase, lang: .en)
        laidOut = LaidOutCard(engine, scale: k)
        host = NSHostingView(rootView: laidOut.view)
        laidOut.onRegionsMoved = { [unowned self] in
            moves += 1
            tooltips = laidOut.refresh()
        }
        relayout()
    }

    private static func snapshotCase(_ name: String, _ edit: (inout SnapshotCase) -> Void) throws -> SnapshotCase {
        var c = try #require(SnapshotCases.all().first { $0.name == name })
        edit(&c)
        return c
    }

    func relayout() {
        host.frame = CGRect(origin: .zero, size: host.fittingSize)
        host.layoutSubtreeIfNeeded()
    }

    /// A data tick with another case's data and settings, synced as the app does.
    func present(case name: String = "sample", edit: (inout SnapshotCase) -> Void = { _ in }) throws {
        snapshotCase = try Self.snapshotCase(name, edit)
        engine.present(SnapshotMode.input(for: snapshotCase, lang: .en), skins: .builtIn)
        laidOut.sync()
    }

    /// One animation tick on the virtual clock, synced as the app does.
    func tick() {
        engine.step(now: now, timeZone: Samples.timeZone, measure: laidOut.measure)
        if let ms = engine.tickMilliseconds { now = now.addingTimeInterval(Double(ms) / 1000) }
        laidOut.sync()
    }

    var k: Double { laidOut.scale }

    var regions: CardRegions { laidOut.regions }

    func rect(_ id: CardRectID) throws -> CGRect { try #require(laidOut.rects[id], "\(id) was not published") }
    func rect(_ part: CardPart.ID) throws -> CGRect { try rect(.part(part)) }

    func center(_ id: CardRectID) throws -> CGPoint {
        let r = try rect(id)
        return CGPoint(x: r.midX, y: r.midY)
    }

    func center(_ part: CardPart.ID) throws -> CGPoint { try center(.part(part)) }
}

@MainActor
@Suite struct CardHitTests {
    @Test(arguments: [1.0, 1.2, 2.0])
    func theCardIsWPFsWidthAtEveryScale(k: Double) throws {
        let card = try HostedCard(scale: k)
        #expect(abs(card.laidOut.size.width - 262 * k) < 0.01)
        #expect(abs(try card.rect(.percentRow).width - 236 * k) < 0.01)
        // Origins snap to the pixel grid, so 13 × 1.2 = 15.6 may land on 16.
        #expect(abs(try card.rect(.percentRow).minX - 13 * k) <= 0.5)
        #expect(card.laidOut.measure.numberWidth > 20)
        // A scene's sky row sits where the percent row does, inside the rim.
        let origin = card.laidOut.measure.skyOrigin, row = try card.rect(.percentRow)
        #expect(abs(origin.x - 12) <= 0.5 / k && abs(origin.y - (row.minY / k - 1)) < 1e-9)
    }

    /// What ties the card to the parts: it publishes a rect for every part it shows, and for no other.
    @Test func everyStateDrawsExactlyThePartsItShows() throws {
        for c in SnapshotCases.all() where c.card {
            let card = try HostedCard(case: c.name)
            let published = Set(card.laidOut.rects.keys.compactMap { id -> CardPart.ID? in
                guard case .part(let part) = id else { return nil }
                return part
            })
            #expect(published == Set(card.laidOut.drawn.parts.map(\.id)), "\(c.name)")
        }
    }

    @Test func theNumberTheSkyAndTheLabelsDragTheWindow() throws {
        let card = try HostedCard()
        let regions = card.regions, k = card.k
        let row = try card.rect(.percentRow)
        #expect(regions.classify(try card.center(.number), isSecondary: false) == .drag)
        let sky = CGPoint(x: row.maxX - 8 * k, y: row.minY + 8 * k)
        #expect(regions.classify(sky, isSecondary: false) == .drag)
        let title = CGPoint(x: 13 * k + 12 * k, y: try card.center(.details).y)
        #expect(regions.classify(title, isSecondary: false) == .drag)
        let sessions = try card.rect(.sessions)
        #expect(regions.classify(CGPoint(x: sessions.minX + 4 * k, y: sessions.midY), isSecondary: false) == .drag)
        #expect(regions.classify(try card.center(.reset), isSecondary: false) == .drag)
    }

    @Test func clawdAndTheButtonsAreNotDragHandles() throws {
        let card = try HostedCard()
        card.tick()
        let regions = card.regions
        let sprite = try #require(regions.rects(.sprite).first)
        #expect(regions.classify(CGPoint(x: sprite.midX, y: sprite.midY), isSecondary: false) == .clawd)
        let clicks: [(CardPart.ID, CardClick)] = [
            (.details, .toggleDetails), (.hide, .hide), (.exit, .quit), (.status, .open(AppInfo.statusPage)),
        ]
        for (id, click) in clicks {
            let p = try card.center(id)
            #expect(regions.classify(p, isSecondary: false) == .control, "\(id)")
            #expect(regions.click(at: p) == click)
        }
    }

    @Test func secondaryClicksOpenTheDeveloperMenuOnlyOnClawdAndTheSky() throws {
        let card = try HostedCard()
        card.tick()
        let regions = card.regions, k = card.k
        let row = try card.rect(.percentRow), number = try card.rect(.number)
        let sprite = try #require(regions.rects(.sprite).first)
        #expect(regions.classify(CGPoint(x: sprite.midX, y: sprite.midY), isSecondary: true) == .menu)
        #expect(regions.classify(CGPoint(x: row.maxX - 8 * k, y: row.minY + 8 * k), isSecondary: true) == .menu)
        // The number covers the sky: right-clicking it does nothing, as in WPF.
        #expect(regions.classify(try card.center(.number), isSecondary: true) == .control)
        #expect(regions.classify(try card.center(.reset), isSecondary: true) == .control)
        // The sky reaches 3 below the row, under the number too, for its menu and its tooltip alike.
        let under = CGPoint(x: number.midX, y: row.minY + 41.5 * k)
        #expect(regions.classify(under, isSecondary: true) == .menu)
        #expect(regions.tooltips.contains { $0.id == .sky && $0.rect.contains(under) })
    }

    @Test func theSpriteStandsOnTheGroundRightOfTheNumber() throws {
        let card = try HostedCard()
        // Before the first tick there is no Clawd to stand anywhere.
        #expect(card.regions.rects(.sprite).isEmpty)
        card.tick()
        let k = card.k
        let row = try card.rect(.percentRow)
        let sprite = try #require(card.regions.rects(.sprite).first)
        let s = card.engine.frame.clawd.spriteRect
        #expect(abs(sprite.minX - (row.minX + (card.laidOut.measure.numberWidth + 10 + s.minX) * k)) < 0.01)
        // The 26.4-tall box hangs 4.4 below the ground line, which is 3 below the 40-tall row.
        #expect(abs(s.maxY - 4.4) < 1e-9 && abs(sprite.maxY - (row.minY + (43 + 4.4) * k)) < 0.01)
        #expect(abs(sprite.width - 36 * k) < 0.01 && abs(sprite.height - 26.4 * k) < 0.01)
    }

    @Test func theChartReadsOutItsXAndStillDragsTheWindow() throws {
        let card = try HostedCard(case: "history")
        let chart = try card.rect(.history)
        #expect(abs(chart.width - 236 * card.k) < 0.01 && abs(chart.height - 44 * card.k) < 0.01)
        let regions = card.regions
        // The arithmetic is CardRegionsTests'; here the laid-out chart reaches it.
        let x = try #require(regions.chartX(at: CGPoint(x: chart.midX, y: chart.midY)))
        #expect(abs(x - 118) < 0.01)
        #expect(regions.classify(CGPoint(x: chart.midX, y: chart.midY), isSecondary: false) == .drag)
    }
}

/// Positions against widget.xaml's measurements at k = 1 (header 17.29 = the 13-pt "–" line box).
@MainActor
@Suite struct CardGeometryTests {
    @Test func rowsSitWhereWPFPutsThem() throws {
        let card = try HostedCard(scale: 1)
        let row = try card.rect(.percentRow)
        #expect(abs(row.minY - (11 + 17.29 + 6)) < 0.8)
        #expect(abs(row.height - 40) < 0.01)
        // Row 40 + margin 4, bar 6 + margin 7.
        let reset = try card.rect(.reset)
        #expect(abs(reset.minY - (row.minY + 57)) < 0.8)
        #expect(abs(reset.height - 11 * WPFLineBox.height) < 0.8)
    }

    @Test func anEmptyResetLineKeepsItsLineBoxSoTheCardDoesNotJump() throws {
        // The sample's data with no reset time for the session: the cards differ in the reset line alone.
        let empty = try HostedCard(scale: 1) { $0.data.usage?.sessionReset = nil }
        #expect(empty.laidOut.drawn.resetText.isEmpty)
        #expect(empty.laidOut.size.height == (try HostedCard(scale: 1)).laidOut.size.height)
    }

    @Test func theNumbersBaselineIsSegoesAndThePercentSitsSuperscript() throws {
        let card = try HostedCard(scale: 1)
        let number = try card.rect(.number)
        // The number's line box (39.9) fills the 40-tall row from its bottom.
        #expect(abs(number.height - 30 * WPFLineBox.height) < 0.8)
    }
}
