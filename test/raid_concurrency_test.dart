import 'package:flutter_test/flutter_test.dart';
import 'package:nervous_system/services/raid_service.dart';

void main() {
  test('RaidService allows exactly 15 concurrent joins', () async {
    final service = RaidService();

    // Fire 50 concurrent join requests
    final futures = List.generate(50, (index) => service.joinRaid());
    final results = await Future.wait(futures);

    // Count how many succeeded
    final successCount = results.where((result) => result == true).length;

    expect(successCount, 15);
  });
}
