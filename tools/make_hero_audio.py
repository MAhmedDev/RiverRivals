"""The voices of the heroes who came after the first fifteen: synthesised here, no samples.
uv run --with numpy --with scipy --with soundfile python tools/make_hero_audio.py [name ...]
Names as view/sfx.gd wants them: atk_<hero>_1 to 3, hit_<hero>_1 to 3, <hero>_<q|w|e|r> when it is cast and <hero>_<q|w|e|r>_hit when it lands."""
import os, sys
import numpy as np
import soundfile as sf
import sound_lib as S
from sound_lib import SR, u, t, mix, lp, hp, bp, unit, noise, thump, iron, sweep

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio")

# ---------------------------------------------------------------- Signal: relays, lamps, two water tanks, and one very official whistle
def relay(k=1.0): return mix((0, noise(.03, 1800, 9000, .003) * .8), (.004, iron(u(1500, 1900) * k, .07, .0002, .02, 10) * .5), (.022, noise(.02, 900, 5000, .004) * .4))
def lamp(f, d=.12):
    """The hum with which a lamp comes on: square at the edges, soft in the middle"""
    x = t(d); return lp(np.tanh(2.2 * np.sin(2 * np.pi * f * x + .15 * np.sin(2 * np.pi * 50 * x))), 3600) * np.minimum(1, x / .004) * np.minimum(1, (d - x) / .03) * .5
def pea(d, f=2780, rate=34, push=1.0):
    """A whistle with a pea in it: two tones that rub against each other, and the pea going round"""
    x = t(d); e = np.minimum(1, x / .012) * np.minimum(1, (d - x) / .035); flap = .5 + .5 * np.sin(2 * np.pi * rate * x + 1.1 * np.sin(2 * np.pi * 5.3 * x)); p = 2 * np.pi * np.cumsum(f * (1 + .028 * flap - .05 * np.exp(-x / .018))) / SR
    return (np.sin(p) * (.55 + .45 * flap) + .42 * np.sin(p * 1.083) * flap + .16 * np.sin(2 * p) + noise(d, 2200, 7500)[:len(x)] * .22 * push) * e
def tank(f=150, d=.5): return mix((0, iron(f, d, .0012, .010, 18) * .8), (0, thump(78, .2, .05) * .8))
def skid(d=.4): x = t(d); return (np.sign(np.sin(2 * np.pi * np.cumsum(u(880, 960) * (1 - .22 * x / d) * (1 + .02 * np.sin(2 * np.pi * 31 * x))) / SR)) * .10 + noise(d, 900, 3600)[:len(x)] * .5) * np.minimum(1, x / .02) * (1 - x / d) ** 1.4

def shot(k): return lambda: mix((0, relay(k)), (.016, lamp(620 * k, .10) * .8), (.02, sweep(1500 * k, 700 * k, .10, .04) * .28))
def struck(k): return lambda: mix((0, noise(.05, 700, 6000, .010) * .7), (0, thump(130 * k, .13, .03)), (.006, iron(900 * k, .16, .0003, .02, 9) * .35), (.012, lamp(410 * k, .06) * .3))
def whistle(): return mix((0, pea(.13)), (.165, pea(.36, 2830)))
def crossing(): return mix((0, tank(170, .35) * .8), (.05, relay()), (.14, lamp(440)), (.20, relay(1.1) * .7), (.30, lamp(554)), (.36, relay(1.2) * .7), (.46, lamp(740, .20)))
def pulled_over(): return mix((0, thump(92, .3, .07) * 1.1), (0, noise(.10, 300, 2600, .02) * .7), (.03, skid(.42) * .6), (.02, tank(230, .3) * .35))
def all_red(): x = t(.62); return mix((0, relay(.8)), (.03, lp(np.tanh(3 * np.sin(2 * np.pi * np.cumsum(100 + 120 * (x / .62) ** 2) / SR)), 1500) * (x / .62) ** 1.4 * .7), (.02, lamp(554, .14) * .6), (.30, lamp(554, .14) * .8))
def stop(): return mix((0, thump(52, .6, .16) * 1.5), (0, iron(110, .9, .0016, .007, 22) * .7), (.004, relay(.7)), (.02, pea(.74, 2690, 38) * .42), (.05, skid(.62) * .50), (.13, skid(.50) * .32), (.02, lamp(220, .60) * .55), (.02, lamp(277, .60) * .40))

# ---------------------------------------------------------------- Ngubu: a belly, a wooden pole, three tyres and a great deal of water
def belly(f=70, d=.4): return mix((0, thump(f, d, .10) * 1.2), (0, sweep(f * 2.1, f * 1.2, d * .7, .07) * .4), (0, noise(.06, 120, 900, .02) * .4))
def wood(f=310, d=.16): return mix((0, iron(f, d, .0009, .03, 7) * .7), (0, noise(.02, 900, 4200, .005) * .5))
def rubber(f=120, d=.34): x = t(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + .9 * np.exp(-x / .035) + .10 * np.sin(2 * np.pi * 13 * x))) / SR) * np.exp(-x / .10) * np.minimum(1, x / .002)
def voice(d, f0, f1, mouth):
    """A very large throat: a rough low tone through a mouth that opens and shuts (0 to 1 along the way)"""
    x = t(d); f = np.interp(x / d, np.linspace(0, 1, len(f0)), f0) if f1 is None else np.linspace(f0, f1, len(x)); p = np.cumsum(f * (1 + .035 * np.sin(2 * np.pi * 27 * x) + .01 * lp(S.rng.standard_normal(len(x)), 40) * 20)) / SR; y = 2 * (p % 1) - 1 + .4 * np.sin(np.pi * p * 2 * .5); m = np.interp(x / d, np.linspace(0, 1, len(mouth)), mouth)
    return unit(bp(y, 130, 420) * (.5 + .5 * m) + bp(y, 500, 1100) * m * .8 + bp(y, 1500, 2600) * m * .18) * np.minimum(1, x / .05) * np.minimum(1, (d - x) / .04)
