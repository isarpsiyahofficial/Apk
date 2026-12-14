import 'package:flutter_test/flutter_test.dart';
import 'package:islami_hayat/features/notifications/domain/daily_verse_notification_t0291.dart';
import 'package:islami_hayat/features/notifications/domain/notification_preferences.dart';
import 'package:islami_hayat/features/quran/data/quran_search_repository.dart';
import 'package:islami_hayat/features/today/data/daily_verse_repository.dart';

void main() {
  test('T0291 before 09:00 schedules the current civil day at 09:00', () async {
    final scheduler = _Scheduler();
    final source = _DailyVerseSource();
    final orchestrator = _orchestrator(
      scheduler: scheduler,
      source: source,
      now: DateTime(2026, 9, 2, 8, 15),
    );

    await orchestrator.sync(
      languageCode: 'tr',
      preferences: const NotificationPreferences(dailyVerse: true),
    );

    expect(source.requestedDates.first, DateTime(2026, 9, 2));
    expect(scheduler.requests, hasLength(dailyVerseScheduleDaysT0291));
    expect(scheduler.requests.first.scheduledAt, DateTime(2026, 9, 2, 9));
    expect(scheduler.requests.first.payload, 'islami-hayat://quran/3/159');
  });

  test(
    'T0290 user-selected daily verse time drives the actual schedule',
    () async {
      final scheduler = _Scheduler();
      final source = _DailyVerseSource();
      final orchestrator = _orchestrator(
        scheduler: scheduler,
        source: source,
        now: DateTime(2026, 9, 2, 7, 15),
      );

      await orchestrator.sync(
        languageCode: 'tr',
        preferences: const NotificationPreferences(
          dailyVerse: true,
          dailyVerseTime: NotificationTime(hour: 7, minute: 35),
        ),
      );

      expect(scheduler.requests.first.scheduledAt, DateTime(2026, 9, 2, 7, 35));
    },
  );

  test('T0291 at/after selected time rolls to next civil day', () async {
    final scheduler = _Scheduler();
    final source = _DailyVerseSource();
    final orchestrator = _orchestrator(
      scheduler: scheduler,
      source: source,
      now: DateTime(2026, 9, 2, 9),
    );

    await orchestrator.sync(
      languageCode: 'en',
      preferences: const NotificationPreferences(dailyVerse: true),
    );

    expect(source.requestedDates.first, DateTime(2026, 9, 3));
    expect(scheduler.requests.first.scheduledAt, DateTime(2026, 9, 3, 9));
  });

  test('T0291 opt-out cancels without reading religious content', () async {
    final scheduler = _Scheduler();
    final source = _DailyVerseSource();
    final orchestrator = _orchestrator(
      scheduler: scheduler,
      source: source,
      now: DateTime(2026, 9, 2, 7),
    );

    await orchestrator.sync(
      languageCode: 'ar',
      preferences: const NotificationPreferences(dailyVerse: false),
    );

    expect(source.requestedDates, isEmpty);
    expect(scheduler.requests, isEmpty);
    expect(scheduler.cancelled, hasLength(dailyVerseScheduleDaysT0291));
    expect(scheduler.cancelled.toSet(), hasLength(dailyVerseScheduleDaysT0291));
    expect(scheduler.cancelled.first, dailyVerseNotificationIdT0291);
  });

  test(
    'the local queue covers 14 distinct days across year rollover',
    () async {
      final scheduler = _Scheduler();
      final source = _DailyVerseSource();
      final orchestrator = _orchestrator(
        scheduler: scheduler,
        source: source,
        now: DateTime(2026, 12, 30, 17),
      );
      const prefs = NotificationPreferences(
        dailyVerse: true,
        dailyVerseTime: NotificationTime(hour: 7, minute: 35),
      );
      await orchestrator.sync(languageCode: 'tr', preferences: prefs);
      expect(scheduler.requests, hasLength(14));
      for (var offset = 0; offset < 14; offset++) {
        expect(source.requestedDates[offset], DateTime(2026, 12, 31 + offset));
        expect(
          scheduler.requests[offset].scheduledAt,
          DateTime(2026, 12, 31 + offset, 7, 35),
        );
      }
      final ids = scheduler.requests.map((request) => request.id).toSet();
      expect(ids, hasLength(14));
      expect(ids.intersection({2902, 2903, 2904}), isEmpty);
      expect(
        scheduler.requests[0].payload,
        isNot(scheduler.requests[1].payload),
      );
      await orchestrator.sync(
        languageCode: 'tr',
        preferences: const NotificationPreferences(dailyVerse: false),
      );
      expect(scheduler.cancelled.toSet(), ids);
    },
  );

  test('rapid opt-out supersedes a still running opt-in', () async {
    final scheduler = _Scheduler();
    final source = _DailyVerseSource();
    final orchestrator = _orchestrator(
      scheduler: scheduler,
      source: source,
      now: DateTime(2026, 12, 30, 7),
    );
    final enable = orchestrator.sync(
      languageCode: 'tr',
      preferences: const NotificationPreferences(dailyVerse: true),
    );
    final disable = orchestrator.sync(
      languageCode: 'tr',
      preferences: const NotificationPreferences(dailyVerse: false),
    );
    await Future.wait([enable, disable]);
    expect(scheduler.events, [
      ...List.filled(14, 'schedule'),
      ...List.filled(14, 'cancel'),
    ]);
  });

  test('an unverified date does not register a partial window', () async {
    final scheduler = _Scheduler();
    final source = _DailyVerseSource()..failOnDay = 3;
    final orchestrator = _orchestrator(
      scheduler: scheduler,
      source: source,
      now: DateTime(2026, 9, 2, 7),
    );
    const prefs = NotificationPreferences(dailyVerse: true);

    await expectLater(
      orchestrator.sync(languageCode: 'tr', preferences: prefs),
      throwsStateError,
    );
    expect(scheduler.requests, isEmpty);

    source.failOnDay = null;
    await orchestrator.sync(languageCode: 'tr', preferences: prefs);
    expect(scheduler.requests, hasLength(14));
  });

  test(
    'T0291 rejects invalid delivery hour override before touching content',
    () async {
      final scheduler = _Scheduler();
      final source = _DailyVerseSource();
      final coordinator = DailyVerseNotificationCoordinatorT0291(
        dailyVerseDataSource: source,
        preferencesStore: _Store(),
        scheduler: scheduler,
      );
      final orchestrator = DailyVerseNotificationOrchestratorT0291(
        coordinator: coordinator,
        now: () => DateTime(2026, 9, 2, 7),
        deliveryHour: 24,
      );

      await expectLater(
        orchestrator.sync(
          languageCode: 'tr',
          preferences: const NotificationPreferences(dailyVerse: true),
        ),
        throwsStateError,
      );
      expect(source.requestedDates, isEmpty);
      expect(scheduler.requests, isEmpty);
    },
  );
}

