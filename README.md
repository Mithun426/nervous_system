# Aether Nervous System

A high-performance Flutter application designed to handle high-concurrency for a global MMORPG event.

## Features
1. **The Global Pulse**: A countdown timer for a "World Boss" updating every 100ms.
2. **The Geo-Raid**: Thread-safe join system capped exactly at 15 slots, ensuring no race conditions.
3. **The Engagement Chat**: Real-time communication system.

## Firebase Optimization Strategy

If 10,000 players are chatting in the engagement box at once, how would you structure the Firebase queries to avoid a massive 'Read' cost bill?

1. **Sharding & Aggregation**: Instead of each client querying all messages individually, deploy a Cloud Function to aggregate recent messages into a single document array every second (or set interval).
2. **Client-Side Read Limits**: Clients subscribe only to this single aggregated document (or use a periodic pull strategy instead of an open WebSocket/Firestore listener), reading a batch of messages in one read operation instead of thousands.
3. **Pagination & TTL**: Set a hard limit on the UI to only display the last 50-100 messages, and use Firestore TTL policies to automatically delete old chat documents, preventing unbounded index growth and optimizing query speeds.

## Linter & Tests
Run `dart aether_linter.dart` to verify code quality and concurrency constraints.
