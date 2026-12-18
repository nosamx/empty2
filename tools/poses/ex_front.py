"""Exercises seen from the front (x is sideways, z points out of the chest)."""
from build import *
import ex_stand as _s
from ex_stand import STAND_HIP

EX = {}
def reg(key, frames, **k):
    k['frontal'] = True
    _s.add_ex(key, frames, **k)
    EX[key] = _s.EX.pop(key)

def toe_dir(side, out=0.12):
    return v(out if side == 'n' else -out, 0.17, 1)

def fstand(hip=(50.0, None), feet=3.4, arms='hang', torso=-90.0, tilt=0.0):
    hx = hip[0]
    hy = hip[1] if hip[1] is not None else GROUND_ANKLE - math.sqrt((TH + SH - 0.3) ** 2 - (feet - HW) ** 2)
    p = Pose((hx, hy), torso, tilt=tilt, frontal=True)
    for s in 'nf':
        sg = 1 if s == 'n' else -1
        p.leg(s, ankle=(50.0 + sg * feet, GROUND_ANKLE), pole=v(0, 0, 1), foot=toe_dir(s))
    if arms == 'hang':
        p.arm('n', angles=(86, 90), tilt=(3, 8)).arm('f', angles=(94, 90), tilt=(3, 8))
    elif arms == 'chest':
        clasp(p)
    return p

def clasp(p):
    n = p.J['neck']
    for s in 'nf':
        sg = 1 if s == 'n' else -1
        p.arm(s, hand=(n[0], n[1] + 8.0, n[2] + 7.0), pole=v(sg, 0.6, -0.2))
    return p

# ---------------- arms ----------------
def raise_arms(up):
    p = fstand()
    if up:
        p.arm('n', angles=(-3, -5), tilt=(18, 20)).arm('f', angles=(183, 185), tilt=(18, 20))
    return p
reg('sideArmRaise', [raise_arms(False), raise_arms(True)], beats=[1.0, 1.1], segment=0.85)

def circle(i):
    dy, tz = [(-7, 0), (0, 10), (7, 0), (0, -10)][i]
    p = fstand()
    p.arm('n', angles=(dy, dy), tilt=(tz * 0.5, tz)).arm('f', angles=(180 - dy, 180 - dy), tilt=(tz * 0.5, tz))
    return p
reg('armCircles', [circle(i) for i in range(4)], motion='flow', segment=0.13)

def shoulder_stretch(press):
    p = fstand()
    n = p.J['neck']
    p.arm('n', hand=(n[0] - 19.0, n[1] + 6.0 - press, 6.5), pole=v(0, 1, 1))
    e = p.J['ne']
    p.arm('f', hand=add(e, (0.5, 1.0, 3.5)), pole=v(-1, 1, 0))
    return p
reg('shoulderStretch', [shoulder_stretch(0), shoulder_stretch(0.8)], motion='hold', segment=2.2)

# ---------------- jumping jacks ----------------
def jack(state):
    if state == 'closed':
        p = fstand(feet=3.6)
        p.arm('n', angles=(84, 88), tilt=(2, 6)).arm('f', angles=(96, 92), tilt=(2, 6))
    elif state == 'open':
        p = fstand(feet=15.0)
        p.arm('n', angles=(-62, -78)).arm('f', angles=(242, 258))
    else:
        p = Pose((50.0, STAND_HIP - 6.0), -90, frontal=True)
        for s in 'nf':
            sg = 1 if s == 'n' else -1
            p.leg(s, angles=(90 - sg * 10, 90 - sg * 8), foot=v(sg * 0.1, 0.8, 0.6))
        p.arm('n', angles=(-12, -24)).arm('f', angles=(192, 204))
    return p
reg('jumpingJacks', [jack('closed'), jack('air'), jack('open'), jack('air')], beats=[1.0, 0.7, 1.0, 0.7],
    motion='flow', segment=0.17, thumb=2)

