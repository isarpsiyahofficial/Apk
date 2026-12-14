import 'package:islami_hayat/features/notifications/domain/notification_content_policy_t0296.dart';
import 'package:islami_hayat/features/notifications/domain/notification_preferences.dart';
import 'package:islami_hayat/features/quran/data/canonical_quran_source.dart';
import 'package:islami_hayat/features/quran/data/quran_search_repository.dart';
import 'package:islami_hayat/features/today/data/daily_verse_repository.dart';

const int dailyVerseNotificationIdT0291 = 2901;
const int dailyVerseScheduleDaysT0291 = 14;
const int _dailyVerseExtraIdBase = 29100;

int _dailyVerseSlotId(int dayOffset) => dayOffset == 0
    ? dailyVerseNotificationIdT0291
    : _dailyVerseExtraIdBase + dayOffset;
const String notificationDeepLinkSchemeT0291 = 'islami-hayat';
const String notificationQuranDeepLinkHostT0291 = 'quran';
const int dailyVerseDefaultHourT0291 = 9;

final class LocalNotificationRequestT0291 {
  const LocalNotificationRequestT0291({
    required this.id,
    required this.scheduledAt,
    required this.title,
    required this.body,
    required this.payload,
    this.contentExposure = NotificationContentExposureT0296.teaserReferenceOnly,
  });

  final int id;
  final DateTime scheduledAt;
  final String title;
  final String body;
  final String payload;
  final NotificationContentExposureT0296 contentExposure;
}

abstract interface class LocalNotificationSchedulerT0291 {
  Future<void> schedule(LocalNotificationRequestT0291 request);

  Future<void> cancel(int id);
}

/// Small lifecycle bridge for notification taps.
///
/// It intentionally stores only the most recent app-local deep-link payload;
/// no religious text, note, history, user identifier, or analytics data is
/// retained. Listeners are notified for repeated identical payloads as well.
final class NotificationTapControllerT0291 {
  final Set<void Function()> _listeners = <void Function()>{};
  String? _pendingPayload;

  void emit(String payload) {
    final normalized = payload.trim();
    if (normalized.isEmpty) return;
    _pendingPayload = normalized;
    for (final listener in List<void Function()>.of(_listeners)) {
      listener();
    }
  }

  String? takePendingPayload() {
    final payload = _pendingPayload;
    _pendingPayload = null;
    return payload;
  }

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);
}

/// Parses only the canonical Quran notification route produced by this app.
/// Everything else is rejected instead of being forwarded into navigation.
QuranAddress? parseNotificationQuranDeepLinkT0291(String payload) {
  final Uri uri;
  try {
    uri = Uri.parse(payload);
  } on FormatException {
    return null;
  }

  if (uri.scheme != notificationDeepLinkSchemeT0291 ||
      uri.host != notificationQuranDeepLinkHostT0291 ||
      uri.query.isNotEmpty ||
      uri.fragment.isNotEmpty ||
      uri.pathSegments.length != 2) {
    return null;
  }

  final surah = int.tryParse(uri.pathSegments[0]);
  final ayah = int.tryParse(uri.pathSegments[1]);
  if (surah == null || ayah == null) return null;
  if (surah < 1 || surah > canonicalQuranSuraCount) return null;
  if (ayah < 1 || ayah > canonicalQuranAyahCountForSura(surah)) return null;

  return QuranAddress(surah: surah, ayah: ayah);
}

final class DailyVerseNotificationCoordinatorT0291 {
  const DailyVerseNotificationCoordinatorT0291({
    required DailyVerseDataSource dailyVerseDataSource,
    required NotificationPreferencesStore preferencesStore,
    required LocalNotificationSchedulerT0291 scheduler,
  }) : _dailyVerseDataSource = dailyVerseDataSource,
       _preferencesStore = preferencesStore,
       _scheduler = scheduler;

  final DailyVerseDataSource _dailyVerseDataSource;
  final NotificationPreferencesStore _preferencesStore;
  final LocalNotificationSchedulerT0291 _scheduler;

  Future<void> syncForDate({
    required DateTime civilDate,
    required DateTime scheduledAt,
    required String languageCode,
    NotificationPreferences? preferencesOverride,
  }) async {
    final preferences = preferencesOverride ?? await _preferencesStore.load();
    if (!preferences.dailyVerse) {
      await _scheduler.cancel(dailyVerseNotificationIdT0291);
      return;
    }

    _validateLocale(languageCode);
    _validateSchedule(civilDate: civilDate, scheduledAt: scheduledAt);

    await _scheduler.schedule(
      await _requestForDate(
        id: dailyVerseNotificationIdT0291,
        civilDate: civilDate,
        scheduledAt: scheduledAt,
        languageCode: languageCode,
      ),
    );
  }

  Future<LocalNotificationRequestT0291> _requestForDate({
    required int id,
    required DateTime civilDate,
    required DateTime scheduledAt,
    required String languageCode,
  }) async {
    final verse = await _dailyVerseDataSource.forDate(
      date: civilDate,
      languageCode: languageCode,
    );

    final copy = _copyFor(languageCode, verse.sourceLabel);
    return LocalNotificationRequestT0291(
      id: id,
      scheduledAt: scheduledAt,
      title: copy.title,
      body: copy.body,
      payload:
          '$notificationDeepLinkSchemeT0291://'
          '$notificationQuranDeepLinkHostT0291/'
          '${verse.address.surah}/${verse.address.ayah}',
    );
  }

