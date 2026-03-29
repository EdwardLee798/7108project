// ------------------------------------------------------------
// Task A: Validation queries
//
// These queries verify that the dataset has been correctly
// imported and that the graph structure is consistent with
// expectations.
// ------------------------------------------------------------

// Total number of account nodes
MATCH (n:Account)
RETURN count(n) AS account_count;

// Total number of transaction relationships
MATCH ()-[r:TRANSACTION]->()
RETURN count(r) AS transaction_count;

// Sample subgraph
MATCH (a:Account)-[r:TRANSACTION]->(b:Account)
RETURN a, r, b
LIMIT 20;

// Account type distribution
MATCH (a:Account)
RETURN a.accountType AS account_type, count(*) AS cnt
ORDER BY cnt DESC;

// Transaction type distribution
MATCH ()-[r:TRANSACTION]->()
RETURN r.type AS transaction_type, count(*) AS cnt
ORDER BY cnt DESC;

// Fraud transactions
MATCH ()-[r:TRANSACTION]->()
WHERE r.isFraud = 1
RETURN count(r) AS fraud_transactions;

// Flagged fraud transactions
MATCH ()-[r:TRANSACTION]->()
WHERE r.isFlaggedFraud = 1
RETURN count(r) AS flagged_fraud_transactions;