#!/usr/bin/env python3
"""Draws the storybook garments and renders them into the widget's asset catalog.
Needs Python Playwright or Node Playwright (uses render.js). Run from anywhere."""
import json, pathlib, subprocess, math

HERE = pathlib.Path(__file__).parent
SVG = HERE / "svg"
ASSETS = HERE.parent / "WardrobeWidget" / "Assets.xcassets"
INK = "#2b1d2e"

def p(d, fill="none", sw=5, stroke=INK, extra=""):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round" {extra}/>'
def line(d, color=INK, sw=3, extra=""):
    return p(d, "none", sw, color, extra)
def circ(x, y, r, fill, sw=3):
    return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{INK}" stroke-width="{sw}"/>'
def stitch(d, color="#fff6e0"):
    return line(d, color, 2.5, 'stroke-dasharray="6 7" opacity=".85"')
def button(x, y, c="#f7d774", r=7):
    return circ(x, y, r, c, 3) + circ(x-2, y-1, 1, INK, 0) + circ(x+2, y+1, 1, INK, 0)

def hook():
    s = "M150 62 L150 48 C150 40 166 38 166 24 C166 2 134 2 134 24"
    return line(s, INK, 10) + line(s, "#e9c46a", 5)
def hanger():
    d = "M150 58 L72 92 Q62 98 74 100 L226 100 Q238 98 228 92 Z"
    return p(d, "#c98a4b", 5) + line("M90 93 L146 68", "#f0bd7e", 3) + hook()
def peg():
    return hook() + p("M138 58 h24 v22 h-24z", "#c98a4b", 5) + circ(150, 69, 4, "#e9c46a")

def clipped(cid, shape, inner):
    return f'<clipPath id="{cid}"><path d="{shape}"/></clipPath><g clip-path="url(#{cid})">{inner}</g>'

def top(shape, fill, deco, cid):
    return p(shape, fill, 0) + clipped(cid, shape, deco) + p(shape)

G = {}

# T-shirt: coral with cream stripes and a little sun on the chest
tee = "M112 80 Q150 108 188 80 L238 98 L278 158 L236 184 L222 166 L226 312 Q150 328 74 312 L78 166 L64 184 L22 158 L62 98 Z"
d = "".join(f'<rect x="0" y="{y}" width="300" height="14" fill="#fff1d6"/>' for y in (196, 232, 268))
d += '<path d="M188 80 L222 166 L226 330 L190 330 Z" fill="#000" opacity=".10"/>'
sun = "".join(line(f"M{150+27*math.cos(a):.0f} {150+27*math.sin(a):.0f} L{150+36*math.cos(a):.0f} {150+36*math.sin(a):.0f}", "#ffd166", 5) for a in [i*math.pi/4 for i in range(8)])
G["tee"] = hanger() + top(tee, "#ef6f5e", d, "c") + line("M112 80 Q150 122 188 80", INK, 5) + sun + circ(150, 150, 19, "#ffd166") \
    + line("M143 154 q7 7 14 0") + circ(143, 146, 2, INK, 1) + circ(157, 146, 2, INK, 1) + stitch("M82 300 Q150 315 218 300") + stitch("M32 156 L66 176") + stitch("M268 156 L234 176")

# Long-sleeve shirt: sky blue checks
shirt = "M114 80 L150 96 L186 80 L232 98 L262 170 L282 286 L244 296 L222 196 L226 318 Q150 332 74 318 L78 196 L56 296 L18 286 L38 170 L68 98 Z"
d = "".join(f'<rect x="{x}" y="0" width="10" height="340" fill="#fff" opacity=".32"/>' for x in range(14, 300, 34))
d += "".join(f'<rect x="0" y="{y}" width="300" height="10" fill="#2f6db5" opacity=".28"/>' for y in range(118, 340, 34))
G["shirt"] = hanger() + top(shirt, "#6fb7e8", d, "c") + line("M150 96 V322", INK, 4) \
    + p("M114 80 L150 96 L128 128 L104 92 Z", "#fdf3dc") + p("M186 80 L150 96 L172 128 L196 92 Z", "#fdf3dc") \
    + "".join(button(150, y) for y in (142, 182, 222, 262, 300)) + p("M172 160 h38 v34 l-19 12 l-19 -12z", "#8cc8ef", 4) \
    + line("M19 270 L57 280", INK, 4) + line("M281 270 L243 280", INK, 4) + line("M78 196 L80 150") + line("M222 196 L220 150")