def bubble(f=320, d=.09): x = t(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + 1.1 * (x / d) ** 2)) / SR) * np.sin(np.pi * x / d) ** .7
def splash(d=.7, k=.18): return mix((0, noise(d, 500, 7500, k) * .8), (0, noise(d, 120, 900, k * .8) * .7), *[(u(.05, d * .6), bubble(u(380, 900), u(.03, .07)) * u(.10, .28)) for _ in range(9)])
def poke(k): return lambda: mix((0, noise(.12, 500, 2600, .035) * .45), (.02, sweep(420 * k, 210 * k, .10, .04) * .25), (.05, wood(330 * k) * .5))
def bonk(k): return lambda: mix((0, wood(260 * k, .2) * .9), (.002, thump(105 * k, .2, .05)), (.01, rubber(150 * k, .16) * .3))
def yawn(): return mix((0, voice(.40, 92, 148, [.1, .7, 1, 1]) * .8), (.385, thump(84, .22, .05) * 1.3), (.385, wood(190, .14) * .8), (.39, noise(.05, 300, 2600, .012) * .6))
def swallow(): return mix((0, voice(.16, 120, 90, [.6, 1, .2]) * .4), (.10, sweep(300, 88, .16, .09) * .9), (.12, bubble(210, .13) * .5), (.24, thump(66, .26, .07)), (.27, bubble(150, .10) * .35))
def spit(): return mix((0, noise(.07, 700, 4200, .018) * .7), (0, sweep(130, 420, .11, .06) * .8), (.03, bubble(520, .08) * .5), (.05, splash(.32, .07) * .35))
def charge(): return mix((0, voice(.24, 105, 80, [.8, .5, .2]) * .5), (0, noise(.36, 200, 1500, .16) * .4), (.05, belly(62, .3) * .5))
def bounce(): return mix((0, belly(78, .34)), (.004, rubber(118, .36) * .9), (.11, rubber(150, .22) * .35))
def flood(): d = 1.05; x = t(d); w = (x / d) ** 1.6; return mix((0, noise(d, 90, 700)[:len(x)] * w * .8), (0, noise(d, 500, 5200)[:len(x)] * w ** 2 * .6), (.02, voice(.6, 74, 110, [.3, .9, 1, .6]) * .55), (.45, thump(48, .5, .16) * 1.1))
def crash(): return mix((0, thump(50, .6, .15) * 1.4), (0, splash(1.0, .26)), (.05, noise(.8, 60, 380, .22) * .6))

# ---------------------------------------------------------------- Pelejo: cardboard, string, leaves, three claws, and all the time in the world
def card(f=170, d=.16): return mix((0, noise(d, 260, 2100, d * .28) * .9), (0, thump(f, d, .035) * .8), (.006, noise(.03, 1800, 5200, .008) * .35))
def leaves(d=.5, k=.2, n=16): return mix((0, noise(d, 2600, 9000, k) * .16), *[(u(0, d * .8), noise(u(.02, .06), u(1800, 3200), u(5200, 9500), .014) * u(.25, .7)) for _ in range(n)])
def twine(d=.22, f=240): x = t(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + .5 * x / d + .05 * np.sin(2 * np.pi * 31 * x))) / SR) * np.sin(np.pi * x / d) ** 1.4 * (.6 + .4 * np.sign(np.sin(2 * np.pi * 44 * x)))
def tick(f=1500): return mix((0, iron(f, .05, .0006, .008, 5) * .8), (0, noise(.006, 2500, 8000, .002) * .5))
def lob(k): return lambda: mix((0, noise(.18, 350, 1900, .07) * .45), (.0, twine(.12, 210 * k) * .16), (.03, sweep(260 * k, 380 * k, .10, .05) * .12))
def parcel(k): return lambda: mix((0, card(165 * k, .17)), (.004, thump(92 * k, .18, .05) * .8), (.035, tick(1250 * k) * .22))
def reach(): d = .46; x = t(d); return mix((0, noise(d, 300, 2400)[:len(x)] * np.sin(np.pi * x / d) ** 2 * .5), (0, twine(d, 130) * .38), (.05, sweep(110, 250, .34, .2) * .35))
def signed(): return mix((0, card(210, .10) * .7), (0, noise(.05, 900, 5200, .012) * .8), (.03, twine(.20, 330)[::-1] * .35), (.05, sweep(420, 130, .22, .1) * .5), (.24, noise(.10, 2600, 7000, .04) * .4))
def moss(): return mix((0, leaves(.55, .22, 20)), (.04, voice(.42, 96, 78, [.2, .5, .15]) * .30), (.10, thump(70, .22, .06) * .5))
def fragile(): return mix((0, card(150, .14) * .9), *[(.30 + q, tick(f) * g) for q, f, g in ((0, 1300, .5), (.20, 1300, .55), (.37, 1360, .6), (.51, 1420, .7), (.62, 1500, .8), (.71, 1580, .9), (.78, 1680, 1.0))])
def opened(): return mix((0, card(120, .26) * 1.3), (0, thump(74, .3, .08)), (.01, sweep(620, 190, .13, .05) * .5), *[(u(.03, .30), noise(u(.02, .05), 900, 5200, .014) * u(.2, .5)) for _ in range(9)])
def climb(): return mix((.0, twine(.5, 95) * .30), (.10, voice(.40, 84, 118, [.1, .6, .3]) * .34), (.42, leaves(.62, .25, 26) * 1.2), (.50, sweep(150, 520, .30, .16) * .32))
def landed(): return mix((0, thump(46, .55, .15) * 1.5), (0, belly(60, .4) * .8), (.01, card(100, .3) * .7), (.05, leaves(.8, .3, 30)), (.10, tick(1100) * .3))

