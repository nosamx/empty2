"""Floor exercises: planks and push-ups (head to the right), all-fours, lying on the back or front."""
from build import *
from ex_stand import add_ex, EX as _stand, stand, squat_bottom, STAND_HIP

EX = {}
import ex_stand as _s

def reg(key, frames, **k):
    _s.add_ex(key, frames, **k)
    EX[key] = _s.EX.pop(key)

def front_of(J, along=0.0, out=0.0):
    """A point on the front of the chest: `along` down the torso from the shoulders, `out` in front."""
    t = norm(sub(J['neck'], J['hip']))
    o = (-t[1], t[0], 0.0)
    return add(add(J['neck'], mul(t, -along)), mul(o, out))

# ---------------- planks and push-ups ----------------
def plank(tx=18.0, a=None, shoulder_y=62.8, foot_deg=75.0, head=10.0, feet_z=0.0):
    """Body in one straight line from the toes. `shoulder_y` sets the height of the shoulder line."""
    toe = P(tx, 89.6)
    ankle = sub(toe, mul(direction(foot_deg), FT))
    L = TH + SH - 0.3 + TOR
    if a is None:
        a = math.degrees(math.asin(max(-1.0, min(1.0, (shoulder_y - ankle[1]) / L))))
    hip = at(ankle, a, TH + SH - 0.3)
    p = Pose(hip, a, head=a + head)
    p.leg('n', ankle=add(ankle, (0, 0, feet_z)), toe=add(toe, (0, 0, feet_z)), pole=v(0, 1, 0))
    p.leg('f', ankle=add(ankle, (0, 0, -feet_z)), toe=add(toe, (0, 0, -feet_z)), pole=v(0, 1, 0))
    return p

def hands_down(p, x=None, z=0.0, flare=0.6, side='both'):
    hx = p.J['neck'][0] if x is None else x
    for s in (['n', 'f'] if side == 'both' else [side]):
        sz = z if s == 'n' else -z
        p.arm(s, hand=(hx, HAND_FLOOR, sz), pole=v(-0.7, -1, flare if s == 'n' else -flare))
    return p

TOP = plank()
HAND_X = TOP.J['neck'][0]
def pushup_pair(hand_x=HAND_X, z=0.0, flare=0.6, low=81.5):
    top = hands_down(plank(), hand_x, z, flare)
    bottom = hands_down(plank(shoulder_y=low, foot_deg=84), hand_x, z, flare)
    return top, bottom

t, b = pushup_pair()
reg('pushups', [t, b], beats=[1.3, 0.9], segment=0.75)
t, b = pushup_pair(hand_x=HAND_X - 1.5, z=-4.5, flare=0.15)
reg('diamondPushups', [t, b], beats=[1.3, 0.9], segment=0.75)
t, b = pushup_pair(z=7.5, flare=1.4, low=80.5)
reg('widePushups', [t, b], beats=[1.3, 0.9], segment=0.75)

def high_plank(breath=0.0, feet_z=0.0):
    return hands_down(plank(shoulder_y=62.8 - breath, feet_z=feet_z), HAND_X)
reg('highPlank', [high_plank(), high_plank(0.7)], motion='hold', segment=2.0)

def forearm_plank(breath=0.0):
    p = plank(shoulder_y=88.9 - UA + 0.3 - breath)
    for s in 'nf':
        p.arm(s, angles=(90, 1))
    return p
reg('planks', [forearm_plank(), forearm_plank(0.7)], motion='hold', segment=2.0)

# Push-up with a lifted leg.
def one_leg(p):
    hip = p.J['hip']
    a = math.degrees(math.atan2(hip[1] - p.J['neck'][1], hip[0] - p.J['neck'][0]))
    p.leg('n', angles=(a + 14, a + 14), foot=a - 30)
    return p
t, b = pushup_pair()
reg('oneLegPushup', [one_leg(t), one_leg(b)], beats=[1.3, 0.9], segment=0.75)

# Push-up, then rotate into a side plank with the top arm to the ceiling.
t, b = pushup_pair()
rot = hands_down(plank(shoulder_y=61.0), HAND_X, side='f')
rot.arm('n', angles=(-92, -92), tilt=(-10, -10))
rot.leg('n', ankle=add(rot.J['fa'], (0.5, -5.5, -5.0)), toe=add(rot.J['ft'], (0.5, -5.5, -3.0)), pole=v(0, 1, 0))
reg('pushupRotation', [t, b, t, rot], beats=[1.2, 0.9, 0.9, 1.1], segment=0.7, thumb=3)

