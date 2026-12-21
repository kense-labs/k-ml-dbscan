namespace ml_dbscan_core;

import std;
import math;

inline fn count_neighbors(xs: const f64[16]&, n: i64, i: i64, eps: f64) -> i64 {
    var c: i64 = 0;
    let xi = xs[i & 15];
    for j in 0..n {
        if abs(xi - xs[j & 15]) <= eps { c += 1; }
    }
    return c;
}
