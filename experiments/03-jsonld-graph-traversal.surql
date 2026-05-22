-- Experiment: JSON-LD Knowledge Graph Traversal
-- Goal: model Schema.org JSON-LD objects and traverse the graph
-- Status: planned → in progress
-- ─────────────────────────────────────────────────────────────────────────────

USE NS labs DB knowledge_graph;

-- Schema.org JSON-LD tables
DEFINE TABLE s_action SCHEMAFULL;      -- schema:Action (objectives, tasks)
DEFINE TABLE s_creative_work SCHEMAFULL; -- schema:CreativeWork (artifacts)
DEFINE TABLE s_software_agent SCHEMAFULL; -- schema:SoftwareAgent (agents)
DEFINE TABLE s_rating SCHEMAFULL;      -- schema:Rating (trust records)

-- Edge tables
DEFINE TABLE produces    SCHEMAFULL TYPE RELATION IN s_software_agent OUT s_creative_work;
DEFINE TABLE executes    SCHEMAFULL TYPE RELATION IN s_software_agent OUT s_action;
DEFINE TABLE has_trust   SCHEMAFULL TYPE RELATION IN s_creative_work  OUT s_rating;
DEFINE TABLE part_of     SCHEMAFULL TYPE RELATION IN s_action         OUT s_action;

-- Seed data
CREATE s_software_agent:orch SET `@type` = 'SoftwareAgent', name = 'Orchestrator', `@id` = 'urn:agent:orch';
CREATE s_software_agent:res  SET `@type` = 'SoftwareAgent', name = 'Researcher',   `@id` = 'urn:agent:res';
CREATE s_software_agent:wrt  SET `@type` = 'SoftwareAgent', name = 'Writer',       `@id` = 'urn:agent:wrt';

CREATE s_action:obj1 SET `@type` = 'Action', name = 'Write SurrealDB overview', actionStatus = 'CompletedActionStatus';
CREATE s_action:t1   SET `@type` = 'Action', name = 'Research SurrealDB',       actionStatus = 'CompletedActionStatus';
CREATE s_action:t2   SET `@type` = 'Action', name = 'Write article draft',      actionStatus = 'CompletedActionStatus';

CREATE s_creative_work:a1 SET `@type` = 'BlogPosting', name = 'SurrealDB: The Agent Database', encodingFormat = 'text/markdown';
CREATE s_rating:r1 SET `@type` = 'Rating', ratingValue = 0.91, description = 'CLEAR evaluation passed';

-- Build the knowledge graph
RELATE s_software_agent:orch -> executes -> s_action:obj1;
RELATE s_software_agent:res  -> executes -> s_action:t1;
RELATE s_software_agent:wrt  -> executes -> s_action:t2;
RELATE s_action:t1 -> part_of -> s_action:obj1;
RELATE s_action:t2 -> part_of -> s_action:obj1;
RELATE s_software_agent:wrt -> produces -> s_creative_work:a1;
RELATE s_creative_work:a1 -> has_trust -> s_rating:r1;

-- Traversal 1: what did the orchestrator execute?
SELECT ->executes->s_action.name FROM s_software_agent:orch;

-- Traversal 2: what artifacts has the writer produced with trust records?
SELECT ->produces->s_creative_work->has_trust->s_rating.ratingValue AS trust
FROM s_software_agent:wrt;

-- Traversal 3: find all trusted artifacts (ratingValue >= 0.7)
SELECT name, `@type`
FROM s_creative_work
WHERE ->has_trust->s_rating.ratingValue >= 0.7;

-- FINDINGS:
-- Schema.org RELATE traversal works cleanly in SurrealQL
-- Multi-hop: agent → produces → artifact → has_trust → rating in one query
-- next: add FTS over name/description fields for semantic search across graph
