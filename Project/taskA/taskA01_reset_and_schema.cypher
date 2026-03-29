// ------------------------------------------------------------
// Task A: Reset database
//
// Clear all existing nodes and relationships to ensure a clean
// environment before importing the PaySim dataset.
// ------------------------------------------------------------

MATCH (n)
DETACH DELETE n;