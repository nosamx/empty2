"""Standing and lower-body exercises, side view, facing right (+x)."""
from build import *

EX = {}

def add_ex(key, frames, beats=None, motion='reps', segment=0.8, frontal=False, ground=True, props=(), thumb=1):
    js = [f.J if isinstance(f, Pose) else f for f in frames]
    EX[key] = dict(frames=js, beats=beats or [1.0] * len(js), motion=motion, segment=segment,
                   frontal=frontal, ground=ground, props=[list(p) for p in props], thumb=thumb)

STAND_HIP = GROUND_ANKLE - (TH + SH) + 0.4   # knees just off locked

def stand(x=50.0, lean=-89.0, arms='side', feet=(0.0, 0.0)):
    p = Pose((x - 0.5, STAND_HIP), lean)
    p.leg('n', ankle=(x + feet[0], GROUND_ANKLE)).leg('f', ankle=(x + feet[1], GROUND_ANKLE))
    if arms == 'side':
        p.arm('n', angles=(94, 84)).arm('f', angles=(92, 86))
    elif arms == 'hips':
        n = p.J['hip']
        p.arm('n', hand=(n[0] + 3.5, n[1] - 3.0, 3.0), pole=v(-1, 0, 0.6))
        p.arm('f', hand=(n[0] + 3.5, n[1] - 3.0, -3.0), pole=v(-1, 0, -0.6))
    elif arms == 'chest':
        n = p.J['neck']
        p.arms(hand=(n[0] + 7.0, n[1] + 6.0, 0.0), pole=v(-0.2, 1, 0))
    return p

# ---------------- squat family ----------------
def squat_bottom(depth=69.5, hipx=38.0, lean=-60.0, arms='forward', x=50.0):
    p = Pose((hipx + (x - 50), depth), lean, head=-48)
    p.legs(ankle=(x, GROUND_ANKLE))
    n = p.J['neck']
    if arms == 'forward':
        p.arms(angles=(-4, -6))
    elif arms == 'chest':
        p.arms(hand=(n[0] + 8.0, n[1] + 5.0), pole=v(-0.2, 1, 0))
    elif arms == 'back':
        p.arms(angles=(150, 135))
    return p

top = stand()
add_ex('squats', [top, squat_bottom()], beats=[1.25, 0.9], segment=0.85)

# Jump squat: sit back, drive up through the toes, fly, land softly.
sq = squat_bottom(depth=69.0, hipx=38.0, arms='back')
push = Pose((49.0, STAND_HIP - 3.0), -86, head=-88)
push.legs(ankle=(49.5, GROUND_ANKLE - 4.6), toe=(57.5, 89.6)).arms(angles=(-80, -82))
air = Pose((50.0, STAND_HIP - 11.0), -88)
air.legs(angles=(95, 92), foot=55).arms(angles=(-84, -86))
land = Pose((47.0, STAND_HIP + 6.5), -78, head=-70)
land.legs(ankle=(50.0, GROUND_ANKLE - 1.2), toe=(58.0, 89.6)).arms(angles=(30, 0))
add_ex('jumpSquats', [sq, push, air, land], beats=[0.55, 0.3, 0.35, 0.6], segment=0.7, thumb=2)

# ---------------- lunges ----------------
def lunge(front='n', fx=63.0, bx=30.0, drop=True, torso=-90, arms='hips', hipx=None):
    back = 'f' if front == 'n' else 'n'
    hx = hipx if hipx is not None else (fx + bx) / 2 - 2.5
    hy = 68.0 if drop else 56.5
    p = Pose((hx, hy), torso)
    p.leg(front, ankle=(fx, GROUND_ANKLE))
    btoe = (bx, 89.6)
    bank = add(P(*btoe), mul(v(-0.72, -0.69, 0), FT))
    p.leg(back, ankle=bank, toe=btoe, pole=v(0.3, 1, 0))
    if arms == 'hips':
        n = p.J['hip']
        p.arm('n', hand=(n[0] + 3.5, n[1] - 3.0, 3.0), pole=v(-1, 0, 0.6))
        p.arm('f', hand=(n[0] + 3.5, n[1] - 3.0, -3.0), pole=v(-1, 0, -0.6))
    else:
        p.arm('n', angles=(94, 84)).arm('f', angles=(92, 86))
    return p

add_ex('lunges', [stand(arms='hips'), lunge('n'), stand(arms='hips'), lunge('f')],
       beats=[1.1, 1.0, 1.1, 1.0], segment=0.75)

sp_up = lunge('n', drop=False, hipx=45.0)
sp_dn = lunge('n', hipx=45.0)
add_ex('splitSquat', [sp_up, sp_dn], beats=[1.2, 0.9], segment=0.8)

