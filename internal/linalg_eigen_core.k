namespace linalg_eigen_core;

import std;
import math;

fn is_symmetric(a: const f64[:], n: i64) -> bool {
    for i in 0..n {
        for j in (i + 1)..n {
            if abs(a[i * n + j] - a[j * n + i]) > 1.0e-9 { return false; }
        }
    }
    return true;
}
