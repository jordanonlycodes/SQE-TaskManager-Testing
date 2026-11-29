# JMeter execution evidence

Apache JMeter 5.6.3 executed separate 5-user and 20-user final runs against localhost. The raw JTL files contain 100 and 400 successful HTTP 200 samples respectively and show maximum active thread counts of 5 and 20. JMeter logs and zipped dashboards are preserved here. Initial unpaced runs, which did not achieve the requested overlap, are retained under `exploratory_unpaced/`. See `performance_comparison.md` for metrics calculated only from the corrected final JTL files.
