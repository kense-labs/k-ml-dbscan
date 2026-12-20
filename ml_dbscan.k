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

fn dbscan_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid sample count (1..16), eps, or min_pts";
}

fn density_groups(xs: const f64[:], eps: f64, min_pts: i64) -> DbscanResult {
    let n = xs.len;
    if n < 1 || n > 16 || eps <= 0.0 || min_pts < 1 {
        return DbscanResult { ok: false, rc: 1, .. };
    }
    var out = DbscanResult { ok: true, rc: 0, .. };
    var visited:  bool[16] = [false; 16];
    var in_queue: bool[16] = [false; 16];
    var queue:    i64[16]  = [0; 16];
    var cid:      i64      = 0;
    for i in 0..n {
        if visited[i] { continue; }
        visited[i] = true;
        if ml_dbscan_core::count_neighbors(xs, n, i, eps) < min_pts {
            out.labels[i] = -1;
            continue;
        }
        out.labels[i] = cid;
        in_queue[i] = true;
        var head: i64 = 0;
        var tail: i64 = 0;
        for j in 0..n {
            if j != i && !in_queue[j] && abs(xs[i] - xs[j]) <= eps {
                queue[tail] = j;
                in_queue[j] = true;
                tail += 1;
            }
        }
        while head < tail {
            let p = queue[head];
            head += 1;
            if !visited[p] {
                visited[p] = true;
                if ml_dbscan_core::count_neighbors(xs, n, p, eps) >= min_pts {
                    for q in 0..n {
                        if !in_queue[q] && abs(xs[p] - xs[q]) <= eps && tail < 16 {
                            queue[tail] = q;
                            in_queue[q] = true;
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
