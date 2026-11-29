# GET /tasks performance comparison

**Run date:** 29 November 2026, Asia/Karachi.  
**Application:** BinaryNectar/task-manager at `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`, Python 3.11.9, Flask 2.2.2, SQLAlchemy 2.1.9 with pure-Python fallback in the local virtual environment.  
**Host:** Windows build 26200 x64; Intel Core i5-13420H; 12 logical CPUs; about 16 GB RAM; Java 27.0.1.1; JMeter 5.6.3.  
**Dataset:** Fresh SQLite database, GET `/tasks` returned `[]` before and after both runs. No writes ran during the load tests.

Both final runs used GET `http://127.0.0.1:5000/tasks`, 5-second ramp-up, 20 loops per user, a 350 ms constant timer, and an HTTP 200 assertion. They were started separately; the 5-user run finished before the 20-user run began. The JTL `allThreads` field reached 5 and 20 active threads.

| Metric | 5 users | 20 users |
|---|---:|---:|
| Samples | 100 | 400 |
| Mean response time | 21.23 ms | 22.82 ms |
| Minimum | 6 ms | 9 ms |
| Maximum | 248 ms | 140 ms |
| 95th percentile, nearest rank | 31 ms | 38 ms |
| Throughput over sample window | 9.56 requests/s | 35.49 requests/s |
| Errors | 0 | 0 |
| Error rate | 0.00% | 0.00% |
| Observed sample window | 10.456 s | 11.270 s |

**Interpretation:** The 20-user run had 1.59 ms higher mean latency and 7 ms higher p95, while throughput was about 3.7 times the 5-user run. All 500 samples had `responseCode=200`, `success=true`, and the same localhost URL. The first 5-user sample took 248 ms, which may reflect connection or startup cost; a single run per configuration cannot separate that effect from normal variation. Results describe this local empty-list workload only and are not a production capacity estimate.

**Raw evidence:** `results_5_users.jtl`, `results_20_users.jtl`, matching `jmeter_*.log` files, and generated HTML dashboards in `report_5_users.zip` and `report_20_users.zip`. The numbers above were calculated from the JTL files with `tests/jmeter/summarize_jtl.py`. The HTML dashboards confirm sample counts, means, throughput, and error counts. Their interpolated p95 values are 31.95 ms and 38.95 ms, compared with the table's nearest-rank values of 31 ms and 38 ms.

**Why the rerun was necessary:** The first, unpaced JTL files recorded at most 1 and 2 active threads even though JMeter was configured for 5 and 20. Those files and dashboards are preserved in `exploratory_unpaced/` for transparency and are excluded from the table. The same 350 ms timer was added for both final configurations to keep threads active through ramp-up.
