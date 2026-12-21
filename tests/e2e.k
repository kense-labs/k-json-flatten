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

    // Empty object, whitespace, escapes, invalid JSON, capacity & diagnostics
    var t2 = json_flatten::FlatTable { .. };
    assert(json_flatten::flatten_paths(" { } ", 4, t2) == 0 && t2.count == 0);
    assert(json_flatten::flatten_paths("{\"a\\\"b\":\"v\"}", 4, t2) == 0 && t2.count == 1);
    assert(json_flatten::flatten_paths("bad", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{1:2}", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"unterm", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"a\" 1}", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"a\":", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"a\":1 x}", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"a\":1,", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"a\":1}x", 4, t2) == 1);
    assert(json_flatten::flatten_paths("{\"012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345\":1}", 4, t2) == 3);
    assert(json_flatten::flatten_paths("{\"k0\":0,\"k1\":1,\"k2\":2,\"k3\":3,\"k4\":4,\"k5\":5,\"k6\":6,\"k7\":7,\"k8\":8,\"k9\":9,\"k10\":10,\"k11\":11,\"k12\":12,\"k13\":13,\"k14\":14,\"k15\":15,\"k16\":16,\"k17\":17,\"k18\":18,\"k19\":19,\"k20\":20,\"k21\":21,\"k22\":22,\"k23\":23,\"k24\":24,\"k25\":25,\"k26\":26,\"k27\":27,\"k28\":28,\"k29\":29,\"k30\":30,\"k31\":31,\"k32\":32}", 4, t2) == 3);
    assert(json_flatten::flatten_diagnostic(0) == "ok");
    assert(json_flatten::flatten_diagnostic(1) == "invalid_json");
    assert(json_flatten::flatten_diagnostic(3) == "capacity_exceeded");
    assert(json_flatten::find_path(tbl, "db.host") == 0);
    assert(json_flatten::find_path(tbl, "db.missing") == -1);
    assert(json_flatten::has_path(tbl, "db.port") && !json_flatten::has_path(tbl, "db"));
    var val_buf = str("");
    assert(json_flatten::get_value(tbl, "db.host", val_buf) && val_buf[..] == "127.0.0.1");
    assert(!json_flatten::get_value(tbl, "db.missing", val_buf));
    assert(json_flatten::count_prefix(tbl, "db") == 2);
    assert(json_flatten::count_prefix(tbl, "db.host") == 1);
    assert(json_flatten::count_prefix(tbl, "other") == 0);
    assert(json_flatten::count_prefix(tbl, "") == 2);
    print("E2E OK");
}
