import '../models/event_log.dart';
import 'dart:io';

class ExportService {

  String exportTimeline(
    List<EventLog> logs,
  ) {

    if (logs.isEmpty) {
      return 'No timeline data available.';
    }

    return logs.map((log) { 

      return '${log.time} - ${log.message}';

    }).join('\n');
  }
  Future<File> exportTimelineToFile(
    List<EventLog> logs,
  ) async {

    final content = 
        exportTimeline(logs);

    final file = File(
      'timeline_export.txt',
    );

    return await file.writeAsString(
      content,
    );
  }

  String exportTimelineCsv(
    List<EventLog> logs,
  ) {

    if (logs.isEmpty) {
      return 'Time,Event';
    }

    final rows = logs.map((log) { 

      return '${log.time},"${log.message}"';

    }).toList();

    return [
      'Time,Event',
      ...rows,
    ].join('\n');
  }

  Future<File> exportTimelineCsvFile(
    List<EventLog> logs,
  ) async {

    final csvContent = 
        exportTimelineCsv(logs);

    final file = File(
      'timeline_export.csv',
    );

    return await file.writeAsString(  
      csvContent,
    );
  }
}