# Lunge knee hop: back knee drives up as you hop off the front foot.
lk_low = lunge('n', arms='side')
lk_low.arm('n', angles=(125, 60)).arm('f', angles=(55, -40))
hop = Pose((57.0, STAND_HIP - 2.0), -86)
hop.leg('n', ankle=(62.0, GROUND_ANKLE - 3.0), toe=(70.0, 89.0))
hop.leg('f', angles=(-10, 85), foot=40)
hop.arm('n', angles=(60, -40)).arm('f', angles=(120, 70))
add_ex('lungeKneeHop', [lk_low, hop], beats=[0.55, 0.45], segment=0.75, thumb=1)

# Reverse lunge into a front kick.
rl = lunge('f', fx=50.0, bx=18.0, arms='side')
rl.arm('n', angles=(70, 0)).arm('f', angles=(110, 60))
kick = Pose((49.0, STAND_HIP - 0.5), -97)
kick.leg('f', ankle=(50.0, GROUND_ANKLE))
kick.leg('n', angles=(-12, -10), foot=-30)
kick.arm('n', angles=(150, 100)).arm('f', angles=(40, -20))
add_ex('reverseLungeKick', [stand(), rl, stand(), kick], beats=[0.9, 0.8, 0.6, 0.8], segment=0.7, thumb=3)

# ---------------- step-ups (box in front) ----------------
BOX_TOP = 79.0
box = [(58, BOX_TOP, 84, BOX_TOP), (58, BOX_TOP, 58, 91), (84, BOX_TOP, 84, 91)]
s0 = stand(x=44.0)
s1 = Pose((45.5, STAND_HIP + 1.5), -80, head=-85)
s1.leg('f', ankle=(44.0, GROUND_ANKLE)).leg('n', ankle=(65.0, BOX_TOP - 3.4), toe=(73.6, BOX_TOP - 1.6))
s1.arm('n', angles=(80, 40)).arm('f', angles=(105, 95))
s2 = Pose((66.0, BOX_TOP - 3.4 - TH - SH + 0.4), -89)
s2.leg('n', ankle=(66.0, BOX_TOP - 3.4), toe=(74.6, BOX_TOP - 1.6))
s2.leg('f', angles=(15, 100), foot=40)
s2.arm('n', angles=(105, 95)).arm('f', angles=(70, 20))
s3 = Pose((56.0, 53.0), -82)
s3.leg('n', ankle=(66.0, BOX_TOP - 3.4), toe=(74.6, BOX_TOP - 1.6)).leg('f', ankle=(45.0, GROUND_ANKLE))
s3.arms(angles=(94, 86))
add_ex('stepUps', [s0, s1, s2, s3], beats=[0.8, 1.0, 0.8, 1.0], segment=0.75, props=box, thumb=2)

# ---------------- calves ----------------
cr0 = stand(arms='hips')
cr1 = Pose((49.5, STAND_HIP - 4.8), -89)
cr1.legs(ankle=(50.6, GROUND_ANKLE - 4.8), toe=(57.8, 89.6))
h = cr1.J['hip']
cr1.arm('n', hand=(h[0] + 3.5, h[1] - 3.0, 3.0), pole=v(-1, 0, 0.6)).arm('f', hand=(h[0] + 3.5, h[1] - 3.0, -3.0), pole=v(-1, 0, -0.6))
add_ex('calfRaises', [cr0, cr1], beats=[0.8, 1.1], segment=0.7)

# Single-leg calf raise with a hand on a wall (the wall is drawn behind, so the figure faces left).
def slc(up):
    lift = 4.8 if up else 0.0
    p = Pose((52.0, STAND_HIP - lift), -84)
    p.leg('n', ankle=(52.6 if up else 52.0, GROUND_ANKLE - lift), toe=(59.8 if up else 60.5, 89.6))
    p.leg('f', angles=(95, 140), foot=150)
    p.arm('n', hand=(73.5, 38.0 - lift * 0.4), pole=v(-0.3, 1, 0))
    p.arm('f', hand=(73.5, 42.0 - lift * 0.4), pole=v(-0.3, 1, 0))
    return mirror_x(p.J)
add_ex('singleLegCalfRaise', [slc(False), slc(True)], beats=[0.8, 1.1], segment=0.7,
       props=[(24, 10, 24, 91)])

def calf_stretch(lean):
    p = Pose((47.0 + lean, 52.5 + lean * 0.3), -70 + lean, head=-60)
    p.leg('n', ankle=(57.0, GROUND_ANKLE), pole=v(1, 0, 0))
    p.leg('f', ankle=(31.5, GROUND_ANKLE), toe=(40.1, 89.5))
    p.arms(hand=(74.0, 30.0), pole=v(-0.3, 1, 0))
    return mirror_x(p.J)
add_ex('calfStretch', [calf_stretch(0), calf_stretch(1.5)], motion='hold', segment=2.2, props=[(24, 8, 24, 91)])

# ---------------- cardio ----------------
def run_pose(lead, hipy, knee=-10, airborne=0.0):
    """Knee drive with the opposite arm forward. lead = the side whose knee is up."""
    other = 'f' if lead == 'n' else 'n'
    p = Pose((50.0, hipy - airborne), -86)
    p.leg(other, ankle=(50.5, GROUND_ANKLE - airborne * 1.2), toe=(58.6, 89.6 - airborne * 0.6))
    p.leg(lead, angles=(knee, 90), foot=50)
    p.arm(lead, angles=(115, 40)).arm(other, angles=(60, -40))
    return p