  static void _validateLocale(String languageCode) {
    if (languageCode != 'tr' && languageCode != 'en' && languageCode != 'ar') {
      throw UnsupportedError(
        'Unsupported daily verse notification locale: $languageCode',
      );
    }
  }

  static void _validateSchedule({
    required DateTime civilDate,
    required DateTime scheduledAt,
  }) {
    final sameCivilDay =
        civilDate.year == scheduledAt.year &&
        civilDate.month == scheduledAt.month &&
        civilDate.day == scheduledAt.day;
    if (!sameCivilDay) {
      throw ArgumentError.value(
        scheduledAt,
        'scheduledAt',
        'Daily verse notification must be scheduled for the same civil date.',
      );
    }
  }

  static _DailyVerseNotificationCopy _copyFor(
    String languageCode,
    String sourceLabel,
  ) => switch (languageCode) {
    'ar' => _DailyVerseNotificationCopy(
      title: 'آية اليوم',
      body: 'افتح آية اليوم من مصدر القرآن الموثّق: $sourceLabel',
    ),
    'en' => _DailyVerseNotificationCopy(
      title: 'Verse of the day',
      body: 'Open today’s verse from the verified Quran source: $sourceLabel',
    ),
    _ => _DailyVerseNotificationCopy(
      title: 'Günün Ayeti',
      body: 'Bugünün ayetini doğrulanmış Kur’an kaynağından aç: $sourceLabel',
    ),
  };
}

/// Production scheduling policy for the daily-verse reminder.
///
/// The reminder defaults to local 09:00, but a persisted user-selected time
/// takes precedence. A constructor deliveryHour remains available only as an
/// explicit test/integration override. If today's selected time has passed,
/// the next civil day's verified verse is scheduled instead of a stale request.
final class DailyVerseNotificationOrchestratorT0291 {
  const DailyVerseNotificationOrchestratorT0291({
    required DailyVerseNotificationCoordinatorT0291 coordinator,
    DateTime Function()? now,
    this.deliveryHour,
    this.deliveryMinute = 0,
  }) : _coordinator = coordinator,
       _now = now ?? DateTime.now;

  final DailyVerseNotificationCoordinatorT0291 _coordinator;
  final DateTime Function() _now;
  final int? deliveryHour;
  final int deliveryMinute;

  // Startup and preference edits share the production scheduler. Process
  // these in call order so a stale plan cannot undo a newer opt-out or time.
  static final _pending = Expando<Future<void>>();

  Future<void> sync({
    required String languageCode,
    required NotificationPreferences preferences,
  }) {
    final scheduler = _coordinator._scheduler;
    final previous = _pending[scheduler] ?? Future<void>.value();
    final current = previous.then(
      (_) => _sync(languageCode: languageCode, preferences: preferences),
    );
    _pending[scheduler] = current.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );
    return current;
  }

  Future<void> _sync({
    required String languageCode,
    required NotificationPreferences preferences,
  }) async {
    final scheduler = _coordinator._scheduler;
    if (!preferences.dailyVerse) {
      await Future.wait([
        for (var day = 0; day < dailyVerseScheduleDaysT0291; day++)
          scheduler.cancel(_dailyVerseSlotId(day)),
      ]);
      return;
    }

    DailyVerseNotificationCoordinatorT0291._validateLocale(languageCode);
    final overrideHour = deliveryHour;
    if (overrideHour != null &&
        (overrideHour < 0 ||
            overrideHour > 23 ||
            deliveryMinute < 0 ||
            deliveryMinute > 59)) {
      throw StateError(
        'Daily verse delivery time must be a valid local clock time.',
      );
    }

    final deliveryTime = overrideHour == null
        ? preferences.dailyVerseTime
        : NotificationTime(hour: overrideHour, minute: deliveryMinute);
    final now = _now();
    DateTime timeOnCivilDay(int offset) => DateTime(
      now.year,
      now.month,
      now.day + offset,
      deliveryTime.hour,
      deliveryTime.minute,
    );
    final firstOffset = timeOnCivilDay(0).isAfter(now) ? 0 : 1;

    // A repeating alarm would keep yesterday's deep-link payload. Instead
    // stock a bounded window of date-specific alarms, refreshed when the app
    // opens. A civil-day constructor keeps wall-clock times across DST.
    final requests = <LocalNotificationRequestT0291>[];
    for (var day = 0; day < dailyVerseScheduleDaysT0291; day++) {
      final dateOffset = firstOffset + day;
      final civilDate = DateTime(now.year, now.month, now.day + dateOffset);
      final scheduledAt = timeOnCivilDay(dateOffset);
      DailyVerseNotificationCoordinatorT0291._validateSchedule(
        civilDate: civilDate,
        scheduledAt: scheduledAt,
      );
      requests.add(
        await _coordinator._requestForDate(
          id: _dailyVerseSlotId(day),
          civilDate: civilDate,
          scheduledAt: scheduledAt,
          languageCode: languageCode,
        ),
      );
    }

    for (final request in requests) {
      // Asset verification can carry us past the first minute boundary.
      if (request.scheduledAt.isAfter(_now())) {
        await scheduler.schedule(request);
      } else {
        await scheduler.cancel(request.id);
      }
    }
  }
}

final class _DailyVerseNotificationCopy {
  const _DailyVerseNotificationCopy({required this.title, required this.body});

  final String title;
  final String body;
}
