// ============================================================
// Task B03: Mule pattern detection
// ============================================================
//
// This file contains the mule analysis workflow:
//
// 1. Identify candidate mule accounts that both receive from
//    multiple distinct sources and send to multiple distinct
//    destinations.
// 2. Analyse one selected mule candidate in detail.
// 3. Show incoming and outgoing transaction type composition.
// 4. Check whether the candidate is directly connected to
//    fraud-labelled transactions.
// 5. Visualize the local mule structure.
//
// Selected example account used in this analysis:
// C1360393616
// ============================================================



// ------------------------------------------------------------
// B03-1. Basic mule candidate screening
// ------------------------------------------------------------

MATCH (a:Account)
OPTIONAL MATCH (src:Account)-[:TRANSACTION]->(a)
WITH a, count(DISTINCT src) AS in_degree
OPTIONAL MATCH (a)-[:TRANSACTION]->(dst:Account)
WITH a, in_degree, count(DISTINCT dst) AS out_degree
WHERE in_degree >= 2 AND out_degree >= 2
RETURN a.id AS account_id,
       in_degree,
       out_degree
ORDER BY in_degree DESC, out_degree DESC
LIMIT 20;



// ------------------------------------------------------------
// B03-2. Detail analysis for one mule candidate
//
// Selected account: C1360393616
// ------------------------------------------------------------

MATCH (a:Account {id: "C1360393616"})
OPTIONAL MATCH (src:Account)-[rin:TRANSACTION]->(a)
WITH a,
     count(DISTINCT src) AS in_degree,
     count(rin) AS incoming_transactions,
     sum(rin.amount) AS incoming_total_amount,
     sum(CASE WHEN rin.isFraud = 1 THEN 1 ELSE 0 END) AS incoming_fraud_count
OPTIONAL MATCH (a)-[rout:TRANSACTION]->(dst:Account)
RETURN a.id AS account_id,
       in_degree,
       incoming_transactions,
       incoming_total_amount,
       incoming_fraud_count,
       count(DISTINCT dst) AS out_degree,
       count(rout) AS outgoing_transactions,
       sum(rout.amount) AS outgoing_total_amount,
       sum(CASE WHEN rout.isFraud = 1 THEN 1 ELSE 0 END) AS outgoing_fraud_count;



// ------------------------------------------------------------
// B03-3. Incoming and outgoing transaction type breakdown
// ------------------------------------------------------------

MATCH (src:Account)-[r:TRANSACTION]->(a:Account {id: "C1360393616"})
RETURN 'IN' AS direction,
       r.type AS transaction_type,
       count(*) AS transaction_count,
       sum(r.amount) AS total_amount

UNION ALL

MATCH (a:Account {id: "C1360393616"})-[r:TRANSACTION]->(dst:Account)
RETURN 'OUT' AS direction,
       r.type AS transaction_type,
       count(*) AS transaction_count,
       sum(r.amount) AS total_amount
ORDER BY direction, transaction_count DESC;



// ------------------------------------------------------------
// B03-4. Fraud-labelled transactions around mule candidate
// ------------------------------------------------------------

MATCH (src:Account)-[r:TRANSACTION]->(a:Account {id: "C1360393616"})
WHERE r.isFraud = 1
RETURN 'IN' AS direction,
       src.id AS other_account,
       r.step AS step,
       r.type AS transaction_type,
       r.amount AS amount

UNION ALL

MATCH (a:Account {id: "C1360393616"})-[r:TRANSACTION]->(dst:Account)
WHERE r.isFraud = 1
RETURN 'OUT' AS direction,
       dst.id AS other_account,
       r.step AS step,
       r.type AS transaction_type,
       r.amount AS amount;



// ------------------------------------------------------------
// B03-5. Local visualization of the mule structure
// ------------------------------------------------------------

MATCH (n:Account {id: "C1360393616"})
OPTIONAL MATCH (src:Account)-[rin:TRANSACTION]->(n)
OPTIONAL MATCH (n)-[rout:TRANSACTION]->(dst:Account)
RETURN src, rin, n, rout, dst
LIMIT 30;