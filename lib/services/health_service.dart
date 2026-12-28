class HealthService {

  int calculateAverageBattery(
    List<dynamic> speakers, 
  ) {
     
    if (speakers.isEmpty) {
      return 0;
    }

    return (speakers.fold<int>( 
      0, 
      (total, speaker) => 
         total + (speaker.batteryLevel as int),
    ) / 
        speakers.length).round();
  }

  int calculateAverageSignal(
    List<dynamic> speakers,
  ) {

    if (speakers.isEmpty) {
      return 0;
    }

    return (speakers.fold<int>(
      0,
      (total, speaker) => 
          total + (speaker.signalStrength as int),
    ) /
         speakers.length).round();
  }

  int calculateSystemScore(
    int battery,
    int signal,
  ) {
    return (battery + signal) ~/ 2;
  }

  String getConnectionHealth(
    int signal,
  ) {

    if (signal > 80) {
      return 'Excellent';
    } 

    if (signal > 60) {
      return 'Good';
    }

    return 'Weak';
  }

  String getPartyReadiness(
    int score,
  ) {

    if (score >= 80) {
      return 'Party Ready';
    }

    return 'Needs Attention';
  }
}