"""Makes the demo's MagicaVoxel files, from nothing: python tools/make_vox.py
harbour.vox: the showcase, a fishing village as one scene of named objects. pieces.vox: a small file with everything the self-test looks at.
The writer follows the format's own description (github.com/ephtracy/voxel-model) and shares no code with the reader in GMVoxel_Vox.gml."""
import math, os, random, struct
import numpy as np

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'source', 'GMVoxel_gml', 'datafiles')


class Vox:
    def __init__(self):
        self.models, self.nodes, self.layers, self.palette, self.materials, self.notes = [], [], [], [(0, 0, 0, 255)], {}, []
        self.root = []

    def color(self, r, g, b, a=255, **material):
        self.palette.append((r, g, b, a))
        n = len(self.palette) - 1
        assert n < 256
        if material:
            self.materials[n] = material
        return n

    def model(self, a):
        self.models.append(np.asarray(a, dtype=np.uint8))
        return len(self.models) - 1

    # the nodes are numbered at the end
    def shape(self, *models):
        return ('S', models)

    def transform(self, child, name='', at=(0, 0, 0), r=None, layer=-1, hidden=False, frames=None, loop=False):
        return ('T', child, name, at, r, layer, hidden, frames, loop)

    def group(self, *children, hidden=False):
        return ('G', list(children), hidden)

    def put(self, name, model, at, r=None, layer=-1, hidden=False, loop=True):
        models = model if isinstance(model, (tuple, list)) else (model,)
        self.root.append(self.transform(('S', models, loop), name, at, r, layer, hidden))

    @staticmethod
    def text(s):
        s = s.encode('utf-8')
        return struct.pack('<i', len(s)) + s

    @classmethod
    def dict(cls, d):
        return struct.pack('<i', len(d)) + b''.join(cls.text(k) + cls.text(v) for k, v in d.items())

    @staticmethod
    def chunk(name, data):
        return name + struct.pack('<ii', len(data), 0) + data

    def save(self, name, extra=b''):
        out, self.nodes = [], []
        for a in self.models:
            out.append(self.chunk(b'SIZE', struct.pack('<iii', *a.shape)))
            x, y, z = np.nonzero(a)
            v = np.stack([x, y, z, a[x, y, z]], 1).astype(np.uint8)
            out.append(self.chunk(b'XYZI', struct.pack('<i', len(v)) + v.tobytes()))
        flat = []

        def walk(n):
            i = len(flat)
            flat.append(None)
            if n[0] == 'T':
                _, child, title, at, r, layer, hidden, frames, loop = n
                words = {}
                if title: words['_name'] = title
                if hidden: words['_hidden'] = '1'
                if loop: words['_loop'] = '1'
                c = walk(child)
                body = b''
                for f in frames or [(None, at, r)]:
                    w = {}
                    if f[2] is not None: w['_r'] = str(f[2])
                    if tuple(f[1]) != (0, 0, 0): w['_t'] = '%d %d %d' % tuple(f[1])
                    if f[0] is not None: w['_f'] = str(f[0])
                    body += self.dict(w)
                flat[i] = (b'nTRN', struct.pack('<i', i) + self.dict(words) + struct.pack('<iiii', c, -1, layer, len(frames or [1])) + body)
            elif n[0] == 'G':
                kids = [walk(c) for c in n[1]]
                flat[i] = (b'nGRP', struct.pack('<i', i) + self.dict({'_hidden': '1'} if len(n) > 2 and n[2] else {}) + struct.pack('<i', len(kids)) + b''.join(struct.pack('<i', k) for k in kids))
            else:
                m = n[1]
                loop = {'_loop': '1'} if len(m) > 1 and (len(n) < 3 or n[2]) else {}
                flat[i] = (b'nSHP', struct.pack('<i', i) + self.dict(loop) + struct.pack('<i', len(m)) + b''.join(struct.pack('<i', k) + self.dict({'_f': str(j)} if len(m) > 1 else {}) for j, k in enumerate(m)))
            return i
        if self.root:
            walk(self.transform(self.group(*self.root)))
        out += [self.chunk(*n) for n in flat]
        for i, (title, hidden) in enumerate(self.layers):
            out.append(self.chunk(b'LAYR', struct.pack('<i', i) + self.dict({**({'_name': title} if title else {}), **({'_hidden': '1'} if hidden else {})}) + struct.pack('<i', -1)))
        p = self.palette[1:] + [(75, 75, 75, 255)] * (256 - len(self.palette)) + [(0, 0, 0, 0)]
        out.append(self.chunk(b'RGBA', b''.join(bytes(c) for c in p)))
        for i, m in self.materials.items():
            out.append(self.chunk(b'MATL', struct.pack('<i', i) + self.dict({'_' + k: str(v) for k, v in m.items()})))
        if self.notes:
            out.append(self.chunk(b'NOTE', struct.pack('<i', len(self.notes)) + b''.join(self.text(n) for n in self.notes)))
        body = b''.join(out) + extra
        with open(os.path.join(OUT, name), 'wb') as f:
            f.write(b'VOX ' + struct.pack('<i', 200) + b'MAIN' + struct.pack('<ii', 0, len(body)) + body)
        print(name, len(self.models), 'models', len(flat), 'nodes', sum(int((a > 0).sum()) for a in self.models), 'voxels', len(body) + 20, 'bytes')


