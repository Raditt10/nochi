#!/usr/bin/env python3
"""Makes MaterialSymbolsRounded.ttf here from the full variable font of 14 MB, with only the icons that Nochi names in its code.

    python3 fonts/subset.py FULL.ttf     (needs fonttools)

FULL.ttf: variablefont/MaterialSymbolsRounded[FILL,GRAD,opsz,wght].ttf of https://github.com/google/material-design-icons
"""
import re
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

here = Path(__file__).resolve().parent
code = "".join(file.read_text() for file in here.parent.glob("*.qml"))
words = set(re.findall(r'"([a-z]+(?:_[a-z]+)*)"', code))
font = TTFont(sys.argv[1])
letter = {glyph: chr(code) for code, glyph in font.getBestCmap().items() if code < 128}

# An icon is a ligature of the letters of its name. Every other ligature goes, or the letters would keep all icons.
kept = set()
for lookup in font["GSUB"].table.LookupList.Lookup:
    for table in lookup.SubTable:
        table = getattr(table, "ExtSubTable", table)
        if table.LookupType != 4:
            continue
        for first, ligatures in list(table.ligatures.items()):
            name = lambda ligature: "".join(letter.get(glyph, "?") for glyph in [first, *ligature.Component])
            table.ligatures[first] = [ligature for ligature in ligatures if name(ligature) in words]
            kept |= {name(ligature) for ligature in table.ligatures[first]}
            if not table.ligatures[first]:
                del table.ligatures[first]

font = instancer.instantiateVariableFont(font, {axis.axisTag: axis.defaultValue for axis in font["fvar"].axes})
options = subset.Options(layout_features=["*"])
subsetter = subset.Subsetter(options)
subsetter.populate(text="".join(kept))
subsetter.subset(font)
font.save(here / "MaterialSymbolsRounded.ttf")
print(len(kept), "ikon:", *sorted(kept))
