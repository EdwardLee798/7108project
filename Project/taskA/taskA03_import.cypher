// ------------------------------------------------------------
// Task A: Full dataset import
//
// The PaySim dataset is imported using batched transactions.
// Each row in the CSV file is transformed into:
// - two Account nodes (source and destination)
// - one TRANSACTION relationship
//
// MERGE is used for nodes to avoid duplication.
// CREATE is used for relationships to preserve all transactions.
// ------------------------------------------------------------

LOAD CSV WITH HEADERS FROM 'file:///data.csv' AS row
CALL (row) {

    // Source account node
    MERGE (src:Account {id: row.nameOrig})
    SET src.accountType = CASE
        WHEN row.nameOrig STARTS WITH 'C' THEN 'Customer'
        ELSE 'Merchant'
    END

    // Destination account node
    MERGE (dst:Account {id: row.nameDest})
    SET dst.accountType = CASE
        WHEN row.nameDest STARTS WITH 'C' THEN 'Customer'
        ELSE 'Merchant'
    END

    // Transaction relationship
    CREATE (src)-[:TRANSACTION {
        step: toInteger(row.step),
        type: row.type,
        amount: toFloat(row.amount),
        oldbalanceOrig: toFloat(row.oldbalanceOrg),
        newbalanceOrig: toFloat(row.newbalanceOrig),
        oldbalanceDest: toFloat(row.oldbalanceDest),
        newbalanceDest: toFloat(row.newbalanceDest),
        isFraud: toInteger(row.isFraud),
        isFlaggedFraud: toInteger(row.isFlaggedFraud)
    }]->(dst)

} IN TRANSACTIONS OF 1000 ROWS;