# Sweater: plum knit with a zig-zag yoke
sw = "M112 80 Q150 104 188 80 L234 98 Q262 140 284 282 L242 294 L222 190 L224 316 L76 316 L78 190 L58 294 L16 282 Q38 140 66 98 Z"
def zig(y, c, w):
    return line("M0 %d " % y + " ".join(f"L{x} {y+(18 if (x//20)%2 else 0)}" for x in range(0, 321, 20)), c, w)
d = zig(150, "#ffd166", 13) + zig(176, "#5ec8b0", 10) + zig(200, "#fff1d6", 6)
d += "".join(circ(x, 240 + (x//30 % 2)*22, 6, "#fff1d6", 0) for x in range(20, 300, 30))
rib = "".join(line(f"M{x} 294 V314", INK, 2.5) for x in range(86, 220, 12))
cuff = "".join(line(f"M{x} {y} l5 20", INK, 2.5) for x, y in ((24, 262), (36, 265), (48, 268), (270, 262), (258, 265), (246, 268)))
G["sweater"] = hanger() + top(sw, "#8e4a9e", d, "c") + line("M76 292 H224", INK, 4) + rib + cuff \
    + p("M112 80 Q150 104 188 80 Q188 118 150 122 Q112 118 112 80 Z", "#a968b8") + "".join(line(f"M{x} {y} l{(x-150)//9} 14", INK, 2.5) for x, y in ((124, 98), (138, 104), (150, 106), (162, 104), (176, 98)))

# Light jacket: denim with sherpa collar
jk = "M112 76 L150 92 L188 76 L236 98 Q264 150 282 284 L242 294 L222 192 L224 300 L76 300 L78 192 L58 294 L18 284 Q36 150 64 98 Z"
G["jacket"] = hanger() + p(jk, "#3f6fae") + p("M128 100 L150 128 L172 100 L150 92Z", "#f4a259", 3) \
    + line("M150 128 V298", INK, 5) + line("M76 272 H224", INK, 4) \
    + p("M112 76 L150 92 L150 132 Q126 146 104 128 Q90 108 98 92 Z", "#f6e7c8") + p("M188 76 L150 92 L150 132 Q174 146 196 128 Q210 108 202 92 Z", "#f6e7c8") \
    + p("M90 168 h44 v36 l-22 10 l-22 -10z", "#5486c4", 4) + p("M166 168 h44 v36 l-22 10 l-22 -10z", "#5486c4", 4) \
    + button(112, 182) + button(188, 182) + button(150, 160) + button(150, 204) + button(150, 248) \
    + line("M92 226 L86 268") + line("M208 226 L214 268") + stitch("M84 280 H216", "#f4c95d") + stitch("M72 104 Q48 160 30 274", "#f4c95d") + stitch("M228 104 Q252 160 270 274", "#f4c95d")

# Warm coat: mustard-red quilted puffer with a furry hood
coat = "M104 82 L196 82 L244 102 Q278 170 290 298 L242 310 L226 200 L232 340 Q150 354 68 340 L74 200 L58 310 L10 298 Q22 170 56 102 Z"
d = "".join(line(f"M0 {y} Q150 {y+16} 300 {y}", "#8f2338", 5) + line(f"M0 {y+9} Q150 {y+25} 300 {y+9}", "#ff8a7a", 4) for y in (146, 190, 234, 278))
fur = "".join(circ(x, y, 13, "#f6e7c8", 3) for x, y in ((92,104),(104,86),(122,76),(178,76),(196,86),(208,104),(200,122),(100,122),(116,134),(184,134)))
G["coat"] = hanger() + top(coat, "#d9465a", d, "c") + p("M110 88 Q150 62 190 88 Q196 136 150 144 Q104 136 110 88Z", "#8f2338") + fur \
    + line("M150 144 V344", INK, 6) + line("M150 150 V340", "#f7d774", 2.5, 'stroke-dasharray="3 5"') + p("M145 156 h10 v18 h-10z", "#f7d774", 3) \
    + line("M92 246 L112 292", INK, 6) + line("M208 246 L188 292", INK, 6) + p("M18 284 L60 295 L58 310 L10 298Z", "#8f2338", 4) + p("M282 284 L240 295 L242 310 L290 298Z", "#8f2338", 4)

# Raincoat: yellow with toggles and a duck pocket
rc = "M110 80 L190 80 L234 100 Q258 160 280 282 L240 294 L222 196 L250 334 Q150 352 50 334 L78 196 L60 294 L20 282 Q42 160 66 100 Z"
drops = "".join(p(f"M{x} {y} q-8 12 0 16 q8 -4 0 -16z", "#8fd3ef", 2.5) for x, y in ((92,150),(202,160),(108,210),(196,226)))
G["raincoat"] = hanger() + p(rc, "#ffc933") + p("M110 80 Q150 130 190 80 L204 108 Q182 138 150 124 Q118 138 96 108Z", "#ffdd70") \
    + line("M150 126 V344", INK, 5) + "".join(line(f"M132 {y} H168", INK, 9) + line(f"M134 {y} H166", "#8a5a2b", 5) for y in (158, 200, 242)) \
    + p("M80 262 h46 l-4 44 h-38z", "#ffdd70", 4) + p("M174 262 h46 l-4 44 h-38z", "#ffdd70", 4) \
    + circ(196, 287, 9, "#fff6e0") + circ(204, 279, 6, "#fff6e0") + p("M209 279 l8 2 l-8 4z", "#ef6f5e", 2) + drops + stitch("M58 324 Q150 340 242 324", INK)

# Shorts: leaf green on a clip hanger
def clips():
    return hook() + p("M60 62 H240 V78 H60Z", "#c98a4b") + "".join(p(f"M{x} 72 h18 v32 h-18z", "#e9c46a", 4) for x in (84, 198))
sh = "M78 96 H222 L250 236 L170 248 L150 166 L130 248 L50 236 Z"
d = "".join(circ(x, y, 7, "#c9e265", 0) for y in range(140, 250, 30) for x in range(60 + (y//30 % 2)*16, 260, 34))
G["shorts"] = clips() + top(sh, "#2f9e6e", d, "c") + p("M78 96 H222 L227 122 H73Z", "#1f7a55") + line("M150 122 V166") \
    + line("M150 112 q-10 26 -18 30 M150 112 q10 26 18 30", "#fff1d6", 4) + button(150, 110) + stitch("M55 224 L127 236") + stitch("M245 224 L173 236")

# Trousers: chestnut cords with a patch
tr = "M92 96 H208 L230 340 L170 344 L150 176 L130 344 L70 340 Z"
d = "".join(line(f"M{x} 90 L{x+(x-150)//6} 350", "#7c4526", 3) for x in range(76, 232, 14))
G["trousers"] = clips() + top(tr, "#b06a3b", d, "c") + p("M92 96 H208 L211 124 H89Z", "#8a4f2b") + button(150, 110) + line("M150 124 V176") \
    + line("M92 128 q6 34 36 36 M208 128 q-6 34 -36 36") + p("M176 244 h34 v32 h-34z", "#e76f51", 3) + stitch("M181 249 h24 v22 h-24z") \
    + p("M70 314 L133 318 L130 344 L70 340Z", "#d4905c", 4) + p("M167 318 L230 314 L230 340 L170 344Z", "#d4905c", 4)

# Scarf: striped, draped over its peg, with tassels
def tail(path, cid):
    d = "".join(f'<rect x="0" y="{y}" width="300" height="20" fill="{c}"/>' for y, c in ((110,"#ffd166"),(154,"#2a9d8f"),(198,"#fff1d6"),(242,"#ffd166"),(280,"#2a9d8f")))
    return top(path, "#e4572e", d, cid)
fr = lambda x0, y: "".join(line(f"M{x} {y} l{(i%2)*4-2} 30", INK, 8) + line(f"M{x} {y} l{(i%2)*4-2} 30", "#e4572e", 4) for i, x in enumerate(range(x0, x0+60, 14)))
G["scarf"] = peg() + fr(88, 306) + fr(166, 276) + tail("M108 78 Q150 62 160 84 L150 308 L80 308 Q84 130 108 78Z", "a") + tail("M192 78 Q152 58 140 88 L158 278 L228 278 Q220 126 192 78Z", "b")

# Beanie: teal knit, folded brim and pom-pom
bn = "M62 244 Q54 108 150 104 Q246 108 238 244 Z"
d = "".join(line(f"M150 104 Q{x} 160 {x} 250", "#1f7f86", 4) for x in range(60, 260, 30)) + '<rect x="0" y="176" width="300" height="24" fill="#ffd166"/>' \
    + "".join(circ(x, 188, 6, "#e4572e", 0) for x in range(74, 240, 26))
pom = "".join(circ(150+22*math.cos(i*math.pi/5), 100+20*math.sin(i*math.pi/5), 12, "#fff1d6") for i in range(10)) + circ(150, 100, 24, "#fff1d6", 0)
G["beanie"] = peg() + top(bn, "#3fb4b0", d, "c") + p("M52 234 Q150 214 248 234 L250 288 Q150 270 50 288Z", "#e4572e") \
    + "".join(line(f"M{x} {232 - int(16*math.sin((x-50)/200*math.pi))} v44", INK, 2.5) for x in range(66, 250, 18)) + pom

# Mittens on a string
def mitten(tx, rot):
    m = "M-38 0 H38 L44 66 Q70 46 80 66 Q86 86 46 112 Q34 150 -4 148 Q-46 144 -44 92 Z"
    return f'<g transform="translate({tx} 184) rotate({rot})">' + p(m, "#e4572e") + line("M-24 70 l24 24 l24 -24 M-24 100 l24 24 l24 -24", "#fff1d6", 7) \
        + p("M-42 -6 H42 V26 H-42Z", "#fff1d6") + "".join(line(f"M{x} 0 v20", INK, 2.5) for x in range(-28, 36, 14)) + "</g>"
G["gloves"] = peg() + line("M150 80 Q96 96 90 180 M150 80 Q204 96 210 180", "#ffd166", 6) + f'<g transform="translate(180 0) scale(-1 1)">{mitten(90, 6)}</g>' + mitten(210, -6)

# Sun hat: straw with ribbon and a daisy
brim = "M18 232 Q22 190 150 186 Q278 190 282 232 Q276 278 150 280 Q24 278 18 232Z"
crown = "M84 222 Q80 112 150 108 Q220 112 216 222 Q150 244 84 222Z"
weave = "".join(f'<ellipse cx="150" cy="232" rx="{r}" ry="{r*0.34:.0f}" fill="none" stroke="#c99335" stroke-width="3" stroke-dasharray="10 5"/>' for r in (88, 108, 124))
daisy = "".join(circ(208+15*math.cos(i*math.pi/3), 204+15*math.sin(i*math.pi/3), 10, "#fff6e0") for i in range(6)) + circ(208, 204, 9, "#f4a259")
G["sunhat"] = peg() + line("M150 80 V110", INK, 6) + p(brim, "#f2c76b") + weave + p(crown, "#f7d583") + p("M82 188 Q150 208 218 188 L216 222 Q150 244 84 222Z", "#d9465a") \
    + line("M104 150 Q150 132 196 150 M96 172 Q150 154 204 172", "#c99335", 3) + daisy

# Umbrella: furled open canopy hanging by its crook handle
can = "M24 250 Q34 128 150 116 Q266 128 276 250 Q244 226 213 250 Q182 226 150 250 Q118 226 87 250 Q56 226 24 250Z"
d = '<path d="M150 116 Q96 160 87 260 L24 260 L0 100Z" fill="#ffd166"/><path d="M150 116 Q204 160 213 260 L150 260Z" fill="#ffd166"/><path d="M213 260 Q204 160 150 116 L300 100 L300 260Z" fill="#2a9d8f"/>'
G["umbrella"] = line("M150 116 V66", INK, 12) + line("M150 116 V66", "#c98a4b", 6) + hook() + top(can, "#e4572e", d, "c") \
    + line("M150 116 Q96 160 87 250 M150 116 V250 M150 116 Q204 160 213 250") + line("M150 250 V322", INK, 10) + line("M150 250 V322", "#c98a4b", 5) + circ(150, 328, 9, "#e9c46a") \
    + "".join(p(f"M{x} {y} q-9 14 0 18 q9 -4 0 -18z", "#8fd3ef", 2.5) for x, y in ((66,288),(104,312),(206,296),(244,318)))

SVG.mkdir(exist_ok=True)
for name, body in G.items():
    (SVG / f"{name}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 300 360" width="360" height="432">{body}</svg>\n')
    s = ASSETS / f"{name}.imageset"; s.mkdir(parents=True, exist_ok=True)
    (s / "Contents.json").write_text(json.dumps({"images": [{"filename": f"{name}.png", "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}, indent=1) + "\n")
(ASSETS / "Contents.json").write_text('{ "info": { "author": "xcode", "version": 1 } }\n')
subprocess.run(["node", str(HERE / "render.js"), str(SVG), str(ASSETS), *G], check=True)
