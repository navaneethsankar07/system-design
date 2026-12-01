# MongoDB Partitioning — Experiment Results

## Environment

- MongoDB 8.0.38
- Mongosh 2.14.3
- Docker Compose
- One config server replica set
- Two single-member shard replica sets
- One mongos query router
- Local single-host environment

## Cluster Initialization

Successfully initialized a MongoDB sharded cluster containing shard1RS and shard2RS.

The balancer was initially disabled to control data placement and migration experiments.

## Range-Based Sharding

Created a range-sharded collection using customer_id as the shard key.

Inserted 10,000 documents with sequential customer IDs.

| Shard | Owned Documents | Distribution |
|---|---:|---:|
| shard1RS | 5,000 | 50% |
| shard2RS | 5,000 | 50% |
| Total | 10,000 | 100% |

The collection was manually partitioned at customer_id 5000.

## Hashed Sharding

Created a second collection using a hashed customer_id shard key.

Inserted another 10,000 documents.

| Shard | Owned Documents | Distribution |
|---|---:|---:|
| shard1RS | 5,008 | 50.08% |
| shard2RS | 4,992 | 49.92% |
| Total | 10,000 | 100% |

Hashed sharding produced a nearly uniform document distribution for the tested sequential customer IDs.

## Targeted Queries

Equality queries containing the shard key were routed to individual shards.

Observed execution statistics:

- Execution stage: SINGLE_SHARD
- Index scan: IXSCAN
- Documents examined: 1
- Documents returned: 1
- Execution time: 1–3 ms

## Scatter-Gather Queries

Queries filtering by status without the shard key contacted both shards.

Observed execution statistics:

- Execution stage: SHARD_MERGE
- Scan type: COLLSCAN
- Shards contacted: 2
- Documents examined: 10,000
- Documents returned: 5,000
- Execution time: 4–6 ms

The difference in documents examined reflects both query selectivity and index availability, not solely sharding.

## Range vs Hashed Query Routing

| Query | Range Sharding | Hashed Sharding |
|---|---|---|
| Shard key equality | Single shard | Single shard |
| Tested shard key range | Single shard | Both shards |
| Non-shard-key status filter | Both shards | Not tested |

Range-based sharding preserved key locality, while hashed sharding distributed sequential keys more uniformly without manually selecting ranges based on the original customer IDs.

## Chunk Migration

Split the range-sharded collection at customer_id 2500.

Migrated the range containing customer IDs 2500–4999 from shard1RS to shard2RS.

| Shard | Before Migration | After Migration |
|---|---:|---:|
| shard1RS | 5,000 | 2,500 |
| shard2RS | 5,000 | 7,500 |
| Total owned documents | 10,000 | 10,000 |

Reported migration duration: 220 ms.

All 10,000 documents remained accessible through mongos after migration.

## Orphaned Documents

Immediately after migration, shard1RS reported 2,500 orphaned documents.

These were physical copies remaining on the source shard after ownership had transferred to the destination shard.

MongoDB performs asynchronous range cleanup.

The logical collection count remained 10,000.

Final physical cleanup was not independently verified.

## Balancer

Successfully enabled the balancer.

The collection reported balancerCompliant: true despite the 25:75 document distribution.

MongoDB balancing considers data sizes and migration thresholds rather than requiring equal document counts.

## Key Observations

- Sharding distributes different subsets of data across database servers.
- Hashed sharding can distribute sequential shard keys nearly uniformly.
- Range-based sharding preserves key locality.
- Appropriate shard key conditions enable targeted queries.
- Queries without suitable shard key conditions may require scatter-gather execution.
- Chunk migration changes data ownership without changing the logical collection interface.
- Temporary orphaned documents can exist after migration.
- Balancing does not require equal document counts.

## Limitations

- All components run on a single physical machine.
- Each shard contains only one replica set member.
- Authentication and TLS are disabled.
- No production-scale throughput benchmark was conducted.
- Query execution times are individual local observations.
- Continuous availability during migration was not measured.
- Vertical partitioning was not implemented.

## Conclusion

Successfully demonstrated distributed horizontal partitioning using MongoDB, including range-based and hashed sharding, query routing, data distribution, chunk migration, and balancer behaviour.