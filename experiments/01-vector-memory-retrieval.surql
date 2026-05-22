-- Experiment: Vector Memory Retrieval
-- Goal: test MTREE cosine similarity for agent memory recall
-- Status: in progress
-- ─────────────────────────────────────────────────────────────────────────────

USE NS labs DB vector_memory;

DEFINE TABLE memory SCHEMAFULL;
DEFINE FIELD agent_id    ON TABLE memory TYPE string;
DEFINE FIELD content     ON TABLE memory TYPE string;
DEFINE FIELD memory_type ON TABLE memory TYPE string DEFAULT 'semantic';
DEFINE FIELD embedding   ON TABLE memory TYPE array;
DEFINE FIELD importance  ON TABLE memory TYPE float DEFAULT 0.5;
DEFINE FIELD created_at  ON TABLE memory TYPE datetime DEFAULT time::now();

-- MTREE index: 4-dim for experiment, 1536 for production (OpenAI ada-002)
DEFINE INDEX idx_vec ON TABLE memory FIELDS embedding MTREE DIMENSION 4;

-- Seed test memories with synthetic embeddings
-- In production: call embedding model, store result
CREATE memory SET agent_id = 'exp-agent', memory_type = 'semantic',
    content   = 'SurrealDB MTREE supports cosine and euclidean similarity',
    embedding = [0.9, 0.1, 0.8, 0.2], importance = 0.9;

CREATE memory SET agent_id = 'exp-agent', memory_type = 'semantic',
    content   = 'Agent memory retrieval combines vector similarity and importance',
    embedding = [0.2, 0.8, 0.3, 0.7], importance = 0.8;

CREATE memory SET agent_id = 'exp-agent', memory_type = 'episodic',
    content   = 'Completed objective: research SurrealDB vector capabilities',
    embedding = [0.85, 0.15, 0.75, 0.25], importance = 0.7;

CREATE memory SET agent_id = 'exp-agent', memory_type = 'procedural',
    content   = 'I am a research agent. I search and synthesise information.',
    embedding = [0.1, 0.9, 0.2, 0.8], importance = 1.0;

-- Test 1: Pure cosine similarity
SELECT content, memory_type,
    vector::similarity::cosine(embedding, [0.88, 0.12, 0.78, 0.22]) AS score
FROM memory WHERE agent_id = 'exp-agent'
ORDER BY score DESC LIMIT 5;

-- Test 2: Importance-weighted retrieval (70% similarity + 30% importance)
SELECT content, memory_type,
    (vector::similarity::cosine(embedding, [0.88, 0.12, 0.78, 0.22]) * 0.7
     + importance * 0.3) AS weighted_score
FROM memory WHERE agent_id = 'exp-agent' AND embedding != NONE
ORDER BY weighted_score DESC LIMIT 5;

-- Test 3: Type-filtered retrieval (only semantic)
SELECT content,
    vector::similarity::cosine(embedding, [0.88, 0.12, 0.78, 0.22]) AS score
FROM memory WHERE agent_id = 'exp-agent' AND memory_type = 'semantic'
ORDER BY score DESC;

-- FINDINGS:
-- weighted retrieval surfaces procedural memory less aggressively (good)
-- type filtering lets agents query only relevant memory categories
-- next: test with 1536-dim embeddings from a real model
