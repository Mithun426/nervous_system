class RaidService {
  int _joinedCount = 0;
  final int maxSlots = 15;

  // Uses synchronous check and increment to ensure atomicity in Dart's single-threaded event loop.
  // In a real backend like Firebase, this would be handled via a Firestore Transaction.
  Future<bool> joinRaid() async {
    // If we have already reached the maximum slots, fail gracefully.
    if (_joinedCount >= maxSlots) {
      return false;
    }

    // Atomically increment the count before any async yielding occurs.
    _joinedCount++;

    // Simulate network latency for the join request.
    await Future.delayed(const Duration(milliseconds: 100));

    return true;
  }

  int get currentSlots => _joinedCount;
}
