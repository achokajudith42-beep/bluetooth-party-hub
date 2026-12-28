import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/speaker_group.dart';
import '../services/connection_manager.dart';
import '../services/recommendation_service.dart';
import '../models/party_profile.dart';
import '../services/profile_service.dart';
import '../models/event_log.dart';
import '../services/timeline_service.dart';
import '../services/health_service.dart';
import '../services/storage_service.dart';
import  '../widgets/tv_focusable.dart';

class GroupDetailScreen extends StatefulWidget {
  final SpeakerGroup group;

  const GroupDetailScreen({
    super.key,
    required this.group,
  });

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final ConnectionManager connectionManager = ConnectionManager();

  final RecommendationService recommendationService = RecommendationService();

  final ProfileService profileService = ProfileService();

 late final List<PartyProfile> profiles = 
     profileService.getProfiles();

  final TimelineService timelineService = TimelineService();

  final HealthService healthService = HealthService();

  final StorageService storageService = StorageService();

  double masterVolume = 50;
  bool partyMode = false;
  int _selectedTab = 0; // 0 = General, 1 = Enhanced Experience 
  String _selectedSoundProfile = 'Music';

  //Custom EQ values for the 'User' sound preset
  double _userBass = 50;
  double _userMid = 50;
  double _userTreble = 50;

  //Channel role per speaker ID 'ST' (stereo), 'L' (Left), 'R' (right), 'SUB'
  static const List<String> _channelOptions = ['ST', 'L', 'R', 'SUB'];
  final Map<String, String> _speakerChannels = {};

  // Live audio visualizer state
  final Random _random = Random();
  Timer? _visualizerTimer;
  final Map<String, double> _liveLevels = {};

  @override
  void initState() {
    super.initState();
    _loadState();
    _startVisualizer();
  }

  @override
  void dispose() {
    _visualizerTimer?.cancel();
    super.dispose();
  }

  void _startVisualizer() {
    _visualizerTimer = Timer.periodic(
      const Duration(milliseconds: 140),
      (_) {
        if (!mounted || _selectedTab != 0) return;
        setState(() {
          // Master Level responds to active unmuted speakers
          final activeSpeakers = widget.group.speakers 
              .where((s) => s.online && !s.muted && s.volume > 0)
              .toList();

          if (activeSpeakers.isEmpty || masterVolume <= 0) {
            _liveLevels['Master'] = 0;
          } else {
            final jitter = 0.65 + _random.nextDouble() * 0.45;
            _liveLevels['Master'] = (masterVolume * jitter).clamp(0, 100);
          }

          // Idividual speaker levels
          for (var speaker in widget.group.speakers) {
            if (!speaker.online || speaker.muted || speaker.volume <= 0) {
              _liveLevels[speaker.id] = 0;
            } else {
              final jitter = 0.55 + _random.nextDouble() * 0.55;
              _liveLevels[speaker.id] = 
                   (speaker.volume * jitter).clamp(0, 100);
            }
          }
        });
      },
    );
      }

  Future<void> _loadState() async {
    final savedPartyMode = await storageService.loadPartyMode();
    final prefs = await SharedPreferences.getInstance();
    final groupKey = widget.group.name;
    final savedProfile = 
        prefs.getString('sound_profile_$groupKey') ?? 'Music';
    final savedBass = prefs.getDouble('user_bass_$groupKey') ?? 50;
    final savedMid = prefs.getDouble('user_mid_$groupKey') ?? 50;
    final savedTreble = prefs.getDouble('user_treble_$groupKey') ?? 50;

    final loadedChannels = <String, String>{};
    for (var speaker in widget.group.speakers) {
      loadedChannels[speaker.id] = 
          prefs.getString('channel_${groupKey}_${speaker.id}') ?? 'ST';
    }

    
    if (!mounted) return;
    
    setState(() {
      partyMode = savedPartyMode;
      _selectedSoundProfile = savedProfile;
      _userBass = savedBass;
      _userMid = savedMid;
      _userTreble = savedTreble;
      _speakerChannels.addAll(loadedChannels);

      
    });
  }

