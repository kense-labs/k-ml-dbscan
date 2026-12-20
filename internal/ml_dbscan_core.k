namespace ml_dbscan_core;

import std;
import math;

fn count_neighbors(xs: const f64[:], n: i64, i: i64, eps: f64) -> i64 {
    var c: i64 = 0;
    for j in 0..n {
        if abs(xs[i] - xs[j]) <= eps { c += 1; }
    }
    return c;
}
