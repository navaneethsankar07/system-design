# Database Partitioning and Sharding

## Overview

Partitioning divides a dataset into smaller subsets to improve scalability, manageability, and potentially query performance.

## Horizontal Partitioning

Horizontal partitioning divides records into different partitions while maintaining the same data structure.

## Vertical Partitioning

Vertical partitioning separates fields or columns into different tables or collections.

## Sharding

Sharding distributes horizontally partitioned data across multiple database servers.

MongoDB implements sharding using shard replica sets, config servers, and mongos query routers.

## Sharded Cluster Components

### Shards

Store subsets of the complete dataset.

### Config Servers

Maintain cluster metadata, including information about data distribution.

### Mongos

Routes application queries to the appropriate shards and combines results when required.

## Shard Key

The shard key determines how documents are distributed across shards.

A good shard key considers:

- Cardinality.
- Value frequency.
- Monotonicity.
- Query patterns.
- Write distribution.

## Range-Based Sharding

Documents are distributed according to ranges of shard key values.

Advantages:

- Preserves key locality.
- Supports efficient targeting for appropriate range queries.

Disadvantages:

- Sequential keys can create write hotspots.
- Uneven key distribution can cause imbalance.

## Hashed Sharding

Documents are distributed according to hashed shard key values.

Advantages:

- Usually improves distribution of sequential keys.
- Can reduce write hotspots.

Disadvantages:

- Does not preserve original key locality.
- Range queries may contact multiple shards.

## Targeted Queries

Queries containing appropriate shard key conditions can be routed to specific shards.

## Scatter-Gather Queries

Queries that cannot be targeted may be sent to multiple shards. Mongos collects and merges their results.

## Chunks

Chunks represent ranges of shard key values assigned to shards.

MongoDB uses range metadata to determine document placement and query routing.

## Chunk Migration

Data ranges can be migrated between shards without changing how applications access the collection through mongos.

## Balancer

The balancer migrates data ranges according to cluster balancing policies.

Balancing does not necessarily produce equal document counts across shards.

## Practical Experiments

- Config server initialization.
- Two-shard cluster configuration.
- Mongos query routing.
- Range-based sharding.
- Hashed sharding.
- Data distribution inspection.
- Targeted and scatter-gather queries.
- Manual chunk migration.
- Balancer configuration.
- Shard key selection.

## Replication vs Sharding

Replication maintains copies of the same dataset.

Sharding distributes different subsets of a dataset across database servers.

Production systems can combine both by implementing each shard as a replica set.

## Limitations

This project uses single-member shard replica sets and a single-member config server replica set.

It demonstrates horizontal partitioning but does not provide production-grade high availability.

All containers run on one physical machine, so the experiments do not establish real distributed throughput improvements.

## Key Takeaway

Sharding enables horizontal database scaling, but its effectiveness depends heavily on shard key selection, workload characteristics, query routing, and data distribution.