import std;
import ml_dbscan from "..";

fn main() {
    let xs = [0.0, 0.5, 1.0, 10.0, 10.5, 11.0, 50.0];
    let r = ml_dbscan::density_groups(xs[..], 1.0, 2);
    assert(r.ok && r.clusters == 2 && r.noise_count == 1 && r.labels[6] == -1);

    let bad = ml_dbscan::density_groups(xs[..], 0.0, 2);
    assert(!bad.ok && bad.rc == 1);
    assert(ml_dbscan::dbscan_diagnostic(bad.rc) == "invalid sample count (1..16), eps, or min_pts");

    let chain = [0.0, 0.8, 1.6, 2.4];
    let rc = ml_dbscan::density_groups(chain[..], 1.0, 2);
    assert(rc.ok && rc.clusters == 1 && rc.noise_count == 0);
    assert(ml_dbscan::dbscan_diagnostic(0) == "ok");
    print("E2E OK");
}
