namespace json_flatten;

import std;
import .internal.json_flatten_core;

struct FlatItem {
    path:  u8[..95] = "",
    value: u8[..63] = "",
}

struct FlatTable {
    items: FlatItem[32] = [FlatItem { .. }; 32],
    count: i64          = 0,
}

fn flatten_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "invalid_json";
    }
    if rc == 2 {
        return "depth_exceeded";
    }
    return "capacity_exceeded";
}

recursive fn walk_obj(src: const u8[:], p: i64&, prefix: const u8[:], depth: i64, max_depth: i64, out: FlatTable&) -> i64 {
    if depth > max_depth {
        return 2;
    }
    json_flatten_core::skip_ws(src, p);
    if p >= src.len || json_flatten_core::_k_at(src[..], p) != 123 {
        return 1;
    }
    p += 1;
    json_flatten_core::skip_ws(src, p);
    if p < src.len && json_flatten_core::_k_at(src[..], p) == 125 {
        p += 1;
        return 0;
    }
    while p < src.len {
        json_flatten_core::skip_ws(src, p);
        let ks, ke, ok_k = json_flatten_core::read_str(src, p);
        if !ok_k {
            return 1;
        }
        let need_len = prefix.len + (if prefix.len > 0 { 1 } else { 0 }) + (ke - ks);
        if need_len > 95 {
            return 3;
        }
        var full: u8[95] = [0; 95];
        var flen: i64    = 0;
        for i in prefix.len {
            full[json_flatten_core::_k_idx(flen, 95)] = json_flatten_core::_k_at(prefix[..], i);
            flen += 1;
        }
        if flen > 0 {
            full[json_flatten_core::_k_idx(flen, 95)] = 46;
            flen += 1;
        }
        for i in ks..ke {
            full[json_flatten_core::_k_idx(flen, 95)] = json_flatten_core::_k_at(src[..], i);
            flen += 1;
        }
        json_flatten_core::skip_ws(src, p);
        if p >= src.len || json_flatten_core::_k_at(src[..], p) != 58 {
            return 1;
        }
        p += 1;
        json_flatten_core::skip_ws(src, p);
        if p < src.len && json_flatten_core::_k_at(src[..], p) == 123 {
            let rc_sub = walk_obj(src, p, json_flatten_core::_k_sub(full[..], 0, flen), depth + 1, max_depth, out);
            if rc_sub != 0 {
                return rc_sub;
            }
        } else {
            let vs, ve, ok_v = json_flatten_core::read_prim(src, p);
            if !ok_v || ve - vs > 63 {
                return 1;
            }
            if out.count >= 32 {
                return 3;
            }
            out.items[(out.count) & 31] = FlatItem { path: json_flatten_core::_k_sub(full[..], 0, flen), value: json_flatten_core::_k_sub(src[..], vs, ve) };
            out.count += 1;
        }
        json_flatten_core::skip_ws(src, p);
        if p < src.len && json_flatten_core::_k_at(src[..], p) == 44 {
            p += 1;
        } else if p < src.len && json_flatten_core::_k_at(src[..], p) == 125 {
            p += 1;
            return 0;
        } else {
            return 1;
        }
    }
    return 1;
}

fn flatten_paths(src: const u8[:], max_depth: i64, out: FlatTable&) -> i64 {
    var next = FlatTable { .. };
    var p: i64 = 0;
    let rc = walk_obj(src, p, "", 1, max_depth, next);
    if rc != 0 {
        return rc;
    }
    json_flatten_core::skip_ws(src, p);
    if p != src.len {
        return 1;
    }
    out = next;
    return 0;
}
