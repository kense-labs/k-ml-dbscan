import std;
import ml_dbscan from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ns = [0, 3, 16];
    let epss = [0.0, 1.0];
    let mps = [0, 2];
    for ni in 0..3 {
        let n = ns[ni];
        var xs: f64[>..] = [];
        for i in 0..n { xs.push(if i == n - 1 { 100.0 } else { (i * 0.2) }); }
        for ei in 0..2 {
            let eps = epss[ei];
            for mi in 0..2 {
                let mp = mps[mi];
                let res = ml_dbscan::density_groups(xs[..], eps, mp);
                let expected = n >= 1 && n <= 16 && eps > 0.0 && mp >= 1;
                let post = if expected {
                    res.rc == 0 && res.clusters == 1 && res.noise_count == 1 && res.labels[n - 1] == -1
                } else {
                    res.rc == 1
                };
                law(idx, expected, res.ok, post);
                idx += 1;
            }
        }
    }
}
