import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/ads/ad_config.dart';
import 'package:mediaconvert/core/ads/download_credit_service.dart';
import 'package:mediaconvert/core/ads/reward_repository.dart';
import 'package:mediaconvert/core/database/app_database.dart';

import '../helpers/test_db.dart';

AdConfig config({int max = 10}) => AdConfig(
      mode: AdsMode.test,
      adsEnabled: true,
      androidBannerId: AdConfig.testAndroidBannerId,
      androidRewardedId: AdConfig.testAndroidRewardedId,
      iosBannerId: AdConfig.testIosBannerId,
      iosRewardedId: AdConfig.testIosRewardedId,
      maxBonusCredits: max,
    );

void main() {
  late TestDb t;
  late AppDatabase db;
  var now = DateTime(2026, 3, 10, 12);
  DownloadCreditService service({int max = 10}) =>
      DownloadCreditService(RewardRepository(db), config(max: max), clock: () => now);

  setUp(() async {
    now = DateTime(2026, 3, 10, 12);
    t = await TestDb.create();
    db = await t.open();
  });
  tearDown(() async {
    await db.close();
    await t.dispose();
  });

  test('fresh install: 1 free download per day, no bonus', () async {
    final s = await service().snapshot();
    expect(s.freeRemainingToday, 1);
    expect(s.bonusCredits, 0);
    expect(s.downloadsAvailable, 1);
  });

  test('reserve uses the free download first, then bonus credits', () async {
    final c = service();
    await c.grantReward('n1');
    expect((await c.reserve('t1')).source, 'free');
    expect((await c.reserve('t2')).source, 'bonus');
    final r3 = await c.reserve('t3');
    expect(r3.status, ReserveStatus.insufficient);
    expect((await c.snapshot()).downloadsAvailable, 0);
  });

  test('reserve is idempotent per task (no double spending)', () async {
    final c = service();
    await c.grantReward('n1');
    await c.reserve('t1');
    final again = await c.reserve('t1');
    expect(again.status, ReserveStatus.alreadyReserved);
    expect((await c.snapshot()).bonusCredits, 1, reason: 'second reserve must not spend');
  });

  test('failed download refunds the credit exactly once', () async {
    final c = service();
    await c.grantReward('n1');
    await c.reserve('free-task');
    await c.reserve('bonus-task');
    expect(await c.refund('bonus-task'), isTrue);
    expect(await c.refund('bonus-task'), isFalse);
    expect((await c.snapshot()).bonusCredits, 1);
    expect(await c.refund('free-task'), isTrue);
    expect((await c.snapshot()).freeRemainingToday, 1);
  });

  test('consumed credit cannot be refunded', () async {
    final c = service();
    await c.reserve('t1');
    await c.consume('t1');
    expect(await c.refund('t1'), isFalse);
    expect((await c.snapshot()).freeRemainingToday, 0);
  });

  test('free credit resets the next day; yesterday\'s refunded free credit becomes bonus', () async {
    final c = service();
    await c.reserve('t1');
    expect((await c.snapshot()).freeRemainingToday, 0);
    now = DateTime(2026, 3, 11, 9);
    expect((await c.snapshot()).freeRemainingToday, 1);
    // A download reserved yesterday fails today: user must not lose it.
    expect(await c.refund('t1'), isTrue);
    final s = await c.snapshot();
    expect(s.freeRemainingToday, 1);
    expect(s.bonusCredits, 1);
  });

  test('reward grant: duplicate nonce (double callback) is ignored', () async {
    final c = service();
    expect(await c.grantReward('same'), GrantStatus.granted);
    expect(await c.grantReward('same'), GrantStatus.duplicate);
    expect((await c.snapshot()).bonusCredits, 1);
  });

  test('bonus credits are capped at the configured maximum', () async {
    final c = service(max: 3);
    for (var i = 0; i < 3; i++) {
      expect(await c.grantReward('n$i'), GrantStatus.granted);
    }
    expect(await c.grantReward('n3'), GrantStatus.capped);
    final s = await c.snapshot();
    expect(s.bonusCredits, 3);
    expect(s.atMaximum, isTrue);
  });

  test('concurrent grants with different nonces are all applied atomically', () async {
    final c = service();
    await Future.wait([for (var i = 0; i < 5; i++) c.grantReward('c$i')]);
    expect((await c.snapshot()).bonusCredits, 5);
  });

  test('credits, reservations and history survive an app restart', () async {
    var c = service();
    await c.grantReward('n1');
    await c.grantReward('n2');
    await c.reserve('t-free');
    await c.reserve('t-bonus');
    await db.close();

    db = await t.open(); // "restart"
    c = service();
    final s = await c.snapshot();
    expect(s.bonusCredits, 1);
    expect(s.freeRemainingToday, 0);
    expect(s.reserved, 2);
    expect(await c.hasReservation('t-bonus'), isTrue);
    // The pending task fails after restart -> refund still works.
    expect(await c.refund('t-bonus'), isTrue);
    expect((await c.snapshot()).bonusCredits, 2);
    // Nonce uniqueness persists too.
    expect(await c.grantReward('n1'), GrantStatus.duplicate);

    final history = await c.history();
    expect(history.where((e) => e.type == 'earned'), hasLength(2));
    expect(history.where((e) => e.type == 'spent'), hasLength(2));
    expect(history.where((e) => e.type == 'refunded'), hasLength(1));
  });

  test('reserve inside an outer transaction rolls back with it', () async {
    final c = service();
    await expectLater(
      db.db.transaction((txn) async {
        await c.reserve('t1', executor: txn);
        throw StateError('task insert failed');
      }),
      throwsStateError,
    );
    expect((await c.snapshot()).freeRemainingToday, 1);
    expect(await c.hasReservation('t1'), isFalse);
  });
}
