import 'package:material_ui/material_ui.dart';
import '../models/speaker_group.dart';
import '../services/group_service.dart';
import 'group_detail_screen.dart';

class GroupsScreen extends StatelessWidget {
  GroupsScreen({super.key});

  final GroupService groupService = GroupService();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SpeakerGroup>>(
      future: groupService.loadRealGroups(),
      builder: (context, snapshot) {
        final List<SpeakerGroup> groups = snapshot.data ?? [];

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            title: const Row(
              children: [
                Icon(Icons.graphic_eq, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Text(
                  'SPEAKER GROUPS',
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
                    '${groups.length} ACTIVE ${groups.length == 1 ? 'GROUP' : 'GROUPS'}',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white, width: 1.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: groups.isEmpty
                  ? Center(
                      child: Text(
                        'NO SPEAKER GROUP CONFIGURED',
                        style: TextStyle(
                          color: Colors.grey[500],
                          letterSpacing: 1.5,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: groups.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final group = groups[index];
                        final onlineCount =
                            group.speakers.where((s) => s.online).length;
                        final allOnline =
                            onlineCount == group.speakers.length &&
                            group.speakers.isNotEmpty;

                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    GroupDetailScreen(group: group),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  Colors.grey[900]!.withValues(alpha: 0.35),
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: allOnline
                                          ? Colors.white
                                          : Colors.amber,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.speaker_group_outlined,
                                    color:
                                        allOnline ? Colors.white : Colors.amber,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group.name.toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          letterSpacing: 1.2,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${group.speakers.length} Speakers . $onlineCount/${group.speakers.length} Online',
                                        style: TextStyle(
                                          color: allOnline
                                              ? Colors.grey[400]
                                              : Colors.amber,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.white),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'OPEN CONSOLE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          letterSpacing: 1,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        );
      },
    );
  }
}


