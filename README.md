# Agent Labs

Experiments, proofs-of-concept, and research for the AGenNext Agent Platform.

Fast-moving. No structure required. If it works, it graduates to Agent-Platform or Agent-Courses.

## What Lives Here

```
experiments/    One-off SurrealQL experiments
poc/            Proof-of-concept implementations
scripts/        Utility scripts for SurrealDB
research/       Research notes and findings
notebooks/      Jupyter-style exploration
```

## Quick Start

```bash
docker run -p 8000:8000 surrealdb/surrealdb:latest start --user root --pass root memory
```

## Graduation Path

```
Agent-Labs (experiment)
  → proves a pattern works
  → Agent-Courses (teach it)
  → Agent-Platform (ship it)
```

## Active Experiments

| Experiment | Status | Notes |
|---|---|---|
| vector-memory-retrieval | in progress | Testing MTREE cosine similarity for agent memory |
| live-query-presence | in progress | Real-time agent heartbeat via LIVE SELECT |
| jsonld-graph-traversal | planned | Schema.org types + RELATE graph traversal |
| policy-rule-engine | planned | SurrealQL ASSERT as a rules engine |
| spectron-memory-patterns | planned | SurrealDB Spectron memory integration |
