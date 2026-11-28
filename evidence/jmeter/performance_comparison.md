# GET /tasks performance comparison

**Run date:** 29 November 2026, Asia/Karachi.  
**Application:** BinaryNectar/task-manager at `83d90a8b6bf970a93028e56f1dbe66926bbbeab0`, Python 3.11.9, Flask 2.2.2, SQLAlchemy 2.1.9 with pure-Python fallback in the local virtual environment.  
**Host:** Windows build 26200 x64; Intel Core i5-13420H; 12 logical CPUs; about 16 GB RAM; Java 27.0.1.1; JMeter 5.6.3.  
**Dataset:** Fresh SQLite database, GET `/tasks` returned `[]` before and after both runs. No writes ran during the load tests.

Both runs used GET `http://127.0.0.1:5000/tasks`, 5-second ramp-up, 20 loops per user, and an HTTP 200 assertion. They were started separately; the 5-user run finished before the 20-user run began.

| Metric | 5 users | 20 users |
|---|---:|---:|
| Samples | 100 | 400 |
| Mean response time | 15.30 ms | 17.45 ms |
| Minimum | 9 ms | 8 ms |
| Maximum | 134 ms | 43 ms |
| 95th percentile, nearest rank | 21 ms | 27 ms |
| Throughput over sample window | 16.94 requests/s | 80.91 requests/s |
| Errors | 0 | 0 |
| Error rate | 0.00% | 0.00% |

**Interpretation:** The 20-user run had 2.15 ms higher mean latency and 6 ms higher p95, while throughput was about 4.8 times the 5-user run. All 500 samples had `responseCode=200`, `success=true`, and the same localhost URL. The first 5-user sample took 134 ms, which may reflect connection or startup cost; a single run per configuration cannot separate that effect from normal variation. Results describe this local empty-list workload only and are not a production capacity estimate.

**Raw evidence:** `results_5_users.jtl`, `results_20_users.jtl`, matching `jmeter_*.log` files, and generated HTML dashboards in `report_5_users.zip` and `report_20_users.zip`. The numbers above were calculated from the JTL files with `tests/jmeter/summarize_jtl.py`. JMeter's console summary uses a different time-window convention and may show slightly different throughput.
