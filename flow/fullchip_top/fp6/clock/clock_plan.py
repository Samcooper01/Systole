#!/usr/bin/env python3
"""2026-11-17, chip top (fp6): geometry of the hand-built clock distribution. Called by clock/pre_cts_v2.tcl.

  clock_plan.py plan_in.tsv plan_out.tsv [plan.png]

Input (written by pre_cts_v2.tcl, database units): the core box, every macro box, the source point of each feed tree
(the clock port, or a clock gate's AND cell), fixed targets of each feed tree (macro clock pins, the clock gates),
and the position of every register of each register tree with the feed tree its groups hang on.

Two jobs.
1. Register groups. A set of registers is cut in two while (a) its bounding box overlaps a macro by more than OV in
   both directions: cut along the macro edge that splits the set most evenly; or (b) its bounding box is longer than
   WMAX: cut at the median of the longer side. The clock tree synthesizer builds one tree over the bounding box of
   a net's sinks, so a group built this way gives it no macro to put a buffer on. Each group's buffer goes at the
   register nearest the group's centroid, and becomes a target of the feed tree.
2. Feed trees. The die is a grid of G um cells; a cell within MARGIN of a macro is closed. Cheapest paths from the
   source to every target (cells on a "highway" line every HWY cells cost 1, the rest OFF, so paths gather on shared
   lines) are merged into a tree. Repeaters are then placed from the leaves up so that no repeater drives more than
   LMAX um of wire, a pin counting as PINEQ um.

Output: group <tree> <k> <x> <y> <registers>; assign <tree> <k of register 0> <k of register 1> ...;
feed <feedtree> <id> <parent id or -1> <x> <y> (parents before children; id 0 sits on the source);
pin <feedtree> <name> <id of the repeater that drives it>.
"""
import sys, heapq
import numpy as np

G, MARGIN, HWY, OFF = 5.0, 5.0, 30, 1.5
LMAX, PINEQ = 200.0, 20.0
WMAX, OV, NMIN = 300.0, 10.0, 16
CELL_PS, WIRE_PS = 19.0, 6.6e-4   # measured on this top: one BUFx24 stage, and ps per um squared of bare M7 wire


def read_plan(path):
    d = dict(dbu=1000.0, core=None, macros=[], src={}, tgt={}, regs={}, regft={})
    for line in open(path):
        f = line.split()
        if not f:
            continue
        k = f[0]
        if k == "dbu":
            d["dbu"] = float(f[1])
        elif k == "core":
            d["core"] = [int(v) / d["dbu"] for v in f[1:5]]
        elif k == "macro":
            d["macros"].append((f[1],) + tuple(int(v) / d["dbu"] for v in f[2:6]))
        elif k == "src":
            d["src"][f[1]] = (int(f[2]) / d["dbu"], int(f[3]) / d["dbu"])
        elif k == "tree":
            d["regft"][f[1]] = f[2]
        elif k == "tgt":
            d["tgt"].setdefault(f[1], []).append((f[2], int(f[3]) / d["dbu"], int(f[4]) / d["dbu"]))
        elif k == "reg":
            d["regs"].setdefault(f[1], []).append((int(f[2]) / d["dbu"], int(f[3]) / d["dbu"]))
    return d