# ---------------------------------------------------------------- Señor Bufeo: silk, three steps on a wet floor, a click that is not from the shoes
def silk(d=.16, k=1.0): x = t(d); return noise(d, 1400 * k, 5200 * k)[:len(x)] * np.sin(np.pi * x / d) ** 2 * .5
def click(n=5, f=2600, gap=.030): return mix((0, np.zeros(8)), *[(i * gap * (1 - .06 * i), noise(.010, f * .8, f * 2.6, .0025) * (.9 - .1 * i)) for i in range(n)])
def pluck(f, d=.5): x = t(d); return (np.sin(2 * np.pi * f * x) + .45 * np.sin(4 * np.pi * f * x) * np.exp(-x / .10) + .2 * np.sin(6 * np.pi * f * x) * np.exp(-x / .05)) * np.exp(-x / (.38 * d)) * np.minimum(1, x / .003) * .5
def petal(k): return lambda: mix((0, silk(.15, k) * .9), (.03, sweep(900 * k, 1500 * k, .09, .04) * .16))
def drip(k): return lambda: mix((0, splash(.22, .05) * .55), (0, thump(120 * k, .12, .03) * .7), (.012, bubble(560 * k, .07) * .55))
def rose(): return mix((0, silk(.24, .9)), (.02, pluck(587, .34) * .5), (.09, pluck(880, .40) * .42))
def thorn(): return mix((0, noise(.05, 1500, 6500, .010) * .7), (0, thump(140, .12, .03) * .7), (.02, bubble(700, .06) * .4))
def hat(): return mix((0, silk(.20, .8) * .8), (.10, bubble(260, .12) * .7), (.20, bubble(340, .10) * .6), (.28, bubble(470, .08) * .6), (.05, click(4) * .22))
def fountain(): return mix((0, sweep(180, 760, .20, .12) * .5), (0, splash(.8, .20)), (.0, thump(80, .24, .06)), (.03, noise(.45, 1800, 8000, .16) * .35))
def invite(): return mix((0, pluck(440, .5) * .7), (.13, pluck(554, .5) * .7), (.26, pluck(659, .7) * .75), (.02, silk(.3, .7) * .5))
def charmed(): return mix((0, pluck(880, .5) * .6), (.07, pluck(1108, .5) * .5), (.14, pluck(1318, .6) * .5), (.02, click(6, 2900, .034) * .3))
def five(): d = .62; x = t(d); w = (x / d) ** 1.5; return mix((0, noise(d, 90, 700)[:len(x)] * w * .8), (0, noise(d, 500, 5200)[:len(x)] * w ** 2 * .55), (0, click(9, 2400, .040) * .35), (.05, pluck(220, .5) * .4))
def collected(): return mix((0, thump(48, .6, .15) * 1.4), (0, splash(1.1, .28)), (.05, noise(.8, 60, 380, .22) * .6), (.45, bubble(180, .16) * .6), (.62, bubble(240, .12) * .45), (.86, click(6, 2700, .036) * .28))

# ---------------------------------------------------------------- Monsieur Kapi: newsprint, rubber soles, hooves after all
def paper(d=.18, k=1.0, n=7, seed=3): g = np.random.default_rng(seed); return mix((0, noise(d, 1800 * k, 7500 * k, d * .5) * .35), *[(float(g.uniform(0, d * .8)), noise(.016, 2200 * k, 9000, .004) * float(g.uniform(.4, .9))) for _ in range(n)])
def swat(k): return lambda: mix((0, sweep(300 * k, 900 * k, .10, .05) * .12), (0, noise(.12, 500 * k, 2600 * k, .05) * .5), (.02, paper(.08, k, 3) * .4))
def smack(k): return lambda: mix((0, noise(.05, 700 * k, 5200, .009)), (0, thump(170 * k, .09, .02) * .7), (.01, paper(.10, k, 4, 5) * .5))
def hooves(): return mix((0, noise(.14, 250, 1500, .06) * .5), (.05, thump(210, .05, .012) * .5), (.11, thump(180, .05, .012) * .6), (.20, sweep(200, 700, .09, .05) * .3))
def kicked(): return mix((0, thump(62, .34, .08) * 1.4), (0, thump(240, .06, .012) * .9), (0, noise(.09, 500, 3600, .016) * .8), (.05, paper(.14, .8, 5, 9) * .3))
def lick(): return mix((0, sweep(240, 980, .20, .12) * .45), (0, noise(.22, 700, 3200, .10) * .4), (.03, bubble(380, .10) * .5), (.12, bubble(620, .08) * .4))
def stuck(): return mix((0, splash(.14, .03) * .7), (0, thump(130, .12, .03) * .8), (.03, bubble(300, .10) * .7), (.12, sweep(900, 260, .22, .12) * .35))
def unfold(): return mix((0, paper(.34, .9, 16, 7)), (.10, noise(.05, 900, 5200, .012) * .7), (.24, noise(.05, 1100, 6000, .010) * .8))
def rumour(): return mix((0, paper(.12, 1.1, 4, 2) * .7))
def coat_off(): d = .40; x = t(d); return mix((0, noise(d, 220, 2400)[:len(x)] * np.sin(np.pi * x / d) ** 2 * .9), (.02, click(4, 1500, .05) * .6), (.10, sweep(260, 90, .3, .16) * .3))
def dizzy(): d = .9; x = t(d); w = np.sin(2 * np.pi * (330 + 60 * np.sin(2 * np.pi * 5.5 * x)) * x) * np.exp(-x / .34) * .32; return mix((0, thump(70, .4, .10) * 1.2), (0, noise(.3, 300, 2600, .08) * .7), (.02, w), (.09, w * .6), (.10, pluck(392, .6) * .35), (.22, pluck(370, .6) * .3))

# ---------------------------------------------------------------- Lorita: a rough high throat, a palm fan, wings
def squawk(d=.2, f0=950, f1=700, rough=74, seed=1):
    """A parrot: two voices that quarrel, buzzing, through a hard beak."""
    x = t(d); bend = np.interp(x / d, [0, .18, .6, 1], [f0 * .72, f0 * 1.12, f0, f1]); p = np.cumsum(bend * (1 + .03 * np.sin(2 * np.pi * rough * x))) / SR; y = (2 * (p % 1) - 1) + .7 * (2 * ((p * 1.27) % 1) - 1); y = y * (.55 + .45 * np.sign(np.sin(2 * np.pi * rough * x + seed)))
    return unit(bp(y, 900, 2100) * .9 + bp(y, 2400, 4600) * .8 + noise(d, 1800, 5200)[:len(x)] * .22) * np.minimum(1, x / .008) * np.minimum(1, (d - x) / .03)
def fanned(k): return lambda: mix((0, noise(.11, 350 * k, 1900 * k, .05) * .6), (.03, squawk(.10, 1050 * k, 800 * k, 82, k) * .42))
def heard(k): return lambda: mix((0, noise(.04, 700 * k, 5000, .008) * .7), (0, thump(180 * k, .09, .02) * .7), (.01, squawk(.07, 820 * k, 560 * k, 90, k) * .3))
def flutter(d=.36, n=5): return mix(*[(i * d / n, noise(.07, 260, 2100, .03) * (.55 + .1 * (i % 2))) for i in range(n)])
def insulted(): return mix((0, squawk(.13, 880, 1100, 70) * .6), (.14, squawk(.30, 1180, 760, 64) * .95), (.14, noise(.20, 500, 3200, .07) * .3))
def ruffled(): return mix((0, thump(150, .10, .025) * .8), (0, noise(.08, 500, 4200, .018) * .7), (.03, squawk(.09, 700, 480, 88) * .3))
def pardon(): return mix((0, squawk(.10, 640, 900, 60) * .5), (.13, squawk(.15, 760, 1240, 60) * .6), (0, flutter(.2, 3) * .3))
def said_back(): return mix((0, squawk(.10, 1150, 1000, 72) * .8), (.12, squawk(.10, 1000, 880, 72) * .8), (.24, squawk(.20, 1250, 700, 66) * .9), (.24, thump(140, .14, .035) * .7))
def up_she_goes(): return mix((0, flutter()), (.05, squawk(.12, 980, 1200, 80) * .28))
def whole_market(): r = np.random.default_rng(11); return mix((0, noise(.5, 200, 1500, .3) * .3), *[(.02 + .085 * i, squawk(float(r.uniform(.12, .26)), float(r.uniform(620, 1350)), float(r.uniform(480, 1000)), float(r.uniform(58, 92)), i) * float(r.uniform(.5, .85))) for i in range(10)])
def all_heard(): return mix((0, thump(64, .4, .10) * 1.2), (0, noise(.24, 300, 3200, .06) * .7), *[(.03 + .09 * i, squawk(.16, 1100 - 130 * i, 700 - 70 * i, 70, i) * (.5 - .1 * i)) for i in range(4)])

