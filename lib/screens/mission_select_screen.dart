import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/mission.dart';
import '../models/tactical_map.dart';
import '../theme/crusade_theme.dart';
import '../widgets/crusade_chrome.dart';
import 'mission_briefing_screen.dart';

class MissionSelectScreen extends StatefulWidget {
  const MissionSelectScreen({super.key});
  @override
  State<MissionSelectScreen> createState() => _MissionSelectScreenState();
}

class _MissionSelectScreenState extends State<MissionSelectScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          CampaignHeader(
            section: 'TACTICAL OPERATIONS',
            onBack: () => Navigator.of(context).pop(),
            trailing: IconButton(
              tooltip: 'Lore database',
              onPressed: _searchLore,
              icon: const Icon(Icons.travel_explore, size: 20),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final compact = box.maxWidth < 920;
                final missions = _missionList();
                final detail = _MissionDetail(
                  key: ValueKey(_selected),
                  map: campaignMaps[_selected],
                  index: _selected,
                  onDeploy: () {
                    final map = campaignMaps[_selected];
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MissionBriefingScreen(
                          mission: Mission(
                            map.name,
                            map.subtitle,
                            map.icon,
                            map.control,
                            map.threat,
                            map.rewardRP,
                          ),
                          missionIndex: _selected,
                        ),
                      ),
                    );
                  },
                );
                if (compact) {
                  return ListView(
                    padding: const EdgeInsets.all(22),
                    children: [missions, const SizedBox(height: 24), detail],
                  );
                }
                return Padding(
                  padding: const EdgeInsets.all(36),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 320,
                        child: SingleChildScrollView(child: missions),
                      ),
                      const SizedBox(width: 32),
                      Expanded(child: SingleChildScrollView(child: detail)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _missionList() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Kicker('The Obolus Prime incursion'),
      const SizedBox(height: 14),
      Text('Choose your\nbattlefield.', style: CrusadeTheme.display(38)),
      const SizedBox(height: 12),
      const Text(
        'Three fronts. One unbroken oath.',
        style: TextStyle(color: CrusadeTheme.muted, fontSize: 13),
      ),
      const SizedBox(height: 28),
      for (var i = 0; i < campaignMaps.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: _selected == i ? CrusadeTheme.raised : CrusadeTheme.panel,
            child: InkWell(
              key: ValueKey('mission-$i'),
              onTap: () => setState(() => _selected = i),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selected == i
                        ? CrusadeTheme.brass
                        : CrusadeTheme.line,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '0${i + 1}',
                      style: CrusadeTheme.display(24).copyWith(
                        color: _selected == i
                            ? CrusadeTheme.brass
                            : CrusadeTheme.muted,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            campaignMaps[i].name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${campaignMaps[i].threat}% threat  ·  ${campaignMaps[i].rewardRP} RP',
                            style: const TextStyle(
                              color: CrusadeTheme.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_selected == i) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right,
                        color: CrusadeTheme.brass,
                        size: 18,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      const SizedBox(height: 18),
      const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: CrusadeTheme.muted),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Review your objectives before deploying. Cover and positioning will decide the battle.',
              style: TextStyle(
                color: CrusadeTheme.muted,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Future<void> _searchLore() async {
    final controller = TextEditingController();
    final query = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lore database'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Search the archives…'),
          onSubmitted: (value) => Navigator.pop(ctx, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('SEARCH'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (query == null || query.trim().isEmpty) return;
    final uri = Uri.https('www.google.com', '/search', {'q': query.trim()});
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _MissionDetail extends StatelessWidget {
  const _MissionDetail({
    super.key,
    required this.map,
    required this.index,
    required this.onDeploy,
  });
  final TacticalMap map;
  final int index;
  final VoidCallback onDeploy;

  @override
  Widget build(BuildContext context) => CampaignPanel(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.9,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/${map.background}', fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x22090E0C), CrusadeTheme.panel],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              Positioned(
                left: 24,
                top: 22,
                child: Kicker('Orbital survey  /  0${index + 1}'),
              ),
              Positioned(
                right: 24,
                top: 22,
                child: Icon(map.icon, size: 24, color: CrusadeTheme.brass),
              ),
              Positioned(
                left: 24,
                bottom: 20,
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: CrusadeTheme.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Kicker(
                      'Deployment available',
                      color: CrusadeTheme.green,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 2, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(map.name, style: CrusadeTheme.display(30)),
              const SizedBox(height: 12),
              Text(
                map.subtitle,
                style: const TextStyle(color: CrusadeTheme.muted, height: 1.5),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 36,
                runSpacing: 16,
                children: [
                  _stat('Threat level', '${map.threat}%', CrusadeTheme.danger),
                  _stat(
                    'Requisition',
                    '+${map.rewardRP} RP',
                    CrusadeTheme.brass,
                  ),
                  _stat(
                    'Battlefield',
                    '${map.width} × ${map.height}',
                    CrusadeTheme.bone,
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Divider(),
              ),
              const Kicker('Mission objectives'),
              const SizedBox(height: 12),
              for (final objective in map.objectives)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.radio_button_unchecked,
                        size: 15,
                        color: CrusadeTheme.brass,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          objective.label,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey('review-briefing'),
                  onPressed: onDeploy,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('REVIEW BRIEFING'),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _stat(String label, String value, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 9,
          letterSpacing: 1.5,
          color: CrusadeTheme.muted,
        ),
      ),
      const SizedBox(height: 6),
      Text(value, style: CrusadeTheme.display(24).copyWith(color: color)),
    ],
  );
}
