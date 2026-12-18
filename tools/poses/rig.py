"""Skeleton, inverse kinematics and the in-between solver.

Grid units: x right, y DOWN, z toward the camera. Ground contact is y = 91.
The interpolation here is mirrored exactly in FigureView.swift.
"""
import math

# Proportions for a ~79-unit-tall adult (segment ratios after Drillis & Contini).
UA, FA = 14.5, 13.0          # upper arm, forearm (to the middle of the hand)
TH, SH = 19.5, 19.0          # thigh, shank
FT = 8.6                     # ankle to toe
TOR, HD = 22.5, 9.0          # hip to shoulder line, shoulder line to head centre
SW, HW = 5.25, 3.25          # half shoulder width, half hip width

NAMES = ['head', 'neck', 'hip', 'fe', 'fh', 'ne', 'nh', 'fk', 'fa', 'ft', 'nk', 'na', 'nt']
IDX = {n: i for i, n in enumerate(NAMES)}

# ---------- vectors ----------
def add(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])
def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def mul(a, s): return (a[0] * s, a[1] * s, a[2] * s)
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def length(a): return math.sqrt(dot(a, a))
def norm(a):
    l = length(a)
    return mul(a, 1 / l) if l > 1e-9 else (0.0, 0.0, 0.0)
def lerp(a, b, t): return add(a, mul(sub(b, a), t))
def P(x, y, z=0.0): return (float(x), float(y), float(z))

def direction(deg, tilt=0.0):
    """Screen angle in degrees (0 = +x, 90 = down, -90 = up), tilted toward the camera by `tilt`."""
    r, t = math.radians(deg), math.radians(tilt)
    return (math.cos(r) * math.cos(t), math.sin(r) * math.cos(t), math.sin(t))

def at(p, deg, L, tilt=0.0): return add(p, mul(direction(deg, tilt), L))

def slerp(a, b, t):
    """Spherical interpolation between unit vectors."""
    d = max(-1.0, min(1.0, dot(a, b)))
    if d > 0.9995:
        return norm(lerp(a, b, t))
    if d < -0.9995:  # opposite: turn through the camera axis
        axis = norm(cross(a, (0.0, 0.0, 1.0))) if abs(a[2]) < 0.9 else norm(cross(a, (1.0, 0.0, 0.0)))
        b = norm(add(mul(a, math.cos(math.pi * 0.999)), mul(cross(axis, a), math.sin(math.pi * 0.999))))
        d = dot(a, b)
    th = math.acos(d)
    s = math.sin(th)
    return add(mul(a, math.sin((1 - t) * th) / s), mul(b, math.sin(t * th) / s))