# ---------------------------------------------------------------- Don Eusebio: sheet iron, rivets, hinges, a door bell
def sheet(f=92, d=.5, k=.09): return mix((0, iron(f, d, .0016, k, 16) * .8), (0, iron(f * 2.7, d * .6, .0010, k * .6, 12) * .35), (0, thump(74, .16, .04) * .7))
def clank(k): return lambda: mix((0, noise(.10, 400 * k, 2200 * k, .045) * .45), (.03, iron(520 * k, .22, .0006, .05, 11) * .45))
def clout(k): return lambda: mix((0, noise(.04, 800 * k, 5200, .008) * .7), (0, thump(118 * k, .16, .035)), (.004, iron(410 * k, .30, .0007, .07, 12) * .6))
def hinge(d=.30, f=420): x = t(d); return bp(2 * ((np.cumsum(f * (1 + .35 * x / d + .06 * np.sin(2 * np.pi * 9 * x))) / SR) % 1) - 1, 700, 3200) * np.sin(np.pi * x / d) ** .6 * .4
def long_swing(): return mix((0, noise(.30, 260, 1500, .16) * .6), (.10, iron(300, .4, .0009, .10, 10) * .3))
def long_end(): return mix((0, thump(84, .26, .06) * 1.2), (0, noise(.06, 600, 4200, .012) * .8), (.004, sheet(150, .5, .10) * .6))
def set_down(): return mix((0, hinge(.16) * .5), (.12, thump(58, .4, .09) * 1.3), (.12, sheet(84, .6, .13)), (.30, iron(1250, .5, .0003, .16, 5) * .25))
def knock(): return mix((0, wood(230, .14)), (0, thump(120, .10, .025) * .8), (.004, sheet(170, .3, .06) * .35))
def rumble(): return mix((0, noise(.34, 90, 700, .18) * .6), (0, sheet(70, .4, .12) * .45), (.08, sheet(88, .3, .08) * .4))
def roof_first(): return mix((0, thump(60, .34, .08) * 1.3), (0, sheet(120, .5, .10) * .7), (.05, noise(.2, 900, 5200, .05) * .4), (.09, wood(190, .12) * .5))
def moving_in(): return mix(*[(.045 * i, sheet(96 + 17 * i, .28, .05) * (.35 + .05 * i)) for i in range(8)], (.34, hinge(.2, 380) * .4))
def housewarming(): return mix((0, thump(50, .6, .14) * 1.4), (0, sheet(66, .9, .20) * .8), (.10, iron(1320, .8, .0003, .24, 5) * .30), (.28, iron(1050, .8, .0003, .26, 5) * .30))

# ---------------------------------------------------------------- Captain Casimiro: chain, rope, a snore, and the horn of the night boat
def snore(d=.62, f=74): x = t(d); s_ = 2 * ((np.cumsum(f * (1 + .10 * np.sin(2 * np.pi * 1.6 * x))) / SR) % 1) - 1; return bp(s_ * (.6 + .4 * np.sin(2 * np.pi * 23 * x)), 140, 900) * np.sin(np.pi * x / d) ** .8 * .8
def drag(k): return lambda: mix((0, noise(.16, 200 * k, 1100 * k, .07) * .6), *[(.02 + .035 * i, iron(900 * k * (1 + .13 * i), .12, .0005, .03, 8) * .3) for i in range(3)])
def bump(k): return lambda: mix((0, thump(88 * k, .22, .05) * 1.2), (0, iron(280 * k, .4, .0008, .09, 11) * .5), (0, noise(.03, 700, 4000, .007) * .5))
def let_go(): return mix((0, noise(.30, 240, 1700, .14) * .5), *[(.05 + .042 * i, iron(760 + 60 * (i % 3), .10, .0005, .025, 8) * .32) for i in range(8)])
def holds(): return mix((0, bump(.9)()), (.05, iron(620, .5, .0004, .12, 9) * .3), (.08, noise(.2, 300, 1400, .08) * .3))
def sigh(): return mix((0, snore(.5, 82)), (.40, noise(.24, 500, 2600, .10) * .25))
def creak(): x = t(.34); return mix((0, bp(2 * ((np.cumsum(190 + 90 * np.sin(np.pi * x / .34)) / SR) % 1) - 1, 500, 2400) * np.sin(np.pi * x / .34) * .4), (.05, noise(.2, 300, 1500, .09) * .5))
def rolls_over(): return mix((0, snore(.34, 66) * .8), (.10, noise(.3, 120, 700, .14) * .7), (.24, thump(52, .4, .09) * 1.2))
def shoved_out(): return mix((0, thump(66, .3, .07) * 1.3), (0, noise(.10, 300, 1900, .03) * .6))
def horn(d=1.7): x = t(d); e = np.minimum(1, x / .09) * np.minimum(1, (d - x) / .30); return sum(lp(2 * ((f * x * (1 + .002 * np.sin(2 * np.pi * 5 * x))) % 1) - 1, 900) * a_ for f, a_ in ((87.3, .5), (130.8, .4), (174.6, .28), (220.0, .16))) * e
def lapping(): return mix((0, noise(.5, 300, 1500, .2) * .5), (.05, horn(.5) * .35))