# ---------------- wide stance ----------------
SUMO_W = 15.0
def sumo(depth, heels=0.0):
    hy = depth
    p = Pose((50.0, hy - heels), -90, frontal=True)
    for s in 'nf':
        sg = 1 if s == 'n' else -1
        toe = (50.0 + sg * (SUMO_W + 5.5), 89.6, 6.6)
        ank = (50.0 + sg * SUMO_W, GROUND_ANKLE - heels, 0.0)
        if heels:
            ank = (50.0 + sg * (SUMO_W + 1.0), GROUND_ANKLE - heels, 1.3)
        p.leg(s, ankle=ank, toe=toe, pole=v(sg * 0.64, 0, 0.77))
    return clasp(p)
SUMO_UP = GROUND_ANKLE - math.sqrt((TH + SH - 0.4) ** 2 - (SUMO_W - HW) ** 2)
reg('sumoSquats', [sumo(SUMO_UP), sumo(66.5)], beats=[1.2, 0.9], segment=0.85)
reg('sumoCalfRaises', [sumo(65.0), sumo(65.0, 4.0)], beats=[0.9, 1.0], segment=0.55)

def side_lunge(side):
    W = 20.0
    if side is None:
        hy = GROUND_ANKLE - math.sqrt((TH + SH - 0.4) ** 2 - (W - HW) ** 2)
        p = Pose((50.0, hy), -90, frontal=True)
    else:
        sg = 1 if side == 'n' else -1
        p = Pose((50.0 + sg * 11.0, 65.5), -90, tilt=22, frontal=True)
    for s in 'nf':
        sg = 1 if s == 'n' else -1
        p.leg(s, ankle=(50.0 + sg * W, GROUND_ANKLE), pole=v(sg * 0.4, 0, 1), foot=toe_dir(s, 0.35))
    return clasp(p)
reg('sideLunges', [side_lunge(None), side_lunge('n'), side_lunge(None), side_lunge('f')],
    beats=[0.9, 1.1, 0.9, 1.1], segment=0.75, thumb=1)

def curtsy(side):
    if side is None:
        return fstand(arms='chest')
    back = side
    front = 'f' if side == 'n' else 'n'
    sb = 1 if back == 'n' else -1
    p = Pose((50.0 - sb * 1.5, 63.0), -90, frontal=True)
    p.leg(front, ankle=(50.0 - sb * 3.6, GROUND_ANKLE), pole=v(0, 0, 1), foot=toe_dir(front))
    p.leg(back, ankle=(50.0 - sb * 7.5, 83.5, -13.0), toe=(50.0 - sb * 7.0, 89.6, -6.0), pole=v(-sb * 0.3, 0.4, 1))
    return clasp(p)
reg('curtsyLunges', [curtsy(None), curtsy('n'), curtsy(None), curtsy('f')], beats=[0.9, 1.1, 0.9, 1.1],
    segment=0.75, thumb=1)

# ---------------- pull-ups (no floor) ----------------
BAR_Y = 13.0
def pullup(top):
    neck_y = 18.5 if top else BAR_Y + 1.5 + math.sqrt((UA + FA - 0.6) ** 2 - (15.0 - SW) ** 2)
    p = Pose((50.0, neck_y + TOR), -90, head=(-82 if top else -95), frontal=True)
    for s in 'nf':
        sg = 1 if s == 'n' else -1
        p.arm(s, hand=(50.0 + sg * 15.0, BAR_Y + 1.5), pole=v(sg, 0.8, -0.3))
        h = p.J['hip']
        p.leg(s, ankle=(50.0 - sg * 0.6, h[1] + TH + SH - 4.0, -8.0), pole=v(0, 0, 1), foot=v(0, 0.9, 0.4))
    return p
reg('pullUps', [pullup(False), pullup(True)], beats=[1.0, 1.25], segment=0.9, ground=False,
    props=[(28, BAR_Y, 72, BAR_Y)])

