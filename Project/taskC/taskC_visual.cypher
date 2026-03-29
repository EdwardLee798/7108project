// ============================================================
// Step1：Identify and label fraudulent accounts
// ============================================================

MATCH (a:Account)
WHERE EXISTS {
    MATCH (a)-[r:TRANSACTION]->()
    WHERE r.isFraud = 1 OR r.isFlaggedFraud = 1
}
SET a:FraudAccount;

// Add display label for visualization
MATCH (a:FraudAccount)
SET a.displayLabel = "[F] " + a.id;

// ============================================================
// Step2: Configure node visualization
// ============================================================

// All accounts have basic label
MATCH (a:Account)
SET a.displayLabel = a.id;

// Fraud accounts override label
MATCH (a:FraudAccount)
SET a.displayLabel = "[F] " + a.id;

// ============================================================
// Step3: Set relationship display properties
// ============================================================

MATCH ()-[r:TRANSACTION]->()
SET r.displayLabel =
    "amt: " + toString(r.amount) +
    ", step: " + toString(r.step);


// ============================================================
// Step4: Extract fraud-related subgraph
// ============================================================

MATCH (a:FraudAccount)-[r:TRANSACTION]->(b:Account)
RETURN a, r, b
LIMIT 100;