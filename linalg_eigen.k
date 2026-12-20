namespace linalg_eigen;

import std;
import math;
import .internal.linalg_eigen_core;

struct EigenResult {
    ok:        bool    = false,
    rc:        i64     = 0,
    n:         i64     = 0,
    values:    f64[6]  = [0.0; 6],
    vectors:   f64[36] = [0.0; 36],
    trace_err: f64     = 0.0,
}

fn eigen_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid matrix order"; }
    if rc == 2 { return "input size mismatch"; }
    return "matrix is not symmetric";
}

fn eigenpairs(a: const f64[:], n: i64) -> EigenResult {
    if n < 1 || n > 6 {
        return EigenResult { ok: false, rc: 1, .. };
    }
    if a.len != n * n {
        return EigenResult { ok: false, rc: 2, .. };
    }
    if !linalg_eigen_core::is_symmetric(a, n) {
        return EigenResult { ok: false, rc: 3, .. };
    }
    var m: f64[36] = [0.0; 36];
    var out = EigenResult { ok: true, rc: 0, n: n, .. };
    var tr = 0.0;
    for i in 0..n {
        tr += a[i * n + i];
        out.vectors[i * n + i] = 1.0;
        for j in 0..n { m[i * n + j] = a[i * n + j]; }
    }
    for sweep in 0..24 {
        for p in 0..n {
            for q in (p + 1)..n {
                let mpq = m[p * n + q];
                if abs(mpq) > 1.0e-13 {
                    let mpp = m[p * n + p];
                    let mqq = m[q * n + q];
                    let tau = (mqq - mpp) / (2.0 * mpq);
                    let t = if tau >= 0.0 { 1.0 / (tau + sqrt(1.0 + tau * tau)) } else { -1.0 / (-tau + sqrt(1.0 + tau * tau)) };
                    let c = 1.0 / sqrt(1.0 + t * t);
                    let s = t * c;
                    for k in 0..n {
                        if k != p && k != q {
                            let mkp = m[k * n + p];
                            let mkq = m[k * n + q];
                            m[k * n + p] = c * mkp - s * mkq;
                            m[p * n + k] = m[k * n + p];
                            m[k * n + q] = s * mkp + c * mkq;
                            m[q * n + k] = m[k * n + q];
                        }
                        let vkp = out.vectors[k * n + p];
                        let vkq = out.vectors[k * n + q];
                        out.vectors[k * n + p] = c * vkp - s * vkq;
                        out.vectors[k * n + q] = s * vkp + c * vkq;
                    }
                    m[p * n + p] = mpp - t * mpq;
                    m[q * n + q] = mqq + t * mpq;
                    m[p * n + q] = 0.0;
                    m[q * n + p] = 0.0;
                }
            }
        }
    }
    var ev_sum = 0.0;
    for i in 0..n {
        out.values[i] = m[i * n + i];
        ev_sum += out.values[i];
    }
    for i in 0..n {
        for j in (i + 1)..n {
            if out.values[j] > out.values[i] {
                let tv = out.values[i]; out.values[i] = out.values[j]; out.values[j] = tv;
                for r in 0..n {
                    let tc = out.vectors[r * n + i];
                    out.vectors[r * n + i] = out.vectors[r * n + j];
                    out.vectors[r * n + j] = tc;
                }
            }
        }
    }
    out.trace_err = abs(ev_sum - tr);
    return out;
}
