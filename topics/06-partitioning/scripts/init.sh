set -Eeuo pipefail

wait_for_mongo() {
    local service="$1"

    for i in $(seq 1 60); do
        if docker compose exec -T "$service" \
            mongosh --quiet --eval \
            'db.adminCommand({ping: 1}).ok' \
            2>/dev/null | grep -qx 1; then
            return 0
        fi

        sleep 2
    done

    echo "$service failed to become available."
    return 1
}

wait_for_primary() {
    local service="$1"

    for i in $(seq 1 60); do
        if docker compose exec -T "$service" \
            mongosh --quiet --eval \
            'db.hello().isWritablePrimary' \
            2>/dev/null | grep -qx true; then
            return 0
        fi

        sleep 2
    done

    echo "$service failed to become primary."
    return 1
}

echo "Starting database servers..."

docker compose up -d configsvr shard1 shard2

for service in configsvr shard1 shard2; do
    wait_for_mongo "$service"
done

echo "Initializing config server..."

docker compose exec -T configsvr mongosh --quiet --eval '
rs.initiate({
    _id: "configRS",
    configsvr: true,
    members: [
        {_id: 0, host: "configsvr:27017"}
    ]
})
'

echo "Initializing shard 1..."

docker compose exec -T shard1 mongosh --quiet --eval '
rs.initiate({
    _id: "shard1RS",
    members: [
        {_id: 0, host: "shard1:27017"}
    ]
})
'

echo "Initializing shard 2..."

docker compose exec -T shard2 mongosh --quiet --eval '
rs.initiate({
    _id: "shard2RS",
    members: [
        {_id: 0, host: "shard2:27017"}
    ]
})
'

for service in configsvr shard1 shard2; do
    wait_for_primary "$service"
done

echo "Starting mongos router..."

docker compose up -d mongos

wait_for_mongo mongos

echo "Registering shards..."

docker compose exec -T mongos mongosh --quiet --eval '
sh.addShard("shard1RS/shard1:27017");
sh.addShard("shard2RS/shard2:27017");
'

echo "Disabling balancer for controlled experiments..."

docker compose exec -T mongos mongosh --quiet --eval '
sh.stopBalancer();
sh.enableSharding("partition_demo", "shard1RS");
sh.status();
'

echo "Sharded cluster initialized."