// ============================================================
// Task E03: Fraud activity timeline
//
// Analyze the distribution of fraudulent transactions across
// the 744 time steps.
// ============================================================



// ------------------------------------------------------------
// E03-1. Fraud transactions per step
// ------------------------------------------------------------

MATCH ()-[r:TRANSACTION]->()
WHERE r.isFraud = 1
RETURN r.step AS step,
       count(*) AS fraud_count
ORDER BY step;



// ------------------------------------------------------------
// E03-2. Flagged fraud transactions per step
// ------------------------------------------------------------

MATCH ()-[r:TRANSACTION]->()
WHERE r.isFlaggedFraud = 1
RETURN r.step AS step,
       count(*) AS flagged_count
ORDER BY step;



// ------------------------------------------------------------
// E03-3. Fraud source account activity span
// ------------------------------------------------------------

MATCH (a:Account)-[r:TRANSACTION]->()
WHERE r.isFraud = 1
RETURN a.id AS fraud_source_account,
       min(r.step) AS first_step,
       max(r.step) AS last_step,
       max(r.step) - min(r.step) AS active_span,
       count(*) AS fraud_tx_count
ORDER BY fraud_tx_count DESC, active_span ASC
LIMIT 30;