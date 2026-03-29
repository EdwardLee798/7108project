// ------------------------------------------------------------
// Create graph projection
// ------------------------------------------------------------

CALL gds.graph.project(
  'transactionGraph',
  'Account',
  {
    TRANSACTION: {
      type: 'TRANSACTION',
      orientation: 'NATURAL'
    }
  }
)
YIELD graphName, nodeCount, relationshipCount;

// ------------------------------------------------------------
// Run PageRank top 10
// ------------------------------------------------------------
CALL gds.pageRank.stream('transactionGraph')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).id AS account_id,
       score
ORDER BY score DESC
LIMIT 10;

// ------------------------------------------------------------
// Check whether top 10 is related to fraud
// ------------------------------------------------------------

CALL gds.pageRank.stream('transactionGraph')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS a, score
ORDER BY score DESC
LIMIT 10
OPTIONAL MATCH (a)-[r:TRANSACTION]-()
WHERE r.isFraud = 1 OR r.isFlaggedFraud = 1
RETURN a.id AS account_id,
       score,
       count(r) AS fraud_related_transactions
ORDER BY score DESC;

// ------------------------------------------------------------
// Account type inspection
// ------------------------------------------------------------
CALL gds.pageRank.stream('transactionGraph')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS a, score
ORDER BY score DESC
LIMIT 10
RETURN a.id AS account_id,
       a.accountType AS account_type,
       score
ORDER BY score DESC;