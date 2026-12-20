import std;
import json_flatten from "..";

fn main() {
    var tbl = json_flatten::FlatTable { .. };
    let rc = json_flatten::flatten_paths("{\"db\":{\"host\":\"127.0.0.1\",\"port\":5432}}", 4, tbl);
    assert(rc == 0 && tbl.count == 2);
    assert(tbl.items[0].path[..] == "db.host" && tbl.items[0].value[..] == "127.0.0.1");
    assert(tbl.items[1].path[..] == "db.port" && tbl.items[1].value[..] == "5432");

    // Depth limit rejected without clobbering tbl
    let rc_d = json_flatten::flatten_paths("{\"a\":{\"b\":{\"c\":1}}}", 2, tbl);
    assert(rc_d == 2 && json_flatten::flatten_diagnostic(rc_d) == "depth_exceeded");
    assert(tbl.count == 2);
    print("E2E OK");
}