# ---------------- side plank (built upright, then laid down) ----------------
def side_plank(breath=0.0, left=False):
    p = Pose((50.0, 50.0), -90, frontal=True)
    p.arm('n', angles=(15, 15), tilt=(0, 86))
    p.arm('f', angles=(195, 195), tilt=(0, 5))
    p.legs(angles=(90, 90), foot=v(0, 0.2, 1))
    J = p.J
    def laid(r):
        R = rotate_xy(J, r, 50.0, 50.0)
        return R
    lo, hi = 55.0, 89.0
    for _ in range(40):
        r = (lo + hi) / 2
        R = laid(r)
        # The support elbow and the bottom ankle both rest on the floor.
        if R['na'][1] - R['ne'][1] > -0.6:
            lo = r
        else:
            hi = r
    R = laid((lo + hi) / 2 - breath)
    R = drop_to(R, ['ne'], ELBOW_FLOOR)
    dx = 50.0 - R['hip'][0]
    R = {k: (q[0] + dx, q[1], q[2]) for k, q in R.items()}
    if left:
        R = swap_sides(mirror_x(R))
    return R
reg('sidePlankRight', [side_plank(), side_plank(1.5)], motion='hold', segment=2.0)
reg('sidePlankLeft', [side_plank(left=True), side_plank(1.5, left=True)], motion='hold', segment=2.0)

# ---------------- lying on the side (built upright, then laid down) ----------------
def side_lying(top_leg=None, bottom_lift=0.0, crossed=False):
    p = Pose((50.0, 50.0), -90, head=-96, frontal=True)
    p.arm('f', angles=(-98, -100), tilt=(0, 10))
    n = p.J['neck']
    p.arm('n', hand=(n[0] - 9.0, n[1] + 10.0, 10.0), pole=v(0.5, 0.2, 1))
    p.leg('f', angles=(90 - bottom_lift, 92 - bottom_lift), foot=v(0, 0.2, 1))
    if crossed:
        h = p.J['hip']
        p.leg('n', ankle=(h[0] - 3.9, h[1] + 18.0, 13.0), pole=v(0.6, -0.2, 1), foot=v(-0.15, 0.7, 0.7))
    else:
        a, t = top_leg or (0.0, 0.0)
        p.leg('n', angles=(90 - a, 90 - a), tilt=(t, t), foot=v(0.1, 0.2, 1))
    R = rotate_xy(p.J, -90, 50.0, 50.0)
    bottom_hip = limb_root(R, 'f', 'leg', True)
    R = {k: (q[0], q[1] + (91.0 - 3.6 - bottom_hip[1]), q[2]) for k, q in R.items()}
    dx = 54.0 - R['hip'][0]
    R = {k: (q[0] + dx, q[1], q[2]) for k, q in R.items()}
    # The bottom arm rests on the floor as a pillow under the head.
    root = limb_root(R, 'f', 'arm', True)
    h = R['fh']
    R['fe'], R['fh'] = ik(root, (h[0] + 3.0, HAND_FLOOR - 0.6, h[2] + 4.0), UA, FA, (0.0, -1.0, 0.4))
    if R['nh'][1] > HAND_FLOOR:
        root = limb_root(R, 'n', 'arm', True)
        h = R['nh']
        R['ne'], R['nh'] = ik(root, (h[0], HAND_FLOOR, h[2]), UA, FA, sub(R['ne'], lerp(root, h, 0.5)))
    return R

reg('sideLyingLegLift', [side_lying((3, 0)), side_lying((40, 0))], beats=[1.0, 1.1], segment=0.8)
reg('sideLegCircles', [side_lying((40, 0)), side_lying((33, 11)), side_lying((26, 0)), side_lying((33, -11))],
    motion='flow', segment=0.28)
reg('bottomLegLift', [side_lying(crossed=True), side_lying(crossed=True, bottom_lift=16)], beats=[1.0, 1.1], segment=0.75)
