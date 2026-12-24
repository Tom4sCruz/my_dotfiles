#!/usr/bin/env python3
"""Build TaucetiDot.ttf: one rounded square for the glyph on Neovim's start page.

It replaces U+F14FB (nf-md-square_rounded) through symbol_map in kitty.conf: the Nerd Font's
own square is smaller and leaves wide gaps. Needs python-fonttools. After changing a size:
  python3 dot.py && cp TaucetiDot.ttf ~/.local/share/fonts/ && fc-cache
"""
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

# units: 1000 per em. A dot has two terminal cells: 1200 wide, 1320 high (JetBrainsMono's metrics)
W, H, R = 1020, 1080, 250       # width, height, corner radius
ASC, DESC = 1020, -300

y0 = (ASC + DESC - H) // 2
x1, y1 = W, y0 + H
pen = TTGlyphPen(None)
pen.moveTo((0, y0 + R))
pen.lineTo((0, y1 - R)); pen.qCurveTo((0, y1), (R, y1))
pen.lineTo((x1 - R, y1)); pen.qCurveTo((x1, y1), (x1, y1 - R))
pen.lineTo((x1, y0 + R)); pen.qCurveTo((x1, y0), (x1 - R, y0))
pen.lineTo((R, y0)); pen.qCurveTo((0, y0), (0, y0 + R))
pen.closePath()

fb = FontBuilder(1000, isTTF=True)
fb.setupGlyphOrder([".notdef", "dot"])
fb.setupCharacterMap({0xF14FB: "dot"})
fb.setupGlyf({".notdef": TTGlyphPen(None).glyph(), "dot": pen.glyph()})
fb.setupHorizontalMetrics({".notdef": (600, 0), "dot": (600, 0)})
fb.setupHorizontalHeader(ascent=ASC, descent=DESC)
fb.setupNameTable({"familyName": "Tauceti Dot", "styleName": "Regular", "psName": "TaucetiDot-Regular",
                   "fullName": "Tauceti Dot", "uniqueFontIdentifier": "TaucetiDot-Regular"})
fb.setupOS2(sTypoAscender=ASC, sTypoDescender=DESC, usWinAscent=ASC, usWinDescent=-DESC)
fb.setupPost(isFixedPitch=1)
fb.save(Path(__file__).with_name("TaucetiDot.ttf"))
