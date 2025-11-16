# Lakesail Overview & Sample Notebook

Lakesail is a Rust-native distributed compute engine that keeps the Spark SQL/DataFrame APIs while delivering lower latency, tighter resource usage, and more predictable scaling than legacy JVM runtimes. This repo captures talking points about why Lakesail stands out and includes a reproducible notebook (`main.ipynb`) that connects to a Lakesail cluster via Spark Connect to build an end-to-end sales analytics pipeline.

## Why Lakesail?

- **Rust-native core:** No JVM garbage collection or serialization stalls; execution stays deterministic even when mixing Python and SQL workloads.
- **Vectorized engine:** Columnar operators run 4× faster on the published derived TPC-H benchmark (102.75 s vs Spark’s 387.36 s) using identical queries.
- **Cost-efficient footprint:** Benchmarking shows Lakesail delivering the same workload on one quarter of the hardware for up to 94 % lower cloud spend.
- **Zero shuffle spill:** Lakesail’s scheduler keeps shuffles in memory (0 GB spill) while Spark spilled >110 GB during the same test, eliminating slow I/O tails.
- **Spark-compatible:** Because Lakesail speaks Spark Connect, existing DataFrame code or BI tools can point at Lakesail without rewrites.

References: [Benchmark results](https://docs.lakesail.com/sail/latest/introduction/benchmark-results/), [Why Sail?](https://lakesail.com/why-sail/), [Sail GitHub](https://github.com/lakehq/sail).

## Benchmark Snapshot

| Metric | Spark | Lakesail |
| --- | --- | --- |
| Total query time | 387.36 s | 102.75 s |
| Query speed-up | Baseline | 43 % – 727 % faster |
| Peak memory usage | 54 GB (sustained) | 22 GB (1 s peak) |
| Shuffle spill | >110 GB | 0 GB |

> Source: Derived TPC-H benchmark published in the [Lakesail docs](https://docs.lakesail.com/sail/latest/introduction/benchmark-results/). Tests used identical datasets and queries across both engines.

## What This Repo Provides

- **Container scaffolding** (`Dockerfile`, `docker-compose.yml`): Spins up the Lakesail services and exposes Spark Connect on `sc://localhost:50051`.
- **Sample notebook** (`main.ipynb`):
  - Creates a remote `SparkSession` via `SparkSession.builder.remote("sc://localhost:50051")`.
  - Generates 10 k synthetic maritime sales rows with Faker, exercising vectorized inserts.
  - Builds gold-layer aggregates (week, channel, category) with advanced Window and percentile operations.
  - Registers a temporary view so BI clients or SQL cell magics can query the same metrics.

Together they illustrate how Lakesail accelerates practical analytics workloads without any API churn.

## Running the Sample

```bash
/bin/bash build.sh
docker compose up -d --force-recreate
```

Then open `main.ipynb` in VS Code or Jupyter, select a Python environment with `pyspark` and `faker`, and run the cells top to bottom. The notebook prints record counts, previews the synthetic dataset, and shows aggregated KPIs that come back quickly thanks to Lakesail’s low-latency execution.

## Notebook Walkthrough

1. **Bootstrap Spark Connect** – Creates a remote Spark session pointed at the Lakesail controller.
2. **Generate synthetic sales facts** – Parameterized Faker pipeline populates realistic maritime sales attributes (region, channel, promotions, pricing).
3. **Materialize bronze-to-gold pipeline** – Converts lists to DataFrames, caches data, and derives monetization metrics with columnar expressions.
4. **Serve BI-ready KPIs** – Aggregates by region/channel/season, computes medians and percentile approximations, and exposes a temp view.

Use the notebook as a template for plugging in your lake data sources or for demonstrating Lakesail’s Spark-compatible workflow during evaluations.

## Additional Resources

- [Benchmark results](https://docs.lakesail.com/sail/latest/introduction/benchmark-results/)
- [Why Sail?](https://lakesail.com/why-sail/)
- [Sail GitHub repo](https://github.com/lakehq/sail)
- [Sail turns one (blog)](https://lakesail.com/blog/sail-turns-one/)


