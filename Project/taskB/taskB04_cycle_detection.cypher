// ============================================================
// Task B04: Cycle detection attempts
// ============================================================
//
// This file records the cycle-detection queries attempted in
// the current stage of Task B.
//
// Result summary at this stage:
// - No stable 3+ account cycle was detected.
// - Directed and weak interaction-based variants were tested.
// - The imported graph appears to be dominated by aggregation
//   and redistribution patterns rather than closed loops.
//
// These queries are retained for documentation and reporting.
// ============================================================



// ------------------------------------------------------------
// B04-1. Directed 3-account cycle
// ------------------------------------------------------------

MATCH (a:Account)-[:TRANSACTION]->(b:Account)
MATCH (b)-[:TRANSACTION]->(c:Account)
MATCH (c)-[:TRANSACTION]->(a)
WHERE a <> b AND b <> c AND a <> c
  AND a.id < b.id AND b.id < c.id
RETURN a.id AS account_a,
       b.id AS account_b,
       c.id AS account_c
LIMIT 20;



// ------------------------------------------------------------
// B04-2. Directed 4-account cycle
// ------------------------------------------------------------

MATCH (a:Account)-[:TRANSACTION]->(b:Account)
MATCH (b)-[:TRANSACTION]->(c:Account)
MATCH (c)-[:TRANSACTION]->(d:Account)
MATCH (d)-[:TRANSACTION]->(a)
WHERE a <> b AND a <> c AND a <> d
  AND b <> c AND b <> d
  AND c <> d
  AND a.id < b.id
  AND a.id < c.id
  AND a.id < d.id
RETURN a.id AS account_a,
       b.id AS account_b,
       c.id AS account_c,
       d.id AS account_d
LIMIT 20;



// ------------------------------------------------------------
// B04-3. Undirected 3-account interaction cycle
// ------------------------------------------------------------

MATCH (a:Account)-[:TRANSACTION]-(b:Account)
MATCH (b)-[:TRANSACTION]-(c:Account)
MATCH (c)-[:TRANSACTION]-(a:Account)
WHERE a <> b AND b <> c AND a <> c
  AND a.id < b.id AND b.id < c.id
RETURN a.id AS account_a,
       b.id AS account_b,
       c.id AS account_c
LIMIT 20;



// ------------------------------------------------------------
// B04-4. Local cycle search around the mule candidate
// ------------------------------------------------------------

MATCH (a:Account {id: "C1360393616"})-[:TRANSACTION]-(b:Account)
MATCH (b)-[:TRANSACTION]-(c:Account)
MATCH (c)-[:TRANSACTION]-(a)
WHERE a <> b AND a <> c AND b <> c
  AND b.id < c.id
RETURN a.id AS account_a,
       b.id AS account_b,
       c.id AS account_c
LIMIT 20;