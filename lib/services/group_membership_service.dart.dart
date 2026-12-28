import '../models/speaker.dart';
import 'storage_service.dart';


class GroupMembershipService {

  static final List<Speaker> 
      partyGroupMembers = [];

  final  StorageService 
      storageService = 
          StorageService();

  List<Speaker> getPartyGroupMembers() { 
    return partyGroupMembers;
  }


  Future<void> addToPartGroup(
    Speaker speaker,
  ) async { 
    final exists = partyGroupMembers.any(   
      (s) => s.id == speaker.id,
    );
    if (!exists) {
      partyGroupMembers.add(speaker);   
      await persistGroup();
    }
  }

Future<void> removeFromPartyGroup(
  Speaker speaker,
) async { 

  partyGroupMembers.removeWhere(   
    (s) => s.id == speaker.id,
  );

  await persistGroup();
}

Future<void> persistGroup() async { 
  final speakerIds = partyGroupMembers 
      .map((speaker) => speaker.id)
      .toList(); 

  await storageService  
      .saveGroupMembers(
        speakerIds,
      );
}

Future<void> restoreGroup( 
  List<Speaker> availableSpeakers,
) async { 
  final savedIds =  
      await storageService.loadGroupMembers();

  partyGroupMembers.clear();

  for (final speaker in availableSpeakers) {  
    if (savedIds.contains(speaker.id)) { 
      partyGroupMembers.add(speaker);
    }
  }
}

bool isGroupMember(String speakerId) {  
  return partyGroupMembers.any(  
    (speaker) => speaker.id == speakerId,
  );
}

int get memberCount {  
  return partyGroupMembers.length;
}
}