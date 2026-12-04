// The built-in skins of clawd-usage-winwidget 1.19.0's `skins/` folder (MIT, see LICENSE), copied as they are but for
// ClawBar's redraws with `under:`: Astronaut, Dracula crab, Nerd, Netrunner, Orange parka, Skeleton crab, Square pants
// and Zombie crab.

/// The skins that ship with ClawBar: Classic, then upstream's files in `Get-Skins`' order, by file name.
public enum BuiltInSkin: String, Sendable, CaseIterable {
    case classic
    case astronaut, bow, crown, cyanbeanie, dracula, ears, flowershorts, frankenstein, frost, frycook, headtie, nerd
    case netrunner, parka, party, pompom, redcrab, rockerboy, santa, shades, skeleton, squarepants, tired, tophat
    case ushanka, witch, zombie

    public var skin: Skin { Self.parsed[self]! }

    private static let parsed: [BuiltInSkin: Skin] = Dictionary(uniqueKeysWithValues: allCases.map { s in
        (s, s.file.flatMap { Skin.parse($0, id: s.rawValue) } ?? .classic)
    })

    /// The skin file's text; Classic has none.
    private var file: String? {
        switch self {
        case .classic: nil
        case .astronaut: #"""
            ---
            name: Astronaut
            top: -4
            under: g
            w: #F1F5F9
            g: #5593C5FD
            h: #E6FFFFFF
            c: #94A3B8
            ---
            ......wwwwwww.....
            ....wwgggggggww...
            ...wghhggggggggw..
            ..wghgggggggggggw.
            ..whggggggggggggw.
            ..wgggggggggggggw.
            ..wgggggggggggggw.
            ..wgggggggggggggw.
            ..ccccccccccccccc.
            """#
        case .bow: #"""
            ---
            name: Bow
            top: -3
            b: #EF4444
            k: #B91C1C
            ---
            ..........bb...bb.
            .........bbbb.bbbb
            .........bbbbkbbbb
            .........bbbb.bbbb
            ..........bb...bb.
            """#
        case .crown: #"""
            ---
            name: Crown
            g: #FBBF24
            r: #EF4444
            ---
            .....g...g...g....
            .....gg.ggg.gg....
            .....ggggggggg....
            .....ggrgggrgg....
            """#
        case .cyanbeanie: #"""
            ---
            name: Cyan beanie
            top: -4
            c: #22D3EE
            y: #FACC15
            ---
            ........yy........
            .......yyyy.......
            ....ccccccccccc...
            ...yyyyyyyyyyyyy..
            """#
        case .dracula: #"""
            ---
            name: Dracula crab
            body: #CFC8DC
            eyes: #DC2626
            top: -1
            under: h
            h: #3B3350
            c: #5B21B6
            r: #B91C1C
            d: #7F1D1D
            w: #F8FAFC
            ---
            .c...............c
            .c.hhhhhhhhhhhhh.c
            .crhh...hhh...hhrc
            .cr......h......rc
            .cr.............rc
            .cc.....ddd.....cc
            .cc.....w.w.....cc
            ...ccrwwrdrwwrcc..
            ...ccrwwwwwwwrcc..
            """#
        case .ears: #"""
            ---
            name: Cat ears
            o: #D77757
            p: #F9A8D4
            ---
            ...o...........o..
            ...oo.........oo..
            ...opo.......opo..
            ...oppo.....oppo..
            """#
        case .flowershorts: #"""
            ---
            name: Flower shorts
            body: #F9A8D4
            top: -2
            p: #F9A8D4
            g: #4ADE80
            v: #A855F7
            ---
            ........pp........
            .......pppp.......
            ..................
            ..................
            ..................
            ..................
            ..................
            ..................
            ...gvgggvgggvggg..
            ...vgggvgggvgggv..
            """#
        case .frankenstein: #"""
            ---
            name: Frankenstein crab
            body: #65A30D
            top: -2
            k: #1C1917
            s: #27272A
            g: #A1A1AA
            j: #292524
            w: #E7E5E4
            ---
            ...kkkkkkkkkkkkk..
            ...kkkkkkkkkkkkk..
            ...k.kk.kkk.kk.k..
            .......sssss......
            ..................
            .gg.............gg
            ..................
            ..................
            ...jjjjjwwwjjjjj..
            ...jjjjjjwjjjjjj..
            """#
        case .frost: #"""
            ---
            name: Frost
            body: #93C5FD
            eyes: #0C4A6E
            w: #F8FAFC
            b: #2563EB
            ---
            .........w........
            ......bbbbbbb.....
            ....wwwwwwwwwww...
            """#
        case .frycook: #"""
            ---
            name: Fry cook hat
            top: -4
            w: #F8FAFC
            b: #2563EB
            g: #CBD5E1
            ---
            .....wwwwwwwww....
            .....wwwwbwwww....
            .....wwwbbbwww....
            ....ggggggggggg...
            """#
        case .headtie: #"""
            ---
            name: Head tie
            top: -4
            r: #DC2626
            s: #1E3A8A
            k: #991B1B
            ---
            ................rr
            ...............rsr
            ..............rsr.
            ...rrsrrrsrrrsrkk.
            ................r.
            ................r.
            """#
        case .nerd: #"""
            ---
            name: Nerd
            top: 1
            under: g
            f: #1F2937
            w: #F8FAFC
            g: #80DBEAFE
            ---
            ...fffff...fffff..
            ...fgggffwffgggf..
            ...fgggf...fgggf..
            ...fffff...fffff..
            """#
        case .netrunner: #"""
            ---
            name: Netrunner
            eyes: #5EF6FF
            top: -1
            under: v
            k: #1E1B2E
            v: #FF0F172A
            c: #5EF6FF
            ---
            ....kkkckkkckkk...
            ..................
            ..kvvvvvvvvvvvvvk.
            ..kvvvvvvvvvvvvvk.
            ..kvvvvvvvvvvvvvk.
            """#
        case .parka: #"""
            ---
            name: Orange parka
            body: #F97316
            top: -2
            under: fs
            o: #EA580C
            f: #8A4B1D
            s: #D77757
            d: #78350F
            ---
            .....ooooooooo....
            ...oofffffffffoo..
            ..oofsssssssssfoo.
            ..ofsssssssssssfo.
            ..ofsssssssssssfo.
            ..ofsssssssssssfo.
            ...ffsssssssssff..
            ....fffffffffff...
            .......d...d......
            """#
        case .party: #"""
            ---
            name: Party
            p: #EC4899
            y: #FDE047
            w: #FFFFFF
            ---
            .........w........
            ........ppp.......
            ........pyp.......
            .......ppppp......
            .......yyyyy......
            ......ppppppp.....
            .....ppyyyyypp....
            """#
        case .pompom: #"""
            ---
            name: Pompom beanie
            top: -4
            b: #2563EB
            r: #DC2626
            ---
            ........rr........
            .......rrrr.......
            ....bbbbbbbbbbb...
            ...rrrrrrrrrrrrr..
            """#
        case .redcrab: #"""
            ---
            name: Red crab
            body: #DC2626
            top: -4
            r: #B91C1C
            w: #F8FAFC
            k: #141416
            ---
            ....wkw.....wkw...
            ....www.....www...
            .....r.......r....
            .....r.......r....
            """#
        case .rockerboy: #"""
            ---
            name: Rockerboy
            top: -2
            k: #1C1917
            g: #D4A017
            s: #3B1F0E
            h: #F59E0B
            c: #E5E7EB
            d: #9CA3AF
            ---
            .....kkkkkkkkkk...
            ...kkkkkkkkkkkkkk.
            ...k..........kkk.
            ...ggggggggggggg..
            ...ghssg...ghssg..
            ....sss.....sss...
            .........k......cc
            ........kkk.....dc
            """#
        case .santa: #"""
            ---
            name: Santa hat
            r: #DC2626
            w: #F8FAFC
            ---
            .............ww...
            ..........rrrww...
            .........rrrr.....
            ........rrrrr.....
            .......rrrrrrr....
            ......rrrrrrrrr...
            ...wwwwwwwwwwwww..
            """#
        case .shades: #"""
            ---
            name: Shades
            top: 1
            s: #111827
            w: #9CA3AF
            ---
            ...sssssssssssss..
            ...swsss...swsss..
            ....sss.....sss...
            """#
        case .skeleton: #"""
            ---
            name: Skeleton crab
            body: #E7E5E4
            eyes: #F8FAFC
            top: 0
            under: s
            s: #1C1917
            k: #1C1917
            ---
            ..................
            ....sss.....sss...
            ....sss.....sss...
            ....sss..k..sss...
            ....sss.k.k.sss...
            ..................
            .....kkkkkkkkk....
            ......k.k.k.k.....
            """#
        case .squarepants: #"""
            ---
            name: Square pants
            body: #FDE047
            top: 0
            under: wh
            w: #F8FAFC
            h: #CA8A04
            s: #F8FAFC
            r: #DC2626
            p: #92400E
            ---
            ....www.h...www...
            ....www.....www...
            ....www..h..www...
            ...hwww.....www...
            ..............h...
            ...........hh.....
            ...ssssssrssssss..
            ...pppppprpppppp..
            """#
        case .tired: #"""
            ---
            name: Tired
            body: #BD7F6B
            top: 3
            d: #3F2A36
            p: #7A5156
            ---
            ....p.p.....p.p...
            ....ddd.....ddd...
            """#
        case .tophat: #"""
            ---
            name: Top hat
            k: #4B5563
            r: #DC2626
            ---
            ......kkkkkkk.....
            ......kkkkkkk.....
            ......kkkkkkk.....
            ......rrrrrrr.....
            ...kkkkkkkkkkkkk..
            """#
        case .ushanka: #"""
            ---
            name: Green ushanka
            top: -3
            g: #22C55E
            d: #15803D
            ---
            .....ggggggggg....
            ...ggggggggggggg..
            ..ddddddddddddddd.
            .dd.............dd
            .dd.............dd
            ..d.............d.
            """#
        case .witch: #"""
            ---
            name: Witch hat
            k: #7C3AED
            o: #F97316
            ---
            ..........kk......
            .........kkk......
            ........kkkk......
            .......kkkkkk.....
            .......oooooo.....
            ...kkkkkkkkkkkkk..
            """#
        case .zombie: #"""
            ---
            name: Zombie crab
            body: #84A66B
            eyes: #FDE68A
            top: -1
            under: pqsd
            p: #F9A8D4
            q: #EC4899
            s: #34482A
            d: #5B7A48
            b: #3B5B8C
            r: #9F1239
            ---
            ....pqp...........
            ...pqppq..........
            ...rsss.....sss...
            ...rsss.....sss...
            ....sss.....sss...
            ....sss....dsss...
            ......dd..........
            ...bbbbbbbbbbbbb..
            ...b.bb..bbb.b.b..
            """#
        }
    }
}