# Up-down plank: forearms to hands one arm at a time.
low = forearm_plank()
high = hands_down(plank(), None)
mid_n = hands_down(plank(shoulder_y=68.5), None, side='n')
mid_n.arm('f', angles=(95, 2))
mid_f = hands_down(plank(shoulder_y=68.5), None, side='f')
mid_f.arm('n', angles=(95, 2))
reg('upDownPlank', [low, mid_n, high, mid_f], beats=[0.8, 0.8, 0.8, 0.8], segment=0.6, thumb=2)

# Shoulder taps from a wide-footed high plank.
def tap(side):
    p = hands_down(plank(feet_z=4.0), HAND_X)
    if side:
        other_shoulder = add(p.J['neck'], (1.5, 2.5, -2 * SW if side == 'n' else 2 * SW))
        p.arm(side, hand=other_shoulder, pole=v(-0.3, 1, 0.8 if side == 'n' else -0.8))
    return p
reg('plankTaps', [tap(None), tap('n'), tap(None), tap('f')], segment=0.42)

# Mountain climbers: knees drive toward the chest under a steady plank.
def climber(side):
    other = 'f' if side == 'n' else 'n'
    p = hands_down(plank(shoulder_y=61.0), HAND_X)
    hip = p.J['hip']
    p.leg(side, ankle=(hip[0] + 1.0, 82.6), pole=v(1, 0.3, 0), toe=(hip[0] + 4.0, 89.6))
    return p
def climber_pass():
    """Mid-stride: hips ride a little higher while both feet pass under the body."""
    base = hands_down(plank(shoulder_y=61.0), HAND_X)
    hip0, neck = base.J['hip'], base.J['neck']
    hip = (hip0[0] + 1.5, hip0[1] - 5.0)
    d = norm(sub(P(*hip), neck))
    hip = add(neck, mul(d, TOR))
    p = Pose(hip, neck=neck, head=base.J['head'] and sub(base.J['head'], neck))
    p.J['head'] = base.J['head']
    hands_down(p, HAND_X)
    for s_, dx in (('n', -6.0), ('f', -13.0)):
        p.leg(s_, ankle=(hip[0] + dx, 82.4), toe=(hip[0] + dx + 3.0, 89.6), pole=v(1, 0.4, 0))
    return p
def climber_pass_f():
    return {k if k[0] not in 'nf' or len(k) != 2 else ('f' if k[0] == 'n' else 'n') + k[1]: q for k, q in climber_pass().J.items()}
reg('mountainClimbers', [climber('n'), climber_pass(), climber('f'), climber_pass_f()], motion='flow', segment=0.15)

# Burpee: squat, hands down, jump back to a plank, jump in, jump up.
BX = 71.0
def bstand():
    q = stand(x=58.0)
    return q
def bsquat():
    p = Pose((48.0, 73.5), -28, head=5)
    p.legs(ankle=(58.0, GROUND_ANKLE))
    p.arms(hand=(BX, HAND_FLOOR), pole=v(-1, 0, 0))
    return p
bplank = hands_down(plank(tx=BX - (HAND_X - 18.0)), BX)
bjump = Pose((57.0, STAND_HIP - 10.0), -88)
bjump.legs(angles=(93, 90), foot=60).arms(angles=(-84, -86))
reg('burpees', [bstand(), bsquat(), bplank, bsquat(), bjump], beats=[0.8, 0.55, 0.6, 0.6, 0.6], segment=0.6, thumb=2)

# ---------------- all fours ----------------
QHIP = (36.0, KNEE_FLOOR - TH)
def fours(head=15.0, hip_dy=0.0, neck_dy=0.0):
    hip = (QHIP[0], QHIP[1] + hip_dy)
    neck_y = HAND_FLOOR - UA - FA + 0.8 + neck_dy
    nx = hip[0] + math.sqrt(TOR ** 2 - (neck_y - hip[1]) ** 2)
    p = Pose(hip, neck=(nx, neck_y), head=head)
    for s in 'nf':
        p.leg(s, ankle=(QHIP[0] - SH + 0.5, 88.6), toe=(QHIP[0] - SH - 8.0, 89.8), pole=v(0, 1, 0))
        p.arm(s, hand=(nx, HAND_FLOOR), pole=v(-1, 0, 0))
    return p

def kick(p, side):
    p.leg(side, angles=(190, -82), foot=180)
    return p
reg('donkeyKicks', [fours(), kick(fours(), 'n'), fours(), kick(fours(), 'f')], beats=[1, 0.9, 1, 0.9], segment=0.55)

def hydrant(p, side):
    s = 1 if side == 'n' else -1
    p.leg(side, angles=(90, 180), tilt=(s * 68, 0), foot=178)
    return p