# ---------------------------------------------------------------- Zoraida: a two-stroke motor, and what it does to water
def motor(d, f0, f1, rough=.35):
    x = t(d); f = f0 + (f1 - f0) * (x / d) ** .7; p = np.cumsum(f) / SR; saw = (p % 1); pulse = np.exp(-saw * 7) * (1 + rough * np.sin(2 * np.pi * p / 2)); return bp((pulse - pulse.mean()) + .25 * np.random.default_rng(7).normal(size=len(x)) * np.exp(-saw * 9), 90, 3200) * np.minimum(1, x / .015) * np.minimum(1, (d - x) / .06)
def whirr(k): return lambda: mix((0, motor(.24, 70 * k, 118 * k) * .55), (.02, noise(.16, 300 * k, 1800 * k, .06) * .45))
def blade(k): return lambda: mix((0, noise(.035, 900 * k, 5200, .008) * .8), (0, thump(108 * k, .16, .035)), *[(.022 * i, iron(640 * k, .10, .0006, .02, 8) * .35) for i in range(3)])
def sweep(): return mix((0, motor(.42, 74, 150) * .7), (.06, noise(.30, 260, 1700, .13) * .6))
def chop(): return mix((0, blade(.9)()), (.05, blade(1.05)() * .7), (0, thump(76, .24, .05)))
def pull(): return mix((0, noise(.13, 600, 3000, .05) * .5), (.10, motor(.16, 46, 40) * .5), (.30, noise(.12, 700, 3400, .05) * .5), (.40, motor(.60, 48, 132) * .9))
def started(): return motor(.40, 96, 120) * .8
def race(): return mix((0, motor(.62, 90, 190) * .85), (.04, noise(.5, 500, 4200, .22) * .35))
def rammed(): return mix((0, thump(72, .28, .06) * 1.2), (0, motor(.18, 170, 90) * .5), (0, noise(.06, 500, 3600, .014) * .7))
def bow_wave(): return mix((0, motor(.9, 70, 210) * .7), (.24, noise(.8, 120, 1500, .34) * .8), (.30, thump(48, .5, .12) * 1.1))
def drenched(): return mix((0, noise(.55, 240, 3800, .16) * .8), (0, thump(56, .4, .09) * 1.1))

# ---------------------------------------------------------------- Shapi: dry twigs, leaves, a hollow trunk that laughs
def rustle(d=.3, k=1.0, n=9, seed=5): g = np.random.default_rng(seed); return mix((0, noise(d, 1600 * k, 6000 * k, d * .6) * .22), *[(float(g.uniform(0, d * .85)), noise(float(g.uniform(.012, .03)), 1200 * k, 7000, .007) * float(g.uniform(.3, .8))) for _ in range(n)])
def twig(k): return mix((0, noise(.012, 900 * k, 6000, .003)), (.002, thump(420 * k, .05, .010) * .6))
def hollow(f, d=.18): x = t(d); return (np.sin(2 * np.pi * f * x) + .4 * np.sin(2 * np.pi * f * 2.41 * x) * np.exp(-x / .03)) * np.exp(-x / (.30 * d)) * np.minimum(1, x / .002) * .7
def chuckle(f=210, n=4): return mix(*[(.085 * i, hollow(f * (1 - .07 * i) * (1.12 if i % 2 else 1), .12) * (.9 - .12 * i)) for i in range(n)])
def jab(k): return lambda: mix((0, rustle(.12, k, 4) * .7), (.03, noise(.08, 700 * k, 3200, .025) * .5))
def pricked(k): return lambda: mix((0, twig(k)), (0, thump(150 * k, .12, .03) * .8), (.02, rustle(.10, k, 4, 8) * .5))
def handful(): return mix((0, rustle(.26, 1.1, 14)), *[(.03 * i, twig(1.1 + .1 * i) * .4) for i in range(4)])
def turned_round(): return mix((0, pricked(.9)()), (.08, hollow(330, .14) * .6), (.18, hollow(247, .20) * .7))
def like_me(): return mix((0, rustle(.36, .9, 16, 2)), (.12, chuckle(240, 3) * .7))
def not_him(): return mix((0, rustle(.42, 1.0, 22, 9)), (0, thump(96, .16, .04) * .6), (.10, chuckle(300, 4) * .7))
def roots(): return mix((0, thump(66, .3, .07)), (0, rustle(.5, .7, 18, 4) * .8), (.10, hollow(120, .3) * .5), (.34, twig(.8) * .6))
def tripped(): return mix((0, twig(.7)), (0, thump(84, .24, .05) * 1.1), (.03, rustle(.16, .8, 6) * .5))
def lamp_out(): d = .34; x = t(d); return mix((0, noise(d, 400, 2600)[:len(x)] * np.sin(np.pi * x / d) ** 1.5 * .8), (.30, thump(44, .8, .22) * 1.1), (.36, hollow(98, .8) * .5), (.55, chuckle(180, 5) * .6))
def dark(): return mix((0, thump(50, .5, .12) * 1.2), (.02, noise(.4, 120, 900, .12) * .6), (.10, hollow(140, .3) * .5))

# ---------------------------------------------------------------- Aurelia: water out of an umbrella, thunder that is on time, a jingle from the radio
def splash(k, d=.22): return mix((0, noise(d, 500 * k, 3600 * k, d * .30) * .8), (.01, thump(210 * k, .10, .025) * .5), *[(.05 + .035 * i, drip(900 * k * (1 + .23 * i))) for i in range(3)])
def drip(f, d=.07): x = t(d); return np.sin(2 * np.pi * (f + 900 * x / d * .5) * x) * np.exp(-x / .016) * .35
def slosh(k): return lambda: mix((0, noise(.16, 300 * k, 1500 * k, .05) * .6), (.05, noise(.10, 1200 * k, 5000, .03) * .4))
def wetted(k): return lambda: mix((0, splash(k)), (0, thump(130 * k, .12, .03) * .8))
def crack(d=.7): return mix((0, noise(.05, 1800, 9000, .010) * 1.2), (.012, noise(.16, 500, 5000, .045) * .8), (.03, thump(58, d, .20) * 1.0), (.05, noise(d, 60, 420, d * .32) * .7))
def crackle(): g = np.random.default_rng(3); return mix(*[(float(g.uniform(0, .38)), noise(.014, 2400, 9000, .004) * float(g.uniform(.2, .6))) for _ in range(16)])
def shower(d=2.6, k=1.0): g = np.random.default_rng(11); x = t(d); e = np.minimum(1, x / .25) * np.minimum(1, (d - x) / .9); return mix((0, noise(d, 1500 * k, 7500, d * 9)[:len(x)] * e * .28), *[(float(g.uniform(.1, d - .4)), drip(float(g.uniform(700, 1700))) * .5) for _ in range(26)])
def gust(d=.55): x = t(d); return mix((0, noise(d, 260, 2200, d * 9)[:len(x)] * np.sin(np.pi * x / d) ** 2 * 1.1), (.02, thump(92, .16, .04) * .9), (.03, noise(.05, 700, 3800, .014) * .7))
def pip(f, d=.09): x = t(d); return np.sin(2 * np.pi * f * x) * np.minimum(1, x / .004) * np.minimum(1, (d - x) / .01) * .30
def three(): return mix((0, pip(1000)), (.17, pip(1000)), (.34, pip(1000, .26)), (.44, crack(1.2) * .9), (.50, shower(2.8, .8) * 1.1))