def turn(*rows):
    """The byte of a rotation, from three rows such as '+x', '-y', '+z'"""
    i = ['xyz'.index(r[1]) for r in rows]
    return i[0] | i[1] << 2 | sum((16 << k) for k, r in enumerate(rows) if r[0] == '-')


# ---------------------------------------------------------------------------------------------------------------------
def pieces():
    v = Vox()
    v.layers = [('things', False), ('secret', True)]
    v.notes = ['skin', 'cloth', 'Grün 緑']
    red, green, blue = v.color(255, 0, 0), v.color(0, 255, 0), v.color(0, 0, 255)
    lamp = v.color(255, 220, 120, type='_emit', emit='0.8', flux='2', weight='0.8')
    glass = v.color(120, 200, 255, 255, type='_glass', trans='0.6', alpha='0.6', rough='0')
    gold = v.color(255, 200, 60, type='_metal', metal='1', rough='0.2')
    v.materials[red] = dict(type='_diffuse', weight='1')
    a = np.zeros((3, 5, 7))  # an axis cross of odd sizes: red along x, green along y (away), blue up
    a[:, 0, 0], a[0, 1:, 0], a[0, 0, 1:] = red, green, blue
    axes = v.model(a)
    b = np.zeros((2, 4, 6))
    b[:, 0, 0], b[0, 1:, 0], b[0, 0, 1:] = red, green, blue
    even = v.model(b)
    c = [np.zeros((4, 4, 4)) for _ in range(3)]
    for i in range(3):
        c[i][0, 0, :i + 1] = [lamp, glass, gold][i]
    frames = [v.model(x) for x in c]
    v.model(np.zeros((1, 1, 1)))  # empty
    v.put('axes', axes, (0, 0, 3), layer=0)
    v.put('turned', axes, (20, 0, 3), turn('-y', '+x', '+z'), layer=0)
    v.put('fallen', axes, (0, 20, 3), turn('+x', '-z', '+y'), layer=0)
    v.put('upside', axes, (20, 20, 3), turn('-z', '-y', '-x'), layer=0)
    v.put('even', even, (-20, 0, 3), layer=0)
    v.put('even turned', even, (-20, 20, 3), turn('-y', '+x', '+z'), layer=0)
    v.put('blink', frames, (-20, -20, 2), layer=0)
    v.put('secret', even, (40, 0, 3), layer=1)
    v.put('hidden', even, (40, 20, 3), hidden=True)
    # a group that is turned and moved, with a moving thing in it
    inner = v.transform(v.shape(axes), 'inner', (5, 2, 1), turn('-y', '+x', '+z'))
    moving = v.transform(v.shape(even), 'moving', frames=[(0, (0, 0, 10), None), (3, (4, 0, 10), None), (6, (4, 6, 10), turn('-x', '-y', '+z'))])
    v.root.append(v.transform(v.group(inner, moving), 'group', (0, -30, 5), turn('+y', '-x', '+z')))
    # parts that a reader has to skip: how the editor sorts its palette, its renderer's settings, and one nobody knows
    extra = Vox.chunk(b'IMAP', bytes((i + 1) % 256 for i in range(256))) + Vox.chunk(b'rOBJ', Vox.dict({'_type': '_env', '_mode': '0'})) + Vox.chunk(b'zzzz', b'12345')
    v.save('pieces.vox', extra)
    old = Vox()  # as old versions wrote them: one model, no scene
    old.palette = [(0, 0, 0, 255), (10, 20, 30, 255), (200, 100, 50, 255)]
    m = np.zeros((4, 3, 5))
    m[0, 0, 0], m[3, 2, 4] = 1, 2
    old.model(m)
    old.save('old.vox')