reg('fireHydrant', [fours(), hydrant(fours(), 'n'), fours(), hydrant(fours(), 'f')], beats=[1, 0.9, 1, 0.9], segment=0.55)

def bird(p, arm, leg):
    p.arm(arm, angles=(-4, -4))
    p.leg(leg, angles=(181, 181), foot=95)
    return p
reg('birdDog', [fours(), bird(fours(), 'n', 'f'), fours(), bird(fours(), 'f', 'n')], beats=[1, 1.2, 1, 1.2], segment=0.7)

reg('catCow', [fours(head=48, hip_dy=1.5, neck_dy=-2.5), fours(head=-25, hip_dy=-1.5, neck_dy=2.0)],
    motion='hold', segment=1.8)

# Child's pose: hips back on the heels, chest on the thighs, arms long.
def child(breath=0.0):
    p = Pose((39.0, 79.5 - breath), 4, head=27)
    for s in 'nf':
        p.leg(s, ankle=(39.5, 88.7), toe=(31.0, 90.0), pole=v(1, 0, 0))
        p.arm(s, hand=(90.0, HAND_FLOOR), pole=v(0, -1, 0))
    return p
reg('childsPose', [child(), child(1.0)], motion='hold', segment=2.4)

# ---------------- lying on the back (head to the left) ----------------
SUP_HIP = (48.5, BACK_FLOOR)
def supine(torso=180.0, hip=SUP_HIP, head=None):
    p = Pose(hip, torso, head=(torso + 9 if head is None else head))
    return p

def feet_flat(p, ax=66.0):
    for s in 'nf':
        p.leg(s, ankle=(ax, GROUND_ANKLE), pole=v(0, -1, 0))
    return p

def hands_by_hips(p):
    for s in 'nf':
        p.arm(s, hand=(p.J['hip'][0] - 1.0, HAND_FLOOR, 2.0 if s == 'n' else -2.0), pole=v(0, -0.2, 1 if s == 'n' else -1))
    return p

def hands_behind_head(p):
    h = p.J['head']
    for s in 'nf':
        z = -SW + 1.5 if s == 'n' else SW - 1.5
        p.arm(s, hand=(h[0] + 1.0, h[1] + 1.0, z), pole=v(0.2, -0.3, 1 if s == 'n' else -1))
    return p

def crunch(up):
    p = feet_flat(supine(180 + (32 if up else 0)))
    return hands_behind_head(p)
reg('crunches', [crunch(False), crunch(True)], beats=[0.9, 1.1], segment=0.75)

def situp(up):
    p = feet_flat(supine(-78 if up else 180, head=(-60 if up else None)))
    p.arms(hand=front_of(p.J, 4.0, 4.5), pole=v(0, 1, 0) if up else v(1, -0.5, 0))
    return p
reg('sitUps', [situp(False), situp(True)], beats=[1.1, 1.0], segment=0.85)

def bicycle(side):
    other = 'f' if side == 'n' else 'n'
    p = supine(180 + 28)
    p.leg(side, angles=(-122, -8), foot=-60)
    p.leg(other, angles=(-22, -22), foot=-80)
    hands_behind_head(p)
    e = side
    p.J[e + 'e'] = add(p.J[e + 'e'], (3.0, 0.0, -5.0 if e == 'n' else 5.0))
    return p
reg('bicycleCrunches', [bicycle('n'), bicycle('f')], motion='flow', segment=0.55)

def twist(side):
    hip = (46.0, BACK_FLOOR - 0.5)
    p = Pose(hip, -128, head=-105)
    p.legs(angles=(-48, 12), foot=-35)
    c = front_of(p.J, 7.0, 9.0)
    z = 11.0 if side == 'n' else -11.0
    p.arms(hand=add(c, (2.0, 2.0, z)), pole=v(0, 1, 0))
    return p
reg('russianTwists', [twist('n'), twist('f')], motion='flow', segment=0.55)

def leg_raise(angle, hips=True):
    p = supine()
    p.legs(angles=(-angle, -angle), foot=-angle - 80)
    return hands_by_hips(p)
reg('legRaises', [leg_raise(8), leg_raise(88)], beats=[1.0, 1.3], segment=0.9)

def flutter(side):
    p = supine(188)
    other = 'f' if side == 'n' else 'n'
    p.leg(side, angles=(-17, -17), foot=-40)
    p.leg(other, angles=(-6, -6), foot=-30)
    return hands_by_hips(p)
reg('flutterKicks', [flutter('n'), flutter('f')], motion='flow', segment=0.22)