  Future<void> _saveUserEq() async {
    final prefs = await SharedPreferences.getInstance();
    final groupKey = widget.group.name;
    await prefs.setDouble('user_bass_$groupKey', _userBass);
    await prefs.setDouble('user_mid_$groupKey', _userMid);
    await prefs.setDouble('user_treble_$groupKey', _userTreble);
  }

  Future<void> _cycleSpeakerChannel(String speakerId, String speakerName) async {
    final current = _speakerChannels[speakerId] ?? 'ST';
    final nextIndex = 
        (_channelOptions.indexOf(current) + 1) % _channelOptions.length;
    final nextChannel = _channelOptions[nextIndex];

    setState(() {
      _speakerChannels[speakerId] = nextChannel;
      timelineService.addLog(   
        '$speakerName Channel set to ${_channelFullName(nextChannel)} ($nextChannel)',
      );
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'channel_${widget.group.name}_$speakerId',
      nextChannel,
    );
  }

  Future<void> _autoAssignStereoSetup() async {
    final onlineSpeakers = 
        widget.group.speakers.where((s) => s.online).toList();
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      for (int i =  0; i < onlineSpeakers.length; i++) {
        final role = i == 0  
            ? 'L'
            : i == 1 
                ? 'R'
                : i == 2
                    ? 'SUB'
                    : 'ST';
      _speakerChannels[onlineSpeakers[i].id] = role;
      }
      timelineService.addLog(   
        'Auto Assigned Spatial Channels across ${onlineSpeakers.length} online speakers',
      );
    });

