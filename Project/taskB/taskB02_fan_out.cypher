// ============================================================
// Task B02: Fan-out pattern detection
// ============================================================
//
// This file contains the fan-out analysis workflow:
//
// 1. Identify accounts with non-trivial fan-out.
// 2. Analyse one selected fan-out candidate in detail.
// 3. Show outgoing transaction type composition.
// 4. Check whether the candidate is directly connected to
//    fraud-labelled outgoing transactions.
// 5. Visualize the local fan-out structure.
//
// Selected example account used in this analysis:
// C2098525306
// ============================================================



// ------------------------------------------------------------
// B02-1. Basic fan-out screening
//
// The threshold is set to 3 because larger thresholds returned
// no results in the imported graph.
// ------------------------------------------------------------

MATCH (src:Account)-[:TRANSACTION]->(dst:Account)
WITH src, count(DISTINCT dst) AS out_degree
WHERE out_degree >= 3
RETURN src.id AS account_id,
       out_degree
ORDER BY out_degree DESC
LIMIT 20;



// ------------------------------------------------------------
// B02-2. Detail analysis for one fan-out candidate
//
// Selected account: C2098525306
// ------------------------------------------------------------

MATCH (src:Account {id: "C2098525306"})-[r:TRANSACTION]->(dst:Account)
RETURN src.id AS account_id,
       count(DISTINCT dst) AS out_degree,
       count(r) AS outgoing_transactions,
       sum(r.amount) AS total_amount,
       avg(r.amount) AS avg_amount,
       min(r.amount) AS min_amount,
       max(r.amount) AS max_amount,
       sum(CASE WHEN r.isFraud = 1 THEN 1 ELSE 0 END) AS fraud_count,
       sum(CASE WHEN r.isFlaggedFraud = 1 THEN 1 ELSE 0 END) AS flagged_fraud_count;



// ------------------------------------------------------------
// B02-3. Outgoing transaction type breakdown
// ------------------------------------------------------------

MATCH (src:Account {id: "C2098525306"})-[r:TRANSACTION]->(:Account)
RETURN src.id AS account_id,
       r.type AS transaction_type,
       count(*) AS transaction_count,
       sum(r.amount) AS total_amount
ORDER BY transaction_count DESC;



// ------------------------------------------------------------
// B02-4. Fraud-labelled outgoing transactions
// ------------------------------------------------------------

MATCH (src:Account {id: "C2098525306"})-[r:TRANSACTION]->(dst:Account)
WHERE r.isFraud = 1
RETURN src.id AS source_account,
       dst.id AS target_account,
       r.step AS step,
       r.type AS transaction_type,
       r.amount AS amount,
       r.isFlaggedFraud AS is_flagged_fraud
ORDER BY r.amount DESC
LIMIT 50;



// ------------------------------------------------------------
// B02-5. Local visualization of the fan-out structure
// ------------------------------------------------------------

MATCH (src:Account {id: "C2098525306"})-[r:TRANSACTION]->(dst:Account)
RETURN src, r, dst
LIMIT 30;