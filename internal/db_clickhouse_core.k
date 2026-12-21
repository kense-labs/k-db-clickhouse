namespace db_clickhouse_core;

import std;

inline fn seen_hash(hashes: const i64[:], n: i64, h: i64) -> bool {
    for i in 0..n {
        if hashes[(i) & 15] == h { return true; }
    }
    return false;
}
