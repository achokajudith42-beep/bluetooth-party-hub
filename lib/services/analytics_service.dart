import '../models/event_log.dart';

class AnalyticsService {
  int getTotalEvents(
    List<EventLog> logs,
  ) {
    return logs.length;
  }

  int getRecoveryCount(
    List<EventLog> logs,
  ) {
    return logs
        .where(
          (log) => log.message.contains(
            'Recovery',
          ),
        )
        .length;
  }

  int getConnectionCount(
    List<EventLog> logs,
  ) {
    return logs
        .where(
          (log) =>
              log.message.contains(
                'Connect',
              ) ||
              log.message.contains(
                'Reconnect',
              ),
        )
        .length;
  }

  String getMostActiveSpeaker(
    List<EventLog> logs,
  ) {
    Map<String, int> speakerActivity = {};

    for (var log in logs) {
      if (log.message.contains('JBL Flip 6')) {
        speakerActivity['JBL Flip 6'] =
            (speakerActivity['JBL Flip 6'] ?? 0) + 1;
      }

      if (log.message.contains('Sony XB23')) {
        speakerActivity['Sony XB23'] = (speakerActivity['Sony XB23'] ?? 0) + 1;
      }

      if (log.message.contains('Anker Soundcore')) {
        speakerActivity['Anker Soundcore'] =
            (speakerActivity['Anker Soundcore'] ?? 0) + 1;
      }
    }

    if (speakerActivity.isEmpty) {
      return 'No Activity';
    }

    return speakerActivity.entries
        .reduce(
          (a, b) => a.value > b.value ? a : b,
        )
        .key;
  }

  String getMostUsedProfile(
    List<EventLog> logs,
  ) {
    Map<String, int> profileUsage = {};

    for (var log in logs) {
      if (log.message.contains(
        'House Party Profile Loaded',
      )) {
        profileUsage['House Party'] = (profileUsage['House Party'] ?? 0) + 1;
      }

      if (log.message.contains(
        'Movie Night Profile Loaded',
      )) {
        profileUsage['Movie Night'] = (profileUsage['Movie Night'] ?? 0) + 1;
      }

      if (log.message.contains(
        'Study Session Profile Loaded',
      )) {
        profileUsage['Study Session'] =
            (profileUsage['Study Session'] ?? 0) + 1;
      }
    }

    if (profileUsage.isEmpty) {
      return 'No Profile Activity';
    }

    return profileUsage.entries
        .reduce(
          (a, b) => a.value > b.value ? a : b,
        )
        .key;
  }

  Map<String, int> getProfileUsageStats(
    List<EventLog> logs,
  ) {
    Map<String, int> profileUsage = {
      'House Party': 0,
      'Movie Night': 0,
      'Studt Session': 0,
    };

    for (var log in logs) {
      if (log.message.contains(
        'House Party Profile Loaded',
      )) {
        profileUsage['House Party'] = profileUsage['House Party']! + 1;
      }

      if (log.message.contains(
        'Study Session Profile Loaded',
      )) {
        profileUsage['Study Session'] = profileUsage['Study Session']! + 1;
      }
    }

    return profileUsage;
  }

  Map<String, int> getSpeakerUsageStats(
    List<EventLog> logs,
  ) {
    Map<String, int> speakerUsage = {
      'JBL Flip 6': 0,
      'Sony XB23': 0,
      'Anker Soundcore': 0,
    };

    for (var log in logs) {
      if (log.message.contains('JBL Flip 6')) {
        speakerUsage['JBL Flip 6'] = speakerUsage['JBL Flip 6']! + 1;
      }

      if (log.message.contains('Sony XB23')) {
        speakerUsage['Sony XB23'] = speakerUsage['Sony XB23']! + 1;
      }

      if (log.message.contains('Anker Soundcore')) {
        speakerUsage['Anker Soundcore'] = speakerUsage['Anker Soundcore']! + 1;
      }
    }

    return speakerUsage;
  }

  double getRecoveryRate(
    List<EventLog> logs,
  ) {
    final totalEvents = getTotalEvents(logs);

    if (totalEvents == 0) {
      return 0;
    }

    final recoveries = getRecoveryCount(logs);

    return (recoveries / totalEvents) * 100;
  }

  String getSystemStatus(
    int totalEvents,
    double recoveryRate,
  ) {
    if (totalEvents == 0) {
      return 'Idle';
    }

    if (recoveryRate > 20) {
      return 'Needs Attention';
    }

    return 'Healthy';
  }
}
