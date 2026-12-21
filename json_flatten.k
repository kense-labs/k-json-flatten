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

inline fn flatten_diagnostic(rc: i64) -> const u8[:] {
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

fn find_path(tbl: FlatTable&, path: const u8[:]) -> i64 {
    for i in tbl.count {
        if tbl.items[i & 31].path[..] == path {
            return i;
        }
    }
    return -1;
}

inline fn has_path(tbl: FlatTable&, path: const u8[:]) -> bool {
    return find_path(tbl, path) >= 0;
}

fn get_value(tbl: FlatTable&, path: const u8[:], out: u8[>..]&) -> bool {
    let idx = find_path(tbl, path);
    if idx < 0 {
        return false;
    }
    out.append(tbl.items[idx & 31].value[..]);
    return true;
}

fn count_prefix(tbl: FlatTable&, prefix: const u8[:]) -> i64 {
    var total: i64 = 0;
    let plen = prefix.len;
    for i in tbl.count {
        let p = tbl.items[i & 31].path[..];
        if plen == 0 {
            total += 1;
        } else if p.len >= plen && p[0..plen] == prefix {
            if p.len == plen || p[plen] == 46 {
                total += 1;
            }
        }
    }
    return total;
}

recursive fn walk_obj(src: const u8[:], p: i64&, prefix: u8[95]&, plen: i64, depth: i64, max_depth: i64, out: FlatTable&) -> i64 {
    if depth > max_depth {
        return 2;
    }
    let n = src.len;
    json_flatten_core::skip_ws(src, p);
    if p >= n || src[p] != 123 {
        return 1;
    }
    p += 1;
    json_flatten_core::skip_ws(src, p);
    if p < n && src[p] == 125 {
        p += 1;
        return 0;
    }
    while p < n {
        json_flatten_core::skip_ws(src, p);
        let ks, ke, ok_k = json_flatten_core::read_str(src, p);
        if !ok_k {
            return 1;
        }
        let klen = ke - ks;
        let need_len = plen + (if plen > 0 { 1 } else { 0 }) + klen;
        if need_len > 95 {
            return 3;
        }
        var flen = plen;
        if flen > 0 {
            prefix[flen] = 46;
            flen += 1;
        }
        for i in ks..ke {
            prefix[flen] = src[i];
            flen += 1;
        }
        json_flatten_core::skip_ws(src, p);
        if p >= n || src[p] != 58 {
            return 1;
        }
        p += 1;
        json_flatten_core::skip_ws(src, p);
        if p < n && src[p] == 123 {
            let rc_sub = walk_obj(src, p, prefix, flen, depth + 1, max_depth, out);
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
            out.items[out.count & 31] = FlatItem { path: prefix[0..flen], value: src[vs..ve] };
            out.count += 1;
        }
        json_flatten_core::skip_ws(src, p);
        if p < n && src[p] == 44 {
            p += 1;
        } else if p < n && src[p] == 125 {
            p += 1;
            return 0;
        } else {
            return 1;
        }
    }
    return 1;
}

fn flatten_paths(src: const u8[:], max_depth: i64, out: FlatTable&) -> i64 {
    var prefix: u8[95] = [0; 95];
    var p: i64 = 0;
    if out.count == 0 {
        let rc = walk_obj(src, p, prefix, 0, 1, max_depth, out);
        if rc != 0 {
            out.count = 0;
            return rc;
        }
        json_flatten_core::skip_ws(src, p);
        if p != src.len {
            out.count = 0;
            return 1;
        }
        return 0;
    }
    var next = FlatTable { .. };
    let rc = walk_obj(src, p, prefix, 0, 1, max_depth, next);
    if rc != 0 {
        return rc;
    }
    json_flatten_core::skip_ws(src, p);
    if p != src.len {
        return 1;
    }
    out.count = next.count;
    for i in next.count {
        out.items[i & 31] = next.items[i & 31];
    }
    return 0;
}
