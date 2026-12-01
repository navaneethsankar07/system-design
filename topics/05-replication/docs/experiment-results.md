# MongoDB Replication — Experiment Results

## Environment

- MongoDB: 8.0.38
- Mongosh: 2.14.3
- Docker Compose
- Three data-bearing replica set members
- Replica set: rs0
- Local single-host environment

## Initial Replica Set

| Member | State | Health |
|---|---|---|
| mongo1 | PRIMARY | Healthy |
| mongo2 | SECONDARY | Healthy |
| mongo3 | SECONDARY | Healthy |

## Secondary Downtime and Recovery

The mongo3 secondary was stopped while the primary continued accepting writes.

A batch of 1,000 documents was inserted into the primary.

After restarting mongo3:

- Expected documents: 1,000
- Replicated documents: 1,000
- Missing batch documents: 0 by count comparison
- Reported replication lag after recovery: 0 seconds

The secondary successfully caught up with the replica set.

## Automatic Failover

The original primary, mongo1, was stopped.

The remaining two members maintained a voting majority and automatically elected mongo2 as the new primary.

| Member | State |
|---|---|
| mongo1 | Offline |
| mongo2 | PRIMARY |
| mongo3 | SECONDARY |

A new document was successfully inserted using majority write concern and retrieved from the newly elected primary.

## Original Primary Recovery

After restarting mongo1, all three members became healthy.

Mongo1 regained the primary role, consistent with its higher configured election priority.

| Member | Final State |
|---|---|
| mongo1 | PRIMARY |
| mongo2 | SECONDARY |
| mongo3 | SECONDARY |

## Key Observations

- Replica sets maintain redundant copies of data.
- A secondary can recover missed operations after temporary downtime.
- A voting majority enables automatic primary elections.
- Majority-acknowledged writes can succeed with one member unavailable in this configuration.
- Write availability can resume after a new primary is elected.
- Secondary reads introduce potential consistency trade-offs.

## Limitations

- All members run on a single physical machine.
- Authentication and TLS are disabled.
- Exact failover duration was not measured.
- Peak replication lag was not measured.
- No throughput or latency benchmark was conducted.
- The experiment does not establish zero-downtime or zero-data-loss guarantees.

## Conclusion

The practical successfully demonstrated MongoDB replication, secondary recovery, automatic primary election, write availability after failover, and replica set recovery.