def make_groups(x, y, macros):
    """Returns (group id per register, list of (x, y, count, bounding box) per group)."""
    gid = np.full(len(x), -1, dtype=np.int64)
    groups = []
    stack = [np.arange(len(x))]
    while stack:
        idx = stack.pop()
        xs, ys = x[idx], y[idx]
        x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
        cut = None
        if len(idx) > NMIN:
            best = 0
            for (_, mx0, my0, mx1, my1) in macros:
                if min(x1, mx1) - max(x0, mx0) > OV and min(y1, my1) - max(y0, my0) > OV:
                    for axis, c in ((0, mx0), (0, mx1), (1, my0), (1, my1)):
                        v = xs if axis == 0 else ys
                        nl = int((v < c).sum())
                        s = min(nl, len(idx) - nl)
                        if s > best:
                            best, cut = s, (axis, c)
        if cut is None and len(idx) > 1 and max(x1 - x0, y1 - y0) > WMAX:
            axis = 0 if (x1 - x0) >= (y1 - y0) else 1
            v = xs if axis == 0 else ys
            c = float(np.median(v))
            if not (v < c).any():                     # many registers exactly on the median
                c = (v.min() + v.max()) / 2.0
            cut = (axis, c)
        if cut is None:
            cx, cy = xs.mean(), ys.mean()
            j = int(np.argmin((xs - cx) ** 2 + (ys - cy) ** 2))
            gid[idx] = len(groups)
            groups.append((float(xs[j]), float(ys[j]), len(idx), (x0, y0, x1, y1)))
        else:
            v = xs if cut[0] == 0 else ys
            stack.append(idx[v >= cut[1]])
            stack.append(idx[v < cut[1]])
    return gid, groups


