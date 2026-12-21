namespace db_clickhouse;

import std;
import .internal.db_clickhouse_core;

struct MergeTree {
    max_parts:  i64     = 8,
    parts:      i64     = 0,
    total_rows: i64     = 0,
    hashes:     i64[16] = [0; 16],
}

struct InsertReply {
    ok:         bool = false,
    rc:         i64  = 0,
    req_id:     i64  = 0,
    deduped:    bool = false,
    total_rows: i64  = 0,
}

inline fn clickhouse_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid request id or row count"; }
    return "too many active MergeTree parts";
}

inline fn insert_rows(tbl: MergeTree&, req_id: i64, block_hash: i64, rows: i64) -> InsertReply {
    if req_id <= 0 || rows <= 0 || block_hash <= 0 {
        return InsertReply { ok: false, rc: 1, req_id: req_id, deduped: false, total_rows: tbl.total_rows };
    }
    if db_clickhouse_core::seen_hash(tbl.hashes[..], tbl.parts, block_hash) {
        return InsertReply { ok: true, rc: 0, req_id: req_id, deduped: true, total_rows: tbl.total_rows };
    }
    let lim = if tbl.max_parts < 16 { tbl.max_parts } else { 16 };
    if tbl.parts >= lim {
        return InsertReply { ok: false, rc: 2, req_id: req_id, deduped: false, total_rows: tbl.total_rows };
    }
    tbl.hashes[(tbl.parts) & 15] = block_hash;
    tbl.parts += 1;
    tbl.total_rows += rows;
    return InsertReply { ok: true, rc: 0, req_id: req_id, deduped: false, total_rows: tbl.total_rows };
}