    for (var speaker in onlineSpeakers) {
      await prefs.setString(
        'channel_${widget.group.name}_${speaker.id}',
        _speakerChannels[speaker.id] ?? 'ST',
      );
    }
  }

  String _channelFullName(String code) {
    switch (code) {
      case 'L' : 
        return 'Left';
      case 'R' : 
        return 'Right';
      case 'SUB' : 
        return 'Subwoofer';
      default: 
        return 'Stereo';
    }
  }
  
        

  @override
  Widget build(BuildContext context) {
    final isTv = MediaQuery.of(context).size.width >= 1200;
    final outerPadding = isTv ? 36.0 : 16.0;

    final averageBattery = healthService.calculateAverageBattery(
      widget.group.speakers,
    );

    final averageSignal = healthService.calculateAverageSignal(
      widget.group.speakers,
    );

    final systemScore = healthService.calculateSystemScore(
      averageBattery,
      averageSignal,
    );


    final recommendations = recommendationService.generateRecommendations(
      widget.group.speakers,
    );
    final List<EventLog> logs = timelineService.getLogs();
    final onlineCount = 
        widget.group.speakers.where((s) => s.online).length;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.graphic_eq, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(
          '${widget.group.name.toUpperCase()} AUDIO',
          style: const TextStyle(
            letterSpacing: 1.5,
            fontSize: 16,
            fontWeight: FontWeight.w500,
        ),
      ),
          ],
        ),
        actions:[
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                'ONLINE $onlineCount/${widget.group.speakers.length} . SCORE $systemScore%',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: systemScore >= 80 ? Colors.white : Colors.amber,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
          padding:  EdgeInsets.fromLTRB(
            outerPadding,
            8,
            outerPadding,
            outerPadding,
          ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded (
                      child: _buildFolderTab(
                        title: 'General',
                        isSelected: _selectedTab == 0,
                          onTap: () => setState(() => _selectedTab = 0),
                        ),
                      ),
                      Expanded(
                        child: _buildFolderTab(
                          title: 'Enhanced Experience',
                          isSelected: _selectedTab == 1,
                          onTap: () => setState(() => _selectedTab = 1),
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(  
                      color: Colors.black,
                      border: Border.all(color: Colors.white, width: 1.5),
                      borderRadius: BorderRadius.only(
                        topLeft: _selectedTab == 0 
                            ? Radius.zero 
                            : const Radius.circular(14),
                        topRight: _selectedTab == 1 
                            ? Radius.zero  
                            : const Radius.circular(14),
                        bottomLeft: const Radius.circular(14),
                        bottomRight: const Radius.circular(14),
                      ),
                    ),
                    child: _selectedTab == 0 
                        ? _buildGeneralConsole(recommendations)
                        : _buildEnhancedExperienceConsole(logs),
                  ),
                ),
                const SizedBox(height: 14),
                _buildBottomActionBar(),
              ],
            ),
      ),
    );
  }

  Widget _buildFolderTab({  
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return TvFocusable(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 1.5,
            ),
            left: BorderSide(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 1.5,
            ),
            right: BorderSide(
              color: isSelected ? Colors.white : Colors.transparent,
              width: 1.5,
            ),
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontSize: 18,
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGeneralConsole(List<String> recommendations) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (recommendations.isNotEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.amber.withValues(alpha: 0.7)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.amber, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    recommendations.join(' . '),
                    style: const TextStyle(color: Colors.amber, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(right: 28),
                    child: Text(
                      'Platback\nDevices',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.4,
                      ),
                    ),
                  ),
                  _buildVerticalFaderColumn(
                    label: 'Master',
                    value: masterVolume,
                    liveLevel: _liveLevels['Master'] ?? 0,
                    isOnline: true,
                    isMuted: false,
                    autofocus: true,
                    channelCode: 'ALL',
                    onChanged: (val) {
                      setState(() {
                        masterVolume = val;
                        for (var speaker in widget.group.speakers) {
                          speaker.volume = val.toInt();
                        }
                      });
                    },
                  ),
                  const SizedBox(width: 24),
                  ...widget.group.speakers.map((speaker) {
                    final channel = _speakerChannels[speaker.id] ?? 'ST';
                    return Padding(  
                      padding: const EdgeInsets.only(right: 24),
                      child: _buildVerticalFaderColumn(
                        label: speaker.name,
                        value: speaker.volume.toDouble(),
                        liveLevel: _liveLevels[speaker.id] ?? 0,
                        isOnline: speaker.online,
                        isMuted: speaker.muted,
                        battery: speaker.batteryLevel,
                        signal: speaker.signalStrength,
                        channelCode: channel,
                        onCycleChannel: speaker.online 
                            ? () => _cycleSpeakerChannel(
                                   speaker.id,
                                   speaker.name,
                            )
                            : null,
                        onToggleMute: () {
                          setState(() {
                            speaker.muted = !speaker.muted;
                            timelineService.addLog(
                              speaker.muted 
                                 ? '${speaker.name} Muted'
                                 : '${speaker.name} Unmuted',
                            );
                          });
                        },
                        onChanged: (val) {
                          setState(() {
                            speaker.volume = val.toInt();
                            timelineService.addLog(
                              '${speaker.name} Volume Changed to ${val.toInt()}',
                              );
                              });
                              },
                              ),
                              );
                              }),
                              ],
                              ),
                              ),
                              ),
                              ],
                              ),
                              );
                              }

                              Widget _buildVerticalFaderColumn({
                                  required String label,
                                  required double value,
                                  required double liveLevel,
                                  required bool isOnline,
                                  required bool isMuted,
                                  required ValueChanged<double> onChanged,
                                  required String channelCode,
                                  bool autofocus = false,
                                  int? battery,
                                  int? signal,
                                  VoidCallback? onToggleMute,
                                  VoidCallback? onCycleChannel,
                                  }) {

                                  final isDedicatedChannel = channelCode != 'ST' && channelCode != 'ALL';
                                  final activeColor = isOnline ? Colors.white: Colors.grey[700]!;

                                      return SizedBox(
                                      width: 132,
                                      child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                      Text(
                                      label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                      color: activeColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      ),
                                      ),
                                      const SizedBox(height: 10),
                                      Expanded(
                                      child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        // Live 12-segment Audio Level Visualizer Bar
                                        _buildAudioVisualizerBar(
                                          level: liveLevel,
                                          isActive: isOnline && !isMuted,
                                        ),
                                        const SizedBox(width: 4),

                                        // Vertical Volume Fader
                                      RotatedBox(
                                      quarterTurns: 3,
                                      child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                      activeTrackColor: activeColor,
                                      inactiveTrackColor: Colors.grey[800],
                                      thumbColor: activeColor,
                                      trackHeight: 4,
                                      thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 8,
                                      ),
                                      ),
                                      child: Slider(
                                        autofocus: autofocus,
                                      value: value.clamp(0,100),
                                             min: 0,
                                             max: 100,
                                      onChanged: isOnline ? onChanged: null,
                                      ),
                                      ),
                                      ),

                                      const SizedBox(width: 6),

                                      // Status & Mute Column
                                      Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                      IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: Icon(
                                      isMuted ? Icons.volume_off : Icons.volume_up,
                                      color: activeColor,
                                      size: 20,
                                      ),
                                      onPressed: onToggleMute,
                                      ),
                                      if (battery!= null) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                      '$battery%',
                                      style: TextStyle(
                                      color: battery <25? Colors.amber: activeColor,
                                          fontSize: 11,
                                          ),
                                          ),
                                          ],
                                          if (signal!= null) ...[
                                          const SizedBox(height: 6),
                                          Icon(
                                          Icons.wifi,
                                          color: signal < 40 ? Colors.amber : activeColor,
                                            size: 16,
                                            ),
                                            ],
                                            const SizedBox(height: 10),
                                            Icon(
                                            isOnline ? Icons.check_circle: Icons.cancel,
                                            color: activeColor,
                                            size:18,
                                            ),
                                            ],
                                            ),
                                            ],
                                            ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                            '${value.toInt()}%',
                                            style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                            ),
                                            const SizedBox(height: 8),

                                            // Channel Role Selector Badge (ST / L / R / SUB)
                                            if (onCycleChannel != null)
                                            TvFocusable(  
                                              borderRadius: BorderRadius.circular(6),
                                              onTap: onCycleChannel,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isDedicatedChannel ? Colors.white : Colors.black,
                                                  border: Border.all(color: activeColor, width: 1.2),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  'CH: $channelCode',
                                                  style: TextStyle(
                                                    color: isDedicatedChannel ? Colors.black : activeColor,
                                                    fontSize: 11,
                                                    letterSpacing: 0.8,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            )
                                              else 
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(color: Colors.grey[800]!),
                                                    borderRadius: BorderRadius.circular(6),
                                                  ),
                                                  child: Text(
                                                    'CH: $channelCode',
                                                    style: TextStyle(
                                                      color: Colors.grey[500],
                                                      fontSize: 11,
                                                      letterSpacing: 0.8,
                                                    ),
                                                  ),
                                                ),

                                            ],
                                            ),
                                            );
                                            }

                                            Widget _buildAudioVisualizerBar({
                                              required double level,
                                              required bool isActive,
                                            }) {
                                              const int segmentCount = 12;
                                              final int activeSegments = 
                                                  isActive ? ((level / 100) * segmentCount).round().clamp(0, segmentCount) : 0;

                                              return Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: List.generate(segmentCount, (index) {
                                                    // Index 0 is top (peak), index 11 is bottom 
                                                    final segmentNumber = segmentCount - index;
                                                    final lit = segmentNumber <= activeSegments;
                                                    final isPeak = segmentNumber >=10;

                                                    Color segmentColor;
                                                    if (!lit) {
                                                      segmentColor = Colors.grey[900]!;
                                                    } else if (isPeak) {
                                                      segmentColor = Colors.amber;
                                                    } else {
                                                      segmentColor = Colors.white;
                                                    }

                                                    return AnimatedContainer(  
                                                      duration: const Duration(milliseconds: 110),
                                                      width:6,
                                                      height: 6,
                                                      decoration: BoxDecoration(
                                                        color: segmentColor,
                                                        borderRadius: BorderRadius.circular(1.5),
                                                      ),
                                                    );
                                                  }),
                                                ),
                                              );
                                            }
                                            
                                            Widget _buildEnhancedExperienceConsole(List logs) {
                                                 return SingleChildScrollView(
                                                 padding: const EdgeInsets.all(24),
                                                 child: Column(
                                                   crossAxisAlignment: CrossAxisAlignment.start,
                                                   children: [
                                                   Row(
                                                   crossAxisAlignment: CrossAxisAlignment.start,
                                                   children: [
                                                   Expanded(
                                                   child: Column(
                                                   crossAxisAlignment: CrossAxisAlignment.start,
                                                   children: [
                                                   const Text(
                                                   'Group Sync',
                                                   style: TextStyle(color: Colors.white, fontSize: 18),
                                                   ),
                  const SizedBox(height: 14),
                  Row(
                  children: [
                  Switch(
                  value: partyMode,
                  activeThumbColor: Colors.black,
                  activeTrackColor: Colors.white,
                  inactiveThumbColor: Colors.grey[600],
                  inactiveTrackColor: Colors.grey[900],
                  onChanged: (val) async {
                  setState(() {
                  partyMode = val;
                  timelineService.addLog(
                  val
                  ? 'Party Mode Enabled'
                  : 'Party Mode Disabled',
                  );
                  for (var speaker in widget.group.speakers) {
                  speaker.connected = val;
                  speaker.online = val;
                  speaker.volume = val ? 80 : 0;
                  speaker.muted = !val;
                  }
                  masterVolume = val ? 80 : 0;
                  });
                  await storageService.savePartyMode(val);
                  },
                  ),
                  const SizedBox(width: 10),
                  Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:[
                  const Text(
                  'Party Mode Sync',
                  style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  ),
                  ),
                  Text(
                  '(Applies to all online speakers)',
                  style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 12,
                  ),
                  ),
                  ],
                  ),
                  ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                  'Bang & Olufsen Experience',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text( 'Optimize Speaker for:',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                  spacing: 16,
                  children: ['Standard', 'Music', 'Movie', 'News', 'User']
                  .map<Widget>((mode) {
                  final selected = _selectedSoundProfile == mode;
                  return GestureDetector(
                  onTap: () async {
                  setState(() {
                  _selectedSoundProfile = mode;
                  });

                  final prefs = 
                      await SharedPreferences.getInstance();
                  await prefs.setString( 
                    'sound_profile_${widget.group.name}',
                    mode,
                  );

                  final onlineSpeakers = widget.group.speakers 
                      .where((s) => s.online)  
                      .toList();
                  await Future.wait( 
                    onlineSpeakers.map((speaker) async {}),
                  );

                  if (!mounted) return;
                  setState(() {
                  timelineService.addLog(
                  'Voice & Sound Optimization set to $mode (${onlineSpeakers.length} online speakers)',
                  );
                  });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal:12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: selected  
                            ? Colors.white  
                            : Colors.grey[800]!,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  Icon(
                  selected 
                  ? Icons.radio_button_checked 
                  :Icons.radio_button_off,
                  color: Colors.white,
                  size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                  mode,
                  style: const TextStyle(color: Colors.white),
                  ),
                  ],
                  ),
                  ),
                  );
                  }).toList(),
                  ),

                  //Custom Eq panel shown when 'User' mode is selected
                  if (_selectedSoundProfile == 'User') ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey[900]!.withValues(alpha: 0.4),
                        border: Border.all(color: Colors.white),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'USER CUSTOM EQ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildEqSlider('Bass', _userBass, (v) {
                            setState(() => _userBass = v);
                            _saveUserEq();
                          }),
                          _buildEqSlider('Voice Clarity', _userMid, (v) {
                            setState(() => _userMid = v);
                            _saveUserEq();
                          }),
                          _buildEqSlider('Treble', _userTreble, (v) {
                            setState(() => _userTreble = v);
                            _saveUserEq();
                          }),
                  ],

                  ),
                  ),
                  ],
                                                   ],
                                                   ),
                                                   ),
                  const SizedBox(width: 24),
                  Expanded(
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  const Text(
                  'Saved Presets',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: profiles.map((profile) {
                  return OutlinedButton(
                  style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                  ),
                  onPressed: () {
                  setState(() {
                  masterVolume = profile.masterVolume.toDouble();
                  partyMode = profile.partyMode;
                  for (var speaker in widget.group.speakers) {
                  speaker.volume = profile.masterVolume;
                  speaker.muted = !profile.partyMode;
                  }
                  timelineService.addLog(
                  '${profile.name} Profile Loaded',
                  );
                  });
                  },
                  child: Text(profile.name),
                  );
                  }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Spatial Channel Routing',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Assign Left / Right / Subwoofer roles or CH  badges on the General tab.',
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(  
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white, width: 1.5),
                    ),
                    onPressed: _autoAssignStereoSetup,
                    icon: const Icon(Icons.surround_sound, size: 18),
                    label: const Text('Auto-Assign L / R / SUB'), 
                  ),

                  ],
                  ),
                  ),
                  ],
                  ),
                  const SizedBox(height: 24),
                  Divider(color: Colors.grey[800]),
                  const SizedBox(height: 12),
                  Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  const Text(
                  'Recent Activity',
                  style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  TextButton(
                  onPressed: () {
                  setState (() {
                  timelineService.clearLogs();
                  timelineService.addLog('Timeline Cleared');
                  });
                  },
                  child: const Text(
                  'Clear',
                  style: TextStyle(color: Colors.grey),
                  ),
                  ),
                  ],
                  ),
                  ...logs.take(4).map(  
                  (log) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                  '${log.time} . ${log.message}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  ),
                  ),
                  ],
                  ),
                  );
                  }

                  Widget _buildEqSlider(
                    String label,
                    double val,
                    ValueChanged<double> onChanged,
                  ) {
                    return Row(
                      children: [
                        SizedBox(
                          width: 95,
                          child: Text(
                            label,
                             style: TextStyle(color: Colors.grey[300], fontSize: 12),
                          ),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: Colors.white,
                              inactiveTrackColor: Colors.grey[800],
                              thumbColor: Colors.white,
                              trackHeight: 3,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            ),
                            child: Slider(
                              value: val.clamp(0, 100),
                              min: 0,
                              max: 100,
                              onChanged: onChanged,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 36,
                          child: Text(
                            '${val.toInt()}%',
                            textAlign: TextAlign.right,
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ],
                    );
                  }


                  Widget _buildBottomActionBar() {
                  return Row(
                  children: [
                  Expanded(
                  child: _buildConsoleButton(
                  label: 'Auto Recover',
                  onPressed: () {
                  setState(() { 
                  connectionManager.autoRecover(widget.group.speakers);
                  timelineService.addLog('Auto Recovery Triggered');
                  });
                  },
                  ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                  flex: 2,
                  child: _buildConsoleButton(
                  label: 'Equalizer ($_selectedSoundProfile)',
                  onPressed: () => setState(() => _selectedTab = 1),
                            ),
                          ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildConsoleButton(  
                          label: 'Rconnect All',
                          onPressed: () {
                            setState(() {
                            connectionManager.reconnectAll(widget.group.speakers);
                            timelineService.addLog('Reconnect All Executed');
                            });
                          },
                        ),
                        ),
                        ],
                        );
                        }

                        Widget _buildConsoleButton({
                             required String label,
                             required VoidCallback onPressed,
                             }) {
                             return OutlinedButton(
                             style: OutlinedButton.styleFrom(
                             foregroundColor: Colors.white,
                             backgroundColor: Colors.black,
                             padding: const EdgeInsets.symmetric(vertical: 14),
                             side: const BorderSide(color: Colors.white,width: 1.5),
                             shape: RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(10),
                             ),
                             ),
                             onPressed: onPressed,
                             child: Text(
                             label,
                             overflow: TextOverflow.ellipsis,
                             style: const TextStyle(fontSize: 13),
                             ),
                             );
                             }
                             }





