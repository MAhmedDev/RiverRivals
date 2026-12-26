"""Lorita, the macaw who only repeats what she hears (Iquitos). Measured off review/reference/lorita.   tools/build_models.sh sculpted lorita
blender -b --factory-startup --python-exit-code 1 --python tools/blender/lorita.py -- <folder> [bare]      bare: without the fan, to compare with the sheet"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.64 / 426                                      # metres in one point of sheet.jpg, where she is 426 high with her crest and stands at 474
H = lambda y: (474 - y) * S
RED, DEEP, YEL, BLU, NAVY, APRON, TEAL, HORN, DARK, CLAW, SKIN_, GOLD_ = V(.78, .045, .035), V(.36, .015, .03), V(.94, .70, .05), V(.03, .27, .62), V(.02, .06, .32), V(.07, .46, .34), V(.03, .24, .21), V(.86, .74, .53), V(.035, .03, .05), V(.13, .12, .16), V(.88, .78, .72), V(.95, .66, .20)
at = lambda x, y, z: V(x * S, H(y), z * S)          # forward from her middle, height on the sheet, to her right

J = dict(root=V(0, 0, 0), hips=at(-4, 376, 0), spine=at(-4, 344, 0), chest=at(-6, 292, 0), neck=at(-6, 242, 0), head=at(-4, 222, 0), cape1=at(-70, 260, 0), cape2=at(-80, 300, 0), cape3=at(-80, 340, 0), skirt_f=at(60, 376, 0), skirt_b=at(-60, 370, 0), hair=at(-10, 92, 0),
         jaw=at(40, 216, 0), tail1=at(-58, 372, 0), tail2=at(-94, 412, 0), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(-8, 256, 62 * z), "fore_" + q: at(-10, 304, 100 * z), "hand_" + q: at(-4, 350, 126 * z), "leg_" + q: at(-4, 396, 37 * z), "shin_" + q: at(-3, 420, 37 * z), "foot_" + q: at(-4, 448, 37 * z)})
J["prop"] = at(4, 380, 136)
f = Figure(J, dict(jaw="head", tail1="hips", tail2="tail1"))
row = lambda y, b, fr, w: (H(y), b * S, fr * S, w * S)

# ---- plumage: rows of small scales, each lying on the next like tiles
def scales(P, size, c=V(0, 0, 0)):
    """How far down its feather each point lies (0 to 1), and how far from the middle of it."""
    a = np.arctan2(P[:, 2] - c[2], P[:, 0] - c[0]); r = np.hypot(P[:, 0] - c[0], P[:, 2] - c[2]); n = np.maximum(6, np.round(np.maximum(r, .05).mean() * 2 * np.pi / size)); best = np.zeros(len(P)); side = np.ones(len(P)); v = -P[:, 1] / size * 1.25
    for k in (1, 0):                                 # first the row that hangs over a point, then the one it is in
        i = np.floor(v) - k; u = a / (2 * np.pi) * n + .5 * (i % 2); u = np.abs(u - np.round(u)) * 2; d = v - i; tip = 1.75 - .95 * u ** 2.2; on = (d < tip) & (best == 0); best = np.where(on, d / tip, best); side = np.where(on, u, side)
    return best, side
def plumed(size, deep=.007, c=V(0, 0, 0)):
    def g(P, N): d, u = scales(P, size, c); return P + N * (deep * smooth(0, .85, d) * (1 - .5 * u ** 2) - deep * .4 + .002 * noise(P, 9, 2))[:, None]
    return g
def red(size, c=V(0, 0, 0)):
    def g(P, N): d, u = scales(P, size, c); t = (smooth(.55, 1.0, d) * .55 + .25 * smooth(.2, -.8, N[:, 1]))[:, None]; return RED * (1 - t) + DEEP * t + V(.05, .012, .008) * noise(P, 6, 3)[:, None]
    return g
def feather(path, n, wide, thick, k=26, m=16, bow=.35):
    """One long feather: a blade along the path, n is the way its upper side looks, with a quill down the middle."""
    C = spline(path, k); D = np.gradient(C, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); u = np.linspace(0, 1, k); w = wide * np.interp(u, [0, .12, .45, .75, .92, 1], [.45, .72, 1, .90, .52, .08]); a = np.arange(m) * 2 * np.pi / m; R = []
    for c, d, q in zip(C, D, w): e = n - d * (n @ d); e /= np.linalg.norm(e); s = np.cross(d, e); x = np.cos(a); R.append(c + np.outer(x * q, s) + np.outer(np.sin(a) * thick * min(1, q / wide + .2) - bow * q * x ** 2 + thick * .7 * np.exp(-(x / .16) ** 2) * (np.sin(a) > 0), e))
    return grid(R)
def barbs(base, tip, k=1.0): return lambda P, N: base * k * (1 + .13 * noise(P, 46, 1)[:, None]) * (1 - .22 * smooth(.2, -.8, N[:, 1])[:, None]) + tip * 0

# ---- a body like a pear
BODY = [row(224, -38, 28, 40), row(240, -54, 42, 57), row(268, -68, 57, 74), row(300, -72, 72, 85), row(334, -71, 79, 90), row(364, -63, 77, 86), row(386, -50, 58, 70), row(400, -30, 38, 46), row(407, -12, 16, 18)]
B = spline(BODY, 200)
def skin(t, y, off=0.0):
    """A point on her body: t round it from the front (towards her right), and which way is out there."""
    k = np.array([np.interp(H(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)]); c, s = np.cos(t), np.sin(t); q = 2 / 2.2; p = V((k[0] + k[1]) / 2 + (k[1] - k[0]) / 2 * np.sign(c) * abs(c) ** q, H(y), k[2] * np.sign(s) * abs(s) ** q)
    lean = np.interp(y, [224, 250, 300, 340, 370, 400], [.9, .5, .16, 0, -.35, -.9]); n = V(c, lean, s); n /= np.linalg.norm(n); return p + n * off * S, n
def trunk(P): a = smooth(H(322), H(268), P[:, 1]); b = smooth(H(352), H(384), P[:, 1]); return {"chest": a, "hips": b * (1 - a), "spine": (1 - a) * (1 - b)}
f.add(clay([tower(BODY, 2.2)], voxel=.0085, soft=2, shape=plumed(.075)), red(.075), CLOTH, trunk, rough=.72, share=1.7)

# ---- the apron, starched, with money in the pocket
def cloth(t0, t1, top, bottom, off, thick=2.4, nt=44, ny=16, wave=0.0):
    """A piece of cloth on the body between two angles; top and bottom: heights as functions of the angle."""
    R = []
    for t in np.linspace(t0, t1, nt):
        ys = np.linspace(top(t), bottom(t), ny); o = lambda y: off + wave * np.sin(t * 9) * smooth(330, 396, y) + 1.2 * np.exp(-((y - bottom(t) + 4) / 3.5) ** 2); R.append([skin(t, y, o(y) + thick)[0] for y in ys] + [skin(t, y, o(y) - 1.5)[0] for y in ys[::-1]])
    return grid(R)
linen = lambda c: (lambda P, N: c * (1 - .16 * smooth(.2, -.8, N[:, 1])[:, None]) + V(.008, .02, .018) * noise(P, 7, 3)[:, None])
f.add(cloth(-1.32, 1.32, lambda t: 270 + 5 * np.cos(t * 2.4) + 34 * smooth(.62, 1.32, abs(t)), lambda t: 396 - 20 * smooth(.7, 1.32, abs(t)), 2.0, wave=1.6), linen(APRON), CLOTH, trunk, rough=.75, share=1.4)
f.add(cloth(-.50, .50, lambda t: 322 + 5 * np.cos(t * 6), lambda t: 376 + 5 * np.cos(t * 3), 5.4, 3.0, 26, 14), linen(APRON * .72), CLOTH, trunk, rough=.75, share=.8)
for t, y in ((-.62, 296), (0, 294), (.62, 296), (-.92, 332), (.92, 332), (-.78, 366), (.78, 366), (-.34, 388), (.34, 388), (-1.18, 356), (1.18, 356)):
    p, n = skin(t, y, 4.6 if abs(y - 388) > 1 else 5.4); m = V(0, 1, 0) - n * n[1]; m /= np.linalg.norm(m); f.add(ball(p, V(6.2, 6.2, 1.4) * S, np.stack([np.cross(m, n), m, n], 1), n=16), V(.93, .86, .55), CLOTH, trunk, rough=.8, share=.35)
for t, y, k in ((-.24, 318, .2), (.0, 313, 0), (.25, 318, -.25)): p, n = skin(t, y, 7.4); M = np.stack([np.cross(n, V(0, 0, 1)), n, V(0, 0, 1)], 1) @ rot((0, 1, 0), 30 * k); f.add(turned(p, [(-2.4 * S, 10.5 * S), (-1.4 * S, 12 * S), (1.4 * S, 12 * S), (2.4 * S, 10.5 * S), (1.5 * S, 8 * S)], M, 22), GOLD_, METAL, trunk, rough=.25, metal=.8, share=.4)
for z in (1, -1):                                   # straps over the shoulders, a band round the back, and a bow that has been tied for thirty years
    q = [skin(z * .48, 276, 4)[0], skin(z * .62, 256, 4)[0], skin(z * .95, 238, 4)[0], skin(z * 1.9, 238, 4)[0], skin(z * 2.5, 262, 4)[0], skin(z * 2.9, 310, 4)[0], skin(z * 3.02, 342, 5)[0]]
    f.add(tube(q, [5.2 * S] * 7, n=10, m=46), linen(TEAL), CLOTH, trunk, rough=.75, share=.6)
    f.add(tube([skin(z * t, y, 3.6)[0] for t, y in ((1.24, 334), (1.7, 338), (2.3, 342), (3.05, 344))], [5.4 * S] * 4, n=10, m=30), linen(TEAL), CLOTH, trunk, rough=.75, share=.5)
    c = skin(np.pi, 342, 9)[0]; M = rot((1, 0, 0), 12 * z); f.add(clay([tube([c, c + M @ V(-5, 7, 20 * z) * S, c + M @ V(-7, 0, 40 * z) * S, c + M @ V(-4, -7, 20 * z) * S, c], np.array([5, 7, 9, 7, 5]) * S, n=12, m=30)], voxel=.006, soft=2), linen(APRON), CLOTH, "spine", rough=.75, share=.8)
    f.add(clay([tube([c, c + V(-6, -20, 7 * z) * S, c + V(-7, -44, 12 * z) * S], np.array([4.6, 6.6, 7.4]) * S, n=12, m=18)], voxel=.006, soft=2), linen(APRON), CLOTH, "hips", rough=.75, share=.5)
f.add(ball(skin(np.pi, 342, 12)[0], V(8, 9, 9) * S, n=20), linen(TEAL), CLOTH, "spine", rough=.75, share=.4)

# ---- the head: a round one, with a beak that has been in everybody's business
SKULL = [row(67, -12, 20, 14), row(72, -30, 40, 34), row(84, -48, 57, 54), row(103, -62, 69, 70), row(136, -73, 75, 82), row(168, -78, 70, 85), row(200, -69, 62, 78), row(226, -53, 50, 62), row(244, -32, 34, 42), row(251, -10, 12, 14)]
def face_free(P, N):                                 # the feathers lie flat where the bare skin begins
    Q = plumed(.058, .005)(P, N); k = np.minimum(*[np.linalg.norm(P - at(50, 170, 47 * z), axis=1) for z in (1, -1)]); return P + (Q - P) * smooth(.135, .185, k)[:, None]
f.add(clay([tower(SKULL, 2.1)], voxel=.0085, soft=2, shape=face_free), red(.058), CLOTH, "head", rough=.72, share=1.4)
for z in (1, -1):
    n = V(.78, -.04, .63 * z); n /= np.linalg.norm(n); w = np.cross(V(0, 1, 0), n); w /= np.linalg.norm(w); M = np.stack([n, np.cross(n, w), w], 1); c = at(49, 170, 48 * z)          # bare white skin round the eye: it goes pink when she is cross
    f.add(clay([ball(c, V(15, 37, 33) * S, M)], voxel=.006, soft=3), lambda P, N: SKIN_ + V(.04, .0, .0) * noise(P, 9, 2)[:, None], SKIN, "head", rough=.5, share=.9)
    e = c + M @ V(5.5, 6, -1 * z) * S; f.eye(e, 17 * S, n + V(.55, -.05, 0), (.95, .55, .04), wide=1.05)
    u = np.cross(rot((1, 0, 0), -16 * z) @ rot((0, 0, 1), -6) @ V(0, 1, 0), V(0, 0, 1)); ln = rot((1, 0, 0), -16 * z) @ rot((0, 0, 1), -6) @ V(0, 1, 0); u /= np.linalg.norm(u); L = np.stack([u, ln, np.cross(u, ln)], 1); a = np.radians(np.linspace(4, 76, 14))
    f.add(turned(e, [(np.cos(q) * 19.6 * S, np.sin(q) * 19.6 * S) for q in a] + [(3.0 * S, 18.6 * S), (2.6 * S, 15 * S)], L, 32), SKIN_ * V(.96, .80, .76), SKIN, "head", rough=.5, share=.6)          # lids at half past two: seen it, heard it, sold it
    b = [c + M @ V(8, 31, 22 * z) * S, c + M @ V(13, 38, 6 * z) * S, c + M @ V(12, 35, -14 * z) * S, c + M @ V(8, 27, -28 * z) * S]; f.add(clay([tube(b, np.array([3.4, 6.6, 7.4, 3.6]) * S, n=14, m=26)], voxel=.006, soft=1), DEEP, CLOTH, "head", rough=.8, share=.6)
    for k, (y0, z0, long) in enumerate(((-15, 4, 17), (-21, 3, 14), (-27, 1, 9))): f.add(tube([c + M @ V(15.6 * np.sqrt(max(0, 1 - ((y0 - 2.6 * (1 - o * o)) / 37) ** 2 - ((z0 + long * o) / 33) ** 2)) + .4, y0 - 2.6 * (1 - o * o), (z0 + long * o) * z) * S for o in (-1, -.5, 0, .5, 1)], np.array([.8, 1.6, 2.0, 1.6, .8]) * S, n=8, m=20), V(.70, .20, .19), SKIN, "head", rough=.6, share=.35)
def horn(P, N): x = P[:, 0] / S; y = 474 - P[:, 1] / S; t = (smooth(214, 256, y) * .55)[:, None]; g = noise(P * V(1, 3, 1), 12, 4)[:, None]; return HORN * (1 - t) + V(.50, .36, .22) * t + V(.03, .03, .025) * g
f.add(clay([tube([at(42, 164, 0), at(78, 154, 0), at(114, 163, 0), at(139, 189, 0), at(150, 219, 0), at(147, 247, 0)], np.array([38, 41, 38, 28, 15, 3.6]) * S, n=36, m=60, around=lambda k, a: 1 - .05 * np.abs(np.sin(a)))], voxel=.007, soft=4), horn, LEATHER, "head", rough=.28, share=1.2)
for z in (1, -1): f.add(ball(at(73, 130, 20 * z), V(4.6, 3.0, 4.0) * S, rot((0, 1, 0), 20 * z), n=14), V(.12, .05, .035), LEATHER, "head", rough=.7, share=.35)
f.add(clay([tube([at(46, 208, 0), at(78, 219, 0), at(103, 218, 0), at(117, 208, 0)], np.array([24, 26, 20, 9]) * S, n=30, m=36)], voxel=.007, soft=4), DARK, LEATHER, "jaw", rough=.25, share=.9)
f.add(clay([tube([at(54, 198, 0), at(84, 202, 0), at(106, 203, 0)], np.array([15, 15, 9]) * S, n=20, m=20)], voxel=.007, soft=3), V(.78, .16, .20), SKIN, "jaw", rough=.3, share=.4)
for i, (dx, dy, dz, long) in enumerate(((-.62, .95, -.62, 66), (-1.0, .50, -1.05, 66), (-1.0, .16, -.62, 52))):      # the crest: up when she is offended, so mostly up
    o = at(-14 - 12 * i, 86 + 5 * i, (4, -7, 6)[i]); d = V(dx, dy, dz); d /= np.linalg.norm(d); up = V(.8, 1, 0); f.add(feather([o - d * 10 * S, o + d * long * .4 * S + V(0, 7, 0) * S, o + d * long * .8 * S + V(0, 5, 0) * S, o + d * long * S - V(0, 3, 0) * S], up, 17 * S, 7 * S), barbs(RED, RED), CLOTH, "hair", rough=.7, share=.8)

# ---- wings: red shoulders, yellow sleeves, and blue feathers that count money
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c = np.cross(d, u); c = c if c[2] * z < 0 else -c; h = w + d * 12 * S; R = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q, d=d): t1 = smooth(-.18, .18, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .24); t2 = smooth(-.02, .035, (P - w) @ d); return {"arm_" + q: 1 - t1, "fore_" + q: t1 * (1 - t2), "hand_" + q: t1 * t2}
    f.add(clay([tube([a_ + V(0, .03, -.05 * z), a_, (a_ + e) / 2 + V(0, .012, .014 * z), e, w], R([26, 34, 36, 29, 18]), n=28, around=lambda k, a: 1 + .10 * np.cos(a * 2))], voxel=.0085, soft=3, shape=plumed(.055, .006, (a_ + e) / 2)), red(.055, (a_ + e) / 2), CLOTH, arm, rough=.72, share=1.2, shade=.55, moves=True)
    for i, (g, k, far) in enumerate([(g, k, far) for k, far in ((.02, 58), (.36, 50)) for g in (-95, -55, -15, 25, 65, 105)]):          # two rows of yellow, laid round the forearm; the outer side is the long one
        o = np.cos(np.radians(g)); s_ = np.sin(np.radians(g)); r = -c * o + u * s_; p = e + (w - e) * k; long = far * (.72 + .28 * o); f.add(feather([p + r * 14 * S, p + r * 27 * S + d * long * .4 * S, p + r * 25 * S + d * long * .8 * S, p + r * 22 * S + d * long * S], r, 14 * S, 4.2 * S), barbs(YEL, YEL, 1.0 - .10 * (i % 2)), CLOTH, "fore_" + q, rough=.7, share=.6, shade=.6, moves=True)
    for i, (g, far) in enumerate(((-62, 66), (-22, 82), (20, 84), (60, 68))):          # the long blue ones, outside
        o = np.cos(np.radians(g)); r = -c * o + u * np.sin(np.radians(g)); p = w - d * 8 * S; f.add(feather([p + r * 10 * S, p + r * 20 * S + d * far * .4 * S, p + r * 25 * S + d * far * .8 * S, p + r * 31 * S + d * far * S], r, 11.5 * S, 4.4 * S), barbs(BLU, NAVY, 1.0 - .14 * (i % 2)), CLOTH, "hand_" + q, rough=.65, share=.8, shade=.6, moves=True)
    fist = [ball(h, R((17, 19, 14)), np.stack([u, d, c], 1))]
    for o_ in (-1, 0, 1): fist.append(tube([h + (d * 4 + u * 12 * o_) * S, h + (d * 24 + u * 13 * o_ - c * 1) * S, h + (d * 36 + u * 12 * o_ + c * 8) * S, h + (d * 32 + u * 11 * o_ + c * 21) * S], R([9, 9.4, 8.4, 5.4]), n=16, m=22))
    fist.append(tube([h + (u * 13 - d * 6 + c * 5) * S, h + (u * 23 + d * 6 + c * 14) * S, h + (u * 17 + d * 19 + c * 22) * S], R([8, 8, 5.4]), n=14, m=18)); f.add(clay(fist, voxel=.006, soft=2), lambda P, N: BLU * .92 + V(.01, .025, .07) * noise(P, 26, 1)[:, None], CLOTH, "hand_" + q, rough=.6, share=1.1, shade=.6, moves=True)

# ---- legs like two old umbrella handles, and a tail in three colours
def scaly(P, N): return CLAW * (1 + .22 * np.sin(P[:, 1] * 320))[:, None]
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 37 * z + dz)
    def leg(P, q=q): x = smooth(H(408), H(430), P[:, 1]); y = smooth(H(442), H(452), P[:, 1]); return {"leg_" + q: 1 - x, "shin_" + q: x * (1 - y), "foot_" + q: x * y}
    f.add(clay([tube([X(-4, 372), X(-4, 392), X(-3, 408)], R([34, 28, 17]), n=26)], voxel=.0085, soft=3, shape=plumed(.05, .005, X(-4, 392))), red(.05, X(-4, 392)), CLOTH, leg, rough=.72, share=.6, shade=.7)          # feather trousers
    f.add(clay([tube([X(-3, 400), X(-4, 430), X(-4, 456)], R([12.5, 11, 13]), n=18)], voxel=.007, soft=2, shape=lambda P, N: P + N * (.0022 * np.sin(P[:, 1] * 320))[:, None]), scaly, LEATHER, leg, rough=.5, share=.6, shade=.7)
    f.add(clay([ball(X(4, 450), V(24, 17, 25) * S)], voxel=.007, soft=2), lambda P, N: CLAW * (1 + .16 * noise(P, 50, 1))[:, None], LEATHER, "foot_" + q, rough=.5, share=.5, shade=.7)
    for x1, z1, r in ((44, 26, 12), (52, 0, 13), (42, -26, 12), (-36, 0, 10)):
        o = V(-4 * S, H(460), 37 * z * S); d = V(x1, 0, z1) * S; p = [o, o + d * .45 + V(0, 5, 0) * S, o + d * .85 - V(0, 2, 0) * S]; f.add(clay([tube(p, R([11, r, r * .82]), n=16, m=20)], voxel=.007, soft=2), lambda P, N: CLAW * (1 + .16 * noise(P, 50, 1))[:, None], LEATHER, "foot_" + q, rough=.5, share=.55, shade=.7)
        f.add(tube([o + d * .84 - V(0, 1, 0) * S, o + d * 1.05 - V(0, 3, 0) * S, o + d * 1.18 - V(0, 10, 0) * S], R([6.6, 5, 1.4]), n=12, m=14), DARK, LEATHER, "foot_" + q, rough=.25, share=.3, shade=.6)
def swish(P): t = smooth(-72 * S, -104 * S, P[:, 0]); return {"tail1": 1 - t, "tail2": t}
for i, (dz, x1, y1, col, wide) in enumerate(((-26, -142, 432, BLU, 13), (26, -142, 432, BLU, 13), (-15, -132, 448, YEL, 14), (15, -132, 448, YEL, 14), (0, -112, 462, RED, 17))):
    f.add(feather([at(-40, 356 + 2 * i, dz * .4), at(-72, 384 + 3 * i, dz * .7), at((x1 - 72) / 2 - 2, (y1 + 384) / 2 + 2 * i, dz), at(x1, y1, dz * 1.15)], V(-.8, .6, .010 * dz), wide * 1.15 * S, 8 * S, k=34), barbs(col, col), CLOTH, swish, rough=.65, share=.9)

if not BARE:
    # ---- a fan of plaited palm leaf: for the coals, for the flies, and to underline a word
    p = J["prop"]; o = p + V(0, .30, 0); STRAW = V(.80, .58, .25)
    def plait(P, N): y, z = (P - o)[:, 1], (P - o)[:, 2]; return P + N * (.0035 * np.sign(np.sin((y + z) * 95)) * np.abs(np.sin((y + z) * 95)) ** .5 * np.where(np.sin((y - z) * 95) > 0, 1, -1) * np.abs(np.sin((y - z) * 95)) ** .5)[:, None]
    def straw(P, N): y, z = (P - o)[:, 1], (P - o)[:, 2]; k = np.sin((y + z) * 95) * np.sin((y - z) * 95); r = np.hypot((y - .01) / .215, z / .20); t = smooth(.90, .95, r)[:, None]; return (STRAW * (1 + .20 * k)[:, None]) * (1 - t) + V(.70, .07, .06) * t
    a = np.arange(56) * 2 * np.pi / 56; out = np.stack([np.zeros(56), np.sin(a) * np.where(np.sin(a) > 0, .215, .20) - .03 * np.exp(-((a - 1.5 * np.pi) / .35) ** 2), np.cos(a) * .20], 1)
    f.add(clay([grid([o + out * k + V(x, 0, 0) for x, k in ((-.011, .4), (-.012, .92), (-.007, 1.0), (.007, 1.0), (.012, .92), (.011, .4))])], voxel=.0065, soft=1, shape=plait), straw, CLOTH, "prop", rough=.85, share=1.6, moves=True)
    f.add(tube([p + V(0, -.13, 0), p + V(0, .02, 0), p + V(0, .20, 0)], [.021, .020, .017], n=14, m=18), V(.36, .19, .08), LEATHER, "prop", rough=.6, share=.4, moves=True)
    for y in (.085, .115): f.add(tube([p + V(np.cos(q) * .020, y, np.sin(q) * .020) for q in np.arange(10) * 2 * np.pi / 10], [.0075] * 10, n=8, m=24, closed=True), V(.74, .07, .06), CLOTH, "prop", rough=.7, share=.3, moves=True)
print("built lorita", f.build(os.path.join(ARGS[0], "lorita.bin")), flush=True)
