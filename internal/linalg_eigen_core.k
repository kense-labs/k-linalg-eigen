namespace linalg_eigen_core;

import std;
import math;

inline fn is_symmetric(a: const f64[:], n: i64) -> bool {
    for i in 0..n {
        for j in (i + 1)..n {
            let k1 = i * n + j;
            let k2 = j * n + i;
            let v1 = if k1 >= 0 && k1 < a.len { a[k1] } else { 0.0 };
            let v2 = if k2 >= 0 && k2 < a.len { a[k2] } else { 0.0 };
            if abs(v1 - v2) > 1.0e-9 { return false; }
        }
    }
    return true;
}
