import '../models/event_log.dart';
import 'storage_service.dart';

class TimelineService {

 final List<EventLog> _logs = [

      EventLog(
        time: '10:15',
        message: 'Sony XB23 Connected',
      ),

      EventLog(
        time: '10:25',
        message: 'Party Mode Enabled',
      ),

      EventLog(
        time: '10:40',
        message: 'Anker Battery Low',
      ),
      
      EventLog(
        time: '10:45',
        message: 'Auto Recovery Triggered',
      ),
 ];


 List<EventLog> getLogs() {
    return _logs;
 }

 Future<void> addLog(
   String message,
 ) async {

  await saveLogs();

  final now = 
      DateTime.now();

  final time = 
      '${now.hour}:${now.minute.toString().padLeft(2,'0')}';
      _logs.add(
        EventLog(
          time: time,
          message: message,
        ),
      );

      if (_logs.length > 50) {
        _logs.removeAt(0);
      }
 }

      Future<void> clearLogs() async {

        await saveLogs();
        _logs.clear();
      }
      
  final StorageService 
      storageService = 
          StorageService();

  Future<void> saveLogs() async {

    await storageService 
        .saveTimeline(
      _logs,
        );
  }

  Future<void> loadLogs() async {

    _logs.clear();

    _logs.addAll(
      await storageService 
          .loadTimeline(),
    );
  }
}