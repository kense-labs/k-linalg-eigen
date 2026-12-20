import std;
import math;
import linalg_eigen from "..";

fn main() {
    let a = [2.0, 1.0, 1.0, 2.0];
    let r = linalg_eigen::eigenpairs(a[..], 2);
    assert(r.ok && abs(r.values[0] - 3.0) < 1.0e-10 && abs(r.values[1] - 1.0) < 1.0e-10 && r.trace_err < 1.0e-12);

    let asym = [1.0, 2.0, 0.0, 1.0];
    let bad = linalg_eigen::eigenpairs(asym[..], 2);
    assert(!bad.ok && bad.rc == 3);
    assert(linalg_eigen::eigen_diagnostic(bad.rc) == "matrix is not symmetric");

    let d = [5.0, 0.0, 0.0, -1.0];
    let r2 = linalg_eigen::eigenpairs(d[..], 2);
    assert(r2.ok && abs(r2.values[0] - 5.0) < 1.0e-12 && abs(r2.values[1] + 1.0) < 1.0e-12);
    print("E2E OK");
}
