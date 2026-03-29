// ============================================================
// Task B05: Shortest path and path exploration
// ============================================================
//
// This file contains the path-based analysis workflow:
//
// 1. Attempt shortest paths between suspicious candidates.
// 2. Inspect direct neighbors of the mule candidate.
// 3. Compute local shortest paths through the mule candidate.
// 4. Explore explicit 2-hop transaction paths through the
//    mule node.
// 5. Explore longer paths from one outgoing neighbor.
//
// Example accounts used in this analysis:
// - Fan-in candidate: C1286084959
// - Mule candidate:   C1360393616
// - Incoming neighbor: C571251299
// - Outgoing neighbors: C654237876, M1163496950
// ============================================================



// ------------------------------------------------------------
// B05-1. Shortest path between suspicious candidates
// ------------------------------------------------------------

MATCH (src:Account {id: "C1286084959"}),
      (dst:Account {id: "C1360393616"})
MATCH p = shortestPath((src)-[:TRANSACTION*..6]->(dst))
RETURN p;



// ------------------------------------------------------------
// B05-2. Reverse-direction shortest path
// ------------------------------------------------------------

MATCH (src:Account {id: "C1360393616"}),
      (dst:Account {id: "C1286084959"})
MATCH p = shortestPath((src)-[:TRANSACTION*..6]->(dst))
RETURN p;



// ------------------------------------------------------------
// B05-3. Inspect direct neighbors of the mule candidate
// ------------------------------------------------------------

MATCH (src:Account)-[:TRANSACTION]->(a:Account {id: "C1360393616"})
RETURN src.id AS neighbor_id, 'IN' AS direction
LIMIT 10

UNION ALL

MATCH (a:Account {id: "C1360393616"})-[:TRANSACTION]->(dst:Account)
RETURN dst.id AS neighbor_id, 'OUT' AS direction
LIMIT 10;



// ------------------------------------------------------------
// B05-4. Local shortest path through mule candidate
// ------------------------------------------------------------

MATCH (src:Account {id: "C571251299"}),
      (dst:Account {id: "C654237876"})
MATCH p = shortestPath((src)-[:TRANSACTION*..3]->(dst))
RETURN p;



// ------------------------------------------------------------
// B05-5. Local shortest path through mule candidate
// ------------------------------------------------------------

MATCH (src:Account {id: "C571251299"}),
      (dst:Account {id: "M1163496950"})
MATCH p = shortestPath((src)-[:TRANSACTION*..3]->(dst))
RETURN p;



// ------------------------------------------------------------
// B05-6. Explicit path exploration through the mule candidate
// ------------------------------------------------------------

MATCH p = (src:Account)-[:TRANSACTION]->(m:Account {id: "C1360393616"})-[:TRANSACTION]->(dst:Account)
RETURN p
LIMIT 20;



// ------------------------------------------------------------
// B05-7. Further path exploration from one outgoing neighbor
// ------------------------------------------------------------

MATCH p = (a:Account {id: "C654237876"})-[:TRANSACTION*1..3]->(b:Account)
RETURN p
LIMIT 10;