DailyVerseNotificationOrchestratorT0291 _orchestrator({
  required _Scheduler scheduler,
  required _DailyVerseSource source,
  required DateTime now,
}) {
  final coordinator = DailyVerseNotificationCoordinatorT0291(
    dailyVerseDataSource: source,
    preferencesStore: _Store(),
    scheduler: scheduler,
  );
  return DailyVerseNotificationOrchestratorT0291(
    coordinator: coordinator,
    now: () => now,
  );
}

final class _Store implements NotificationPreferencesStore {
  @override
  Future<NotificationPreferences> load() async =>
      const NotificationPreferences();

  @override
  Future<void> save(NotificationPreferences preferences) async {}
}

final class _DailyVerseSource implements DailyVerseDataSource {
  final List<DateTime> requestedDates = <DateTime>[];
  int? failOnDay;

  @override
  Future<DailyVerse> forDate({
    required DateTime date,
    required String languageCode,
  }) async {
    requestedDates.add(DateTime(date.year, date.month, date.day));
    if (date.day == failOnDay) throw StateError('source verification failed');
    final ordinal = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(2026, 9, 2)).inDays;
    return DailyVerse(
      address: QuranAddress(surah: 3, ayah: ordinal.isEven ? 159 : 160),
      arabic: 'canonical-source-only',
      translation: 'verified-translation',
      surahDisplayName: 'Ali Imran',
    );
  }
}

final class _Scheduler implements LocalNotificationSchedulerT0291 {
  final List<LocalNotificationRequestT0291> requests =
      <LocalNotificationRequestT0291>[];
  final List<int> cancelled = <int>[];
  final List<String> events = [];

  @override
  Future<void> cancel(int id) async {
    events.add('cancel');
    cancelled.add(id);
  }

  @override
  Future<void> schedule(LocalNotificationRequestT0291 request) async {
    events.add('schedule');
    requests.add(request);
  }
}
