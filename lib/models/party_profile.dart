class PartyProfile {
  final String name;
  final int masterVolume;
  final bool partyMode;

  const PartyProfile({
    required this.name,
    required this.masterVolume,
    required this.partyMode,
  });
 
  Map<String, dynamic> toJson() { 
    return {
      'name': name,
      'masterVolume': masterVolume,
      'partyMode': partyMode,
    };
  }

  factory PartyProfile.fromJson(
    Map<String, dynamic> json,
  ) {
    return PartyProfile(
      name: json['name'],
      masterVolume: 
           json['maserVolume'],
      partyMode: 
           json['partyMode'],
    );
  }
} 
