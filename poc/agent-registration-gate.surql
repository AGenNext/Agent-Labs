-- POC: Agent Registration Gate
-- Goal: prove ASSERT enforces capability requirements at DB level
-- No application-layer validation needed.
-- ─────────────────────────────────────────────────────────────────────────────

USE NS labs DB registration_gate;

DEFINE TABLE agent SCHEMAFULL;
DEFINE FIELD name         ON TABLE agent TYPE string ASSERT $value != NONE;
DEFINE FIELD agent_id     ON TABLE agent TYPE string ASSERT $value != NONE;
DEFINE FIELD tenant_id    ON TABLE agent TYPE string ASSERT $value != NONE;
DEFINE FIELD capabilities ON TABLE agent TYPE object
    ASSERT
        $value.analytics  = true AND
        $value.billing    = true AND
        $value.health     = true AND
        $value.tracing    = true AND
        $value.auth       = true AND
        $value.artifacts  = true AND
        $value.skills     = true AND
        $value.trust      = true;

-- Test 1: Valid registration — all capabilities true
CREATE agent SET
    name       = 'Researcher',
    agent_id   = 'agent-researcher',
    tenant_id  = 'tenant-acme',
    capabilities = {
        analytics: true, billing: true, health: true, tracing: true,
        auth: true, artifacts: true, skills: true, trust: true
    };
-- Expected: success, record created

-- Test 2: Missing capability — should FAIL
-- CREATE agent SET
--     name      = 'Bad Agent',
--     agent_id  = 'agent-bad',
--     tenant_id = 'tenant-acme',
--     capabilities = {
--         analytics: true, billing: false,  -- missing billing!
--         health: true, tracing: true,
--         auth: true, artifacts: true, skills: true, trust: true
--     };
-- Expected: Error: Found value for field `capabilities`, with check:
--   $value.billing = true

-- Test 3: No capabilities at all — should FAIL
-- CREATE agent SET name = 'Empty', agent_id = 'agent-empty', tenant_id = 'acme';
-- Expected: Error: Found NONE for field `capabilities`, with check: ...

-- RESULT: ASSERT enforces the registration gate at the DB layer.
-- The runtime can trust that every agent:agent record has all 8 capabilities.
-- Application code only needs to call CREATE — the DB rejects invalid agents.

SELECT name, agent_id, capabilities FROM agent;
