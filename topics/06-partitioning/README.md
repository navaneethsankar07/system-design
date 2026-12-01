# MongoDB Partitioning and Sharding

A hands-on implementation of distributed horizontal partitioning using MongoDB 8.0 and Docker Compose.

## Architecture

- One config server replica set
- Two single-member shard replica sets
- One mongos query router

## Concepts Covered

- Range-based and hashed sharding
- Shard key selection and data distribution
- Targeted and scatter-gather queries
- Chunk splitting and migration
- Balancing and orphaned documents

## Getting Started

Initialize the cluster:

```bash
chmod +x scripts/init.sh
./scripts/init.sh
```

Seed the range-sharded and hash-sharded collections:

```bash
docker compose exec -T mongos \
  mongosh --quiet < scripts/seed-range.js

docker compose exec -T mongos \
  mongosh --quiet < scripts/seed-hashed.js
```

Connect to the query router:

```bash
docker compose exec mongos mongosh
```

Inspect the cluster and data distribution:

```javascript
use partition_demo

sh.status()
db.orders_range.getShardDistribution()
db.orders_hashed.getShardDistribution()
```

## Experimental Results

### Data Distribution

| Strategy | Shard 1 | Shard 2 |
|---|---:|---:|
| Range-based | 5,000 (50%) | 5,000 (50%) |
| Hashed | 5,008 (50.08%) | 4,992 (49.92%) |
| Range after migration | 2,500 (25%) | 7,500 (75%) |

Total documents: 20,000 across both collections.

### Query Routing

| Query | Range-based | Hashed |
|---|---|---|
| Shard key equality | Single shard | Single shard |
| Tested shard key range | Single shard | Both shards |
| Non-shard-key filter | Both shards | Not tested |

### Key Observations

- Indexed equality queries examined one document on a single shard.
- An unindexed scatter-gather query examined 10,000 documents across both shards.
- Successfully migrated 2,500 documents in a reported 220 ms.
- All 10,000 range-sharded documents remained accessible after migration.
- Observed temporary orphaned documents and balancer compliance despite unequal distribution.

## Cleanup

```bash
docker compose down
```

To reset the cluster and delete its data:

```bash
docker compose down -v
```

## Documentation

- [Partitioning Concepts](docs/partitioning.md)
- [Experiment Results](docs/experiment-results.md)

This project is intended for local educational use, not production deployment.