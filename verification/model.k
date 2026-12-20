import std;
import db_clickhouse from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for max_p in 1..3 {
        for pre in 0..3 {
            for h in 1..4 {
                for rows in 0..2 {
                    var mt = db_clickhouse::MergeTree { max_parts: max_p, .. };
                    let before_p = if pre < max_p { pre } else { max_p };
                    let before_r = if before_p == 0 { 0 } else if before_p == 1 { 10 } else { 30 };
                    if before_p >= 1 { mt.hashes[0] = 1; mt.parts = 1; mt.total_rows = 10; }
                    if before_p >= 2 { mt.hashes[1] = 2; mt.parts = 2; mt.total_rows = 30; }
                    let dup = (h == 1 && before_p >= 1) || (h == 2 && before_p >= 2);
                    let exp = rows > 0 && (dup || before_p < max_p);
                    let r = db_clickhouse::insert_rows(mt, 9, h, rows * 5);
                    let post = if exp {
                        r.rc == 0 && r.req_id == 9 && r.deduped == dup &&
                        mt.total_rows == (if dup { before_r } else { before_r + rows * 5 })
                    } else {
                        r.rc > 0 && r.req_id == 9 && mt.parts == before_p && mt.total_rows == before_r
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