# ---------------------------------------------------------------- Mama Béa: open hands, a ring floor, a street full of people, a bell
def swing(k, d=.2): x = t(d); return noise(d, 260 * k, 1500 * k, d * 9)[:len(x)] * np.sin(np.pi * np.minimum(1, x / d)) ** 2 * .75
def smack(k, big=1.0): return mix((0, noise(.05, 1100 * k, 6500, .012) * 1.1 * big), (.002, noise(.10, 420 * k, 2200, .030) * .8), (0, thump(120 * k, .16, .04) * .9 * big))
def boards(k=1.0, d=.5): return mix((0, thump(62 * k, d, .12) * 1.2), (.004, noise(.16, 140, 900, .05) * .8), (.03, thump(118 * k, .14, .03) * .5), (.09, noise(.10, 300, 1400, .03) * .25))
def bell(f=1180, d=.9): x = t(d); return sum(a * np.sin(2 * np.pi * f * r * x) * np.exp(-x / (d * q)) for r, a, q in ((1, .5, .34), (2.41, .30, .16), (3.9, .16, .08), (.5, .20, .40))) * np.minimum(1, x / .002) * .5
def people(d=1.4, seed=4):
    g = np.random.default_rng(seed); x = t(d); e = np.minimum(1, x / .18) * np.minimum(1, (d - x) / (.5 * d)); out = np.zeros(len(x))
    for f, w, a in ((520, 160, 1.0), (1050, 260, .8), (2500, 500, .35)): out += noise(d, f - w, f + w, d * 9)[:len(x)] * a
    for _ in range(9): f = g.uniform(210, 520); s0 = g.uniform(0, 6); out += .05 * np.sin(2 * np.pi * f * x * (1 + .06 * np.sin(2 * np.pi * g.uniform(1, 3) * x + s0)) + s0) * (np.sin(2 * np.pi * g.uniform(.8, 2) * x + s0) > -.2)
    return out * e * .45
def rope(): x = t(.4); return np.sin(2 * np.pi * (86 + 60 * np.exp(-x / .05)) * x + 2.2 * np.sin(2 * np.pi * 17 * x) * np.exp(-x / .12)) * np.exp(-x / .11) * .8

# ---------------------------------------------------------------- Dieudonné: a cane through the air, chalk on cloth, a glove, new soles, two trumpets
def flick(k): x = t(.16); return np.sin(2 * np.pi * np.cumsum(520 * k + 900 * k * x / .16) / SR) * np.sin(np.pi * x / .16) ** 2 * .12 + noise(.16, 900 * k, 4200 * k, .05)[:len(x)] * np.sin(np.pi * x / .16) * .8
def chalk(k): return mix((0, noise(.03, 2400 * k, 8000, .006) * 1.0), (0, thump(310 * k, .08, .018) * .8), (.012, noise(.09, 3200, 7600, .03) * .35))
def slapped(): return mix((0, noise(.05, 900, 5200, .013) * 1.1), (.004, noise(.12, 300, 1500, .03) * .6), (0, thump(180, .12, .03) * .6))
def silk(d=.4): x = t(d); return noise(d, 1600, 7000, d * 9)[:len(x)] * (np.sin(np.pi * x / d) ** 2) * (.6 + .4 * np.sin(2 * np.pi * 31 * x)) * .7
def brass(f, d=.34, g=1.0):
    x = t(d); e = np.minimum(1, x / .02) * np.minimum(1, (d - x) / .08); w = 2 * np.pi * f * (x + .0006 * np.sin(2 * np.pi * 5.5 * x) * np.minimum(1, x / .2)); b = np.minimum(1, x / .06)
    return sum(np.sin(w * n) / n ** (1.15 + .8 * (1 - b)) for n in range(1, 9)) * e * .30 * g
def squeak(k=1.0): x = t(.20); return np.sin(2 * np.pi * np.cumsum((1500 + 700 * np.sin(np.pi * x / .20)) * k) / SR + 1.6 * np.sin(2 * np.pi * 92 * x)) * np.sin(np.pi * x / .20) ** 2 * .35

# ---------------------------------------------------------------- Merveille: rubber, tin, a jar lid, ten thousand bottle caps at once
def twang(k): x = t(.18); return np.sin(2 * np.pi * np.cumsum((210 + 150 * np.exp(-x / .025)) * k) / SR + 1.4 * np.sin(2 * np.pi * 43 * k * x)) * np.exp(-x / .045) * .7 + noise(.18, 1200, 5200, .03)[:len(x)] * np.sin(np.pi * np.minimum(1, x / .10)) ** 2 * .35
def clink(k=1.0, d=.22, g=1.0): x = t(d); return sum(a * np.sin(2 * np.pi * f * k * x) * np.exp(-x / (d * q)) for f, a, q in ((3150, .5, .16), (4870, .34, .10), (7020, .20, .07), (1840, .22, .10))) * np.minimum(1, x / .0008) * .55 * g
def shake(d=.7, n=46, seed=3, lo=.75, hi=1.35):
    g = np.random.default_rng(seed); return mix(*[(float(q), clink(float(g.uniform(lo, hi)), .14, float(g.uniform(.25, .7)))) for q in np.sort(g.beta(1.5, 2.4, n)) * d])
def lid(d=.6): x = t(d); w = 1 + .5 * np.sin(2 * np.pi * 15 * x); return noise(d, 500, 2600, d * 9)[:len(x)] * w * np.sin(np.pi * x / d) ** 1.2 * .5 + np.sin(2 * np.pi * 640 * x) * w * np.exp(-x / .2) * .08

