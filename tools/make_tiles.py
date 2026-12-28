"""Draws the demo's tiles (8 x 8 tiles of 16 x 16 pixels) and writes the sprite spr_vx_tiles: python tools/make_tiles.py

All art is made here, by code. Needs Pillow."""
import os, random
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
DIR = os.path.join(ROOT, 'source', 'GMVoxel_gml', 'sprites', 'spr_vx_tiles')
FRAME, LAYER, KEY = 'a1f0c3d2-5b1e-4c7a-9a55-6d0c1e2f3a41', 'b2e1d4c3-6c2f-4d8b-8b66-7e1d2f3a4b52', 'c3d2e5f4-7d30-4e9c-9c77-8f2e3a4b5c63'
S = 16
sheet = Image.new('RGBA', (S * 8, S * 8), (0, 0, 0, 0))
rnd = random.Random(7)


def rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def put(index, paint):
    """paint(x, y) -> (r, g, b) or (r, g, b, a) or None"""
    for y in range(S):
        for x in range(S):
            c = paint(x, y)
            if c is not None:
                sheet.putpixel((index % 8 * S + x, index // 8 * S + y), tuple(int(max(0, min(255, v))) for v in c) + ((255,) if len(c) == 3 else ()))


def speckle(colors, weights):
    """Patches of a few near colours that join at the edges of the tile"""
    base = [[rnd.choices(range(len(colors)), weights)[0] for _ in range(S)] for _ in range(S)]
    grid = [row[:] for row in base]
    for y in range(S):
        for x in range(S):
            if rnd.random() < 0.45:
                grid[y][x] = base[y][(x + 1) % S]
    return lambda x, y: rgb(colors[grid[y % S][x % S]])


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


grass = speckle(['#5d9e3f', '#67ab46', '#549238', '#74b84f'], [5, 5, 3, 2])
dirt = speckle(['#8a6242', '#7c5738', '#986d4b', '#6d4b30'], [5, 4, 3, 1])
stone = speckle(['#85888c', '#7a7d82', '#909398', '#6f7277'], [5, 4, 3, 1])
sand = speckle(['#dccb94', '#d3c088', '#e5d6a3', '#c9b57c'], [5, 4, 3, 1])
snow = speckle(['#eef4fa', '#e3ecf5', '#f8fbfe'], [5, 3, 3])
drip = [rnd.choice([3, 3, 4, 4, 5]) for _ in range(S)]

put(0, grass)
put(1, lambda x, y: grass(x, y) if y < drip[x] else mix(dirt(x, y), (0, 0, 0), 0.18) if y == drip[x] else dirt(x, y))
put(2, dirt)
put(3, stone)

# cobble: round stones with dark gaps
centres = [(2, 2), (8, 1), (13, 3), (5, 6), (11, 8), (1, 9), (6, 12), (13, 13), (2, 14), (9, 14)]
tone = [rnd.choice(['#8d9095', '#7b7e84', '#999ca1', '#84878c']) for _ in centres]


def cobble(x, y):
    d = sorted((min(abs(x - cx), S - abs(x - cx)) ** 2 + min(abs(y - cy), S - abs(y - cy)) ** 2 * 1.2, i) for i, (cx, cy) in enumerate(centres))
    if d[1][0] - d[0][0] < 4.5:
        return rgb('#55585d')
    cx, cy = centres[d[0][1]]
    c = rgb(tone[d[0][1]])
    return mix(c, (255, 255, 255), 0.16) if (y - cy) % S in (S - 1, S - 2) else c


put(4, cobble)
put(5, sand)
bark = [rnd.choice(['#6b4a2b', '#5d3f24', '#79552f', '#523619']) for _ in range(S)]
put(6, lambda x, y: mix(rgb(bark[x]), (0, 0, 0), 0.22 if (x * 7 + y * 3) % 11 == 0 else 0))


def rings(x, y):
    r = max(abs(x - 7.5), abs(y - 7.5))
    return rgb('#5d3f24') if r > 6.6 else rgb('#b98d58') if int(r) % 2 else rgb('#a27848')


put(7, rings)
leaf = speckle(['#3f7f36', '#4a8f3f', '#356d2d', '#58a04b'], [5, 4, 3, 2])
gaps = {(rnd.randrange(S), rnd.randrange(S)) for _ in range(46)}
put(8, lambda x, y: None if (x, y) in gaps else leaf(x, y))


def planks(x, y):
    row = y // 4
    c = rgb(['#b98a52', '#ad7f49', '#c2945b', '#b38449'][row])
    if y % 4 == 3 or (x + row * 5) % 16 == 0:
        return rgb('#7d5830')
    return mix(c, (0, 0, 0), 0.08 if (x * 5 + y * 11 + row) % 7 == 0 else 0)


put(9, planks)
put(10, lambda x, y: rgb('#d7ecf2') if x in (0, 15) or y in (0, 15) else (235, 250, 255) if x + y in (9, 10, 21) and 2 < x < 13 else None)
wave = speckle(['#2f6fc0', '#2a66b4', '#377acb'], [5, 3, 2])
put(11, lambda x, y: tuple(wave(x, y)) + (165,))


def lamp(x, y):
    r = max(abs(x - 7.5), abs(y - 7.5))
    return rgb('#6b5330') if r > 7 else rgb('#c9963f') if r > 6 else mix((255, 250, 215), (255, 205, 105), min(1, r / 6)) if (x + y) % 5 else (255, 240, 180)


put(12, lamp)


def bricks(x, y):
    row = y // 4
    if y % 4 == 3 or (x + (row % 2) * 4) % 8 == 7:
        return rgb('#c3b8ab')
    return mix(rgb('#a4503c'), rgb('#8c3f2f'), ((x + (row % 2) * 4) // 8 * 3 + row * 5) % 4 / 3)


put(13, bricks)
put(14, snow)
put(15, lambda x, y: snow(x, y) if y < drip[x] + 1 else dirt(x, y))


def ore(colour, light):
    spots = [(4, 4), (11, 3), (8, 8), (3, 11), (12, 12)]

    def paint(x, y):
        for i, (cx, cy) in enumerate(spots):
            d = abs(x - cx) + abs(y - cy)
            if d <= 1 + i % 2:
                return rgb(light) if d == 0 else rgb(colour)
        return stone(x, y)
    return paint


put(16, ore('#2c2f34', '#4a4e55'))
put(17, ore('#e0b13a', '#fff0a0'))


def flower(x, y):
    if y >= 8 and x in (7, 8):
        return rgb('#3f8a36')
    if (x, y) in ((5, 11), (6, 12), (10, 10), (9, 11)):
        return rgb('#56a548')
    r = abs(x - 7.5) + abs(y - 5)
    return rgb('#ffd95a') if r < 1.6 else rgb('#d8413f') if r < 4 else None


put(18, flower)
blades = [(1, 8), (3, 5), (5, 9), (7, 3), (9, 7), (11, 4), (13, 8), (14, 10)]
put(19, lambda x, y: next((mix(rgb('#4f9440'), rgb('#86c766'), (15 - y) / 14) for bx, by in blades if y >= by and x == bx + (1 if y < by + 3 else 0)), None))
put(20, lambda x, y: (205, 230, 250, 190) if (x - y) % 11 in (0, 1) else (150, 195, 235, 175))
F = ['111111', '100000', '100000', '111100', '100000', '100000', '100000']
put(21, lambda x, y: (255, 255, 255) if 5 <= x < 11 and 4 <= y < 11 and F[y - 4][x - 5] == '1' else rgb('#b0413e') if y < 8 else rgb('#2f5d8a'))

# See-through pixels get the colour of their tile, so that smooth textures show no dark edges
for ty in range(8):
    for tx in range(8):
        box = [(tx * S + x, ty * S + y) for y in range(S) for x in range(S)]
        solid = [sheet.getpixel(p)[:3] for p in box if sheet.getpixel(p)[3]]
        if solid and len(solid) < len(box):
            mean = tuple(sum(c[i] for c in solid) // len(solid) for i in range(3))
            for p in box:
                if not sheet.getpixel(p)[3]:
                    sheet.putpixel(p, mean + (0,))

# for the showcase: pale castle stone in rows, blue roof tiles, a red banner with gold
pale = speckle(['#cfc6b2', '#c3b9a3', '#d9d1be', '#b7ac95'], [5, 4, 3, 1])


def ashlar(x, y):
    row = y // 4
    gap = y % 4 == 3 or (x + (row % 2) * 4) % 8 == 7
    c = pale(x, y)
    return mix(c, (70, 62, 52), 0.42) if gap else mix(c, (255, 255, 255), 0.10) if y % 4 == 0 else mix(c, (120, 105, 85), 0.16 * ((x + row * 5) // 8 % 2))


def rooftile(x, y):
    row = y // 4
    c = mix(rgb('#35568c'), rgb('#4a72ad'), ((x // 4 * 7 + row * 5) % 4) / 3)
    return mix(c, (10, 14, 32), 0.5) if y % 4 == 3 else mix(c, (10, 14, 32), 0.25) if (x + (row % 2) * 2) % 4 == 3 else c


put(22, ashlar)
put(23, rooftile)
put(24, lambda x, y: rgb('#e8b84a') if x in (0, 15) or (x - 7.5) ** 2 + (y - 7.5) ** 2 < 9 else rgb('#a8242c') if (x + y) % 5 else rgb('#96202a'))

os.makedirs(os.path.join(DIR, 'layers', FRAME), exist_ok=True)
sheet.save(os.path.join(DIR, FRAME + '.png'))
sheet.save(os.path.join(DIR, 'layers', FRAME, LAYER + '.png'))
W = S * 8
yy = r'''{
  "$GMSprite":"v2",
  "%Name":"spr_vx_tiles",
  "bboxMode":0,
  "bbox_bottom":@B,
  "bbox_left":0,
  "bbox_right":@B,
  "bbox_top":0,
  "collisionKind":1,
  "collisionTolerance":0,
  "DynamicTexturePage":false,
  "edgeFiltering":false,
  "For3D":true,
  "frames":[
    {"$GMSpriteFrame":"v1","%Name":"@F","name":"@F","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},
  ],
  "gridX":16,
  "gridY":16,
  "height":@W,
  "HTile":false,
  "layers":[
    {"$GMImageLayer":"","%Name":"@L","blendMode":0,"displayName":"default","isLocked":false,"name":"@L","opacity":100.0,"resourceType":"GMImageLayer","resourceVersion":"2.0","visible":true,},
  ],
  "name":"spr_vx_tiles",
  "nineSlice":null,
  "origin":0,
  "parent":{
    "name":"Demo",
    "path":"folders/Demo.yy",
  },
  "preMultiplyAlpha":false,
  "resourceType":"GMSprite",
  "resourceVersion":"2.0",
  "sequence":{
    "$GMSequence":"v1",
    "%Name":"spr_vx_tiles",
    "autoRecord":true,
    "backdropHeight":768,
    "backdropImageOpacity":0.5,
    "backdropImagePath":"",
    "backdropWidth":1366,
    "backdropXOffset":0.0,
    "backdropYOffset":0.0,
    "events":{
      "$KeyframeStore<MessageEventKeyframe>":"",
      "Keyframes":[],
      "resourceType":"KeyframeStore<MessageEventKeyframe>",
      "resourceVersion":"2.0",
    },
    "eventStubScript":null,
    "eventToFunction":{},
    "length":1.0,
    "lockOrigin":false,
    "moments":{
      "$KeyframeStore<MomentsEventKeyframe>":"",
      "Keyframes":[],
      "resourceType":"KeyframeStore<MomentsEventKeyframe>",
      "resourceVersion":"2.0",
    },
    "name":"spr_vx_tiles",
    "playback":1,
    "playbackSpeed":30.0,
    "playbackSpeedType":0,
    "resourceType":"GMSequence",
    "resourceVersion":"2.0",
    "showBackdrop":true,
    "showBackdropImage":false,
    "timeUnits":1,
    "tracks":[
      {"$GMSpriteFramesTrack":"","builtinName":0,"events":[],"inheritsTrackColour":true,"interpolation":1,"isCreationTrack":false,"keyframes":{"$KeyframeStore<SpriteFrameKeyframe>":"","Keyframes":[
            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{
                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"@F","path":"sprites/spr_vx_tiles/spr_vx_tiles.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},
              },"Disabled":false,"id":"@K","IsCreationKey":false,"Key":0.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},
          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>","resourceVersion":"2.0",},"modifiers":[],"name":"frames","resourceType":"GMSpriteFramesTrack","resourceVersion":"2.0","spriteId":null,"trackColour":0,"tracks":[],"traits":0,},
    ],
    "visibleRange":null,
    "volume":1.0,
    "xorigin":0,
    "yorigin":0,
  },
  "swatchColours":null,
  "swfPrecision":2.525,
  "textureGroupId":{
    "name":"Default",
    "path":"texturegroups/Default",
  },
  "type":0,
  "VTile":false,
  "width":@W,
}'''.replace('@F', FRAME).replace('@L', LAYER).replace('@K', KEY).replace('@W', str(W)).replace('@B', str(W - 1))
open(os.path.join(DIR, 'spr_vx_tiles.yy'), 'w', encoding='utf-8', newline='\n').write(yy)
print('tiles written')