# ---------------------------------------------------------------------------------------------------------------------
class Kit:
    """Colours in a few shades, and shapes made of them"""

    def __init__(self, v):
        self.v, self.r = v, random.Random(7)
        self.c = {}

    def shades(self, name, r, g, b, n=4, spread=0.10, **m):
        self.c[name] = [self.v.color(*[max(0, min(255, round(k * (1 + spread * (2 * i / max(1, n - 1) - 1))))) for k in (r, g, b)], **m) for i in range(n)]

    def pick(self, name):
        return self.r.choice(self.c[name])

    def fill(self, a, x1, y1, z1, x2, y2, z2, name):
        """a box, both ends included, every voxel in one of the shades. name None = air"""
        x1, y1, z1 = max(0, x1), max(0, y1), max(0, z1)
        s = a[x1:x2 + 1, y1:y2 + 1, z1:z2 + 1]
        if s.size == 0: return
        if name is None:
            s[...] = 0
            return
        c = self.c[name]
        rng = np.random.RandomState(self.r.randrange(1 << 30))
        s[...] = np.asarray(c, dtype=np.uint8)[rng.randint(0, len(c), s.shape)]

    def rows(self, a, x1, y1, z1, x2, y2, z2, name, axis=2, long=0, step=3, height=1):
        """planks or bricks: neighbours along `long` share a shade"""
        c = self.c[name]
        for z in range(z1, z2 + 1):
            for y in range(y1, y2 + 1):
                for x in range(x1, x2 + 1):
                    p = (x, y, z)
                    row = p[axis] // height
                    i = (p[long] + (row % 2) * (step // 2)) // step
                    if 0 <= x < a.shape[0] and 0 <= y < a.shape[1] and 0 <= z < a.shape[2]:
                        a[x, y, z] = c[(i * 7 + row * 13 + (i * row) % 5) % len(c)]


def harbour():
    v = Vox()
    k = Kit(v)
    v.layers = [('land', False), ('buildings', False), ('things', False), ('moving', False)]
    LAND, BUILD, THINGS, MOVING = range(4)
    k.shades('grass', 104, 150, 66, 5, 0.12)
    k.shades('earth', 122, 88, 58, 3)
    k.shades('rock', 126, 122, 124, 5, 0.14)
    k.shades('sand', 222, 196, 142, 3, 0.05)
    k.shades('path', 176, 160, 138, 4, 0.09)
    k.shades('quay', 150, 146, 146, 5, 0.12)
    k.shades('wood', 142, 98, 60, 5, 0.14)
    k.shades('dark', 82, 56, 40, 4, 0.14)
    k.shades('white', 236, 230, 218, 3, 0.03)
    k.shades('cream', 240, 214, 168, 3, 0.03)
    k.shades('rose', 222, 134, 116, 3, 0.04)
    k.shades('sky', 120, 170, 198, 3, 0.04)
    k.shades('mint', 142, 190, 158, 3, 0.04)
    k.shades('mustard', 226, 170, 74, 3, 0.04)
    k.shades('red', 196, 58, 48, 4, 0.10)
    k.shades('tile', 188, 84, 52, 5, 0.13)
    k.shades('slate', 78, 92, 118, 5, 0.14)
    k.shades('moss', 92, 122, 84, 4, 0.12)
    k.shades('leaf', 74, 128, 62, 5, 0.16)
    k.shades('pine', 40, 92, 70, 5, 0.18)
    k.shades('autumn', 226, 132, 48, 5, 0.14)
    k.shades('blossom', 244, 168, 190, 4, 0.08)
    k.shades('navy', 44, 68, 112, 4, 0.12)
    k.shades('teal', 40, 138, 140, 4, 0.10)
    k.shades('sail', 246, 238, 216, 3, 0.04)
    k.shades('iron', 58, 60, 70, 3, 0.12, type='_metal', metal='0.6', rough='0.4')
    k.shades('gold', 250, 190, 70, 2, 0.05, type='_metal', metal='1', rough='0.2')
    k.shades('window', 255, 206, 112, 3, 0.05, type='_emit', emit='0.75', flux='1')
    k.shades('lantern', 255, 176, 80, 1, 0, type='_emit', emit='1', flux='3')
    k.shades('beacon', 255, 240, 190, 1, 0, type='_emit', emit='1', flux='4')
    k.shades('glass', 170, 214, 230, 1, 0, type='_glass', trans='0.75', alpha='0.75', rough='0')
    k.shades('skin', 240, 186, 146, 1, 0)
    k.shades('hair', 74, 48, 34, 1, 0)
    k.shades('beak', 250, 160, 40, 1, 0)
    k.shades('flower', 236, 88, 112, 2, 0.12)
    k.shades('petal', 250, 226, 110, 2, 0.05)
    F = k.fill
    SEA = 8  # z of the water in the scene

    # --- land ---------------------------------------------------------------------------------------------------------
    W, L, H = 236, 170, 56
    X0, Y0 = -W // 2, -58  # scene place of the array's corner
    land = np.zeros((W, L, H), np.uint8)
    rng = np.random.RandomState(3)
    grid = rng.rand(64, 64)

    def noise(x, y, s):
        x, y = x / s + 11.3, y / s + 5.7
        i, j = int(math.floor(x)), int(math.floor(y))
        f, g = x - i, y - j
        f, g = f * f * (3 - 2 * f), g * g * (3 - 2 * g)
        q = lambda a, b: grid[a % 64, b % 64]
        return (q(i, j) * (1 - f) + q(i + 1, j) * f) * (1 - g) + (q(i, j + 1) * (1 - f) + q(i + 1, j + 1) * f) * g

    def ss(a, b, t):
        t = max(0, min(1, (t - a) / (b - a)))
        return t * t * (3 - 2 * t)

    heights = np.zeros((W, L), int)
    kind = np.empty((W, L), object)
    for i in range(W):
        for j in range(L):
            x, y = i + X0, j + Y0
            n, m = noise(x, y, 23), noise(x, y, 8)
            edge = math.hypot(x / 108, (y - 34) / 66)  # an oval island
            h = 15 + 9 * ss(18, 24, y + 2 * (n - .5)) + (18 * ss(52, 80, y + 18 * (n - .5)) + 5 * m) * (y > 40)
            h += 12 * ss(40, 75, -x + 10 * n) * ss(20, 48, y)
            what = 'grass'
            if y < 22: what = 'path'
            fall = ss(0.80, 1.02, edge + 0.13 * (n - .5))
            if fall > 0:
                h = h * (1 - fall) + (3 + 3 * m) * fall
                if fall > 0.12: what = 'rock' if m > 0.35 or h > SEA + 5 else 'sand'
            # the quay: a straight wall in front
            if -74 <= x <= 66 and y < 22 and y >= -20: h, what = 14, 'quay' if y < -13 else 'path'
            elif y < -20:
                h, what = 4 + 3 * m - (-20 - y) * 0.12, 'sand'
            # the lighthouse's rock
            d = math.hypot(x - 90, (y + 22) * 1.05)
            r = 19 + 5 * (n - .5)
            if d < r + 9:
                t = 1 - ss(r - 7, r + 8, d + 3 * (m - .5))
                if 3 + 17 * t > h: h, what = 3 + 17 * t, 'rock' if t < 0.93 else 'grass'
            if 62 < x < 92 and abs(y + 4 + (x - 62) * 0.5) < 3.4 and h < 15: h, what = 14 + (x - 62) * 0.16, 'path'
            if h < SEA + 1.2 and what == 'grass': what = 'sand'
            heights[i, j], kind[i, j] = max(1, min(H - 2, int(h))), what
    for i in range(W):
        for j in range(L):
            h, what = heights[i, j], kind[i, j]
            lo = min(heights[max(0, i - 1):i + 2, max(0, j - 1):j + 2].min(), h - 3)
            if h < 3: continue
            for z in range(max(0, lo - 1), h + 1):  # only a shell: nobody sees the inside
                t = what if z == h else ('quay' if what in ('quay', 'path') and j + Y0 < 0 else ('earth' if what == 'grass' and z > h - 3 else 'rock'))
                if t == 'quay' and z < h:
                    c = k.c['quay']
                    land[i, j, z] = c[((i + (z // 3 % 2) * 4) // 8 * 5 + z // 3 * 3) % len(c)]
                elif t == 'rock':
                    land[i, j, z] = k.c['rock'][int(noise(i + z * 1.7, j - z * 1.3, 4) * 4.99)]
                elif t == 'path':
                    land[i, j, z] = k.c['path'][((i // 3) * 7 + (j // 3) * 5 + (i // 3) * (j // 3)) % 4]
                elif t == 'grass':
                    land[i, j, z] = k.c['grass'][min(4, int(noise(i, j, 6) * 4 + k.r.random() * 1.2))]
                else:
                    land[i, j, z] = k.pick(t)
            if what == 'grass' and k.r.random() < 0.02: land[i, j, h + 1] = k.pick(k.r.choice(['flower', 'petal', 'leaf', 'leaf']))
    # an edge of light stone on the quay, and steps up to the second row of houses
    for x in range(-74, 67):
        land[x - X0, -20 - Y0, 14] = land[x - X0, -19 - Y0, 14] = k.c['white'][(x // 6) % 3]
    for sx in (-8, 50):
        for s in range(10):
            for x in range(sx - 4, sx + 5):
                for y in (13 + s, 14 + s):
                    if abs(x - sx) == 4: land[x - X0, y - Y0, 15:18 + s] = [k.pick('quay') for _ in range(3 + s)]
                    else: land[x - X0, y - Y0, 14:15 + s] = [k.pick('path') for _ in range(1 + s)]
                    land[x - X0, y - Y0, (18 if abs(x - sx) == 4 else 15) + s:28 + s] = 0
    v.put('island', v.model(land), (X0 + W // 2, Y0 + L // 2, H // 2), layer=LAND)

    def ground(x, y): return int(heights[x - X0, y - Y0]) + 1

    def put(name, model, x, y, z=None, r=None, layer=THINGS, size=None):
        """stands on the ground: x, y is the middle"""
        a = v.models[model[0] if isinstance(model, (tuple, list)) else model]
        z = ground(x, y) if z is None else z
        v.put(name, model, (x, y, z + a.shape[2] // 2), r, layer)

    # --- houses. The front is towards -y ------------------------------------------------------------------------------
    def house(w, d, h, wall, roof, beams='dark', side=False, floors=1, awning=None, sign=None, chimney=1):
        o = 3  # room around it for roof and things
        rise = (w if side else d) // 2 + 2
        a = np.zeros((w + 2 * o, d + 2 * o, h + rise + 8), np.uint8)
        x1, y1, x2, y2 = o, o, o + w - 1, o + d - 1
        F(a, x1, y1, 0, x2, y2, h, wall)
        k.rows(a, x1, y1, 0, x2, y2, 1, 'quay', step=4)
        F(a, x1 + 1, y1 + 1, 1, x2 - 1, y2 - 1, h - 1, None)
        fl = h // floors
        for x in (x1, x2):
            for y in (y1, y2): F(a, x, y, 0, x, y, h, beams)
        for f in range(1, floors + 1):
            z = f * fl if f < floors else h
            F(a, x1, y1, z, x2, y1, z, beams); F(a, x1, y2, z, x2, y2, z, beams)
            F(a, x1, y1, z, x1, y2, z, beams); F(a, x2, y1, z, x2, y2, z, beams)
        # roof
        n = rise
        for s in range(n + 1):
            z = h + s
            if side:  # the gable looks to the front
                l, r = x1 - 2 + s, x2 + 2 - s
                if l > r: break
                for y in range(y1 - 2, y2 + 3):
                    for x in ((l, l + 1), (r - 1, r)):
                        for q in x: a[q, y, z] = k.c[roof][((y + (s % 2) * 2) // 3 * 3 + s * 2) % len(k.c[roof])]
                for y in (y1, y2):
                    if l + 2 <= r - 2: F(a, l + 2, y, z, r - 2, y, z, wall)
                F(a, (x1 + x2) // 2, y1, z, (x1 + x2) // 2, y1, z, beams)
            else:
                l, r = y1 - 2 + s, y2 + 2 - s
                if l > r: break
                for x in range(x1 - 2, x2 + 3):
                    for y in ((l, l + 1), (r - 1, r)):
                        for q in y: a[x, q, z] = k.c[roof][((x + (s % 2) * 2) // 3 * 3 + s * 2) % len(k.c[roof])]
                for x in (x1, x2):
                    if l + 2 <= r - 2: F(a, x, l + 2, z, x, r - 2, z, wall)
        top = h + (w if side else d) // 2 + 2

        def window(x, y, z, ww=3, hh=4, axis=0):
            """a lit window with a frame, a sill and shutters"""
            out = -1 if (y == y1 if axis == 0 else x == x1) else 1
            for i in range(-1, ww + 1):
                for q in range(-1, hh + 1):
                    p = (x + i, y, z + q) if axis == 0 else (x, y + i, z + q)
                    inside = 0 <= i < ww and 0 <= q < hh
                    a[p] = k.pick('window') if inside and not (i == ww // 2 and ww > 2) and not q == hh // 2 else k.pick('white' if beams == 'dark' else 'dark')
            for i in range(-1, ww + 1):
                p = (x + i, y + out, z - 1) if axis == 0 else (x + out, y + i, z - 1)
                a[p] = k.pick('wood')
                if k.r.random() < 0.8:
                    p = (p[0], p[1], p[2] + 1)
                    a[p] = k.pick(k.r.choice(['flower', 'leaf', 'petal']))
        # door and windows in front
        dx = x1 + w // 2 - 2 if not side else x1 + 3
        F(a, dx - 1, y1, 0, dx + 4, y1, 8, beams)
        k.rows(a, dx, y1, 1, dx + 3, y1, 7, 'teal' if wall in ('rose', 'mustard', 'cream') else 'red', axis=0, long=2, step=9)
        a[dx + 3, y1 - 1, 4] = k.pick('gold')
        F(a, dx - 1, y1 - 1, 0, dx + 4, y1 - 1, 0, 'quay')
        a[dx - 2, y1 - 1, 8] = k.pick('iron'); a[dx - 2, y1 - 1, 7] = k.pick('lantern')
        for f in range(floors):
            z = f * fl + 4
            for x in range(x1 + 3, x2 - 4, 6):
                if f == 0 and dx - 5 < x < dx + 6: continue
                window(x, y1, z)
            for y in range(y1 + 4, y2 - 5, 7):
                window(x1, y, z, axis=1); window(x2, y, z, axis=1)
            for x in range(x1 + 3, x2 - 4, 7): window(x, y2, z)
        if side: window((x1 + x2) // 2 - 1, y1, h + 3, 3, 3)
        if awning:
            for x in range(x1 + 1, x2):
                for s in range(4):
                    a[x, y1 - 1 - min(s, 2), 11 - s if s < 3 else 9] = k.pick(awning if (x // 2) % 2 else 'white')
        if chimney:
            cx, cy = (x2 - 5, y2 - 5) if not side else (x2 - 4, y2 - 6)
            k.rows(a, cx, cy, h, cx + 3, cy + 3, top + 1, 'tile' if roof != 'tile' else 'rock', step=2)
            F(a, cx - 0, cy - 0, top + 2, cx + 3, cy + 3, top + 2, 'quay')
            F(a, cx + 1, cy + 1, top + 1, cx + 2, cy + 2, top + 2, 'dark')
        return v.model(a)

    homes = [
        ('house red', house(20, 16, 12, 'rose', 'slate'), -58, 4), ('inn', house(28, 18, 22, 'white', 'tile', floors=2, awning='red'), -30, 6),
        ('house blue', house(17, 18, 13, 'sky', 'tile', beams='white', side=True), 12, 5), ('shop', house(22, 16, 13, 'mustard', 'moss', awning='teal'), 32, 4),
        ('house mint', house(18, 17, 20, 'mint', 'slate', beams='white', side=True, floors=2), -36, 36), ('house cream', house(22, 17, 13, 'cream', 'tile'), 16, 37),
        ('house white', house(16, 18, 21, 'white', 'slate', side=True, floors=2), 70, 35), ('house rose', house(20, 16, 12, 'rose', 'moss'), 36, 58),
    ]
    for name, m, x, y in homes: put(name, m, x, y, z=(15 if y < 14 else None), layer=BUILD)

    # --- the lighthouse ----------------------------------------------------------------------------------------------
    a = np.zeros((25, 25, 76), np.uint8)
    for z in range(76):
        r = 9.5 if z < 3 else (7.6 - 2.6 * (z / 54) if z < 55 else 0)
        for x in range(25):
            for y in range(25):
                d = math.hypot(x - 12, y - 12)
                if z < 55 and r - 1.9 < d <= r + 0.35:
                    a[x, y, z] = k.pick('quay' if z < 3 else ('red' if (z // 9) % 2 else 'white'))
                if z in (55, 56) and d <= 7.6 - (z == 56) * 0: a[x, y, z] = k.pick('dark' if z == 55 else 'wood')
                if 57 <= z <= 59 and 6.6 < d <= 7.6 and (z == 59 or (x + y) % 3 == 0): a[x, y, z] = k.pick('iron')
                if 57 <= z <= 65:
                    if d <= 2.3 and z > 57: a[x, y, z] = k.pick('beacon')
                    elif 4.0 < d <= 5.0: a[x, y, z] = k.pick('iron') if min(abs(x - 12), abs(y - 12)) == 0 or z == 57 else k.pick('glass')
                if 66 <= z <= 72 and d <= 6.2 - (z - 66) * 0.95: a[x, y, z] = k.pick('red')
                if 72 < z < 75 and d < 0.8: a[x, y, z] = k.pick('gold')
    for z in (12, 26, 40):
        for q in range(3):
            y = next(y for y in range(25) if a[12, y, z + q])
            a[12, y, z + q] = a[11, y, z + q] = k.pick('window')
    F(a, 10, 2, 0, 14, 5, 8, 'dark'); F(a, 11, 2, 0, 13, 3, 7, 'teal')
    put('lighthouse', v.model(a), 90, -22, layer=BUILD)

    # --- the windmill, and its sails as a thing of their own ----------------------------------------------------------
    a = np.zeros((23, 25, 44), np.uint8)
    for z in range(44):
        r = 9.0 - 3.4 * z / 32 if z < 33 else (6.6 - (z - 33) * 0.75 if z > 33 else 7)
        for x in range(23):
            for y in range(25):
                d = max(abs(x - 11), abs(y - 13), (abs(x - 11) + abs(y - 13)) * 0.72)
                if r - 1.6 < d <= r: a[x, y, z] = k.pick('quay' if z < 5 else ('white' if z < 32 else ('dark' if z == 33 else 'tile')))
    F(a, 8, 4, 0, 14, 5, 9, 'dark'); F(a, 9, 4, 0, 13, 4, 8, 'red')
    for z in (16, 24):
        for y in range(3, 12):
            if a[11, y, z]:
                F(a, 10, y, z, 12, y, z + 2, 'window'); break
    F(a, 10, 3, 31, 12, 9, 33, 'wood')
    F(a, 11, 1, 32, 11, 3, 32, 'iron')
    put('windmill', v.model(a), -74, 52, layer=BUILD)
    mill_z = ground(-74, 52)
    a = np.zeros((49, 3, 49), np.uint8)
    for s in range(4):
        for d in range(2, 24):
            for w in range(-1, 6):
                x, z = [(d, w), (-w, d), (-d, -w), (w, -d)][s]
                t = 'dark' if w == 0 else ('wood' if d % 5 == 4 or w == 5 or d == 23 else 'sail')
                if (w == 0) or (d > 5 and w > 0): a[24 + x, 1, 24 + z] = k.pick(t)
    F(a, 23, 0, 23, 25, 2, 25, 'iron')
    v.put('sails', v.model(a), (-74, 52 - 25 // 2 + 1, mill_z + 32), layer=MOVING)

    # --- trees, lamps and things on the quay --------------------------------------------------------------------------
    def tree(kind, s):
        n = 15 if kind != 'pine' else 13
        a = np.zeros((n, n, 28), np.uint8)
        c = n // 2
        if kind == 'pine':
            F(a, c, c, 0, c + 1, c + 1, 6, 'dark')
            for z in range(4, 24):
                r = (6.4 - (z - 4) * 0.30) * (1 if (z % 5) < 3 else 0.72)
                for x in range(n):
                    for y in range(n):
                        d = math.hypot(x - c - .5, y - c - .5) + k.r.random() * 1.2
                        if d < r: a[x, y, z] = k.c['pine'][min(4, max(0, int(2 + (z % 5) * 0.5 + k.r.random() * 2 - 1)))]
        else:
            F(a, c, c, 0, c + 1, c + 1, 11, 'dark')
            blobs = [(c, c, 14, 5.6)] + [(c + s_ * 3, c + t_ * 3, 12 + 2 * k.r.random(), 3.6) for s_, t_ in ((1, 1), (-1, 1), (1, -1), (-1, -1))]
            for x in range(n):
                for y in range(n):
                    for z in range(7, 22):
                        d = min(math.dist((x, y, z * 1.1), (p[0], p[1], p[2] * 1.1)) - p[3] for p in blobs) + k.r.random() * 0.9
                        if d < 0: a[x, y, z] = k.c[kind][min(len(k.c[kind]) - 1, max(0, int((z - 7) / 3 + k.r.random() * 1.5)))]
        return v.model(a)
    trees = {t: [tree(t, i) for i in range(2)] for t in ('pine', 'leaf', 'autumn', 'blossom')}
    placed = [(x, y) for _, _, x, y in homes] + [(-74, 52)]
    spots = [('blossom', -8, 38), ('leaf', -56, 34), ('autumn', 46, 38), ('blossom', 92, 20), ('leaf', -78, 26), ('autumn', -14, 58), ('pine', 60, 62)]
    tries = 0
    while len(spots) < 40 and tries < 9000:
        tries += 1
        x, y = k.r.randrange(-100, 104), k.r.randrange(26, 98)
        if kind[x - X0, y - Y0] != 'grass' or ground(x, y) < 16: continue
        if min(math.hypot(x - q[0], y - q[1]) for q in placed) < 21 or min(math.hypot(x - q[1], y - q[2]) for q in spots) < 11: continue
        spots.append((k.r.choice(['pine'] * 5 + ['leaf'] * 2 + ['autumn', 'blossom']) if y > 48 else k.r.choice(['leaf', 'autumn', 'blossom', 'pine']), x, y))
    for i, (t, x, y) in enumerate(spots): put('tree %d' % i, trees[t][i % 2], x, y, z=ground(x, y) - 1)

    a = np.zeros((5, 5, 15), np.uint8)
    F(a, 1, 1, 0, 3, 3, 0, 'iron'); F(a, 2, 2, 0, 2, 2, 10, 'iron')
    F(a, 1, 1, 11, 3, 3, 12, 'lantern'); F(a, 1, 1, 13, 3, 3, 13, 'iron'); F(a, 2, 2, 14, 2, 2, 14, 'gold')
    lamp = v.model(a)
    for i, (x, y) in enumerate([(-68, -15), (-44, -15), (-10, -15), (4, -15), (44, -15), (62, -15), (-20, 26), (2, 26), (44, 27), (74, -12), (-58, 24)]): put('lamp %d' % i, lamp, x, y)

    a = np.zeros((5, 5, 6), np.uint8)
    for x in range(5):
        for y in range(5):
            d = math.hypot(x - 2, y - 2)
            if d < 2.4: a[x, y, :] = [k.c['iron'][0] if z in (1, 4) and d > 1.5 else k.c['wood'][(x * 3 + y) % 5] for z in range(6)]
    barrel = v.model(a)
    a = np.zeros((6, 6, 5), np.uint8)
    k.rows(a, 0, 0, 0, 5, 5, 4, 'wood', step=9)
    for x in (0, 5):
        for y in (0, 5): F(a, x, y, 0, x, y, 4, 'dark')
    crate = v.model(a)
    a = np.zeros((8, 8, 4), np.uint8)
    k.rows(a, 0, 0, 0, 7, 7, 3, 'dark', step=9); F(a, 1, 1, 2, 6, 6, 3, None); F(a, 1, 1, 2, 6, 6, 2, 'sky')
    for x in range(1, 7):
        for y in range(1, 7):
            if k.r.random() < 0.5: a[x, y, 3] = k.pick('sky')
    fish = v.model(a)
    for i, (m, x, y, z) in enumerate([(barrel, -50, -9, 0), (barrel, -45, -8, 0), (barrel, -48, -14, 0), (crate, 46, -9, 0), (crate, 52, -10, 0), (crate, 48, -9, 5), (fish, 28, -13, 0), (fish, 38, -13, 0), (crate, -16, -12, 0), (barrel, 58, -8, 0), (fish, -22, -13, 0)]):
        put('goods %d' % i, m, x, y, 15 + z)

    a = np.zeros((20, 13, 15), np.uint8)  # a stall
    for x in (1, 18):
        for y in (1, 11): F(a, x, y, 0, x, y, 11, 'dark')
    k.rows(a, 1, 1, 4, 18, 4, 4, 'wood', step=6); F(a, 2, 1, 0, 17, 1, 3, 'wood')
    for x in range(2, 18): a[x, 2, 5] = a[x, 3, 5] = k.pick(['autumn', 'leaf', 'red', 'petal'][(x - 2) // 4])
    for x in range(20):
        for y in range(13): a[x, y, 11 + min(3, y // 2, (12 - y) // 2)] = k.pick('red' if (x // 2) % 2 else 'white')
    put('stall', v.model(a), 55, 4, 15)

    a = np.zeros((19, 19, 14), np.uint8)  # a fountain
    for x in range(19):
        for y in range(19):
            d = math.hypot(x - 9, y - 9)
            if d < 9.2: a[x, y, 0] = k.pick('quay')
            if 7.4 < d < 9.2: a[x, y, 1:4] = [k.pick('white') for _ in range(3)]
            elif d < 7.4: a[x, y, 1:3] = k.c['sky'][1]
            if d < 1.6: a[x, y, 1:9] = [k.pick('white') for _ in range(8)]
            if d < 4 and d >= 0: a[x, y, 8] = k.pick('white')
            if d < 3: a[x, y, 9] = k.c['sky'][2]
            if d < 0.8: a[x, y, 9:13] = k.c['gold'][0]
    put('fountain', v.model(a), -8, 2, 15)

    # --- piers -------------------------------------------------------------------------------------------------------
    for i, (px, n) in enumerate(((-26, 34), (22, 40))):
        a = np.zeros((10, n, 15), np.uint8)
        k.rows(a, 0, 0, 11, 9, n - 1, 11, 'wood', axis=1, long=0, step=20)
        for y in range(2, n, 8):
            for x in (0, 9): F(a, x, y, 0, x, y, 13, 'dark')
        F(a, 0, 1, 0, 0, 1, 14, 'dark'); a[0, 1, 14] = k.pick('lantern'); a[9, 1, 14] = k.pick('lantern'); F(a, 9, 1, 0, 9, 1, 13, 'dark')
        v.put('pier %d' % i, v.model(a), (px, -21 - n + n // 2, 2 + 7), layer=LAND)

    # --- boats: the keel is under the water. The bow is towards +x ----------------------------------------------------
    def hull(n, w, h, body, band):
        a = np.zeros((n, w, h + 34), np.uint8)
        c = (w - 1) / 2
        for z in range(h + 1):
            for x in range(n):
                t = x / (n - 1)
                half = (w / 2) * min(1, 1.9 * (1 - t) ** 0.62) * (0.82 if t < 0.05 else 1) * (0.55 + 0.45 * (z / h) ** 0.6)
                for y in range(w):
                    d = abs(y - c)
                    if d <= half:
                        shell = d > half - 1.3 or z <= 1 or x < 1
                        if shell: a[x, y, z + (1 if t > 0.86 and z == h else 0)] = k.pick(band if z >= h - 1 else body)
                        elif z == h - 3: a[x, y, z] = k.c['wood'][(y * 3) % 5]
        return a
    a = hull(46, 17, 11, 'navy', 'white')
    F(a, 9, 4, 8, 20, 12, 18, 'white'); F(a, 10, 5, 9, 19, 11, 17, None)
    F(a, 8, 3, 19, 22, 13, 19, 'red'); F(a, 20, 5, 13, 20, 11, 16, 'window'); F(a, 11, 4, 13, 18, 4, 16, 'window'); F(a, 11, 12, 13, 18, 12, 16, 'window')
    F(a, 12, 7, 20, 14, 9, 25, 'red'); F(a, 12, 7, 23, 14, 9, 23, 'white')
    F(a, 28, 8, 8, 28, 8, 34, 'dark'); a[28, 8, 35] = k.pick('lantern')

    F(a, 32, 6, 9, 36, 10, 11, 'teal')
    fisher = v.model(a[:, :, :38])
    a = hull(38, 13, 8, 'red', 'cream')
    F(a, 17, 6, 5, 17, 6, 41, 'dark'); F(a, 2, 6, 11, 17, 6, 11, 'wood')
    for z in range(12, 40):
        for x in range(int(17 - 15 * (1 - (z - 12) / 28) ** 0.9), 17): a[x, 6, z] = k.pick('sail' if (z // 6) % 2 else 'tile')
        for x in range(19, 19 + int(16 * (1 - (z - 12) / 28))):
            if z > 12: a[x, 6, z] = k.pick('sail')
    sailer = v.model(a)
    a = hull(20, 9, 5, 'teal', 'white')
    F(a, 6, 1, 4, 7, 7, 4, 'wood'); F(a, 12, 2, 4, 13, 6, 4, 'wood')
    rower = v.model(a[:, :, :8])
    # quarter turns: the bow towards -y, or -x
    down, back = turn('+y', '-x', '+z'), turn('-x', '-y', '+z')
    v.put('boat fisher', fisher, (-6, -40, SEA - 4 + 19), down, layer=MOVING)
    v.put('boat sailer', sailer, (46, -46, SEA - 3 + 21), down, layer=MOVING)
    v.put('boat rower', rower, (-44, -34, SEA - 2 + 4), back, layer=MOVING)

    # --- a gull in three pictures, and people in four ------------------------------------------------------------------
    gull = []
    for up in (0, 3, 1):
        a = np.zeros((9, 17, 9), np.uint8)
        F(a, 2, 7, 3, 6, 9, 4, 'white'); F(a, 6, 7, 4, 7, 9, 6, 'white'); a[8, 8, 5] = k.pick('beak'); F(a, 0, 7, 4, 1, 9, 4, 'slate')
        for w in range(1, 8):
            z = 4 + round((up - 1) * w / 3.2)
            for x in range(3, 6 - (w > 5)):
                for s in (-1, 1): a[x, 8 + s * (w + 1) if w < 7 else 8 + s * 8, max(0, min(8, z))] = k.pick('dark' if w > 5 else 'white')
        gull.append(v.model(a))
    v.put('gull', gull, (0, -60, 60), layer=MOVING)
    for who, (coat, legs, hat) in enumerate((('mustard', 'navy', 'mustard'), ('teal', 'dark', 'hair'), ('red', 'navy', 'hair'))):
        walk = []
        for step in (0, 1, 2, 1):
            a = np.zeros((7, 6, 13), np.uint8)
            for s in (0, 1):
                x = 3 + (step - 1) * (1 if s else -1)
                y = 1 + s * 2
                F(a, x, y, 0, x + (1 if True else 0), y + 1, 1, 'dark' if True else legs); F(a, 3 if step != 1 else 3, y, 1, 4, y + 1, 3, legs)
            F(a, 2, 1, 4, 4, 4, 7, coat)
            for s in (0, 1): F(a, 3 - (step - 1) * (1 if s else -1), s * 5, 5, 3 - (step - 1) * (1 if s else -1), s * 5, 7, coat)
            F(a, 2, 1, 8, 5, 4, 10, 'skin'); F(a, 1, 1, 9, 2, 4, 11, 'hair'); F(a, 2, 1, 11, 5, 4, 11, hat)
            if hat == 'mustard': F(a, 1, 0, 11, 6, 5, 11, hat); F(a, 2, 1, 12, 4, 4, 12, hat)
            a[5, 1, 9] = a[5, 4, 9] = k.c['iron'][0]
            walk.append(v.model(a))
        v.put('person %d' % who, walk, ([-20, 16, -60][who], [-10, -8, -16][who], 15 + 6), layer=MOVING)
    print(len(v.palette) - 1, 'colours')
    v.save('harbour.vox')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    pieces()
    harbour()
