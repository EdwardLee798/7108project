// ============================================================
// Task B01: Fan-in pattern detection
// ============================================================
//
// This file contains the fan-in analysis workflow:
//
// 1. Identify accounts with high fan-in.
// 2. Analyse one selected fan-in candidate in detail.
// 3. Show incoming transaction type composition.
// 4. Check whether the candidate is directly connected to
//    fraud-labelled incoming transactions.
// 5. Visualize the local fan-in structure.
//
// Selected example account used in this analysis:
// C1286084959
// ============================================================



// ------------------------------------------------------------
// B01-1. Basic fan-in screening
//
// Identify accounts that receive transactions from many
// distinct source accounts.
// ------------------------------------------------------------

MATCH (src:Account)-[:TRANSACTION]->(dst:Account)
WITH dst, count(DISTINCT src) AS in_degree
WHERE in_degree >= 10
RETURN dst.id AS account_id,
       in_degree
ORDER BY in_degree DESC
LIMIT 20;



// ------------------------------------------------------------
// B01-2. Detail analysis for one fan-in candidate
//
// Selected account: C1286084959
// ------------------------------------------------------------

MATCH (src:Account)-[r:TRANSACTION]->(dst:Account {id: "C1286084959"})
RETURN dst.id AS account_id,
       count(DISTINCT src) AS in_degree,
       count(r) AS incoming_transactions,
       sum(r.amount) AS total_amount,
       avg(r.amount) AS avg_amount,
       min(r.amount) AS min_amount,
       max(r.amount) AS max_amount,
       sum(CASE WHEN r.isFraud = 1 THEN 1 ELSE 0 END) AS fraud_count,
       sum(CASE WHEN r.isFlaggedFraud = 1 THEN 1 ELSE 0 END) AS flagged_fraud_count;



// ------------------------------------------------------------
// B01-3. Incoming transaction type breakdown
// ------------------------------------------------------------

MATCH (:Account)-[r:TRANSACTION]->(dst:Account {id: "C1286084959"})
RETURN dst.id AS account_id,
       r.type AS transaction_type,
       count(*) AS transaction_count,
       sum(r.amount) AS total_amount
ORDER BY transaction_count DESC;



// ------------------------------------------------------------
// B01-4. Fraud-labelled incoming transactions
// ------------------------------------------------------------

MATCH (src:Account)-[r:TRANSACTION]->(dst:Account {id: "C1286084959"})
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
// B01-5. Local visualization of the fan-in structure
// ------------------------------------------------------------

MATCH (src:Account)-[r:TRANSACTION]->(dst:Account {id: "C1286084959"})
RETURN src, r, dst
LIMIT 30;