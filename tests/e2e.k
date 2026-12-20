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

    let bad_dim = linalg_eigen::eigenpairs(a[..], 0);
    assert(!bad_dim.ok && bad_dim.rc == 1);
    assert(linalg_eigen::eigen_diagnostic(0) == "ok");
    assert(linalg_eigen::eigen_diagnostic(1) == "invalid matrix order");
    let bad_len = linalg_eigen::eigenpairs(a[..], 3);
    assert(!bad_len.ok && bad_len.rc == 2);
    assert(linalg_eigen::eigen_diagnostic(2) == "input size mismatch");
    let s3 = [2.0, 1.0, 0.0, 1.0, 2.0, 1.0, 0.0, 1.0, 2.0];
    let r3 = linalg_eigen::eigenpairs(s3[..], 3);
    assert(r3.ok && r3.trace_err < 1.0e-10 && r3.values[0] > r3.values[1]);
    print("E2E OK");
}
