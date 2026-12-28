import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/event_log.dart';
import '../models/party_profile.dart';

class StorageService { 

  Future<void> savePartyMode(
    bool partyMode,
  ) async { 

    final prefs = 
        await SharedPreferences 
            .getInstance();

        await prefs.setBool(
          'partyMode',
          partyMode,
        );
  }

  Future<bool> loadPartyMode() async { 

    final prefs = 
        await SharedPreferences
            .getInstance();

            return prefs.getBool(
              'partyMode',
            ) ?? 
            false;
  }
Future<void> saveTimeline(
  List<EventLog> logs,
) async {

  final prefs = 
      await SharedPreferences
          .getInstance();

  final data = logs.map((log) {

    return jsonEncode({
      'time': log.time,
      'message': log.message,
    });

  }).toList();

  await prefs.setStringList(
    'timeline',
    data,
  );
}

Future<List<EventLog>> 
    loadTimeline() async {

      final prefs = 
          await SharedPreferences
              .getInstance();

      final data = 
          prefs.getStringList(
                'timeline',
          ) ??
          [];

          return data.map((item) { 

            final decoded = 
                jsonDecode(item);

            return EventLog(
              time: decoded['time'],
              message: 
                decoded['message'],
            );

          }).toList();
    }

  Future<void> saveProfiles(
    List<PartyProfile> profiles,
  ) async { 

    final prefs = 
        await SharedPreferences 
            .getInstance();

    final data = profiles 
        .map(
          (profile) => 
              jsonEncode(
                profile.toJson(),
              ),
        ) 
        .toList();

        await prefs.setStringList(
          'profiles',
          data,
        );
  }
  
  Future<List<PartyProfile>> 
      loadProfiles() async {

    final prefs = 
        await SharedPreferences
            .getInstance();

    final data = 
        prefs.getStringList(
             'profiles',
        ) ??
        [];

    return data.map((item) {

        return PartyProfile 
            .fromJson( 
          jsonDecode(item),
            );

       }).toList();
      }

  Future<void> saveAutoRecovery(
    bool enabled,
  ) async {

    final prefs = 
        await SharedPreferences 
            .getInstance();

    await prefs.setBool(
      'autoRecovery',
      enabled,
    );
  }

  Future<bool> loadAutoRecovery()
  async {

    final prefs = 
        await SharedPreferences
            .getInstance();

    return prefs.getBool(
      'autoRecovery',
    ) ??
    true;
  }

  Future<void> saveDefaultVolume(
    double volume,
  ) async {

    final prefs = 
        await SharedPreferences
            .getInstance();

    await prefs.setDouble(
      'defaultVolue',
      volume,
    );
  }

  Future<double> loadDefaultVolume()
  async {

    final prefs = 
        await SharedPreferences
            .getInstance();

    return prefs.getDouble(
      'defaultVolume',
    ) ??
    80;
  }

  Future<void> saveAnalyticsEnabled(
    bool enabled,
  ) async {

    final prefs = 
        await SharedPreferences 
            .getInstance();

    await prefs.setBool(
      'analyticsEnabled',
      enabled,
    );
  }

  Future<bool> loadAnalyticsEnabled()
  async {

    final prefs = 
        await SharedPreferences 
            .getInstance();

    return prefs.getBool(
      'analyticsEnabled',
    ) ??
    true;
  }
  
  Future<void> saveGroupMembers( 
    List<String> speakerIds,
  ) async {

    final prefs = 
        await SharedPreferences 
            .getInstance();

        await prefs.setStringList(
          'partyGroupMembers',
          speakerIds,
        );
  }

  Future<List<String>> 
  loadGroupMembers() async { 

    final prefs = 
        await SharedPreferences 
            .getInstance();

    return prefs.getStringList(  
      'partyGroupMembers',
    ) ?? 
    [];
  }
}