# ---------------------------------------------------------------- Tonton: a front door in B flat, played with a bow
def bowed(f, d=.6, wob=5.2, press=1.0, slide=0.0):
    x = t(d); w = f * (1 + .006 * np.sin(2 * np.pi * wob * x) * np.minimum(1, x / .2) + slide * np.exp(-x / .06)); p = 2 * np.pi * np.cumsum(w) / SR; out = sum(np.sin(p * n + n * n * .37) / n ** 1.15 * np.exp(-((n * f - 260) / 420) ** 2 * .9) for n in range(1, 16))
    grit = noise(d, 500, 2600, d * 9)[:len(x)] * (.5 + .5 * np.sin(p)) * .16 * press; return (out * .55 + grit) * np.minimum(1, x / .045) * np.minimum(1, (d - x) / (.35 * d)) ** .8
def door(k=1.0): return mix((0, thump(92 * k, .16, .03)), (.004, thump(210 * k, .07, .012) * .5), (0, noise(.02, 700, 3000, .005) * .3))
BB, EB, GG = 58.27, 77.78, 98.0

ALL = {f"atk_tonton_{i + 1}": (lambda k=k: mix((0, bowed(BB * 2 * k, .26, 0, 1.4, .10)), (0, pluck(BB * k, .3) * .5))) for i, k in enumerate((1.0, 1.122, .891))} | {f"hit_tonton_{i + 1}": (lambda k=k: mix((0, door(k)), (0, pluck(BB * 2 * k, .25) * .6))) for i, k in enumerate((1.0, .9, 1.12))} | {
    "tonton_beat": lambda: mix((0, pluck(BB * 2, .45)), (0, door(1.2) * .35), (.09, pluck(BB * 3, .4) * .7)), "tonton_q": lambda: mix((0, bowed(BB, 1.1, 4.2, 1.6, -.25) * 1.2), (0, thump(52, .5, .12) * .7)), "tonton_q_hit": lambda: mix((0, thump(58, .35, .09)), (0, bowed(BB, .35, 0, 1.0) * .6)), "tonton_w": lambda: mix((0, bowed(BB * 2, .75)), (.42, bowed(BB * 3, .75) * .9), (.84, bowed(BB * 4, 1.0) * .8), (.84, bowed(BB * 2.52, 1.0) * .5)), "tonton_w_hit": lambda: mix((0, pluck(BB * 6, .6) * .5), (.08, pluck(BB * 8, .7) * .4)), "tonton_e": lambda: mix(*[(.09 * i, pluck(f, .4) * .8) for i, f in enumerate((BB * 4, BB * 3, BB * 2.52, BB * 2))], (.42, bowed(BB * 2, .4, 0, 1.2) * .8)), "tonton_e_hit": lambda: mix((0, pluck(BB * 4, .4) * .7), (.07, pluck(BB * 6, .5) * .6)), "tonton_r": lambda: mix(*[(.165 * i, bowed(GG, .15, 0, 1.8) * 1.1) for i in range(3)], *[(.165 * i, door(.9) * .5) for i in range(3)], (.55, bowed(EB, 1.7, 5.0, 1.8) * 1.5), (.55, bowed(EB * 2, 1.7, 5.2, 1.2) * .8), (.55, thump(48, .6, .16))), "tonton_r_hit": lambda: mix((0, thump(64, .3, .07)), (.03, pluck(EB * 4, .6) * .4))} | {f"atk_merveille_{i + 1}": (lambda k=k: twang(k)) for i, k in enumerate((1.0, .92, 1.10))} | {f"hit_merveille_{i + 1}": (lambda k=k: mix((0, clink(k)), (0, thump(260 * k, .07, .015) * .7))) for i, k in enumerate((1.0, .88, 1.12))} | {
    "merveille_q": lambda: mix((0, twang(.8)), (.02, shake(.25, 12, 5))), "merveille_q_hit": lambda: mix((0, clink(.9)), (.03, clink(1.1)), (0, thump(220, .09, .02) * .7)), "merveille_w": lid, "merveille_w_hit": lambda: mix((0, clink(.42, .5)), (0, thump(170, .12, .03) * .8)), "merveille_e": lambda: mix((0, shake(.35, 34, 6)), (.36, shake(.45, 38, 7))), "merveille_e_hit": lambda: mix((0, clink(.75, .2)), (.07, clink(1.0, .3))), "merveille_r": lambda: mix((0, shake(.4, 26, 8)), (.38, thump(80, .4, .1) * 1.2), (.40, shake(1.4, 120, 9)), (.40, people(1.3, 21) * .7)), "merveille_r_hit": lambda: mix((0, shake(.6, 40, 10)), (0, thump(140, .16, .04)))} | {f"atk_dieudonne_{i + 1}": (lambda k=k: flick(k)) for i, k in enumerate((1.0, .90, 1.12))} | {f"hit_dieudonne_{i + 1}": (lambda k=k: chalk(k)) for i, k in enumerate((1.0, .88, 1.12))} | {
    "dieudonne_q": lambda: mix((0, silk(.24)), (.02, flick(.6) * .7)), "dieudonne_q_hit": slapped, "dieudonne_w": lambda: mix((0, squeak()), (.10, squeak(1.2) * .6), (0, silk(.3) * .6)), "dieudonne_w_hit": lambda: squeak(.8), "dieudonne_e": lambda: mix((0, silk(.5)), (.10, brass(415, .22, .5)), (.10, brass(622, .22, .35))), "dieudonne_e_hit": lambda: mix((0, brass(622, .10, .5)), (.09, brass(784, .10, .5)), (.18, brass(932, .30, .6))), "dieudonne_r": lambda: mix((0, brass(466, .14)), (0, brass(587, .14, .7)), (.17, brass(466, .12)), (.17, brass(587, .12, .7)), (.32, brass(698, .70)), (.32, brass(932, .70, .7)), (.40, people(1.2, 11) * .7)), "dieudonne_r_hit": lambda: mix((0, brass(698, .3)), (0, people(.8, 12) * .5))} | {f"atk_bea_{i + 1}": (lambda k=k: swing(k)) for i, k in enumerate((1.0, .88, 1.14))} | {f"hit_bea_{i + 1}": (lambda k=k: smack(k)) for i, k in enumerate((1.0, .88, 1.12))} | {
    "bea_q": lambda: swing(.7, .34), "bea_q_hit": lambda: mix((0, smack(.8, 1.3)), (.16, people(.8, 7) * .6)), "bea_w": lambda: mix((0, swing(.6, .4)), (.05, people(.9, 5) * .5)), "bea_w_hit": lambda: mix((0, boards()), (.05, people(.9, 8) * .5)), "bea_e": lambda: mix((0, swing(.8, .36)), (0, thump(90, .1, .03)), (.13, thump(90, .1, .03))), "bea_e_hit": lambda: mix((0, rope()), (0, smack(.7) * .6)), "bea_r": lambda: mix((0, bell()), (.22, bell()), (.30, people(1.6, 2) * .9)), "bea_r_hit": lambda: mix((0, boards(.8, .8) * 1.2), (0, smack(.6, 1.2)), (.10, people(1.6, 3)), (.30, bell() * .7))} | {f"atk_aurelia_{i + 1}": slosh(k) for i, k in enumerate((1.0, .90, 1.12))} | {f"hit_aurelia_{i + 1}": wetted(k) for i, k in enumerate((1.0, .88, 1.14))} | {
    "aurelia_q": crackle, "aurelia_q_hit": crack, "aurelia_w": shower, "aurelia_w_hit": lambda: splash(.9), "aurelia_e": gust, "aurelia_e_hit": lambda: mix((0, thump(84, .2, .05)), (0, splash(.8) * .6)), "aurelia_r": three, "aurelia_r_hit": lambda: splash(.7, .30)} | {f"atk_shapi_{i + 1}": jab(k) for i, k in enumerate((1.0, .90, 1.12))} | {f"hit_shapi_{i + 1}": pricked(k) for i, k in enumerate((1.0, .88, 1.14))} | {
    "shapi_q": handful, "shapi_q_hit": turned_round, "shapi_w": like_me, "shapi_w_hit": not_him, "shapi_e": roots, "shapi_e_hit": tripped, "shapi_r": lamp_out, "shapi_r_hit": dark} | {f"atk_zoraida_{i + 1}": whirr(k) for i, k in enumerate((1.0, .92, 1.10))} | {f"hit_zoraida_{i + 1}": blade(k) for i, k in enumerate((1.0, .90, 1.12))} | {
    "zoraida_q": sweep, "zoraida_q_hit": chop, "zoraida_w": pull, "zoraida_w_hit": started, "zoraida_e": race, "zoraida_e_hit": rammed, "zoraida_r": bow_wave, "zoraida_r_hit": drenched} | {f"atk_casimiro_{i + 1}": drag(k) for i, k in enumerate((1.0, .90, 1.12))} | {f"hit_casimiro_{i + 1}": bump(k) for i, k in enumerate((1.0, .88, 1.13))} | {
    "casimiro_q": let_go, "casimiro_q_hit": holds, "casimiro_w": sigh, "casimiro_w_hit": creak, "casimiro_e": rolls_over, "casimiro_e_hit": shoved_out, "casimiro_r": horn, "casimiro_r_hit": lapping} | {f"atk_eusebio_{i + 1}": clank(k) for i, k in enumerate((1.0, .91, 1.10))} | {f"hit_eusebio_{i + 1}": clout(k) for i, k in enumerate((1.0, .89, 1.12))} | {
    "eusebio_q": long_swing, "eusebio_q_hit": long_end, "eusebio_w": set_down, "eusebio_w_hit": knock, "eusebio_e": rumble, "eusebio_e_hit": roof_first, "eusebio_r": moving_in, "eusebio_r_hit": housewarming} | {f"atk_lorita_{i + 1}": fanned(k) for i, k in enumerate((1.0, .92, 1.09))} | {f"hit_lorita_{i + 1}": heard(k) for i, k in enumerate((1.0, .90, 1.11))} | {
    "lorita_q": insulted, "lorita_q_hit": ruffled, "lorita_w": pardon, "lorita_w_hit": said_back, "lorita_e": up_she_goes, "lorita_r": whole_market, "lorita_r_hit": all_heard} | {f"atk_kapi_{i + 1}": swat(k) for i, k in enumerate((1.0, .92, 1.09))} | {f"hit_kapi_{i + 1}": smack(k) for i, k in enumerate((1.0, .90, 1.10))} | {
    "kapi_q": hooves, "kapi_q_hit": kicked, "kapi_w": lick, "kapi_w_hit": stuck, "kapi_e": unfold, "kapi_e_hit": rumour, "kapi_r": coat_off, "kapi_r_hit": dizzy} | {f"atk_bufeo_{i + 1}": petal(k) for i, k in enumerate((1.0, .93, 1.08))} | {f"hit_bufeo_{i + 1}": drip(k) for i, k in enumerate((1.0, .90, 1.11))} | {
    "bufeo_q": rose, "bufeo_q_hit": thorn, "bufeo_w": hat, "bufeo_w_hit": fountain, "bufeo_e": invite, "bufeo_e_hit": charmed, "bufeo_r": five, "bufeo_r_hit": collected} | {f"atk_pelejo_{i + 1}": lob(k) for i, k in enumerate((1.0, .93, 1.08))} | {f"hit_pelejo_{i + 1}": parcel(k) for i, k in enumerate((1.0, .91, 1.10))} | {
    "pelejo_q": reach, "pelejo_q_hit": signed, "pelejo_w": moss, "pelejo_e": fragile, "pelejo_e_hit": opened, "pelejo_r": climb, "pelejo_r_hit": landed} | {f"atk_ngubu_{i + 1}": poke(k) for i, k in enumerate((1.0, .93, 1.08))} | {f"hit_ngubu_{i + 1}": bonk(k) for i, k in enumerate((1.0, .92, 1.09))} | {
    "ngubu_q": yawn, "ngubu_w": swallow, "ngubu_w_hit": spit, "ngubu_e": charge, "ngubu_e_hit": bounce, "ngubu_r": flood, "ngubu_r_hit": crash} | {f"atk_signal_{i + 1}": shot(k) for i, k in enumerate((1.0, .94, 1.07))} | {f"hit_signal_{i + 1}": struck(k) for i, k in enumerate((1.0, .92, 1.08))} | {
    "signal_q": whistle, "signal_w": crossing, "signal_e_hit": pulled_over, "signal_r": all_red, "signal_r_hit": stop}

if __name__ == "__main__":
    for n in sys.argv[1:] or ALL:
        S.seed(n); y = S.finish(S.room(ALL[n](), .5, .12), n)
        if len(y) > SR: sf.write(f"{OUT}/{n}.ogg", np.clip(y, -1, 1), SR, format="OGG", subtype="VORBIS")
        else: S.write(f"{OUT}/{n}", y, ogg=False)
        print("%-14s %.2f s  peak %.2f  %.1f LUFS" % (n, len(y) / SR, np.abs(y).max(), S.loudness(y)), flush=True)
