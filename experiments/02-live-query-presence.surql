-- Experiment: Live Query Agent Presence
-- Goal: test real-time agent heartbeat via LIVE SELECT
-- Status: in progress
-- ─────────────────────────────────────────────────────────────────────────────

USE NS labs DB presence;

DEFINE TABLE agent_presence SCHEMAFULL;
DEFINE FIELD agent_id    ON TABLE agent_presence TYPE string ASSERT $value != NONE;
DEFINE FIELD tenant_id   ON TABLE agent_presence TYPE string;
DEFINE FIELD status      ON TABLE agent_presence TYPE string DEFAULT 'online'
    ASSERT $value IN ['online', 'busy', 'offline'];
DEFINE FIELD last_seen   ON TABLE agent_presence TYPE datetime DEFAULT time::now();
DEFINE FIELD current_task ON TABLE agent_presence TYPE option<string>;

DEFINE INDEX idx_presence_agent ON TABLE agent_presence COLUMNS agent_id UNIQUE;

-- LIVE query pattern (run in a WebSocket client, e.g. Surrealist or JS SDK):
-- LIVE SELECT * FROM agent_presence WHERE status != 'offline';

-- Simulate heartbeat writes (an agent sends these every 30s)
UPSERT agent_presence:researcher SET
    agent_id     = 'agent-researcher',
    tenant_id    = 'tenant-acme',
    status       = 'online',
    last_seen    = time::now(),
    current_task = 'researching SurrealDB vector search';

UPSERT agent_presence:writer SET
    agent_id     = 'agent-writer',
    tenant_id    = 'tenant-acme',
    status       = 'busy',
    last_seen    = time::now(),
    current_task = 'drafting blog post section 2';

-- Check who is online
SELECT agent_id, status, last_seen, current_task
FROM agent_presence
WHERE status != 'offline'
ORDER BY last_seen DESC;

-- Detect stale agents (last seen > 2 minutes ago)
SELECT agent_id, status, last_seen
FROM agent_presence
WHERE last_seen < time::now() - 2m;

-- FINDINGS:
-- UPSERT + LIVE SELECT is the correct presence pattern
-- Stale detection query runs on a timer in the monitor agent
-- Dashboard uses LIVE SELECT — no polling needed
-- next: wire into agent-dashboard RuntimePage
