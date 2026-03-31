// ============================================================
// Task E02: Balance anomaly detection
//
// Identify transactions where the reported balance changes are
// inconsistent with the transaction amount.
// ============================================================



// ------------------------------------------------------------
// E02-1. Detailed anomaly records
// ------------------------------------------------------------

MATCH (a:Account)-[r:TRANSACTION]->(b:Account)
WITH a, b, r,
     abs((r.oldbalanceOrig - r.newbalanceOrig) - r.amount) AS orig_diff,
     abs((r.newbalanceDest - r.oldbalanceDest) - r.amount) AS dest_diff
WHERE orig_diff > 1 OR dest_diff > 1
RETURN a.id AS source_account,
       b.id AS destination_account,
       r.step AS step,
       r.type AS transaction_type,
       r.amount AS amount,
       r.oldbalanceOrig AS oldbalance_orig,
       r.newbalanceOrig AS newbalance_orig,
       r.oldbalanceDest AS oldbalance_dest,
       r.newbalanceDest AS newbalance_dest,
       orig_diff,
       dest_diff,
       r.isFraud AS is_fraud,
       r.isFlaggedFraud AS is_flagged_fraud
ORDER BY orig_diff DESC, dest_diff DESC
LIMIT 100;



// ------------------------------------------------------------
// E02-2. Summary by transaction type
// ------------------------------------------------------------

MATCH ()-[r:TRANSACTION]->()
WITH r,
     abs((r.oldbalanceOrig - r.newbalanceOrig) - r.amount) AS orig_diff,
     abs((r.newbalanceDest - r.oldbalanceDest) - r.amount) AS dest_diff
WHERE orig_diff > 1 OR dest_diff > 1
RETURN r.type AS transaction_type,
       count(*) AS anomaly_count,
       sum(CASE WHEN r.isFraud = 1 THEN 1 ELSE 0 END) AS fraud_count,
       sum(CASE WHEN r.isFlaggedFraud = 1 THEN 1 ELSE 0 END) AS flagged_fraud_count
ORDER BY anomaly_count DESC;