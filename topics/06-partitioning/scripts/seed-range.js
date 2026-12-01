const database = db.getSiblingDB("partition_demo");

database.createCollection("orders_range");

database.orders_range.createIndex({
  customer_id: 1,
});

sh.shardCollection("partition_demo.orders_range", {
  customer_id: 1,
});

// Split the collection into two ranges.
sh.splitAt("partition_demo.orders_range", {
  customer_id: 5000,
});

// Move the upper range to shard 2.
sh.moveChunk(
  "partition_demo.orders_range",
  {
    customer_id: 5000,
  },
  "shard2RS",
);

// Insert 10,000 documents.
const batchSize = 1000;

for (let start = 0; start < 10000; start += batchSize) {
  const documents = [];

  for (let i = start; i < start + batchSize; i++) {
    documents.push({
      customer_id: i,
      amount: (i % 5000) + 100,
      status: i % 2 === 0 ? "completed" : "pending",
      created_at: new Date(),
    });
  }

  database.orders_range.insertMany(documents);
}

print("Range-based sharding completed.");

print("Total documents:", database.orders_range.countDocuments({}));
