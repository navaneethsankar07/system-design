# MongoDB Replication

A hands-on implementation of database replication and automatic failover using MongoDB 8.0 replica sets and Docker Compose.

## Architecture

Three data-bearing members configured as a replica set (`rs0`).

| Member | Host Port |
|---|---:|
| mongo1 | 27021 |
| mongo2 | 27022 |
| mongo3 | 27023 |

## Concepts Covered

- Primary-secondary architecture
- Oplog replication
- Asynchronous replication and write concerns
- Read preferences
- Replication lag
- Automatic failover and replica recovery

## Getting Started

Start the database servers:

```bash
docker compose up -d
```

Once all members accept connections, initialize the replica set for a fresh cluster:

```bash
docker compose exec -T mongo1 \
  mongosh --quiet < scripts/init.js
```

Connect to the replica set:

```bash
docker compose exec mongo1 mongosh \
  "mongodb://mongo1:27017,mongo2:27017,mongo3:27017/replication_demo?replicaSet=rs0"
```

Inspect replication status:

```javascript
rs.status()
rs.printReplicationInfo()
rs.printSecondaryReplicationInfo()
```

## Experimental Results

| Experiment | Result |
|---|---|
| Primary-secondary replication | Successful |
| Secondary read preferences | Verified |
| Secondary write restrictions | Verified |
| Write concern comparison | Verified |
| Offline secondary recovery | 1,000/1,000 documents |
| Replication lag after recovery | 0 seconds reported |
| Automatic primary election | Successful |
| Majority writes after failover | Successful |
| Healthy members after recovery | 3/3 |

### Failover and Recovery

| Member | Initial | During Failure | After Recovery |
|---|---|---|---|
| mongo1 | Primary | Offline | Primary |
| mongo2 | Secondary | Primary | Secondary |
| mongo3 | Secondary | Secondary | Secondary |

The replica set successfully elected a new primary, accepted majority-acknowledged writes after failover, and recovered all three members.

## Cleanup

```bash
docker compose down
```

To reset the replica set and delete its data:

```bash
docker compose down -v
```

## Documentation

- [Replication Concepts](docs/replication.md)
- [Experiment Results](docs/experiment-results.md)

This project is intended for local educational use, not production deployment.