def passing(hipy, bend=6.0, arms=(100, 10)):
    """Both feet under the body, between strides."""
    p = Pose((50.0, hipy + bend * 0.3), -87)
    p.leg('n', ankle=(50.5, GROUND_ANKLE - 0.8), toe=(58.8, 89.6))
    p.leg('f', ankle=(49.0, GROUND_ANKLE - 1.6), toe=(57.0, 89.6))
    p.arms(angles=arms)
    return p

add_ex('highKnees', [run_pose('n', STAND_HIP - 1.5, airborne=1.5), passing(STAND_HIP),
                     run_pose('f', STAND_HIP - 1.5, airborne=1.5), passing(STAND_HIP)],
       motion='flow', segment=0.17)
add_ex('march', [run_pose('n', STAND_HIP, knee=30), passing(STAND_HIP, 0, (92, 80)),
                 run_pose('f', STAND_HIP, knee=30), passing(STAND_HIP, 0, (92, 80))],
       motion='flow', segment=0.32)

def butt_kick(lead):
    other = 'f' if lead == 'n' else 'n'
    p = Pose((50.0, STAND_HIP - 2.0), -84)
    p.leg(other, ankle=(50.5, GROUND_ANKLE - 2.4), toe=(58.6, 89.3))
    p.leg(lead, angles=(100, -100), foot=-140)
    p.arm(lead, angles=(70, -30)).arm(other, angles=(115, 50))
    return p
add_ex('buttKicks', [butt_kick('n'), passing(STAND_HIP - 1.0), butt_kick('f'), passing(STAND_HIP - 1.0)],
       motion='flow', segment=0.16)

# Boxing stance: far foot forward, guard up, straight punches with a turn of the torso.
def punch(side):
    p = Pose((48.0, STAND_HIP + 2.0), -85)
    p.leg('f', ankle=(58.0, GROUND_ANKLE)).leg('n', ankle=(40.0, GROUND_ANKLE), toe=(47.0, 89.6))
    n = p.J['neck']
    guard = (n[0] + 7.0, n[1] + 1.0)
    if side == 'n':
        p.arm('n', angles=(-3, -3), tilt=(-12, -14))
        p.arm('f', hand=guard + (-1.0,), pole=v(0, 1, 0))
    else:
        p.arm('f', angles=(-3, -3), tilt=(12, 14))
        p.arm('n', hand=guard + (1.0,), pole=v(0, 1, 0))
    return p
add_ex('punches', [punch('n'), punch('f')], motion='flow', segment=0.3)

# ---------------- holds ----------------
def wall_sit(breath):
    p = Pose((34.5, 69.0 - breath), -90, neck=(34.5, 69.0 - TOR - breath))
    p.legs(ankle=(53.0, GROUND_ANKLE))
    p.arms(hand=(51.0, 66.5 - breath), pole=v(0, 1, 0))
    return p
add_ex('wallSits', [wall_sit(0), wall_sit(0.6)], motion='hold', segment=2.0, props=[(27.5, 10, 27.5, 91)])

def kneel_stretch(push):
    p = Pose((47.0 + push, 69.0 + push * 0.4), -91)
    p.leg('n', ankle=(66.0, GROUND_ANKLE))
    kn = (40.0, KNEE_FLOOR)
    p.leg('f', ankle=(22.0, 88.5), toe=(13.5, 90.0), pole=v(0, 1, 0))
    p.arms(hand=(60.0, 66.0), pole=v(-0.2, 1, 0))
    return p
add_ex('kneelingLungeStretch', [kneel_stretch(0), kneel_stretch(2.0)], motion='hold', segment=2.4)

def triceps_stretch(press):
    p = Pose((49.5, STAND_HIP), -89)
    p.legs(ankle=(50.0, GROUND_ANKLE))
    p.arm('n', angles=(-98, 105 + press * 4))
    e = p.J['ne']
    p.arm('f', hand=add(e, (1.5, -1.0, -3.0)), pole=v(0.3, -0.2, -1))
    return p
add_ex('tricepsStretch', [triceps_stretch(0), triceps_stretch(1)], motion='hold', segment=2.2)

# ---------------- tricep dips (chair behind) ----------------
SEAT = 62.0
chair = [(14, SEAT, 42, SEAT), (16, SEAT, 16, 91), (40, SEAT, 40, 91)]
def dip(down):
    hy = 56.0 + (12.0 if down else 0.0)
    p = Pose((45.5, hy), -94)
    p.legs(ankle=(66.0, GROUND_ANKLE), toe=(73.5, 84.0))
    p.arms(hand=(40.5, SEAT - 1.4), pole=v(-1, 0, 0))
    return p
add_ex('tricepDips', [dip(False), dip(True)], beats=[1.2, 0.9], segment=0.85, props=chair)