class Grid:
    def __init__(self, core, macros):
        self.x0, self.y0 = core[0], core[1]
        self.nx = int((core[2] - core[0]) // G)
        self.ny = int((core[3] - core[1]) // G)
        cx = self.x0 + (np.arange(self.nx) + 0.5) * G
        cy = self.y0 + (np.arange(self.ny) + 0.5) * G
        free = np.ones((self.nx, self.ny), dtype=bool)
        for (_, mx0, my0, mx1, my1) in macros:
            ix = (cx > mx0 - MARGIN) & (cx < mx1 + MARGIN)
            iy = (cy > my0 - MARGIN) & (cy < my1 + MARGIN)
            free[np.ix_(ix, iy)] = False
        self.free = free
        hw = np.zeros((self.nx, self.ny), dtype=bool)
        hw[::HWY, :] = True
        hw[:, ::HWY] = True
        self.cost = np.where(hw, 1.0, OFF)

    def cell(self, x, y):
        i = min(max(int((x - self.x0) // G), 0), self.nx - 1)
        j = min(max(int((y - self.y0) // G), 0), self.ny - 1)
        return i, j

    def xy(self, u):
        i, j = divmod(u, self.ny)
        return self.x0 + (i + 0.5) * G, self.y0 + (j + 0.5) * G

    def nearest(self, x, y, ok):
        """The cell nearest (x, y) for which ok(cell index) holds, searching rings of growing radius."""
        i0, j0 = self.cell(x, y)
        best = None
        for r in range(0, 200):
            for i in range(i0 - r, i0 + r + 1):
                for j in ((j0 - r, j0 + r) if abs(i - i0) < r else range(j0 - r, j0 + r + 1)):
                    if 0 <= i < self.nx and 0 <= j < self.ny and ok(i * self.ny + j):
                        cx, cy = self.xy(i * self.ny + j)
                        d = abs(cx - x) + abs(cy - y)
                        if best is None or d < best[0]:
                            best = (d, i * self.ny + j)
            if best is not None and best[0] <= (r + 1) * G:
                return best[1], best[0]
        raise SystemExit("clock_plan: no usable cell within 1 mm of (%.1f, %.1f)" % (x, y))

    def dijkstra(self, s):
        nx, ny = self.nx, self.ny
        fr = self.free.ravel().tolist()
        cost = self.cost.ravel().tolist()
        INF = float("inf")
        dist = [INF] * (nx * ny)
        par = [-1] * (nx * ny)
        dist[s] = 0.0
        heap = [(0.0, s)]
        while heap:
            d, u = heapq.heappop(heap)
            if d > dist[u]:
                continue
            j = u % ny
            for v in (u - ny, u + ny, u - 1 if j > 0 else -1, u + 1 if j < ny - 1 else -1):
                if 0 <= v < nx * ny and fr[v]:
                    nd = d + cost[v]
                    if nd < dist[v]:
                        dist[v] = nd
                        par[v] = u
                        heapq.heappush(heap, (nd, v))
        return dist, par


def feed_tree(grid, field, src, targets):
    """targets: (name, x, y). Returns (buffers [(id, parent, x, y)], pins {name: id}, stats, edges for the picture)."""
    dist, par, s = field
    INF = float("inf")
    children = {s: []}
    links = []
    pins = {}                                    # cell -> [(name, extra wire to the true position)]
    for (name, x, y) in targets:
        u, off = grid.nearest(x, y, lambda c: dist[c] < INF)
        pins.setdefault(u, []).append((name, off))
        while u not in children:                 # walk up until the path joins the tree; each cell is linked once
            children[u] = []
            links.append((par[u], u))
            u = par[u]
    for (p, u) in links:
        children[p].append(u)
    # repeaters, leaves first: load[c] is the wire plus pin budget hanging on the net that reaches cell c
    order, stack = [], [s]
    while stack:
        u = stack.pop()
        order.append(u)
        stack.extend(children[u])
    load, buffered = {}, {s}
    for u in reversed(order):
        own = sum(PINEQ + off for (_, off) in pins.get(u, []))
        kids = sorted(children[u], key=lambda c: -load[c])
        total = own + sum(load[c] + G for c in kids)
        for c in kids:
            if total <= LMAX:
                break
            total -= load[c] + G
            total += G + PINEQ
            buffered.add(c)
        load[u] = total
    ids, bufs, pin_of, edges = {}, [], {}, []
    depth, est = {}, {}
    worst_net = 0.0
    stack = [(s, -1, 0.0, 0, 0.0)]               # cell, driving repeater id, wire since it, stages, estimated ps
    while stack:
        u, drv, wire, stages, ps = stack.pop()
        if u in buffered:
            if drv >= 0:
                ps += WIRE_PS * wire * wire
            ps += CELL_PS
            ids[u] = len(bufs)
            x, y = grid.xy(u)
            bufs.append((ids[u], drv, x, y))
            drv, wire, stages = ids[u], 0.0, stages + 1
        for (name, off) in pins.get(u, []):
            pin_of[name] = drv
            depth[name] = stages
            est[name] = ps + WIRE_PS * (wire + off) ** 2
        for c in children[u]:
            edges.append((grid.xy(u), grid.xy(c)))
            stack.append((c, drv, wire + G, stages, ps))
    worst_net = max(load[c] for c in buffered)
    stats = dict(buffers=len(bufs), wire=len(children) * G, worst_net=worst_net,
                 max_stages=max(depth.values()), min_ps=min(est.values()), max_ps=max(est.values()), est=est)
    return bufs, pin_of, stats, edges


def main():
    inp, outp = sys.argv[1], sys.argv[2]
    png = sys.argv[3] if len(sys.argv) > 3 else None
    d = read_plan(inp)
    dbu = d["dbu"]
    out = []
    drawn = {}
    for tr, pts in d["regs"].items():
        a = np.array(pts)
        gid, groups = make_groups(a[:, 0], a[:, 1], d["macros"])
        ft = d["regft"][tr]
        for k, (x, y, n, _) in enumerate(groups):
            out.append("group %s %d %d %d %d" % (tr, k, round(x * dbu), round(y * dbu), n))
            d["tgt"].setdefault(ft, []).append(("%s_%d" % (tr, k), x, y))
        out.append("assign %s %s" % (tr, " ".join(map(str, gid.tolist()))))
        sizes = sorted(g[2] for g in groups)
        print("CLOCK PLAN: %-6s %7d registers in %4d groups (%d to %d registers, median %d)"
              % (tr, len(pts), len(groups), sizes[0], sizes[-1], sizes[len(sizes) // 2]))
        dirty = 0
        for (_, _, n, (x0, y0, x1, y1)) in groups:
            if any(min(x1, m[3]) - max(x0, m[1]) > OV and min(y1, m[4]) - max(y0, m[2]) > OV for m in d["macros"]):
                dirty += 1
                if n > NMIN:
                    raise SystemExit("clock_plan: a group of %d registers still covers a macro" % n)
        wide = max(max(g[3][2] - g[3][0], g[3][3] - g[3][1]) for g in groups)
        print("CLOCK PLAN: %-6s widest group box %.0f um; %d groups of at most %d registers still touch a macro box"
              % (tr, wide, dirty, NMIN))
        drawn[tr] = (a, gid, groups)
    grid = Grid(d["core"], d["macros"])
    fields, all_edges, all_bufs = {}, {}, {}
    for ft, (sx, sy) in d["src"].items():
        s, _ = grid.nearest(sx, sy, lambda c: grid.free.flat[c])
        if s not in fields:
            dist, par = grid.dijkstra(s)
            fields[s] = (dist, par, s)
        bufs, pin_of, st, edges = feed_tree(grid, fields[s], (sx, sy), d["tgt"][ft])
        for (i, p, x, y) in bufs:
            out.append("feed %s %d %d %d %d" % (ft, i, p, round(x * dbu), round(y * dbu)))
        for name, i in pin_of.items():
            out.append("pin %s %s %d" % (ft, name, i))
        late = max(st["est"], key=st["est"].get)
        print("CLOCK PLAN: feed %-5s %4d targets, %4d repeaters, %7.0f um of wire, heaviest net %.0f um, at most %d stages, "
              "estimated delay to a target %.0f to %.0f ps (latest: %s)"
              % (ft, len(d["tgt"][ft]), st["buffers"], st["wire"], st["worst_net"], st["max_stages"], st["min_ps"], st["max_ps"], late))
        all_edges[ft], all_bufs[ft] = edges, bufs
    open(outp, "w").write("\n".join(out) + "\n")
    print("CLOCK PLAN DONE: %s" % outp)
    if png:
        try:
            import matplotlib
            matplotlib.use("Agg")
            import matplotlib.pyplot as plt
            from matplotlib.collections import LineCollection
            fig, ax = plt.subplots(figsize=(20, 15.5))
            for (name, x0, y0, x1, y1) in d["macros"]:
                ax.add_patch(plt.Rectangle((x0, y0), x1 - x0, y1 - y0, fc="#d9d9d9", ec="#808080", lw=0.6))
                if (x1 - x0) > 90:
                    ax.text((x0 + x1) / 2, (y0 + y1) / 2, name, ha="center", va="center", fontsize=7, color="#404040")
            rng = np.random.default_rng(7)
            for tr, (a, gid, groups) in drawn.items():
                col = rng.random((len(groups), 3)) * 0.8
                step = max(1, len(a) // 60000)
                ax.scatter(a[::step, 0], a[::step, 1], s=0.3, c=col[gid[::step]], linewidths=0)
                for (_, _, _, (x0, y0, x1, y1)) in groups:
                    ax.add_patch(plt.Rectangle((x0, y0), max(x1 - x0, 1), max(y1 - y0, 1), fc="none", ec="#000000", lw=0.25))
            colors = dict(mesh="#d62728", trunk="#1f77b4", proc="#2ca02c", dbg="#ff7f0e")
            for ft, edges in all_edges.items():
                ax.add_collection(LineCollection(edges, colors=colors.get(ft, "k"), linewidths=1.1, label="feed tree %s" % ft))
                b = np.array([(x, y) for (_, _, x, y) in all_bufs[ft]])
                ax.scatter(b[:, 0], b[:, 1], s=7, c=colors.get(ft, "k"), marker="s", zorder=5)
            ax.set_xlim(0, d["core"][2] + 10)
            ax.set_ylim(0, d["core"][3] + 10)
            ax.set_aspect("equal")
            ax.legend(loc="center", fontsize=9)
            ax.set_title("fp6 chip top clock plan: register groups (boxes), hand-built feed trees (lines), repeaters (squares); um")
            fig.savefig(png, dpi=110, bbox_inches="tight")

        except Exception as e:
            print("CLOCK PLAN: picture skipped (%s)" % e)

if __name__ == "__main__":
    main()
