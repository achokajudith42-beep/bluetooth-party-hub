import '../models/party_profile.dart';
import 'storage_service.dart';

class ProfileService {
  final StorageService storageService = StorageService();

  List<PartyProfile> getProfiles()  {

    return const [
      PartyProfile(
        name: 'House Party',
        masterVolume: 90,
        partyMode: true,
      ),
      PartyProfile(
        name: 'Movie Night',
        masterVolume: 55,
        partyMode: false,
      ),
      PartyProfile(
        name: 'Study Session',
        masterVolume: 35,
        partyMode: false,
      ),
    ];
  }
}