def ik(root, target, l1, l2, pole):
    """Two-bone IK: returns (mid, end). `pole` is a direction the middle joint bends toward."""
    d = sub(target, root)
    dist = length(d)
    u = norm(d) if dist > 1e-6 else (0.0, 1.0, 0.0)
    reach = l1 + l2
    dist = max(min(dist, reach * 0.9999), abs(l1 - l2) + 1e-3)
    a = (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
    h = math.sqrt(max(l1 * l1 - a * a, 0.0))
    p = sub(pole, mul(u, dot(pole, u)))
    if length(p) < 1e-6:
        p = cross(u, (0.0, 0.0, 1.0))
    p = norm(p)
    mid = add(add(root, mul(u, a)), mul(p, h))
    end = add(root, mul(u, dist))
    return mid, end

# ---------- skeleton topology ----------
# limb: (side, kind, root joint, mid, end, tip)
LIMBS = [('f', 'arm', 'fe', 'fh', None), ('n', 'arm', 'ne', 'nh', None),
         ('f', 'leg', 'fk', 'fa', 'ft'), ('n', 'leg', 'nk', 'na', 'nt')]

def perp(J):
    """Sideways unit vector for frontal poses: the figure's 'near' side."""
    t = sub(J['neck'], J['hip'])
    return norm((-t[1], t[0], 0.0))

def limb_root(J, side, kind, frontal):
    base = J['neck'] if kind == 'arm' else J['hip']
    if not frontal:
        return base
    w = SW if kind == 'arm' else HW
    return add(base, mul(perp(J), w if side == 'n' else -w))

def rig_points(J, frontal):
    """The 17 points the 3D renderer draws, in grid units."""
    if frontal:
        p = perp(J)
        sn, sf = add(J['neck'], mul(p, SW)), add(J['neck'], mul(p, -SW))
        hn, hf = add(J['hip'], mul(p, HW)), add(J['hip'], mul(p, -HW))
        on = of = an = af = (0.0, 0.0, 0.0)
    else:
        sn, sf = add(J['neck'], (0, 0, SW)), add(J['neck'], (0, 0, -SW))
        hn, hf = add(J['hip'], (0, 0, HW)), add(J['hip'], (0, 0, -HW))
        an, af, on, of = (0, 0, SW), (0, 0, -SW), (0, 0, HW), (0, 0, -HW)
    return [J['head'], J['neck'], J['hip'], sn, sf, hn, hf,
            add(J['ne'], an), add(J['nh'], an), add(J['fe'], af), add(J['fh'], af),
            add(J['nk'], on), add(J['na'], on), add(J['nt'], on),
            add(J['fk'], of), add(J['fa'], of), add(J['ft'], of)]

# ---------- the in-between solver (mirrored in Swift) ----------
PLANT = 2.0        # an end joint that moves less than this between key poses stays planted
FLOOR = 86.0       # end joints lower than this (larger y) count as touching the floor
TOE_FLOOR = 89.8   # lowest a toe may go
LIFT = 4.0         # how high a stepping foot or hand is lifted mid-step

def blend(A, B, u, frontal, ground=True):
    J = {'hip': lerp(A['hip'], B['hip'], u)}
    def bone(parent_pt_a, parent_pt_b, parent_now, child):
        da, db = sub(A[child], parent_pt_a), sub(B[child], parent_pt_b)
        L = length(da) + (length(db) - length(da)) * u
        return add(parent_now, mul(slerp(norm(da), norm(db), u), L))
    J['neck'] = bone(A['hip'], B['hip'], J['hip'], 'neck')
    J['head'] = bone(A['neck'], B['neck'], J['neck'], 'head')
    for side, kind, mid, end, tip in LIMBS:
        ra, rb, r = limb_root(A, side, kind, frontal), limb_root(B, side, kind, frontal), limb_root(J, side, kind, frontal)
        J[mid] = bone(ra, rb, r, mid)
        J[end] = bone(A[mid], B[mid], J[mid], end)
        l1 = length(sub(A[mid], ra)) + (length(sub(B[mid], rb)) - length(sub(A[mid], ra))) * u
        l2 = length(sub(A[end], A[mid])) + (length(sub(B[end], B[mid])) - length(sub(A[end], A[mid]))) * u
        moved = length(sub(A[end], B[end]))
        grounded = (A[end][1] > FLOOR and B[end][1] > FLOOR) or \
            (tip is not None and A[tip][1] > FLOOR and B[tip][1] > FLOOR)
        if moved < PLANT or grounded:
            target = lerp(A[end], B[end], u)
            if moved >= PLANT:
                target = add(target, (0.0, -LIFT * math.sin(math.pi * u), 0.0))
            # Bend the way the key poses bend, so a straightening knee never flips.
            pa = sub(A[mid], lerp(ra, A[end], 0.5))
            pb = sub(B[mid], lerp(rb, B[end], 0.5))
            pole = add(lerp(pa, pb, u), mul(sub(J[mid], lerp(r, J[end], 0.5)), 0.25))
            J[mid], J[end] = ik(r, target, l1, l2, pole)
        if tip:
            ta, tb = sub(A[tip], A[end]), sub(B[tip], B[end])
            if length(sub(A[tip], B[tip])) < PLANT and moved < PLANT:
                J[tip] = lerp(A[tip], B[tip], u)
            else:
                Lt = length(ta) + (length(tb) - length(ta)) * u
                J[tip] = add(J[end], mul(slerp(norm(ta), norm(tb), u), Lt))
            # A toe that rests on the floor in both key poses never sinks below it.
            if A[tip][1] > FLOOR and B[tip][1] > FLOOR:
                cap = max(A[tip][1], B[tip][1])
            else:
                cap = TOE_FLOOR if ground else 1e9
            if J[tip][1] > cap:
                J[tip] = (J[tip][0], cap, J[tip][2])
    return J

def smoother(t): return t * t * t * (t * (t * 6 - 15) + 10)

def ease(t, motion):
    if motion == 'flow':
        return 0.65 * t + 0.35 * (0.5 - 0.5 * math.cos(math.pi * t))
    if motion == 'hold':
        return 0.5 - 0.5 * math.cos(math.pi * t)
    dwell = 0.12
    return 0.0 if t < dwell else smoother((t - dwell) / (1 - dwell))

def sample(frames, beats, motion, frontal, time, segment, ground=True):
    """The pose at `time` seconds; frames are joint dicts."""
    n = len(frames)
    if n == 1:
        return frames[0]
    total = sum(beats) * segment
    t = time % total
    i = 0
    while t >= beats[i] * segment and i < n - 1:
        t -= beats[i] * segment
        i += 1
    f = min(t / (beats[i] * segment), 1.0)
    return blend(frames[i], frames[(i + 1) % n], ease(f, motion), frontal, ground)
