"""Calibrate model.py against SCALE-Sim on small matmuls (where SCALE-Sim runs),
then validate. Fits per-tile overhead (rc, c) per dataflow via least squares and
writes calibration.json. Run inside the scalesim venv."""
import subprocess, os, tempfile, math, json
import numpy as np
import model

HERE = os.path.dirname(os.path.abspath(__file__))
CFG_TMPL = open(os.path.join(HERE, "configs", "smoke_16x16_ws.cfg")).read()

# Small calibration grid (fits in SCALE-Sim memory): vary M, N, K, array size, dataflow.
ARRS = [16, 32]
DFS = ["ws", "os"]
SHAPES = [(64, 64, 64), (128, 64, 64), (64, 128, 64), (64, 64, 128),
          (128, 128, 128), (256, 64, 64)]

def run_scalesim(M, N, K, R, df, wd):
    cfg = CFG_TMPL
    cfg = cfg.replace("ArrayHeight:    16", f"ArrayHeight:    {R}")
    cfg = cfg.replace("ArrayWidth:     16", f"ArrayWidth:     {R}")
    cfg = cfg.replace("Dataflow : ws", f"Dataflow : {df}")
    cfg = cfg.replace("run_name = smoke_16x16_ws", "run_name = cal")
    cf = os.path.join(wd, "cal.cfg"); open(cf, "w").write(cfg)
    tf = os.path.join(wd, "cal.topo.csv")
    open(tf, "w").write(f"Layer, M, N, K,\ncal, {M}, {N}, {K},\n")
    subprocess.run(["python3", "-m", "scalesim.scale", "-c", cf, "-t", tf,
                    "-p", wd, "-i", "gemm"], capture_output=True, timeout=300)
    rpt = os.path.join(wd, "cal", "COMPUTE_REPORT.csv")
    line = open(rpt).read().splitlines()[1]
    return int(line.split(",")[1].strip())  # Total Cycles

def main():
    data = []
    with tempfile.TemporaryDirectory() as wd:
        for df in DFS:
            for R in ARRS:
                for (M, N, K) in SHAPES:
                    import shutil
                    d = os.path.join(wd, "run"); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
                    cyc = run_scalesim(M, N, K, R, df, d)
                    data.append((M, N, K, R, df, cyc))
                    print(f"  scalesim {df} {R}x{R} {M}x{N}x{K} -> {cyc} cycles")

    coeffs = {}
    for df in DFS:
        # per_tile_actual = cyc/(rf*cf); fit per_tile - stream = rc*(R+C)/2 + c
        A, y = [], []
        for (M, N, K, R, df2, cyc) in data:
            if df2 != df: continue
            rf, cf, stream = model.folds(M, N, K, R, R, df)
            per_tile = cyc / (rf * cf)
            A.append([R, 1.0]); y.append(per_tile - stream)  # (R+C)/2 = R for square
        A = np.array(A); y = np.array(y)
        sol, *_ = np.linalg.lstsq(A, y, rcond=None)
        coeffs[df] = {"rc": float(sol[0]), "c": float(sol[1])}

    json.dump(coeffs, open(os.path.join(HERE, "calibration.json"), "w"), indent=2)
    print("\ncalibration:", coeffs)

    # validation: predicted vs actual
    print("\n=== validation (predicted vs SCALE-Sim actual) ===")
    errs = []
    for (M, N, K, R, df, cyc) in data:
        pred = model.cycles(M, N, K, R, R, df, coeffs)
        e = 100.0 * (pred - cyc) / cyc
        errs.append(abs(e))
        print(f"  {df} {R}x{R} {M}x{N}x{K}: actual {cyc}, pred {pred:.0f}, err {e:+.1f}%")
    print(f"\nmean abs error: {np.mean(errs):.2f}%, max: {np.max(errs):.2f}%")

if __name__ == "__main__":
    main()
