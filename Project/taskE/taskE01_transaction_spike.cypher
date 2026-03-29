// ============================================================
// Task E01: Transaction spike analysis
//
// Identify accounts that show an abnormal spike in transaction
// frequency within a short 3-step window.
// ============================================================



// ------------------------------------------------------------
// E01-1. Export outgoing transactions with step information
// ------------------------------------------------------------

MATCH (a:Account)-[r:TRANSACTION]->()
RETURN a.id AS account_id,
       'OUT' AS direction,
       r.step AS step,
       r.isFraud AS is_fraud,
       r.isFlaggedFraud AS is_flagged_fraud
ORDER BY account_id, step;



// ------------------------------------------------------------
// E01-2. Export incoming transactions with step information
// ------------------------------------------------------------

MATCH ()-[r:TRANSACTION]->(a:Account)
RETURN a.id AS account_id,
       'IN' AS direction,
       r.step AS step,
       r.isFraud AS is_fraud,
       r.isFlaggedFraud AS is_flagged_fraud
ORDER BY account_id, step;