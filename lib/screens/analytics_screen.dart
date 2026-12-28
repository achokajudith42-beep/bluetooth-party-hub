import 'package:material_ui/material_ui.dart';

import '../models/event_log.dart';
import '../services/analytics_service.dart';
import '../services/timeline_service.dart';
import '../services/export_service.dart';

class AnalyticsScreen extends StatelessWidget {

  AnalyticsScreen({ 
    super.key,
  });

  final TimelineService timelineService = 
      TimelineService();

  final AnalyticsService analyticsService = 
      AnalyticsService();

  final ExportService exportService = 
      ExportService();

      @override
  Widget build(BuildContext context) {
  
  final List<EventLog> logs = 
      timelineService.getLogs();

  final totalEvents = 
      analyticsService.getTotalEvents(
        logs,
      );

  final recoveryCount = 
      analyticsService.getRecoveryCount(
        logs,
      );

  final recoveryRate = 
      analyticsService.getConnectionCount(
        logs,
      ).toDouble();

  final systemStatus = 
      analyticsService.getSystemStatus(
        totalEvents,
        recoveryRate,
      );

  final connectionCount = 
      analyticsService.getConnectionCount(
        logs,
      );

  final mostActiveSpeaker = 
      analyticsService 
          .getMostActiveSpeaker(
      logs,
          );

  final mostUsedProfile = 
      analyticsService 
          .getMostUsedProfile(
            logs,
          );

  final speakerStats = 
      analyticsService 
          .getSpeakerUsageStats(
            logs,
          );

  final profileStats =
      analyticsService
          .getProfileUsageStats(
            logs,
          );

  final exportedLogs = 
      exportService.exportTimeline( 
        logs,
      );

          return Scaffold(
            backgroundColor: Colors.black,
            appBar: AppBar(
              backgroundColor: Colors.black ,
              foregroundColor: Colors.white,
              elevation: 0,
              title: const Row(
                children: [
                  Icon(Icons.graphic_eq, color :Colors.white, size: 22),
                  SizedBox(width: 10),
                  Text( 
                'ANALYTICS CONSOLE',
                style: TextStyle(
                  letterSpacing: 1.8,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                  ),
                ],
              ),
              actions: [
                Center(  
                  child: Padding(  
                    padding: const EdgeInsets.only(right: 20),
                    child: Text( 
                      'STATUS: ${systemStatus.toUpperCase()}',
                      style: const TextStyle(
                        fontSize: 12,
                        letterSpacing: 1,
                        color: Colors.white,
                      ),
                    )
              ),
            ),
              ],
            ),

            body: Padding(  
              padding: 
                  const EdgeInsets.all(20),

                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      border: Border.all(color: Colors.white, width: 1.5),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                    crossAxisAlignment: 
                      CrossAxisAlignment.start,

                      children: [
                        // Top Row: Key Telemetry Counters
                        Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: [
                            _buildStatBadge('TOTAL EVENTS', '$totalEvents'),
                            _buildStatBadge('RECOVERIES', '$recoveryCount'),
                            _buildStatBadge('RECOVERY RATE', '${recoveryRate.toStringAsFixed(1)}%',
                            ),
                            _buildStatBadge('CONNECTIONS', '$connectionCount'),
                            _buildStatBadge('TOP SPEAKER', mostActiveSpeaker),
                            _buildStatBadge('TOP PROFILE', mostUsedProfile),

                          ],
                        ),

                        const SizedBox(height: 24),

                        // Middle Row: Profile Usage & Speaker Usage Panels
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth > 650;
                            final panels = [
                              _buildUsagePanel(
                                title: 'PROFILE USAGE',
                                items: {
                                  'House Party': profileStats['House Party'] ?? 0,
                                  'Movie Night': profileStats['Movie Night'] ?? 0,
                                  'Study Session': profileStats['Study Session'] ?? 0,
                                },
                                total: totalEvents,
                              ),
                              _buildUsagePanel(
                                title: 'SPEAKER USAGE',
                                items: {
                                  'JBL Flip 6': speakerStats['JBL Flip 6'] ?? 0,
                                  'Sony XB23': speakerStats['Sony XB23'] ?? 0,
                                  'Anker Soundcore': 
                                      speakerStats['Anker Soundcore'] ?? 0,
                                },
                                total: totalEvents,
                              ),
                            ];

                            if (isWide) { 
                              return Row( 
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: panels[0]),
                                  const SizedBox(width: 16),
                                  Expanded(child: panels[1]),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                panels[0],
                                const SizedBox(height: 16),
                                panels[1],
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // Bottom Section: Export Preview Terminal & Actions
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.grey[900]!.withValues(alpha: 0.35),
                            border: Border.all(color: Colors.grey[700]!),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TIMELINE EXPORT PREVIEW',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  letterSpacing: 1.3,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                constraints: const BoxConstraints(maxHeight: 140),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  border: Border.all(color: Colors.grey[850]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: SingleChildScrollView(
                                  child: Text(  
                                    exportedLogs.isEmpty 
                                         ? 'No timeline events recorded yet.'
                                         : exportedLogs,
                                    style: TextStyle( 
                                      color: Colors.grey[300],
                                      fontSize: 12,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children:[
                                  Expanded(
                                    child: _buildExportButton(
                                      icon: Icons.description_outlined,
                                      label: 'EXPORT TIMELINE (.TXT)',
                                      onPressed: () async {
                                        await exportService.exportTimelineToFile(logs);
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar( 
                                          const SnackBar(  
                                            content: Text( 
                                              'Timeline exported successfully',
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildExportButton(
                                      icon: Icons.table_chart_outlined,
                                      label: 'EXPORT CSV (.CSV)',
                                      onPressed: () async { 
                                        await exportService.exportTimelineCsvFile(logs);
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(  
                                          const SnackBar(  
                                            content: Text('CSV exported successfully'),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      ),
                    ),
                  ),
            ),
          );
  }
  Widget _buildStatBadge(String label, String value) { 
    return Container(
      width: 170,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,  
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 10,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),  
          Text(  
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(  
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsagePanel({  
    required String title,
    required Map<String, int> items,
    required int total,
  }) {  
    return Container(  
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.35),
        border: Border.all(color: Colors.white, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(  
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(  
            title,
            style: const TextStyle(  
              color: Colors.white,
              fontSize: 13,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ...items.entries.map((entry) {  
            final ratio = total > 0 ? (entry.value / total).clamp(0.0, 1.0) : 0.0;
            return Padding(  
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(  
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ 
                  Row(  
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [ 
                  Text(  
                    entry.key,
                    style: const TextStyle(  
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  Text(  
                    '${entry.value}',
                    style: const TextStyle(  
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                  Text(  
                    '${entry.value}',
                    style: TextStyle(  
                      color: Colors.grey[400],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6), 
              LinearProgressIndicator(  
                value: ratio,
                minHeight: 4,
                backgroundColor: Colors.grey[850],
                valueColor: const AlwaysStoppedAnimation<Color>(  
                  Colors.white,
                ),
              ),
        ],
      ),
    );
  }),
  ],
  ),
  );
}

Widget _buildExportButton({  
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
}) { 
  return OutlinedButton.icon(  
    style: OutlinedButton.styleFrom(  
      foregroundColor: Colors.white,
      backgroundColor: Colors.black,
      padding: const EdgeInsets.symmetric(vertical: 14),
      side: const BorderSide(color: Colors.white, width: 1.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 16),
    label: Text(  
      label,  
      style: const TextStyle(fontSize: 12, letterSpacing: 0.8),
    ),
  );
}
}
