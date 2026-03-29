// ------------------------------------------------------------
// Task A: Constraints and indexes
//
// A uniqueness constraint is defined on Account.id to prevent
// duplicate nodes during MERGE operations.
//
// Additional indexes are created to improve query performance
// for later analytical tasks, including fraud detection and
// temporal analysis.
// ------------------------------------------------------------

// Ensure each account node is unique.
CREATE CONSTRAINT account_id IF NOT EXISTS
FOR (a:Account)
REQUIRE a.id IS UNIQUE;

// Index for distinguishing account types.
CREATE INDEX account_type IF NOT EXISTS
FOR (a:Account)
ON (a.accountType);

// Index for temporal queries.
CREATE INDEX transaction_step IF NOT EXISTS
FOR ()-[r:TRANSACTION]-()
ON (r.step);

// Index for transaction type filtering.
CREATE INDEX transaction_type IF NOT EXISTS
FOR ()-[r:TRANSACTION]-()
ON (r.type);

// Index for fraud detection queries.
CREATE INDEX transaction_isFraud IF NOT EXISTS
FOR ()-[r:TRANSACTION]-()
ON (r.isFraud);

// Index for amount-based filtering.
CREATE INDEX transaction_amount IF NOT EXISTS
FOR ()-[r:TRANSACTION]-()
ON (r.amount);