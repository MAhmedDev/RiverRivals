"""Captain Casimiro, asleep since 1998 (Iquitos). Measured off review/reference/casimiro.   tools/build_models.sh sculpted casimiro
blender -b --factory-startup --python-exit-code 1 --python tools/blender/casimiro.py -- <folder> [bare]      bare: without anchor, cup and bubble, to compare with the sheet"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from clay import *
ARGS = sys.argv[sys.argv.index("--") + 1:]; BARE = "bare" in ARGS
S = 1.68 / 112.4                                     # metres in one point of his drawing, where he is 112.4 high with his cap and stands at 116
at = lambda x, y, z: V(x * S, (116 - y) * S, z * S)  # forward from his middle, height in the drawing, to his right
Y = lambda y: (116 - y) * S
NAVY, LINEN, SKIN_, BEARD, WHITE, RED, GOLD_, BLACK, ROPE, IRON = V(.040, .072, .185), V(.86, .80, .70), V(.43, .255, .165), V(.30, .30, .34), V(.90, .88, .83), V(.80, .07, .04), V(.95, .66, .20), V(.02, .025, .05), V(.62, .45, .24), V(.20, .24, .32)

J = dict(root=V(0, 0, 0), hips=at(0, 92, 0), spine=at(0, 82, 0), chest=at(-1, 64, 0), neck=at(-1, 50, 0), head=at(-1, 46, 0), cape1=at(-22, 54, 10), cape2=at(-24, 70, 0), cape3=at(-24, 86, -10), skirt_f=at(18, 92, 0), skirt_b=at(-18, 92, 0), hair=at(20.4, 42.6, -4.4), float=V(0, 1.1, 0))
for q, z in (("r", 1), ("l", -1)): J.update({"arm_" + q: at(-2, 57, 20 * z), "fore_" + q: at(-3, 68, 33.6 * z), "hand_" + q: at(0, 84.4, 38.4 * z), "leg_" + q: at(-1, 92, 11 * z), "shin_" + q: at(-1, 101, 11 * z), "foot_" + q: at(-1, 109, 11 * z)})
J["prop"] = at(2, 91, 39); J["prop_l"] = at(2, 91, -39)
f = Figure(J, dict(prop_l="hand_l"))
def cloth_of(c, k=.07, q=6): return lambda P, N: c * (1 + k * noise(P, q, 2)[:, None]) * (1 - .15 * smooth(.2, -.8, N[:, 1])[:, None])

# ---- a belly that rises and falls, in a shirt, in a jacket with room for both
BODY = [(46, -9, 7, 11), (50, -12, 10, 17), (56, -15.4, 14.6, 21.4), (64, -18.4, 19.4, 25.4), (72, -19.6, 22.6, 27.2), (80, -19.2, 23, 26.6), (88, -17.6, 21.4, 24.4), (95, -13.6, 17, 19.4), (100, -9, 11, 13)]
B = spline([(Y(y), b, fr, w) for y, b, fr, w in BODY], 200)
def skin(t, y, off=0.0):
    """A point on the body: t round it from the front (towards his right), and which way is out there."""
    k = np.array([np.interp(Y(y), B[::-1, 0], B[::-1, i]) for i in (1, 2, 3)]); c, s = np.cos(t), np.sin(t); q = 2 / 2.2; p = V(((k[0] + k[1]) / 2 + (k[1] - k[0]) / 2 * np.sign(c) * abs(c) ** q) * S, Y(y), k[2] * np.sign(s) * abs(s) ** q * S)
    lean = np.interp(y, [48, 56, 66, 76, 86, 98], [.9, .55, .22, 0, -.25, -.9]); n = V(c, lean, s); n /= np.linalg.norm(n); return p + n * off * S, n
def trunk(P): a = smooth(Y(80), Y(62), P[:, 1]); b = smooth(Y(86), Y(95), P[:, 1]); return {"chest": a, "hips": b * (1 - a), "spine": (1 - a) * (1 - b)}
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BODY], 2.2)], voxel=.0095, soft=3, shape=lambda P, N: P + N * (.004 * noise(P, 9, 1) + .005 * np.sin(P[:, 1] * 70 + 3 * P[:, 2]) * smooth(.1, .3, P[:, 0]))[:, None]), cloth_of(LINEN), CLOTH, trunk, rough=.85, share=.9)
def cloth(t0, t1, top, bottom, off, thick=2.4, nt=60, ny=18, wave=0.0):
    R = []
    for t in np.linspace(t0, t1, nt):
        ys = np.linspace(top(t), bottom(t), ny); o = lambda y: off + wave * np.sin(t * 8 + y * .11) + .9 * np.exp(-((y - bottom(t) + 1.4) / 1.3) ** 2); R.append([skin(t, y, o(y) + thick)[0] for y in ys] + [skin(t, y, o(y) - 1.0)[0] for y in ys[::-1]])
    return grid(R)
open_ = lambda y: np.interp(y, [48, 60, 76, 97], [.42, .34, .37, .60])
R = []
for i in range(84):                                  # the jacket: open in front, wider at the hem
    k = i / 83; ys = np.linspace(48.5, 97.5, 20); row = []
    for side in (1, 0):
        for y in (ys if side else ys[::-1]): g = open_(y); t = g + (2 * np.pi - 2 * g) * k; edge = .8 * np.exp(-min(k, 1 - k) * 60); row.append(skin(t, y, (2.0 + .35 * np.sin(t * 7 + y * .16) + edge + .8 * np.exp(-((y - 96.4) / 1.2) ** 2)) if side else .2)[0])
    R.append(row)
f.add(grid(R), cloth_of(NAVY), CLOTH, trunk, rough=.8, share=1.7)
for k in (1, -1):                                    # lapels, and a stand-up collar
    L = [(.44, 50), (.52, 55), (.46, 60), (.36, 66)]; f.add(clay([tube([skin(k * t, y, 2.6)[0] for t, y in L], np.array([2.6, 3.0, 2.4, .8]) * S, n=12, m=20)], voxel=.007, soft=2), cloth_of(NAVY * 1.25), CLOTH, trunk, rough=.75, share=.45)
    for y in (62.5, 69.5, 76.5): p, n = skin(k * .50, y, 2.6); m = V(0, 1, 0) - n * n[1]; m /= np.linalg.norm(m); f.add(ball(p, V(1.75, 1.75, 1.0) * S, np.stack([np.cross(m, n), m, n], 1), n=14), GOLD_, METAL, trunk, rough=.25, metal=.8, share=.3)
    b = skin(k * 1.25, 53.0, 2.4)[0]; f.add(clay([box(b + V(0, -.004, .012 * k), V(3.2, .8, 4.8) * S, rot((1, 0, 0), 38 * k), bevel=.4)], voxel=.007, soft=1), V(.62, .47, .20), CLOTH, "chest", rough=.7, metal=.1, share=.45)          # epaulettes
f.add(tube([at(10.4 * np.cos(a) - 1, 49.6 + 1.6 * np.cos(a), 12.4 * np.sin(a)) for a in np.arange(14) * 2 * np.pi / 14], [2.3 * S] * 14, n=12, m=40, closed=True), cloth_of(NAVY * 1.15), CLOTH, "chest", rough=.8, share=.6)
for y in (58, 64, 70): p, n = skin(0, y, .5); f.add(ball(p, .95 * S * V(1, 1, 1), n=12), V(.62, .55, .48), CLOTH, trunk, rough=.6, share=.7)

# ---- the life belt: put on for a minute, in 1998
def ringed(P, N): a = np.degrees(np.arctan2(P[:, 2], P[:, 0] - .02)); band = np.abs((a + 45) % 90 - 45) < 17; return np.where(band[:, None], RED, WHITE) * (1 + .05 * noise(P, 9, 1)[:, None])
ring = lambda rr, off=0.0, n=40: [at(1.6 + (24.6 + rr) * np.cos(a), 84.6 - 1.6 * np.cos(a) + off, (27.4 + rr) * np.sin(a)) for a in np.arange(n) * 2 * np.pi / n]
f.add(clay([tube(ring(0, n=24), [6.5 * S] * 24, n=26, m=96, closed=True)], voxel=.0095, soft=3, shape=lambda P, N: P + N * (.003 * noise(P, 12, 4))[:, None]), ringed, LEATHER, "spine", rough=.35, share=1.5)
for a in np.radians((45, 135, 225, 315)):            # the rope that hangs round it, held by four straps
    c = at(1.6 + 24.6 * np.cos(a), 84.6 - 1.6 * np.cos(a), 27.4 * np.sin(a)); o = V(np.cos(a), 0, np.sin(a)); f.add(tube([c + (o * np.cos(t) + V(0, 1, 0) * np.sin(t)) * 6.8 * S for t in np.arange(14) * 2 * np.pi / 14], [1.1 * S] * 14, n=8, m=30, closed=True), RED * .8, CLOTH, "spine", rough=.7, share=.3)
    q = [at(1.6 + (24.6 + r_) * np.cos(a + d), 84.6 - 1.6 * np.cos(a + d) + s_, (27.4 + r_) * np.sin(a + d)) for d, r_, s_ in ((0, 7.2, 0), (.35, 7.0, -2.2), (.785, 6.4, -3.8), (1.22, 7.0, -2.2), (1.571, 7.2, 0))]; f.add(tube(q, [.95 * S] * 5, n=8, m=30, around=lambda k, a: 1 + .16 * np.sin(k * 150 + a)), ROPE, CLOTH, "spine", rough=.85, share=.4)

# ---- the hammock, rolled up, across his back
def woven(P, N):
    d = at(0, 88, -22) - at(0, 50, 20); d /= np.linalg.norm(d); c = P - at(-25, 69, -1); u = np.cross(d, V(1, 0, 0)); a = np.degrees(np.arctan2(c @ u, -c[:, 0])); k = np.floor((a + 180) / 45).astype(int) % 6
    return np.array([V(.92, .56, .05), RED, V(.92, .56, .05), V(.04, .40, .34), V(.92, .56, .05), RED])[k] * (1 + .10 * np.sin((c @ d) * 420)[:, None])
f.add(clay([tube([at(-16, 47, 23), at(-21.4, 54, 16), at(-26.4, 66, 3), at(-27.4, 78, -10), at(-23.4, 88, -22), at(-19, 91, -27)], np.array([2.2, 6.2, 8.4, 8.2, 5.6, 2.2]) * S, n=30, m=60)], voxel=.0085, soft=2), woven, CLOTH, lambda P: trunk(P), rough=.9, share=2.4)
for y, x, z in ((48, -16.6, 22.4), (90.4, -19.8, -26.0)): f.add(ball(at(x, y, z), 2.9 * S * V(1, 1, 1), n=14), ROPE, CLOTH, trunk, rough=.85, share=.35)
f.add(tube([at(-16.6, 48, 22.4)] + [skin(t, y, 3.4)[0] for t, y in ((1.75, 52.5), (1.05, 54), (.60, 60), (.1, 67), (-.45, 73), (-1.0, 77.4), (-1.7, 80), (-2.3, 84))] + [at(-19.8, 90.4, -26)], [1.25 * S] * 10, n=10, m=70, around=lambda k, a: 1 + .14 * np.sin(k * 330 + a)), ROPE, CLOTH, trunk, rough=.85, share=.7)

# ---- the sleeping head
def face(P, N): r = np.exp(-((P[:, 1] - Y(39)) / .035) ** 2) * smooth(.04, .16, P[:, 0]) * .4; return SKIN_ * (1 + .06 * noise(P, 8, 2)[:, None]) * (1 + r[:, None] * V(.22, 0, -.02))
SK = [(16.4, -5, 4, 4), (18.6, -9.6, 8.6, 10), (24, -13.4, 12.4, 14.6), (30, -14.6, 14, 16.6), (36, -14.4, 14.8, 16.8), (42, -12.6, 14.4, 15.2), (48, -9.4, 11.6, 12), (52, -6.6, 7.6, 8), (56, -7, 5, 7)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in SK], 2.1)] + [ball(at(-2, 35.6, 17.6 * k), V(1.9, 4.8, 3.2) * S, rot((0, 1, 0), 24 * k), n=20) for k in (1, -1)] + [ball(at(12.0, 34.2, 6.2 * k), V(3.0, 3.3, 4.2) * S, n=24) for k in (1, -1)] + [ball(at(18.4, 38.4, 0), V(4.7, 4.0, 5.0) * S, n=24), ball(at(16.4, 39.8, 4.2), V(3.0, 2.5, 2.7) * S, n=16), ball(at(16.4, 39.8, -4.2), V(3.0, 2.5, 2.7) * S, n=16)], voxel=.0078, soft=4), face, SKIN, "head", rough=.5, share=1.5)
for k in (1, -1):
    f.add(ball(at(-.8, 35.8, 18.9 * k), V(1.0, 2.8, 1.4) * S, rot((0, 1, 0), 24 * k), n=12), SKIN_ * .6, SKIN, "head", rough=.6, share=.25)
    f.add(tube([at(12.0 + 3.05 * np.cos(q * 1.0), 35.3 + .8 * np.cos(q * 1.4), 6.2 * k + 4.0 * np.sin(q)) for q in np.linspace(-1.15, 1.15, 9)], np.array([.35, .6, .75, .8, .8, .8, .75, .6, .35]) * S, n=8, m=24), V(.05, .02, .02), HAIR, "head", rough=.8, share=.4)          # lashes, closed
    f.add(clay([tube([at(14.6, 29.8, 2.6 * k), at(14.8, 28.4, 6.4 * k), at(11.6, 29.6, 11.6 * k)], np.array([1.3, 2.0, 1.1]) * S, n=12, m=18)], voxel=.006, soft=1, shape=lambda P, N: P + N * (.003 * np.sin(P[:, 2] * 260))[:, None]), BEARD, HAIR, "head", rough=.85, share=.4)
def strands(P, N): return P + N * (.0042 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 20 + 3 * noise(P * V(1, .3, 1), 5, 2)))[:, None]
BE = [(33.4, -14.8, -5, 17.0), (37.4, -15.6, 4, 17.6), (41.4, -15.0, 15.6, 17.2), (45.4, -13.4, 17.8, 16.2), (50, -11, 17.2, 13.8), (54.4, -7, 14.0, 10), (57.6, -2, 9.0, 4.6)]
f.add(clay([tower([(Y(y), b * S, fr * S, w * S) for y, b, fr, w in BE], 2.1), tube([at(15.6, 42.4, 0), at(16.4, 43.4, 5), at(13.4, 45.0, 10.6)], np.array([2.6, 2.7, 1.2]) * S, n=14, m=16), tube([at(15.6, 42.4, 0), at(16.4, 43.4, -5), at(13.4, 45.0, -10.6)], np.array([2.6, 2.7, 1.2]) * S, n=14, m=16)], voxel=.0075, soft=2, shape=strands), lambda P, N: BEARD * (1 + .22 * np.sin(np.arctan2(P[:, 2], P[:, 0]) * 20 + 3 * noise(P * V(1, .3, 1), 5, 2)))[:, None], HAIR, "head", rough=.85, share=2.4)
f.add(ball(at(16.6, 47.8, 0), V(2.7, 3.2, 3.2) * S, n=20), V(.10, .012, .02), SKIN, "head", rough=.5, share=.4); f.add(tube([at(17.7 + .5 * np.cos(a), 47.8 - 3.2 * np.cos(a), 3.2 * np.sin(a)) for a in np.arange(12) * 2 * np.pi / 12], [.8 * S] * 12, n=10, m=36, closed=True), SKIN_ * V(1.02, .80, .78), SKIN, "head", rough=.5, share=.9)

# ---- a cap that knows the way
M = rot((0, 0, 1), -4); c = at(-1, 24.4, 0)
f.add(clay([turned(c, [(y * S, r * S) for y, r in ((-2, 17.6), (0, 18.6), (4.6, 20.4), (7.0, 23.2), (10.6, 24.0), (13.6, 22.0), (16.8, 16.6), (18.6, 9), (19.0, 2))], M, 64, squash=(.93, 1.0))], voxel=.0095, soft=4, shape=lambda P, N: P + N * (.004 * noise(P, 8, 6))[:, None]), cloth_of(WHITE, .04), CLOTH, "head", rough=.8, share=1.0)
f.add(turned(c, [(-2.8 * S, 17.6 * S), (-2.2 * S, 19.8 * S), (4.6 * S, 21.4 * S), (5.4 * S, 19.6 * S)], M, 64, squash=(.94, 1.0)), cloth_of(NAVY * 1.1), CLOTH, "head", rough=.75, share=.7)
f.add(tube([c + M @ (V(20.7 * .94 * np.cos(a), .2, 20.7 * np.sin(a)) * S) for a in np.linspace(-1.35, 1.35, 24)], [.62 * S] * 24, n=8, m=50), GOLD_, METAL, "head", rough=.3, metal=.7, share=.4)
peak = []
for i in range(30):                                  # the peak, down over the eyes: light has not disturbed him for years
    a = np.radians(-68 + 136 * i / 29); k = np.cos(a * 1.25) ** .7 if abs(a) < 1.25 else 0; p0 = V(18.4 * .94 * np.cos(a), -1.4, 18.8 * np.sin(a)); p1 = V((18.4 + 13.4 * k) * .94 * np.cos(a), -1.4 - 5.2 * k, (18.8 + 3.6 * k) * np.sin(a)); peak.append([c + M @ (q * S) for q in (p0 + V(0, .8, 0), p0 * .5 + p1 * .5 + V(0, 1.5, 0), p1 + V(0, .6, 0), p1 + V(.4, 0, 0), p1 - V(0, .6, 0), p0 * .5 + p1 * .5 + V(0, .1, 0), p0 - V(0, .8, 0))])
f.add(grid(peak), BLACK, LEATHER, "head", rough=.12, share=.8)
star = [(np.pi / 6 * i, 4.6 if i % 2 == 0 else 2.2) for i in range(12)]; o = c + M @ (V(22.0, 7.4, 0) * S); Q = M @ rot((0, 0, 1), 14); g_ = lambda x, k: [o + Q @ (V(x, r * k * np.cos(a), r * k * np.sin(a)) * S) for a, r in star]; f.add(grid([g_(-1.4, 1), g_(.2, 1), g_(1.0, .55), g_(1.3, .1)]), GOLD_, METAL, "head", rough=.25, metal=.8, share=.6, fixed=True)

o2 = c + M @ (V(0, 19.0, 0) * S)                     # seen from the match camera he is mostly cap: a navy crown with the star tells him from the cooks
f.add(turned(c, [(17.2 * S, 15.6 * S), (18.2 * S, 13.6 * S), (19.4 * S, 8 * S), (19.8 * S, .5 * S)], M, 56, squash=(.93, 1.0)), cloth_of(NAVY * 1.25, .04), CLOTH, "head", rough=.8, share=.6)
f.add(tube([c + M @ (V(15.4 * .93 * np.cos(t), 17.5, 15.4 * np.sin(t)) * S) for t in np.arange(28) * 2 * np.pi / 28], [.7 * S] * 28, n=8, m=56, closed=True), GOLD_, METAL, "head", rough=.3, metal=.7, share=.4)
g2 = lambda y, k: [o2 + M @ (V(r * 1.9 * k * np.cos(a), y, r * 1.9 * k * np.sin(a)) * S) for a, r in star[::-1]]; f.add(grid([g2(-.6, 1), g2(1.2, 1), g2(1.9, .55), g2(2.2, .1)]), GOLD_, METAL, "head", rough=.25, metal=.8, share=.6, fixed=True)

# ---- sleeves with two gold rings, hands that have not let go of the cup
for q, z in (("r", 1), ("l", -1)):
    a_, e, w = (J[n + "_" + q] for n in ("arm", "fore", "hand")); d = (w - e) / np.linalg.norm(w - e); u = V(1, 0, 0); u -= d * (u @ d); u /= np.linalg.norm(u); c_ = np.cross(d, u); c_ = c_ if c_[2] * z < 0 else -c_; h = w + d * 4.4 * S; R_ = lambda r: np.array(r) * S
    def arm(P, a_=a_, e=e, w=w, q=q): t1 = smooth(-.16, .16, (P - e) @ ((w - a_) / np.linalg.norm(w - a_)) / .22); return {"arm_" + q: 1 - t1, "fore_" + q: t1}
    f.add(clay([tube([a_ + V(0, .02, -.06 * z), a_, (a_ + e) / 2 + V(0, .006, .008 * z), e, (e + w) / 2, w], R_([7.0, 8.0, 7.6, 7.2, 6.4, 5.8]), n=28, m=44)], voxel=.0088, soft=3, shape=lambda P, N, e=e: P + N * (.0065 * np.sin((P - e) @ V(.2, 1, .3 * z) * 120) * np.exp(-(np.linalg.norm(P - e, axis=1) / .085) ** 2))[:, None]), cloth_of(NAVY), CLOTH, arm, rough=.8, share=1.1, shade=.6, moves=True)
    s1 = np.cross(d, V(1, 0, 0)); s1 /= np.linalg.norm(s1); s2 = np.cross(d, s1)
    for off, r, col, rr in ((-.6, 6.0, NAVY * 1.2, 1.1), (-3.8, 6.1, GOLD_, .75), (-6.6, 6.4, GOLD_, .75)): f.add(tube([w + d * off * S + (np.cos(t) * s1 + np.sin(t) * s2) * r * S for t in np.arange(18) * 2 * np.pi / 18], [rr * S] * 18, n=8, m=40, closed=True), col, METAL if col is GOLD_ else CLOTH, "fore_" + q, rough=.3 if col is GOLD_ else .8, metal=.7 if col is GOLD_ else 0, share=.35, moves=True)
    fist = [tube([w - d * 2 * S, w + d * 2 * S], R_([3.9, 4.3]), n=18, m=8), ball(h, R_((5.0, 5.0, 3.6)), np.stack([u, d, c_], 1))]
    for o_, l_ in ((-1.5, .88), (-.5, 1.0), (.5, 1.0), (1.5, .90)): fist.append(tube([h + (d * 1.0 + u * 2.55 * o_) * S, h + (d * 6.2 * l_ + u * 2.65 * o_ - c_ * .3) * S, h + (d * 9.2 * l_ + u * 2.55 * o_ + c_ * 2.4) * S, h + (d * 8.0 * l_ + u * 2.45 * o_ + c_ * 5.6) * S], R_([1.55, 1.7, 1.55, 1.25]), n=12, m=20))
    fist.append(tube([h + (u * 3.4 - d * 2.2 + c_ * 1.2) * S, h + (u * 6.2 + d * 1.0 + c_ * 3.4) * S, h + (u * 4.8 + d * 4.6 + c_ * 5.4) * S], R_([2.0, 1.9, 1.5]), n=12, m=16)); f.add(clay(fist, voxel=.0058, soft=2), lambda P, N: SKIN_ * 1.04 * (1 + .07 * noise(P, 22, 1)[:, None]), SKIN, "hand_" + q, rough=.55, share=1.1, shade=.6, moves=True)

# ---- linen trousers, rolled up; bare feet that find the wheel by themselves
for q, z in (("r", 1), ("l", -1)):
    X = lambda x, y, dz=0.0: at(x, y, 11 * z + dz * z)
    leg = lambda P, q=q: {"leg_" + q: 1 - smooth(Y(99), Y(102.5), P[:, 1]), "shin_" + q: smooth(Y(99), Y(102.5), P[:, 1])}
    f.add(clay([tube([X(-1, 88), X(-1, 97), X(-1, 105)], np.array([9.8, 9.0, 8.2]) * S, n=26, m=16)], voxel=.0088, soft=2, shape=lambda P, N: P + N * (.003 * np.sin(P[:, 1] * 52 + P[:, 2] * 14))[:, None]), cloth_of(LINEN * .95), CLOTH, leg, rough=.85, share=.6, shade=.7)
    f.add(tube([X(-1 + 8.0 * np.cos(t), 105.0, 8.0 * np.sin(t)) for t in np.arange(16) * 2 * np.pi / 16], [1.5 * S] * 16, n=10, m=36, closed=True), cloth_of(LINEN), CLOTH, "shin_" + q, rough=.85, share=.4, shade=.6)
    def foot(P, q=q): t = smooth(Y(106.6), Y(110), P[:, 1]); return {"shin_" + q: 1 - t, "foot_" + q: t}
    toes = [ball(X(14.2 - .3 * i * i, 113.0 + .15 * i, -5.8 + 3.2 * i), V(3.4 - .28 * i, 2.8 - .2 * i, 2.2 - .14 * i + (.5 if i == 0 else 0)) * S, n=14) for i in range(5)]
    f.add(clay([tube([X(-1, 101), X(-1, 107), X(0, 110.6)], np.array([5.0, 4.7, 5.4]) * S, n=20, m=12), ball(X(5.0, 111.0), V(11.0, 5.2, 8.6) * S, n=28), ball(X(-4.4, 111.6), V(6.4, 4.6, 7.0) * S, n=20)] + toes, voxel=.0072, soft=2, shape=lambda P, N: np.stack([P[:, 0], np.maximum(P[:, 1], .003), P[:, 2]], 1)), lambda P, N: SKIN_ * (1 + .06 * noise(P, 16, 1)[:, None]), SKIN, foot, rough=.55, share=1.0, shade=.7)
    for i in range(5): f.add(ball(X(16.6 - .3 * i * i - .28 * i, 111.6 + .35 * i, -5.8 + 3.2 * i), V(1.1, .7, 1.0 - .08 * i) * S, rot((0, 0, 1), -30), n=10), V(.72, .50, .42), SKIN, "foot_" + q, rough=.3, share=.15)

if not BARE:
    f.add(ball(J["hair"] + V(.050, -.012, -.012), .062 * V(1, 1, 1), n=30), V(.70, .90, .96), GLASS, "hair", rough=.05, share=.6, moves=True)          # it swells and shrinks as he breathes (rig.gd)
    p = J["prop"]; iron = lambda P, N: IRON * (1 + .22 * noise(P, 16, 5)[:, None]); o = p + V(0, .60, 0); arc = [o + V(.27 * np.sin(a), .22 * (1 - np.cos(a)) - .235, 0) for a in np.linspace(-1.75, 1.75, 11)]          # the anchor, held upside down like a club
    arc = [V(a[0], 2 * (o[1] - .05) - a[1] - .10, a[2]) for a in arc]
    f.add(clay([tube([p + V(0, -.16, 0), p, p + V(0, .66, 0)], [.024, .024, .034], n=16, m=20), tube(arc, np.interp(np.arange(11), [0, 5, 10], [.022, .040, .022]), n=16, m=40), tube([p + V(-.13, -.10, 0), p + V(.13, -.10, 0)], [.019, .019], n=12, m=8)] + [grid([[arc[i] + V(dz, dy, x) * k for x, dy, dz in ((.018, 0, -.055), (.018, 0, .055), (-.018, 0, .055), (-.018, 0, -.055))] + [] for k, dy_ in ((1, 0),) for _ in (0,)] + [[arc[i] + V(0, -.125, x) for x in (.006, .006, -.006, -.006)]]) for i, s_ in ((0, -1), (10, 1))], voxel=.0072, soft=2), iron, METAL, "prop", rough=.45, metal=.5, share=1.3, moves=True)
    f.add(tube([p + V(0, -.205 + .045 * np.cos(t), .045 * np.sin(t)) for t in np.arange(14) * 2 * np.pi / 14], [.013] * 14, n=10, m=32, closed=True), iron, METAL, "prop", rough=.45, metal=.5, share=.4, moves=True)
    m = J["prop_l"] + V(.062, .012, 0)               # the cup: full, warm, for show
    f.add(turned(m, [(-.075, .030), (-.080, .050), (-.066, .058), (.0, .062), (.070, .066), (.078, .064), (.074, .058), (.050, .056), (.049, .010)], None, 40), WHITE, STONE, "prop_l", rough=.15, share=.8, moves=True); f.add(turned(m, [(.046, .010), (.052, .055), (.053, .030)], None, 24), V(.13, .05, .02), LEATHER, "prop_l", rough=.1, share=.3, moves=True)
    f.add(tube([m + V(-.056, .040, 0), m + V(-.100, .038, 0), m + V(-.112, -.004, 0), m + V(-.092, -.046, 0), m + V(-.052, -.046, 0)], [.012] * 5, n=10, m=24), WHITE, STONE, "prop_l", rough=.15, share=.4, moves=True)
print("built casimiro", f.build(os.path.join(ARGS[0], "casimiro.bin")), flush=True)
