import '../models/speaker.dart';

class RecommendationService {

  List<String> generateRecommendations(
    List<Speaker> speakers,
  ) {

    List<String> recommendations = [];

    for (var speaker in speakers) {

      if (speaker.batteryLevel < 20) {
        recommendations.add(
          'Charge ${speaker.name}',
        );
      }

      if (speaker.signalStrength < 40) {
        recommendations.add(
          'Move closer to ${speaker.name}',
        );
      }
    
     if (!speaker.online) {
      recommendations.add(
        'Auto Recovery Available for ${speaker.name}',
      );
     }
    }

    if (recommendations.isEmpty) {
      recommendations.add(
        'All speakers operating normally',
      );
    }

    return recommendations;
  }
}