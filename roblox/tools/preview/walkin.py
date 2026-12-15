# Walk-in check: from outside each building's front, can a player-sized body (2 wide, 5 tall, steps up to 2.1)
# reach the place marker, and how much floor inside the building can it reach?
import json, re, sys
import numpy as np
from collections import deque
parts = [p for p in json.load(open(sys.argv[1])) if p.get('cc', True)]
places = json.load(open(sys.argv[1] + '.places.json'))
import os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src', 'shared') + '/'
cat = open(root + 'TycoonCatalog.luau').read()
ups = {m[0]: m for m in re.findall(r'up\("(\w+)", "[^"]*", "[^"]*", \d+, [^,]+, "\w+", (-?[\d.]+), (-?[\d.]+), (-?[\d.]+), ([\d.]+), ([\d.]+), ([\d.]+)\)', cat)}
pl = open(root + 'Places.luau').read()
bld = dict(re.findall(r'id = "(\w+)", name = "[^"]*", building = "(\w+)"', pl))
S, F = 0.5, 1.5
ys = np.arange(-1, 14, 0.25)
ok_all = True
for mk in places:
    u = ups[bld[mk['id']]]
    cx, cz, hw, hd = float(u[1]), float(u[2]), float(u[4]) * F / 2, float(u[5]) * F / 2
    x0, x1, z0, z1 = cx - hw - 10, cx + hw + 10, cz - hd - 10, cz + hd + 10
    xs = np.arange(x0, x1, S) + S / 2; zs = np.arange(z0, z1, S) + S / 2
    X, Z, Y = np.meshgrid(xs, zs, ys, indexing='ij')
    occ = np.zeros(X.shape, bool)
    for p in parts:
        c = np.array(p['p']); s = np.array(p['s']) / 2; r = np.array(p['r']).reshape(3, 3)
        ext = np.abs(r) @ s
        if c[0] + ext[0] < x0 or c[0] - ext[0] > x1 or c[2] + ext[2] < z0 or c[2] - ext[2] > z1 or c[1] - ext[1] > 14:
            continue
        d = np.stack([X - c[0], Y - c[1], Z - c[2]], -1)
        loc = d @ r  # local coords (columns of r are axes)
        occ |= np.all(np.abs(loc) <= s + 0.01, -1)
    nx, nz, ny = occ.shape
    H5 = int(5 / 0.25)
    # standable level per cell: lowest y index with solid below and 5 studs clear above
    lvl = np.full((nx, nz), -1)
    for i in range(nx):
        for j in range(nz):
            col = occ[i, j]
            for k in range(1, ny - H5):
                if col[k - 1] and not col[k:k + H5].any():
                    lvl[i, j] = k; break
    def clear(i, j, k):
        a, b = max(0, i - 2), max(0, j - 2)
        # the cell itself is clear from the feet up; the body round it (1 stud each way) above step height
        return not occ[i, j, k:k + H5].any() and not occ[a:i + 3, b:j + 3, k + 9:k + H5].any()
    si, sj = int((cx - x0) / S), int((cz - hd - 6 - z0) / S)
    seen = np.zeros((nx, nz), bool); q = deque([(si, sj)]); seen[si, sj] = True
    while q:
        i, j = q.popleft()
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            a, b = i + di, j + dj
            if 2 <= a < nx - 2 and 2 <= b < nz - 2 and not seen[a, b] and lvl[a, b] >= 0:
                if (lvl[a, b] - lvl[i, j]) * 0.25 <= 2.1 and clear(a, b, lvl[a, b]):
                    seen[a, b] = True; q.append((a, b))
    mi, mj = int((mk['p'][0] - x0) / S), int((mk['p'][2] - z0) / S)
    near = seen[max(0, mi - 6):mi + 7, max(0, mj - 6):mj + 7].any()  # within 3 studs of the marker
    ii, jj = int(10 / S), int(10 / S)
    inside = seen[ii:nx - ii, jj:nz - jj].sum() * S * S
    flag = '[OK]' if near and inside >= 120 else '[!]'
    if flag == '[!]': ok_all = False
    print(f"{flag} {mk['id']:12s} marker reachable: {near}  walkable floor inside: {inside:.0f} sq studs")
print('[OK] all walk-in' if ok_all else '[!] some places fail')
