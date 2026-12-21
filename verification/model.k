import std;
import json_flatten from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for depth in 1..5 {
        for max_d in 1..5 {
            for closed in 2 {
                var s = str("");
                for j in depth {
                    s.append("{\"k\":");
                }
                s.append("7");
                let cl = if closed == 1 { depth } else { depth - 1 };
                for j in cl {
                    s.append("}");
                }
                let expected = closed == 1 && depth <= max_d;
                var tbl = json_flatten::FlatTable { .. };
                let rc = json_flatten::flatten_paths(s[..], max_d, tbl);
                let actual = rc == 0;
                let post = if expected {
                    tbl.count == 1 && tbl.items[0].value[..] == "7"
                        && json_flatten::has_path(tbl, tbl.items[0].path[..])
                        && json_flatten::count_prefix(tbl, "k") == 1
                } else {
                    tbl.count == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
