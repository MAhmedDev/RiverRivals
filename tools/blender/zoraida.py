"""Zoraida, the fastest river taxi without a boat (Iquitos). Measured off review/reference/zoraida.   tools/build_models.sh sculpted zoraida
blender -b --factory-startup --python-exit-code 1 --python tools/blender/zoraida.py -- <folder> [bare]      bare: without the motor, to compare with the sheet"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.70 / 113.2
at = lambda x, y, z: V(x * S, (116 - y) * S, z * S)  # forward from her middle, height in the drawing, to her right
Y = lambda y: (116 - y) * S
SKIN_, VEST, SHIRT, BAND, TEAL, HAIR_, JEAN, BOOT, STRAP, YEL, RED, STEEL_ = V(.42, .235, .135), V(.90, .45, .05), V(.86, .81, .73), V(.95, .84, .48), V(.03, .36, .33), V(.035, .022, .040), V(.085, .175, .33), V(.115, .085, .125), V(.05, .06, .10), V(.95, .66, .12), V(.68, .055, .03), V(.52, .56, .64)

J = dict(root=V(0, 0, 0), hips=at(0, 78, 0), spine=at(0, 68, 0), chest=at(0, 56, 0), neck=at(0, 45, 0), head=at(1, 40, 0), cape1=at(-10, 48, 0), cape2=at(-11, 60, 0), cape3=at(-11, 70, 0), skirt_f=at(10, 78, 0), skirt_b=at(-10, 78, 0), hair=at(-12.4, 25, 0), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(0, 47.4, 13.6 * z), "fore_" + q: at(-1.5, 59.4, 23 * z), "hand_" + q: at(1, 71.4, 30 * z), "leg_" + q: at(0, 78, 8.6 * z), "shin_" + q: at(1, 90, 9 * z), "foot_" + q: at(0, 108, 9 * z)})
J["prop"] = at(2.4, 76.4, 31.6); J["plait2"] = at(-19, 38, 0); J["plait3"] = at(-19.4, 50, 0); J["spin"] = J["prop"] + V(0, .92, 0)
f = Figure(J, dict(plait2="hair", plait3="plait2", spin="prop"))
def cloth_of(c, k=.08, q=7): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])
def trunk(P): a = smooth(Y(66), Y(57), P[:, 1]); b = smooth(Y(68), Y(77), P[:, 1]); return {"chest": a, "hips": b * (1 - a), "spine": (1 - a) * (1 - b)}

# ---- shirt and hips
BODY = [(41.6, -5, 4, 5.6), (44, -7.6, 6, 11.4), (48, -9, 8.4, 14), (56, -9.6, 10.8, 13.8), (64, -9.0, 10.0, 12.2), (71, -9.0, 9.6, 12.6), (78, -9.6, 9.4, 14.4), (83, -7.6, 7.6, 13), (85, -4, 4, 8)]
B = spline([(Y(y), b, fr, w) for y, b, fr, w in BODY], 200)
def skin(t, y, off=0.0):
    """A point on the body: t round it from the front (towards her right), and which way is out there."""
    k = np.array([np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)]); c, s = np.cos(t), np.sin(t); q = 2 / 2.3; p = V(((k[0] + k[1]) / 2 + (k[1] - k[0]) / 2 * np.sign(c) * abs(c) ** q) * S, Y(y), k[2] * np.sign(s) * abs(s) ** q * S)
    n = V(c, np.interp(y, [43, 48, 56, 80], [.9, .4, 0, -.1]), s); n /= np.linalg.norm(n); return p + n * off * S, n
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BODY], 2.3)], voxel=.0082, soft=3, shape=lambda P, N: P + N * (.004 * np.sin(P[:, 1] * 90 + 5 * noise(P, 5, 1)) * smooth(Y(64), Y(76), P[:, 1]))[:, None]), lambda P, N: np.where((P[:, 1] < Y(78.6))[:, None], JEAN, SHIRT) * (1 + .07 * noise(P, 9, 2)[:, None]), CLOTH, trunk, rough=.85, share=.8)

# ---- the life jacket: thick, open, three sizes too brave
gap = lambda y: np.interp(y, [42, 50, 62, 78], [.40, .30, .28, .42])
R = []
for i in range(88):
    k = i / 87; ys = np.linspace(43.4, 77.6, 24); row = []
    for side in (1, 0):
        for y in (ys if side else ys[::-1]):
            g = gap(y); t = g + (2 * np.pi - 2 * g) * k; hole = np.exp(-((abs(((t + np.pi) % (2 * np.pi)) - np.pi) - 1.62) / .40) ** 2) * smooth(56, 47, y); soft_ = 1 - np.exp(-min(k, 1 - k) * 34); lim = 1 - np.exp(-min(y - 43.2, 77.8 - y) / 1.3); pad = 1.12 + .07 * np.cos((y - 43) * .52)
            row.append(skin(t, y, (.8 + 3.7 * soft_ * lim * pad * (1 - .75 * hole)) if side else .3)[0])
    R.append(row)
def jacket(P, N): y = 116 - P[:, 1] / S; band = (np.abs(y - 55.6) < 1.7) | (np.abs(y - 69.4) < 1.7); c = np.where(band[:, None], BAND, VEST); seam = np.exp(-(((y - 49.0 + 6.05) % 12.1 - 6.05) / .35) ** 2) * (~band); return c * (1 + .06 * noise(P, 8, 3)[:, None]) * (1 - .30 * seam[:, None])
f.add(grid(R), jacket, CLOTH, trunk, rough=.7, share=2.6)
q0, n0 = skin(0, 62.6, 2.6); f.add(clay([box(q0, V(1.6, 2.5, 6.4) * S, bevel=.35)], voxel=.006, soft=1), STRAP, LEATHER, trunk, rough=.35, share=.5); f.add(clay([box(q0 + V(1.3, 0, 0) * S, V(1.0, 1.5, 2.4) * S, bevel=.4)], voxel=.005, soft=1), STRAP * 2.4, LEATHER, trunk, rough=.3, share=.3)
f.add(tube([skin(t, 62.6, 5.0 if abs(((t + np.pi) % (2 * np.pi)) - np.pi) > .5 else 3.2)[0] for t in np.arange(24) * 2 * np.pi / 24], [.95 * S] * 24, n=8, m=60, closed=True), STRAP * 1.5, CLOTH, trunk, rough=.7, share=.5)
f.add(tube([at(1, 47, 0), at(1, 42, 0), at(1, 36, 0)], np.array([5.6, 4.7, 4.9]) * S, n=24, m=14), SKIN_ * .92, SKIN, "neck", rough=.55, share=.3)

# ---- a face that has already seen the gap
def face(P, N): r = np.exp(-((P[:, 1] - Y(32.6)) / .022) ** 2) * np.exp(-((np.abs(P[:, 2]) - 8.6 * S) / .045) ** 2) * smooth(.05, .13, P[:, 0]) * .30; return SKIN_ * (1 + .05 * noise(P, 8, 2)[:, None]) * (1 + r[:, None] * V(.55, .05, 0))
SK = [(6, -5, 5, 5), (9, -10.6, 9, 11), (15, -13.4, 12.0, 14.2), (22, -13.4, 13.0, 14.8), (28, -12.2, 13.0, 14.0), (33, -9.4, 12.6, 12.8), (37.4, -6.0, 11.4, 10.2), (41, -2.4, 9.6, 7.0), (43, .6, 7.2, 3.8)]
nose = [tube([at(11.8, 24.6, 0), at(13.8, 28.6, 0), at(15.2, 31.4, 0)], np.array([1.5, 1.7, 2.3]) * S, n=16, m=12)] + [ball(at(13.8, 32.2, 2.1 * k), V(1.7, 1.4, 1.5) * S, n=14) for k in (1, -1)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.15)] + [ball(at(-1, 28.6, 14.8 * k), V(1.6, 4.2, 2.6) * S, rot((0, 1, 0), 24 * k), n=20) for k in (1, -1)] + [ball(at(8.6, 32.0, 7.8 * k), V(3.0, 2.9, 3.4) * S, n=20) for k in (1, -1)] + nose, voxel=.0068, soft=3), face, SKIN, "head", rough=.5, share=1.9)
for k in (1, -1):
    f.add(ball(at(.1, 28.8, 15.8 * k), V(.8, 2.3, 1.1) * S, rot((0, 1, 0), 24 * k), n=12), SKIN_ * .6, SKIN, "head", rough=.6, share=.2); f.add(ball(at(.2, 34.6, 16.2 * k), V(1, 1, 1) * 1.55 * S, n=16), YEL, METAL, "head", rough=.2, metal=.85, share=.3)
    n = V(1, -.02, .16 * k); n /= np.linalg.norm(n); e = at(9.7, 26.6, 5.9 * k); f.eye(e, 3.75 * S, n, (.21, .145, .085), wide=1.02)
    for lo, hi, ang, slant, tone in ((6, 66, 6, -14, .92), (6, 52, 190, 4, .96)):          # sharp from above, laughing from below
        ln = rot((1, 0, 0), slant * k) @ rot((0, 0, 1), ang) @ V(0, 1, 0); u = np.cross(ln, V(0, 0, 1)); u /= np.linalg.norm(u); a = np.radians(np.linspace(lo, hi, 12)); f.add(turned(e, [(np.cos(q) * 4.15 * S, np.sin(q) * 4.15 * S) for q in a] + [(np.cos(a[-1]) * 3.6 * S, 3.8 * S)], np.stack([u, ln, np.cross(u, ln)], 1), 30), SKIN_ * tone, SKIN, "head", rough=.5, share=.8)
        if ang < 90: f.add(tube([e + (ln * np.cos(a[-1]) * 4.25 + np.stack([u, ln, np.cross(u, ln)], 1) @ V(np.cos(w), 0, np.sin(w)) * 4.35 * np.sin(a[-1])) * S for w in np.linspace(-1.5, 1.5, 15)], np.interp(np.linspace(-1, 1, 15), [-1, 0, 1], [.25, .48, .25]) * S, n=8, m=30), V(.02, .012, .02), HAIR, "head", rough=.7, share=.35)
    f.add(clay([tube([at(14.0, 22.4, 2.2 * k), at(13.6, 20.6, 6.0 * k), at(11.0, 18.6, 10.6 * k)], np.array([.9, 1.35, .5]) * S, n=12, m=18)], voxel=.005, soft=1), HAIR_, HAIR, "head", rough=.8, share=.4)
# the grin: laid on the face, wide, all the teeth
def on_face(y, z, off=0.0): w = np.interp(y, [28, 33, 37.4, 41], [14.0, 12.8, 10.2, 7.0]); fr = np.interp(y, [28, 33, 37.4, 41], [13.0, 12.6, 11.4, 9.6]); b = np.interp(y, [28, 33, 37.4, 41], [-12.2, -9.4, -6.0, -2.4]); m = (fr + b) / 2; return at(m + (fr - m) * max(0, 1 - abs(z / w) ** 2.15) ** (1 / 2.15) + off, y, z)
zs = np.linspace(-1, 1, 25); top = lambda t: 35.7 - 1.5 * t * t; bot = lambda t: 39.5 - 5.3 * t * t if abs(t) < 1 else top(t); W_ = 7.4
def patch(lo, hi, off, thick=.8): return grid([[on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off) for k in np.linspace(0, 1, 7)] + [on_face(lo(t) + (hi(t) - lo(t)) * k, t * W_, off - thick) for k in np.linspace(1, 0, 7)] for t in zs * .985])
f.add(patch(top, bot, .35), V(.16, .015, .03), SKIN, "head", rough=.5, share=.5, fixed=True); f.add(patch(lambda t: top(t) + .1, lambda t: top(t) + (bot(t) - top(t)) * .56, .75), V(.93, .90, .84), STONE, "head", rough=.15, share=.4, fixed=True)
f.add(tube([on_face(top(t) - .3, t * W_, .35) for t in zs], np.interp(np.abs(zs), [0, .75, 1], [.85, .70, .45]) * S, n=10, m=36), SKIN_ * V(.98, .74, .70), SKIN, "head", rough=.42, share=.35); f.add(tube([on_face(bot(t) + .35, t * W_, .45) for t in zs], np.interp(np.abs(zs), [0, .75, 1], [1.1, .8, .45]) * S, n=10, m=36), SKIN_ * V(1.05, .80, .74), SKIN, "head", rough=.42, share=.4)

# ---- headscarf, goggles, a plait that is always behind her
M = rot((0, 0, 1), 12); c = at(-.6, 19.2, 0)
f.add(clay([turned(c, [(y * S, r * S) for y, r in ((-2.4, 14.6), (0, 15.9), (4, 16.1), (8.4, 14.6), (12, 11.2), (14.6, 6.4), (15.6, 1.5))], M, 60, squash=(.94, 1.0))], voxel=.0072, soft=3, shape=lambda P, N: P + N * (.0045 * np.sin(P[:, 2] * 44 + 26 * P[:, 0] + 4 * noise(P, 6, 5)) * smooth(.10, -.12, P[:, 0]) + .002 * noise(P, 14, 2))[:, None]), cloth_of(TEAL, .10, 9), CLOTH, "head", rough=.85, share=1.2)
for k in (1, -1): f.add(clay([tube([at(-14.6, 24, 1.5 * k), at(-19.4, 26, 6.4 * k), at(-20.4, 33.6, 9.6 * k)], np.array([2.0, 3.9, .9]) * S, n=16, m=16)], voxel=.006, soft=2, shape=lambda P, N: P + N * (.003 * np.sin(P[:, 1] * 160))[:, None]), cloth_of(TEAL * .92, .10, 9), CLOTH, "hair", rough=.85, share=.45)
f.add(ball(at(-14.2, 25.4, 0), V(3.0, 2.8, 2.8) * S, n=18), cloth_of(TEAL * .85), CLOTH, "hair", rough=.85, share=.3)
o = lambda a, y, r: c + M @ (V(r * .94 * np.cos(a), y, r * np.sin(a)) * S)
f.add(tube([o(a, 3.4, 16.2) for a in np.arange(24) * 2 * np.pi / 24], [1.35 * S] * 24, n=10, m=60, closed=True), STRAP * 1.4, LEATHER, "head", rough=.6, share=.5)
for k in (1, -1):
    a = .42 * k; p = o(a, 4.6, 16.0); n = M @ V(np.cos(a), .22, np.sin(a)); n /= np.linalg.norm(n); u = np.cross(V(0, 1, 0), n); u /= np.linalg.norm(u); Q = np.stack([u, n, np.cross(u, n)], 1)
    f.add(turned(p, [(h * S, r * S) for h, r in ((-1.6, 5.2), (1.4, 5.9), (2.6, 5.8), (2.9, 5.0), (1.8, 4.8))], Q, 40), STRAP * 1.2, LEATHER, "head", rough=.35, share=.4); f.add(turned(p, [(h * S, r * S) for h, r in ((1.0, 5.0), (2.4, 4.6), (3.3, 2.8), (3.6, .4))], Q, 36), V(.98, .72, .28), GLASS, "head", rough=.05, share=.4, fixed=True)
f.add(tube([o(-.10, 4.8, 18.0), o(.10, 4.8, 18.0)], [1.0 * S] * 2, n=10, m=6), STRAP * 1.2, LEATHER, "head", rough=.4, share=.15)
f.add(clay([tube([at(-9, 22, 0), at(-10.8, 28, 0), at(-8.4, 35, 0)], np.array([9, 9.4, 6]) * S, n=24, m=20)], voxel=.0075, soft=3, shape=lambda P, N: P + N * (.003 * np.sin(P[:, 2] * 200))[:, None]), HAIR_, HAIR, "head", rough=.55, share=.5)
PL = [(-13.6, 26, 3.7), (-18.0, 32, 4.2), (-19.8, 40, 4.0), (-19.6, 48, 3.5), (-18.0, 55.4, 2.7)]; L = spline([(x, y, 0, r) for x, y, r in PL], 60)
def plait(P): y = 116 - P[:, 1] / S; a = smooth(34, 41, y); b = smooth(46, 53, y); return {"hair": 1 - a, "plait2": a * (1 - b), "plait3": a * b}
for h in range(3): f.add(clay([tube([at(x + r * .48 * np.sin(2 * w), y, r * .62 * np.sin(w)) for (x, y, _, r), w in zip(L[::2], np.linspace(0, 2 * np.pi * 2.25, 30) + h * 2 * np.pi / 3)], L[::2, 3] * .60 * S, n=14, m=70)], voxel=.0062, soft=1), lambda P, N: HAIR_ * (1 + .5 * np.sin(P[:, 1] * 420 + P[:, 2] * 260))[:, None], HAIR, plait, rough=.5, share=.8)
f.add(turned(at(-17.8, 56, 0), [(-1.5 * S, 2.6 * S), (-1.2 * S, 3.2 * S), (1.2 * S, 3.2 * S), (1.5 * S, 2.6 * S)], None, 24), YEL, METAL, "plait3", rough=.25, metal=.7, share=.25); f.add(clay([tube([at(-17.6, 57, 0), at(-16.4, 61, 0), at(-14.6, 64, 0)], np.array([1.9, 2.4, .4]) * S, n=14, m=14)], voxel=.006, soft=1), HAIR_, HAIR, "plait3", rough=.6, share=.25)

# ---- bare arms, one yellow elbow guard, hands that hold what shakes
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 3.6 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .16); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    f.add(clay([tube([a_ + V(0, .004, -.035 * z), a_ + V(0, -.012, .004 * z), a_ * .5 + e * .5 + V(.004, 0, .004 * z), e, e * .62 + w * .38, w, w + d * 1.5 * S], R_([4.6, 5.7, 5.0, 4.2, 4.7, 3.2, 3.2]), n=26, m=48)], voxel=.0072, soft=2), lambda P, N: SKIN_ * (1 + .06 * noise(P, 12, 1)[:, None]), SKIN, arm, rough=.5, share=1.0, shade=.6, moves=True)
    if q == "r":
        def guard(P, e=e, w=w, a_=a_): t1 = smooth(-.13, .13, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .16); return {"arm_r": 1 - t1, "fore_r": t1}
        f.add(clay([tube([e * .62 + a_ * .38, e + V(-.004, 0, .004), e * .66 + w * .34], R_([5.2, 5.8, 5.2]), n=26, m=20)], voxel=.0072, soft=1), cloth_of(YEL, .06), CLOTH, guard, rough=.6, share=.5, moves=True); f.add(ball(e + V(-.056, .004, .040), V(.030, .042, .040), n=18), YEL * V(.8, .7, .5), LEATHER, guard, rough=.35, share=.3, moves=True)
    else: s1 = np.cross(d, V(1, 0, 0)); s1 /= np.linalg.norm(s1); s2 = np.cross(d, s1); [f.add(tube([w - d * (1.0 + 2.1 * i) * S + (np.cos(t) * s1 + np.sin(t) * s2) * 3.7 * S for t in np.arange(14) * 2 * np.pi / 14], [.72 * S] * 14, n=8, m=30, closed=True), col, CLOTH, "fore_l", rough=.8, share=.25, moves=True) for i, col in enumerate((RED, TEAL * 1.3))]
    fist = [tube([w - d * 1.4 * S, w + d * 1.4 * S], R_([3.1, 3.4]), n=18, m=8), ball(h, R_((3.9, 3.9, 2.8)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .88), (-.5, 1.0), (.5, 1.0), (1.5, .90)): fist.append(tube([h + (d * .8 + u * 2.0 * o_) * S, h + (d * 4.9 * l_ + u * 2.05 * o_ - c_ * .3) * S, h + (d * 7.2 * l_ + u * 2.0 * o_ + c_ * 1.9) * S, h + (d * 6.2 * l_ + u * 1.9 * o_ + c_ * 4.4) * S], R_([1.22, 1.34, 1.22, 1.0]), n=12, m=20))
    fist.append(tube([h + (u * 2.7 - d * 1.7 + c_ * 1.0) * S, h + (u * 4.9 + d * .8 + c_ * 2.7) * S, h + (u * 3.8 + d * 3.6 + c_ * 4.2) * S], R_([1.6, 1.5, 1.2]), n=12, m=16)); f.add(clay(fist, voxel=.0050, soft=2), lambda P, N: SKIN_ * 1.03 * (1 + .06 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.5, share=1.0, shade=.6, moves=True)

# ---- jeans, turned up; rubber boots with an orange line
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 9 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(86), Y(93), P[:, 1]), "shin_" + q: smooth(Y(86), Y(93), P[:, 1])}
    f.add(clay([tube([X(0, 76, -.6), X(.6, 83), X(1, 90), X(.2, 99)], np.array([7.6, 7.8, 6.6, 6.2]) * S, n=26, m=30)], voxel=.0078, soft=2, shape=lambda P, N: P + N * (.005 * np.sin((P[:, 1] + .3 * P[:, 0]) * 130) * np.exp(-((P[:, 1] - Y(90)) / .06) ** 2))[:, None]), cloth_of(JEAN, .10, 12), CLOTH, leg, rough=.85, share=.8, shade=.7)
    f.add(turned(X(.2, 97.4), [(-2.6 * S, 6.4 * S), (-2.2 * S, 7.4 * S), (2.2 * S, 7.5 * S), (2.6 * S, 6.6 * S)], None, 36), cloth_of(JEAN * V(3.2, 2.3, 1.5), .08, 14), CLOTH, "shin_" + q, rough=.85, share=.35, shade=.7)
    def boot(P, q=q): t = smooth(Y(104), Y(109), P[:, 1]); return {"shin_" + q: 1 - t, "foot_" + q: t}
    f.add(clay([tube([X(-.2, 100.4), X(-.4, 106), X(.6, 110.4)], np.array([7.3, 7.5, 7.8]) * S, n=26, m=16), ball(X(5.6, 111.4), V(11.2, 5.4, 7.8) * S, n=30), ball(X(-2.6, 111.6), V(6.8, 4.9, 7.2) * S, n=20)], voxel=.0075, soft=3, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .004), P[:, 2]], 1)), lambda P, N: BOOT * (1 + .06 * noise(P, 9, 1)[:, None]), LEATHER, boot, rough=.22, share=.9, shade=.7)
    f.add(turned(X(-.2, 100.4), [(-.9 * S, 7.2 * S), (0, 8.2 * S), (.9 * S, 7.2 * S)], None, 30), BOOT * 1.6, LEATHER, "shin_" + q, rough=.3, share=.2); ring = [(-8.8, 0), (-7.4, 5.0), (-2, 7.3), (5, 7.6), (12.4, 5.8), (16.2, 0), (12.4, -5.8), (5, -7.6), (-2, -7.3), (-7.4, -5.0)]; f.add(tube([X(x, 113.8, dz) for x, dz in ring], [.8 * S] * 10, n=8, m=44, closed=True), VEST, LEATHER, "foot_" + q, rough=.45, share=.4, shade=.7)

if not BARE:                                         # the motor: engine under the fist, propeller at the far end
    p = J["prop"]; g = lambda x, y, z=0.0: p + V(x, y, z)
    f.add(tube([g(0, -.12), g(0, .40), g(0, .90)], [.027, .025, .022], n=16, m=20), STEEL_ * 1.3, METAL, "prop", rough=.30, metal=.45, share=.7, moves=True); f.add(tube([g(0, -.075), g(0, .075)], [.027, .027], n=14, m=14, around=lambda k, a: 1 + .08 * np.sign(np.sin(k * 60)) * np.ones_like(a)), STRAP, LEATHER, "prop", rough=.7, share=.3, moves=True)
    fins = lambda P, N: P + N * (.006 * np.sign(np.sin((P[:, 1] - p[1]) * 190)) * (np.abs(N[:, 1]) < .5))[:, None]
    f.add(clay([box(g(0, -.235), V(.122, .112, .104), bevel=.25)], voxel=.0065, soft=1, shape=fins), lambda P, N: RED * (1 + .10 * noise(P, 14, 1)[:, None]), METAL, "prop", rough=.30, metal=.2, share=1.2, moves=True); f.add(clay([box(g(-.150, -.215), V(.042, .084, .078), bevel=.3)], voxel=.0065, soft=1), STRAP * 1.6, METAL, "prop", rough=.4, metal=.3, share=.4, moves=True)
    Q = np.stack([V(0, 1, 0), V(0, 0, 1), V(1, 0, 0)], 1); f.add(turned(g(0, -.235, .098), [(-.004, .068), (.024, .073), (.036, .060), (.037, .008)], Q, 30), STRAP * 1.8, METAL, "prop", rough=.35, metal=.4, share=.4, moves=True); f.add(ball(g(0, -.235, .140), V(.027, .027, .015), n=14), YEL, METAL, "prop", rough=.25, metal=.6, share=.2, moves=True)
    f.add(tube([g(.07, -.34), g(.085, -.385), g(.150, -.402)], [.020, .021, .026], n=14, m=14), STEEL_ * .5, METAL, "prop", rough=.35, metal=.7, share=.3, moves=True); f.add(tube([g(.030, -.12, 0), g(.10, -.06, -.02), g(.155, -.02, -.03)], [.013, .013, .018], n=12, m=14), STRAP, LEATHER, "prop", rough=.5, share=.3, moves=True)
    hub = g(0, .92); f.add(turned(hub, [(-.056, .028), (-.034, .048), (.024, .050), (.066, .030), (.078, .004)], None, 28), RED * 1.2, METAL, "spin", rough=.25, metal=.2, share=.5, moves=True)
    for i in range(3):
        A = rot((0, 1, 0), 120 * i); rings = []
        for t, wd, tw in ((.02, .032, 40), (.09, .078, 36), (.17, .110, 30), (.25, .102, 24), (.31, .060, 20), (.33, .012, 18)):
            T = rot((1, 0, 0), tw); rings.append([hub + A @ (V(t, 0, 0) + T @ V(0, .014 * np.sin(a) * min(1, wd * 20), wd * np.cos(a) + .012)) for a in np.arange(18) * 2 * np.pi / 18])
        f.add(grid(rings), V(.92, .60, .10), METAL, "spin", rough=.35, metal=.2, share=.7, moves=True)
print("built zoraida", f.build(os.path.join(ARGS[0], "zoraida.bin")), flush=True)
