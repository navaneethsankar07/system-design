# MongoDB Replication

A hands-on demonstration of database replication using
MongoDB 8.0 replica sets and Docker Compose.

## Concepts

- Primary-secondary architecture
- Oplog replication
- Write concern
- Read preferences
- Replication lag
- Automatic failover
- Replica recovery

## Architecture

Three data-bearing MongoDB replica set members:

| Member | Host port |
|--------|-----------|
| mongo1 | 27021 |
| mongo2 | 27022 |
| mongo3 | 27023 |

## Start

```bash
docker compose up -d
```

Wait until all three members accept connections.

## Initialize

Run once for a fresh cluster.

```bash
docker compose exec -T mongo1 \
  mongosh --quiet < scripts/init.js
```

## Connect

```bash
docker compose exec mongo1 mongosh \
  "mongodb://mongo1:27017,mongo2:27017,mongo3:27017/replication_demo?replicaSet=rs0"
```

## Replication status

```javascript
rs.status()
rs.printReplicationInfo()
rs.printSecondaryReplicationInfo()
```

## Stop

```bash
docker compose down
```

## Reset

Warning: deletes the project's database volumes.

```bash
docker compose down -v
```

See docs/replication.md for detailed concepts.

This project is intended for local educational use.