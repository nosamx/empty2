"""Writes HIITTimer/FigureLibrary.swift from the authored exercises."""
import sys
from rig import NAMES
import ex_stand, ex_floor, ex_front
ALL = {}
for m in (ex_stand, ex_floor, ex_front):
    ALL.update(m.EX)
assert len(ALL) == 61, len(ALL)

def num(x):
    s = f'{x:.2f}'.rstrip('0').rstrip('.')
    return '0' if s in ('-0', '') else s

out = ['''// Generated from the pose scripts: key poses for every exercise animation.
// Each frame lists 13 joints as x, y on a 100x100 grid (y down, the floor at 91):
// head, neck, hip, far elbow, far hand, near elbow, near hand,
// far knee, far ankle, far toe, near knee, near ankle, near toe.
// `depth` gives each joint's distance toward the camera in the same units.
// Bone lengths follow adult proportions; in-betweens are solved in FigureView.swift.
import CoreGraphics

enum FigureMotion {
    /// Pause briefly at each key pose, then move with smooth acceleration.
    case reps
    /// Keep moving through the key poses, for running and other cycles.
    case flow
    /// Slow, even drift for held positions and stretches.
    case hold
}

struct FigureAnimation {
    var segment: Double
    var showsGround = true
    var frames: [[CGFloat]]
    var props: [[CGFloat]] = []
    /// Drawn facing the camera, so shoulders and hips spread sideways.
    var frontal = false
    var depth: [[CGFloat]] = []
    /// Relative length of the move from each key pose to the next.
    var beats: [Double] = []
    var motion: FigureMotion = .reps
    /// The key pose used for still thumbnails.
    var thumb = 1
}

enum FigureLibrary {''']
for key in sorted(ALL):
    a = ALL[key]
    fr = a['frames']
    lines = [f'    static let {key} = FigureAnimation(', f'        segment: {a["segment"]},']
    if not a['ground']:
        lines.append('        showsGround: false,')
    lines.append('        frames: [')
    for J in fr:
        lines.append('            [' + ', '.join(num(c) for n in NAMES for c in J[n][:2]) + '],')
    lines.append('        ],')
    if a['props']:
        lines.append('        props: [' + ', '.join('[' + ', '.join(num(c) for c in p) + ']' for p in a['props']) + '],')
    if a['frontal']:
        lines.append('        frontal: true,')
    if any(abs(J[n][2]) > 0.005 for J in fr for n in NAMES):
        lines.append('        depth: [')
        for J in fr:
            lines.append('            [' + ', '.join(num(J[n][2]) for n in NAMES) + '],')
        lines.append('        ],')
    if any(b != 1.0 for b in a['beats']):
        lines.append('        beats: [' + ', '.join(str(b) for b in a['beats']) + '],')
    if a['motion'] != 'reps':
        lines.append(f'        motion: .{a["motion"]},')
    thumb = min(a['thumb'], len(fr) - 1)
    if thumb != 1:
        lines.append(f'        thumb: {thumb},')
    lines[-1] = lines[-1].rstrip(',')
    lines.append('    )')
    lines.append('')
    out += lines
out[-1] = '}'
open(sys.argv[1], 'w').write('\n'.join(out) + '\n')
print('wrote', len(ALL), 'animations')
