const database = db.getSiblingDB("partition_demo");

database.createCollection("orders_hashed");

database.orders_hashed.createIndex({
  customer_id: "hashed",
});

sh.shardCollection(
  "partition_demo.orders_hashed",
  {
    customer_id: "hashed",
  },
  false,
  {
    numInitialChunks: 4,
  },
);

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

  database.orders_hashed.insertMany(documents);
}

print("Hashed sharding completed.");

print("Total documents:", database.orders_hashed.countDocuments({}));
