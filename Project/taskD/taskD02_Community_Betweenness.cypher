// ------------------------------------------------------------
// Create local graph projection
// ------------------------------------------------------------
CALL gds.graph.project.cypher(
  'taskDLocalGraph',
  '
  MATCH (c:Account {id: "C1360393616"})
  RETURN id(c) AS id, labels(c) AS labels
  UNION
  MATCH (c:Account {id: "C1360393616"})-[:TRANSACTION]-(n:Account)
  RETURN DISTINCT id(n) AS id, labels(n) AS labels
  ',
  '
  MATCH (c:Account {id: "C1360393616"})-[r:TRANSACTION]-(n:Account)
  RETURN DISTINCT
         id(startNode(r)) AS source,
         id(endNode(r)) AS target,
         type(r) AS type
  '
)
YIELD graphName, nodeCount, relationshipCount;

// ------------------------------------------------------------
// Local Louvain
// ------------------------------------------------------------
CALL gds.louvain.stream('taskDLocalGraph')
YIELD nodeId, communityId
WITH communityId,
     collect(gds.util.asNode(nodeId).id) AS members,
     count(*) AS community_size
RETURN communityId,
       community_size,
       members
ORDER BY community_size DESC;

// ------------------------------------------------------------
// Local Betweenness
// ------------------------------------------------------------
CALL gds.betweenness.stream('taskDLocalGraph')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).id AS account_id,
       score
ORDER BY score DESC
LIMIT 10;

// ------------------------------------------------------------
// Check betweenness of the central node
// ------------------------------------------------------------
CALL gds.betweenness.stream('taskDLocalGraph')
YIELD nodeId, score
WITH gds.util.asNode(nodeId) AS a, score
WHERE a.id = "C1360393616"
RETURN a.id AS account_id,
       score;

// ------------------------------------------------------------
// Check whether local communities are related to fraud
// ------------------------------------------------------------
CALL gds.louvain.stream('taskDLocalGraph')
YIELD nodeId, communityId
WITH communityId, gds.util.asNode(nodeId) AS a
OPTIONAL MATCH (a)-[r:TRANSACTION]-()
WHERE r.isFraud = 1 OR r.isFlaggedFraud = 1
RETURN communityId,
       collect(DISTINCT a.id) AS members,
       count(r) AS fraud_related_transactions
ORDER BY fraud_related_transactions DESC;

// ------------------------------------------------------------
// Drop the local graph after completion
// ------------------------------------------------------------
CALL gds.graph.drop('taskDLocalGraph')
YIELD graphName;