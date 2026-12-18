# Exercise pose scripts

These scripts author every exercise animation and write `HIITTimer/FigureLibrary.swift`.

- `rig.py`: body proportions, two-bone IK and the in-between solver (mirrored in `HIITTimer/FigureView.swift`).
- `build.py`: helpers that place the trunk, then solve arms and legs to contact points (hands on the floor, feet planted).
- `ex_stand.py`, `ex_floor.py`, `ex_front.py`: the exercises, grouped by how they are viewed.
- `emit.py`: writes the Swift file.

Regenerate after editing a pose:

```sh
cd tools/poses && python3 emit.py ../../HIITTimer/FigureLibrary.swift
```
