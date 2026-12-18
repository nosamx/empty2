"""Pose-building helpers: place the trunk, then solve arms and legs to contact points."""
from rig import *

GROUND_ANKLE = 88.0   # ankle height with the foot flat
HAND_FLOOR = 89.4     # middle of a hand resting on the floor
KNEE_FLOOR = 88.8
ELBOW_FLOOR = 88.9
BACK_FLOOR = 86.3     # hip / shoulder line when lying on the back or front
HEAD_FLOOR = 84.9

FWD, BACK, UP, DOWN, OUT, IN = (1, 0, 0), (-1, 0, 0), (0, -1, 0), (0, 1, 0), (0, 0, 1), (0, 0, -1)

def v(*a):
    return norm(tuple(float(x) for x in a))

class Pose:
    def __init__(self, hip, torso=-90.0, head=None, tilt=0.0, frontal=False, neck=None):
        self.frontal = frontal
        self.J = {}
        self.J['hip'] = P(*hip)
        if neck is not None:
            self.J['neck'] = P(*neck)
        else:
            self.J['neck'] = at(self.J['hip'], torso, TOR, tilt)
        d = norm(sub(self.J['neck'], self.J['hip']))
        if head is None:
            self.J['head'] = add(self.J['neck'], mul(d, HD))
        elif isinstance(head, tuple):
            self.J['head'] = add(self.J['neck'], mul(norm(head), HD))
        else:
            self.J['head'] = at(self.J['neck'], head, HD)

    def root(self, side, kind):
        return limb_root(self.J, side, kind, self.frontal)

    # ----- arms -----
    def arm(self, side, hand=None, angles=None, pole=BACK, tilt=(0, 0)):
        r = self.root(side, 'arm')
        if hand is not None:
            hand = P(*hand)
            e, h = ik(r, hand, UA, FA, pole)
            self._check(side + 'h', h, hand)
        else:
            e = at(r, angles[0], UA, tilt[0])
            h = at(e, angles[1], FA, tilt[1])
        self.J[side + 'e'], self.J[side + 'h'] = e, h
        return self

    def arms(self, **k):
        return self.arm('n', **k).arm('f', **k)

    # ----- legs -----
    def leg(self, side, ankle=None, angles=None, pole=FWD, toe=None, foot=None, tilt=(0, 0)):
        """toe: absolute toe point; foot: toe direction angle (deg) or a 3D direction."""
        r = self.root(side, 'leg')
        if ankle is not None:
            ankle = P(*ankle)
            k, a = ik(r, ankle, TH, SH, pole)
            self._check(side + 'a', a, ankle)
        else:
            k = at(r, angles[0], TH, tilt[0])
            a = at(k, angles[1], SH, tilt[1])
        if toe is not None:
            t = add(a, mul(norm(sub(P(*toe), a)), FT))
        elif foot is None:
            t = add(a, mul(v(8.5, 1.5, 0) if not self.frontal else v(0, 1.2, 8.5), FT))
        elif isinstance(foot, tuple):
            t = add(a, mul(norm(foot), FT))
        else:
            t = at(a, foot, FT)
        self.J[side + 'k'], self.J[side + 'a'], self.J[side + 't'] = k, a, t
        return self

    def legs(self, **k):
        return self.leg('n', **k).leg('f', **k)

    def _check(self, name, got, want):
        miss = length(sub(got, want))
        if miss > 0.8:
            import traceback
            line = [f'{fr.filename.split("/")[-1]}:{fr.lineno}' for fr in traceback.extract_stack() if '/ex_' in fr.filename]
            print(f'  ! {name} misses by {miss:.1f} at {line}')

    def copy(self):
        q = Pose.__new__(Pose)
        q.frontal, q.J = self.frontal, dict(self.J)
        return q

    def moved(self, dx=0.0, dy=0.0, dz=0.0, only=None):
        q = self.copy()
        for k in (only or q.J):
            q.J[k] = add(q.J[k], (dx, dy, dz))
        return q

def mirror_x(J, cx=50.0):
    return {k: (2 * cx - p[0], p[1], p[2]) for k, p in J.items()}

def swap_sides(J):
    s = {}
    for k, p in J.items():
        if k[0] in 'nf' and len(k) == 2:
            s[('f' if k[0] == 'n' else 'n') + k[1]] = p
        else:
            s[k] = p
    return s

def rotate_xy(J, deg, cx, cy):
    r = math.radians(deg)
    c, s = math.cos(r), math.sin(r)
    return {k: (cx + (p[0] - cx) * c - (p[1] - cy) * s, cy + (p[0] - cx) * s + (p[1] - cy) * c, p[2]) for k, p in J.items()}

def lowest(J, keys):
    return max(J[k][1] for k in keys)

def drop_to(J, keys, y):
    """Shift a pose vertically so the lowest of `keys` sits at y."""
    d = y - lowest(J, keys)
    return {k: (p[0], p[1] + d, p[2]) for k, p in J.items()}
