s=open('round.py').read()
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a)
    s=s.replace(a,b)
r('CLOTH, WOOD, STONE, STRAW, PLASTER, METAL, THIN = 0, 4, 5, 7, 8, 9, 10','CLOTH, LEATHER, WOOD, STONE, LEAF, STRAW, PLASTER, METAL, THIN, CLAY, GLOW = 0, 3, 4, 5, 6, 7, 8, 9, 10, 12, 13\nLIFT = {WOOD: 1.12, STONE: 1.03, METAL: 1.12, CLAY: 1.05, LEAF: 1.14, CLOTH: 1.05, LEATHER: 1.12, STRAW: 1.04}      # how much brighter today\'s colour gets')
i=s.index('rgb = lambda')
s=s[:i]+'''# The other islands keep their own colours, a little brighter and fuller; today's colours of each, and of what. Walls and roofs as the houses there.
WOODS, IRONS = "#8a7358 #7c6955 #99815f #c9b48a", "#575352 #4d4a45 #6a6562 #5f5b59 #787370"
ISLAND = {
    "shrug": ({WOOD: "#8a6d51 #755b44 #a5825f #967759", CLAY: "#c57a55 #b86d4b #d28c64 #6f3d2f #cd8661 #bf7552 #d6956f #b7613f #c77650", LEAF: "#e39238 #d0802c #ea993f #eb9a40 #d27c27 #77804a #7f9148", METAL: "#5f7f8c"}, {}),
    "pots": ({WOOD: WOODS, CLAY: "#a8614a #b16a53 #bf7a5c #c78264 #c88365 #d6a283 #deaa8b #dfab8c", METAL: IRONS, STONE: "#38352f"}, {}),
    "drum_clay": ({WOOD: "#7a5a47", CLAY: "#c57a55 #b86d4b #c98763 #b0694d #e0b08f #bd7a59 #8f5a45 #e3cdb0", METAL: IRONS}, {}),
    "belt": ({WOOD: WOODS + " #5b4336", CLAY: "#c57a55 #b86d4b #d28c64 #cf8f69 #d99a72 #a87452 #cdb698", LEATHER: "#6b4a36", STONE: "#a59a8e", METAL: IRONS + " #4d5155 #d0b577"}, {"wall": ("#e7a680", CLAY), "roof": ("#d28b66", CLAY), "worn": ("#e9b08c", CLAY)}),
    "sunday": ({WOOD: "#8d7c68 #776755 #a2917b #978671 #91806c", METAL: "#565a5e", STONE: "#54443b #614f43", LEAF: "#6f9455 #587c4b #86a763 #6a9470 #8bb086 #d98a45 #e3a55c #7f8c55", STRAW: "#a5946f #87775a", CLOTH: "#7d5b88 #c99a52 #bb8b98 #5f7b93 #866491 #d2a35b #c494a1 #68849c #c9bfa8"}, {}),
    "clock": ({WOOD: "#82735f #72644f " + WOODS, STONE: "#94938c #a5a297", METAL: IRONS + " #3b3833 #b99a58 #d0b577 #9c8965 #b98a3e #a8752f", PLASTER: "#f1e6cd", CLOTH: "#93805c"}, {"wall": ("#a9a79f", STONE), "roof": ("#96989a", STONE)}),
    "ladle": ({WOOD: "#97775a #806349 #8b6d51 #4e3d30", STONE: "#96908a #8b8680 #a19b93 #827c76 #8a8d90 #777a7e #999b9c #38352f", METAL: "#5b5d61 #73757a #48494d #7fa0a8 #bf7c60 #b37055 #c98b6e #9a6a47 #8c5e3f #a87853 #cfa851 #c0993f #dab867 #7d6540 #cfac60 #d8b569 #dbb86c"}, {}),
    "furnace": ({STONE: "#aba69c #b9b4a8 #9e9a92 #c1bbae #40352f", WOOD: WOODS, METAL: IRONS}, {"wall": ("#b2a999", STONE), "roof": ("#d6805f", CLAY)}),
    "bellows": ({STONE: "#aba69c #b9b4a8 #9e9a92", WOOD: WOODS + " #9a7a5e", LEATHER: "#93613f #754a31", METAL: IRONS + " #d0b577 #af7e5d #a27253", CLOTH: "#93805c", CLAY: "#b86d4b #d28c64"}, {}),
    "halfloaf": ({WOOD: "#987657 #a48261 #89694d #5f4736", METAL: "#54565a #6c6e73", CLOTH: "#a88a5b #8f7349 #bda06b #c6aa75 #b39662 #cdb280 #d5bb8a #c4a975 #ae925d", STRAW: "#b18a56 #be9862 #7d5c37 #d3ad66 #ddba76"}, {}),
    "longbreath": ({WOOD: "#7d5b41 #8b684a #70503a #d3a468 #c99a60 #dbb078 #b5834e #59432f #94714f #a07c58 #866546 #a98a63 #b8986f", PLASTER: "#eef3f8 #dfe8f1", STONE: "#45423f #55514d", METAL: "#6c6e73", CLOTH: "#93805c #8f7349", STRAW: "#b18a56 #be9862 #7d5c37"}, {}),
    "goat": ({WOOD: "#7d6349 #8c7053 #6d5640", METAL: "#5b5d61 #7fa0a8", CLOTH: "#b39a6c #9a8259 #ebdfbd #ddcea6 #c4b288 #c4b48e #b8a67f #beae88", STRAW: "#a98659 #8a6b46"}, {}),
}
ISLAND["potter_wheel"] = ISLAND["pots"]
'''+s[i:]
i=s.index('def newer('); j=s.index('def parts(')
s=s[:i]+'''def raised(c, kind):
    """Today's colour in the new light: brighter, a little fuller, dark iron more than the rest, never glaring."""
    k = LIFT.get(kind, 1) * (1.25 if kind == METAL and c.mean() < 110 else 1)
    mid = c.mean()
    return np.clip((mid + (c - mid) * (1.0 if kind in (STONE, PLASTER, CLAY, LEAF) else 1.10)) * min(k, 238 / max(c.max(), 1)), 0, 246)


def newer(name, material, old):
    key = (name, material, old)
    if key not in known:
        c = rgb(old)
        island = next((v for k, v in ISLAND.items() if name.startswith(k)), None)
        skin = {**SKIN, **(island[1] if island else {})}
        if material in skin:
            new, kind = skin[material]
            known[key] = np.clip(rgb(new) * (c.mean() / 255) ** .6, 0, 255) / 255, kind
        elif material == "lamp":
            known[key] = c / 255, GLOW
        elif island:
            kind = min((((rgb(q) - c) ** 2).sum(), k) for k, qs in island[0].items() for q in qs.split())[1]
            known[key] = raised(c, kind) / 255, kind
        else:
            table = {**NEW, **OWN.get(name, {})}
            near = min(table, key=lambda q: ((rgb(q) - c) ** 2).sum())
            new, kind = table[near]
            known[key] = np.clip(rgb(new) * (1 + .7 * (c.mean() / rgb(near).mean() - 1)), 0, 255) / 255, kind
    return known[key]


'''+s[j:]
r('; paints.append(c); kinds.append(max(kind, 0)); glows.append(kind < 0)','; paints.append(c); kinds.append(kind)')
r('points, tris, paints, normals, kinds, glows = [], [], [], [], [], []','points, tris, paints, normals, kinds = [], [], [], [], []')
i=s.index('    if any(glows):'); j=s.index('    new.uv_layers.new(name="UVMap")'); s=s[:i]+s[j:]
r('all is one material `kinds` (UV.x says of what), only what shines stays `lamp`.','all is one material `kinds` (UV.x says of what), also what shines.')
r('MORE = 1.33','MORE = 1.33\nTIGHT = {"belt_house": 1.0, "shrug_yard": 1.12, "goat_yard": 1.12, "ladle": 1.15}                      # few places left in the view')
r('int(before * MORE) - before','int(before * next((v for k, v in TIGHT.items() if name.startswith(k)), MORE)) - before')
r('GAME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../../kitewake/props")','HERE = os.path.dirname(os.path.abspath(__file__))\nGAME, WAITING = os.path.join(HERE, "../../../../kitewake/props"), os.path.join(HERE, "../waiting")')
r('filepath=os.path.join(GAME, name + ".glb"))','filepath=next(p for p in (os.path.join(q, name + ".glb") for q in (GAME, WAITING)) if os.path.exists(p)))')
open('round.py','w').write(s)
