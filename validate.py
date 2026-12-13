"""Local smoke test using Python's built-in SQLite engine."""
from pathlib import Path
import sqlite3, csv, re
base = Path(__file__).resolve().parent
with sqlite3.connect(':memory:') as db:
    db.execute('PRAGMA foreign_keys = ON')
    for file in ('schema.sql','sample_data.sql'):
        db.executescript((base/file).read_text())
    counts = {t:db.execute(f'SELECT COUNT(*) FROM {t}').fetchone()[0] for t in ('guests','rooms','bookings','payments')}
    assert counts == {'guests':50,'rooms':20,'bookings':100,'payments':104}, counts
    assert not db.execute('PRAGMA foreign_key_check').fetchall()
    assert db.execute('SELECT COUNT(*) FROM bookings WHERE julianday(check_out)-julianday(check_in)<>nights').fetchone()[0]==0
    query_text=(base/'queries.sql').read_text()
    queries=re.split(r'^-- (\d{2}) (.+)$',query_text,flags=re.M)
    results=[]
    for n,title,sql in zip(queries[1::3],queries[2::3],queries[3::3]):
        cur=db.execute(sql.strip()); rows=cur.fetchall()
        results.append((n,title,len(rows),str(rows[:2])))
        if int(n)>=28: assert not rows, (n,rows)
    assert len(results)==30
    db.executescript((base/'crud_demo.sql').read_text())
    assert db.execute('SELECT COUNT(*) FROM guests').fetchone()[0]==50
    with (base/'query_preview.csv').open('w',newline='') as f:
        w=csv.writer(f); w.writerow(['query','description','row_count','first_two_rows']); w.writerows(results)
    print('PASS:', counts, '| 30 queries executed | integrity and CRUD checks passed')
