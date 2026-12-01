# Database Replication

## Overview

Replication maintains copies of the same dataset across multiple database servers. It improves redundancy, availability, and read scalability.

## Primary-Replica Architecture

The primary accepts application writes. Secondary members replicate operations from the primary and can serve reads when configured appropriately.

## MongoDB Replica Sets

A replica set is a group of MongoDB processes maintaining the same dataset.

This project uses three data-bearing members with automatic primary elections.

## Oplog

The operation log is a capped collection containing operations used by secondary members to replicate database changes.

If a secondary falls behind beyond the available oplog history, it may require an initial synchronization.

## Asynchronous Replication

MongoDB secondaries replicate operations asynchronously.

With write concern w:1, the client does not require secondary acknowledgement before the write is acknowledged.

## Synchronous Acknowledgement

MongoDB write concern controls acknowledgement requirements.

- w:1 — Primary acknowledgement.
- w:majority — Majority acknowledgement.
- w:3 — Acknowledgement from all three members in this project.
- wtimeout — Maximum waiting time for the required write concern.

Majority acknowledgement does not mean that every secondary has already applied the operation.

A write concern timeout does not automatically roll back the write.

## Replication Lag

Replication lag is the delay between changes occurring on the primary and being applied on a secondary.

Common causes include network delays, heavy workloads, slow storage, and resource limitations.

Replication lag can cause stale reads.

## Read Preferences

MongoDB supports primary, primaryPreferred, secondary, secondaryPreferred, and nearest read preferences.

Reading from secondaries can distribute read traffic but introduces consistency considerations.

## Automatic Failover

When a primary becomes unavailable, eligible replica set members can elect a replacement primary if a voting majority is available.

A three-member replica set can generally tolerate the loss of one voting member.

Writes may be temporarily unavailable during elections.

## Practical Experiments

- Three-member replica set initialization.
- Primary and secondary data replication.
- Secondary read preferences.
- Secondary write restrictions.
- Write concern comparison.
- Replica downtime and oplog catch-up.
- Automatic primary election.
- Recovery of the original primary.

## Limitations

This is a local Docker-based learning environment. All members run on the same physical machine.

Authentication, TLS, independent failure domains, backups, and production monitoring are outside the scope of this project.

Replication is not a replacement for backups.

## Key Takeaway

Replication improves redundancy and availability but introduces trade-offs involving write acknowledgement, consistency, replication lag, and election behaviour.