def reverse_crunch(up):
    if up:
        p = supine(180, hip=(50.0, BACK_FLOOR - 4.0))
        p.legs(angles=(-140, -30), foot=-80)
    else:
        p = supine()
        p.legs(angles=(-90, -2), foot=-70)
    return hands_by_hips(p)
reg('reverseCrunches', [reverse_crunch(False), reverse_crunch(True)], beats=[0.9, 1.1], segment=0.8)

def bridge(up, single=False):
    neck = (26.0, BACK_FLOOR)
    if up:
        hip = at(P(*neck), -34, TOR)
        p = Pose(hip, neck=neck, head=(-1, 0.12, 0))
    else:
        p = Pose(SUP_HIP, 180, head=189)
    feet_flat(p, 64.0)
    if single:
        hip, knee = p.J['hip'], p.J['nk']
        d = norm(sub(knee, hip))
        a = math.degrees(math.atan2(d[1], d[0]))
        p.leg('n', angles=(a, a - 3), foot=a - 85)
    return hands_by_hips(p)
reg('gluteBridges', [bridge(False), bridge(True)], beats=[1.0, 1.2], segment=0.85)
reg('oneLegBridge', [bridge(False, True), bridge(True, True)], beats=[1.0, 1.2], segment=0.85)

def spinal_twist(side):
    p = supine()
    for s in 'nf':
        z = 23.0 if s == 'n' else -23.0
        p.arm(s, hand=(p.J['neck'][0] + 2.0, HAND_FLOOR, z), pole=v(0.3, -0.5, 1 if s == 'n' else -1))
    if side is None:
        p.legs(ankle=(68.0, GROUND_ANKLE), pole=v(0, -1, 0))
    else:
        dz = 12.0 if side == 'n' else -12.0
        for s in 'nf':
            p.leg(s, ankle=(66.0, 86.0, dz * 0.6), pole=v(0.2, -0.3, 1 if side == 'n' else -1))
            k = p.J[s + 'k']
            p.J[s + 'k'] = (k[0], max(k[1], 80.0), k[2] + dz)
    return p
reg('spinalTwist', [spinal_twist(None), spinal_twist('n'), spinal_twist(None), spinal_twist('f')],
    beats=[1.0, 1.4, 1.0, 1.4], motion='hold', segment=1.3, thumb=1)

# ---------------- lying face down (head to the right) ----------------
PR_HIP = (40.0, BACK_FLOOR)
def prone(torso=0.0, head=-8.0, hip=PR_HIP):
    return Pose(hip, torso, head=torso + head)

def legs_back(p, lift=0.0):
    for s in 'nf':
        p.leg(s, angles=(180 + lift, 180 + lift), foot=(160 if lift == 0 else 178 + lift))
    return p

def superman(up):
    p = legs_back(prone(-19 if up else 0, -12 if up else 6), 13 if up else 0)
    if not up:
        p = Pose(PR_HIP, 0, head=(1, 0.25, 0))
        legs_back(p)
    p.arms(angles=(-22 if up else 2, -22 if up else 2))
    return p
reg('superman', [superman(False), superman(True)], beats=[1.0, 1.2], segment=0.9)

def cobra(up):
    p = prone(-28 if up else -4, -16 if up else 10)
    legs_back(p)
    n = p.J['neck']
    for s in 'nf':
        p.arm(s, hand=(PR_HIP[0] + 19.0, HAND_FLOOR, 2.0 if s == 'n' else -2.0), pole=v(-1, -0.3, 0.5 if s == 'n' else -0.5))
    return p
reg('cobra', [cobra(False), cobra(True)], beats=[1.0, 1.4], motion='hold', segment=1.4)

def froggy(up):
    p = prone(0, 6)
    lift = 4.0 if up else 0.0
    for s in 'nf':
        sgn = 1 if s == 'n' else -1
        knee = (PR_HIP[0] - 17.0, KNEE_FLOOR - lift - 1.0, sgn * 9.0)
        p.J[s + 'k'] = knee
        p.J[s + 'a'] = (knee[0] - 2.0, knee[1] - SH + 1.0, sgn * (-1.5))
        p.J[s + 't'] = add(p.J[s + 'a'], (-3.0, -7.5, 0.0))
    for s in 'nf':
        sgn = 1 if s == 'n' else -1
        p.arm(s, hand=(p.J['head'][0] + 0.5, 88.6, -sgn * 2.5), pole=v(-0.3, 0, sgn))
    return p
reg('froggyLifts', [froggy(False), froggy(True)], beats=[1.0, 1.0], segment=0.65)
