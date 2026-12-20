import std;
import math;
import linalg_eigen from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ns = [0, 1, 2, 6];
    for ni in 0..4 {
        let n = ns[ni];
        for asym in 0..2 {
            for off in 0..2 {
                let nn = if n < 1 { 1 } else { n };
                var a: f64[>..] = [];
                for r in 0..nn {
                    for c in 0..nn {
                        if r == c {
                            a.push((r + 2) * 1.0);
                        } else if asym == 1 && r == 0 && c == 1 {
                            a.push(3.0);
                        } else {
                            a.push(if off == 1 { 0.5 } else { 0.0 });
                        }
                    }
                }
                let res = linalg_eigen::eigenpairs(a[..], n);
                let exp = n >= 1 && n <= 6 && !(asym == 1 && n >= 2);
                let post = if exp {
                    res.rc == 0 && res.trace_err < 1.0e-9 && (n < 2 || res.values[0] >= res.values[1])
                } else {
                    res.rc > 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
