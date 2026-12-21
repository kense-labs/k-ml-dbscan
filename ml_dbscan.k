namespace ml_dbscan;

import std;
import math;
import .internal.ml_dbscan_core;

struct DbscanResult {
    ok:          bool    = false,
    rc:          i64     = 0,
    clusters:    i64     = 0,
    noise_count: i64     = 0,
    labels:      i64[16] = [-1; 16],
}

inline fn dbscan_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid sample count (1..16), eps, or min_pts";
}

inline fn density_groups(xs: const f64[:], eps: f64, min_pts: i64) -> DbscanResult {
    let n = xs.len;
    if n < 1 || n > 16 || eps <= 0.0 || min_pts < 1 {
        return DbscanResult { ok: false, rc: 1, .. };
    }
    var lx: f64[16] = [0.0; 16];
    for i in 0..n { lx[i & 15] = xs[i]; }
    var out = DbscanResult { ok: true, rc: 0, .. };
    var visited:  bool[16] = [false; 16];
    var in_queue: bool[16] = [false; 16];
    var queue:    i64[16]  = [0; 16];
    var cid:      i64      = 0;
    for i in 0..n {
        let ii = i & 15;
        if visited[ii] { continue; }
        visited[ii] = true;
        if ml_dbscan_core::count_neighbors(lx, n, ii, eps) < min_pts {
            out.labels[ii] = -1;
            continue;
        }
        out.labels[ii] = cid;
        in_queue[ii] = true;
        var head: i64 = 0;
        var tail: i64 = 0;
        let xi = lx[ii];
        for j in 0..n {
            let jj = j & 15;
            if jj != ii && !in_queue[jj] && abs(xi - lx[jj]) <= eps {
                queue[tail & 15] = jj;
                in_queue[jj] = true;
                tail += 1;
            }
        }
        while head < tail {
            let p = queue[head & 15] & 15;
            head += 1;
            if !visited[p] {
                visited[p] = true;
                if ml_dbscan_core::count_neighbors(lx, n, p, eps) >= min_pts {
                    let xp = lx[p];
                    for q in 0..n {
                        let qq = q & 15;
                        if !in_queue[qq] && abs(xp - lx[qq]) <= eps && tail < 16 {
                            queue[tail & 15] = qq;
                            in_queue[qq] = true;
                            tail += 1;
                        }
                    }
                }
            }
            if out.labels[p] == -1 { out.labels[p] = cid; }
        }
        cid += 1;
    }
    out.clusters = cid;
    for i in 0..n {
        if out.labels[i] == -1 { out.noise_count += 1; }
    }
    return out;
}
