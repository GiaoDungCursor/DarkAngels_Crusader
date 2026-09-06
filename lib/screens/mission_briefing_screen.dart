import 'package:flutter/material.dart';
import '../models/mission.dart';
import '../models/tactical_map.dart';
import '../theme/crusade_theme.dart';
import '../widgets/crusade_chrome.dart';
import 'command_screen.dart';

class MissionBriefingScreen extends StatelessWidget {
  const MissionBriefingScreen({
    super.key,
    required this.mission,
    required this.missionIndex,
  });
  final Mission mission;
  final int missionIndex;

  @override
  Widget build(BuildContext context) {
    final map = campaignMaps[missionIndex];
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CampaignBackdrop(
            asset: 'assets/portraits/cpt_varro.png',
            character: true,
          ),
          SafeArea(
            child: Column(
              children: [
                CampaignHeader(
                  section: 'MISSION BRIEFING',
                  onBack: () => Navigator.pop(context),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      padding: EdgeInsets.all(box.maxWidth < 760 ? 24 : 56),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Kicker(
                                'Inner Circle  /  Priority transmission',
                              ),
                              const SizedBox(height: 22),
                              Text(
                                mission.name,
                                style: CrusadeTheme.display(
                                  box.maxWidth < 760 ? 38 : 52,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                mission.subtitle,
                                style: const TextStyle(
                                  color: CrusadeTheme.muted,
                                  fontSize: 16,
                                  height: 1.6,
                                ),
                              ),
                              const SizedBox(height: 30),
                              CampaignPanel(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Kicker('Master Azael Vorn'),
                                    const SizedBox(height: 14),
                                    const Text(
                                      '“Your orders are clear. Keep your brothers alive. Complete the mission. Leave nothing to chance.”',
                                      style: TextStyle(
                                        fontSize: 18,
                                        height: 1.6,
                                      ),
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      child: Divider(),
                                    ),
                                    for (final objective in map.objectives)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Icon(
                                              Icons.flag_outlined,
                                              color: CrusadeTheme.brass,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(objective.label),
                                            ),
                                          ],
                                        ),
                                      ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      '4 initial battle-brothers · 6 reserves\nDeploy beacons to call in reinforcements.',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: CrusadeTheme.muted,
                                        height: 1.7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  key: const ValueKey('begin-drop'),
                                  onPressed: () =>
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute<void>(
                                          builder: (_) => CommandScreen(
                                            mission: mission,
                                            missionIndex: missionIndex,
                                          ),
                                        ),
                                      ),
                                  icon: const Icon(Icons.flight_land, size: 18),
                                  label: const Text('BEGIN DROP'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
