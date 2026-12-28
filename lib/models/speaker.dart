class Speaker {
  final String id;
  final String name;
  bool connected;
  int batteryLevel;
  int volume;
  bool muted;
  int signalStrength;
  bool online;

  Speaker({
    required this.id,
    required this.name,
    this.connected = false,
    this.batteryLevel = 100,
    this.volume = 50,
    this.muted = false,
    this.signalStrength = 100,
    this.online = true,
  });
}