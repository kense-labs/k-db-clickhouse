import std;
import db_clickhouse from "..";

fn main() {
    var mt = db_clickhouse::MergeTree { max_parts: 2, .. };
    let r1 = db_clickhouse::insert_rows(mt, 1, 777, 100);
    assert(r1.ok && !r1.deduped && r1.total_rows == 100);
    let r2 = db_clickhouse::insert_rows(mt, 2, 777, 100);
    assert(r2.ok && r2.deduped && r2.total_rows == 100 && mt.parts == 1);

    let bad = db_clickhouse::insert_rows(mt, 3, 888, 0);
    assert(!bad.ok && bad.rc == 1 && bad.req_id == 3);
    assert(db_clickhouse::clickhouse_diagnostic(bad.rc) == "invalid request id or row count");

    var mt2 = db_clickhouse::MergeTree { max_parts: 2, .. };
    assert(db_clickhouse::insert_rows(mt2, 1, 999, 5).ok && mt.total_rows == 100);
    // diagnostic coverage
    assert(db_clickhouse::clickhouse_diagnostic(0) == "ok");
    assert(db_clickhouse::clickhouse_diagnostic(1) == "invalid request id or row count");
    assert(db_clickhouse::clickhouse_diagnostic(99) == "too many active MergeTree parts");
    assert(db_clickhouse::clickhouse_diagnostic(-1) == "too many active MergeTree parts");
    // edge coverage
    assert(db_clickhouse::insert_rows(mt, 4, 889, 50).ok);
    let full = db_clickhouse::insert_rows(mt, 5, 890, 50);
    assert(!full.ok && full.rc == 2 && full.req_id == 5 && full.total_rows == 150);
    print("E2E OK");
}
