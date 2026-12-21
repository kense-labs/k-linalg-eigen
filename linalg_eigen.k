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

inline fn eigen_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid matrix order"; }
    if rc == 2 { return "input size mismatch"; }
    return "matrix is not symmetric";
}

inline fn eigenpairs(a: const f64[:], n: i64) -> EigenResult {
    if n < 1 || n > 6 {
        return EigenResult { ok: false, rc: 1, .. };
    }
    if a.len != n * n {
        return EigenResult { ok: false, rc: 2, .. };
    }
    if !linalg_eigen_core::is_symmetric(a, n) {
        return EigenResult { ok: false, rc: 3, .. };
    }
    var m:    f64[64] = [0.0; 64];
    var vecs: f64[64] = [0.0; 64];
    var out = EigenResult { ok: true, rc: 0, n: n, .. };
    for idx in 0..a.len { m[idx & 63] = a[idx]; }
    var tr = 0.0;
    for i in 0..n {
        let diag = (i * n + i) & 63;
        tr += m[diag];
        vecs[diag] = 1.0;
    }
    for sweep in 0..24 {
        for p in 0..n {
            let pn = p * n;
            for q in (p + 1)..n {
                let qn = q * n;
                let mpq = m[(pn + q) & 63];
                if abs(mpq) > 1.0e-13 {
                    let mpp = m[(pn + p) & 63];
                    let mqq = m[(qn + q) & 63];
                    let tau = (mqq - mpp) / (2.0 * mpq);
                    let t = if tau >= 0.0 { 1.0 / (tau + sqrt(1.0 + tau * tau)) } else { -1.0 / (-tau + sqrt(1.0 + tau * tau)) };
                    let c = 1.0 / sqrt(1.0 + t * t);
                    let s = t * c;
                    for k in 0..n {
                        let kn = k * n;
                        if k != p && k != q {
                            let mkp = m[(kn + p) & 63];
                            let mkq = m[(kn + q) & 63];
                            let np = c * mkp - s * mkq;
                            let nq = s * mkp + c * mkq;
                            m[(kn + p) & 63] = np;
                            m[(pn + k) & 63] = np;
                            m[(kn + q) & 63] = nq;
                            m[(qn + k) & 63] = nq;
                        }
                        let vkp = vecs[(kn + p) & 63];
                        let vkq = vecs[(kn + q) & 63];
                        vecs[(kn + p) & 63] = c * vkp - s * vkq;
                        vecs[(kn + q) & 63] = s * vkp + c * vkq;
                    }
                    m[(pn + p) & 63] = mpp - t * mpq;
                    m[(qn + q) & 63] = mqq + t * mpq;
                    m[(pn + q) & 63] = 0.0;
                    m[(qn + p) & 63] = 0.0;
                }
            }
        }
    }
    var ev_sum = 0.0;
    for i in 0..n {
        let ev = m[(i * n + i) & 63];
        out.values[i] = ev;
        ev_sum += ev;
    }
    for i in 0..n {
        for j in (i + 1)..n {
            if out.values[j] > out.values[i] {
                let tv = out.values[i]; out.values[i] = out.values[j]; out.values[j] = tv;
                for r in 0..n {
                    let rn = r * n;
                    let tc = vecs[(rn + i) & 63];
                    vecs[(rn + i) & 63] = vecs[(rn + j) & 63];
                    vecs[(rn + j) & 63] = tc;
                }
            }
        }
    }
    let nn = n * n;
    for idx in 0..out.vectors.len {
        if idx < nn { out.vectors[idx] = vecs[idx]; }
    }
    out.trace_err = abs(ev_sum - tr);
    return out;
}
