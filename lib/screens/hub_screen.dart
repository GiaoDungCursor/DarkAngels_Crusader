import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_state_provider.dart';
import '../models/tactical_map.dart';
import '../theme/crusade_theme.dart';
import '../widgets/crusade_chrome.dart';
import 'armory_screen.dart';
import 'mission_select_screen.dart';

class HubScreen extends ConsumerWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameStateProvider);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CampaignBackdrop(
            asset: 'assets/images/backgrounds/hub_spaceship.png',
          ),
          SafeArea(
            child: Column(
              children: [
                CampaignHeader(
                  section: 'THE STRATEGIUM',
                  onBack: () => Navigator.of(context).pop(),
                  trailing: Kicker('${state.requisitionPoints} RP'),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final compact = box.maxWidth < 850;
                      return SingleChildScrollView(
                        padding: EdgeInsets.all(compact ? 24 : 56),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Kicker('Command deck  /  Awaiting orders'),
                            const SizedBox(height: 18),
                            Text(
                              'The long vigil\ncontinues.',
                              style: CrusadeTheme.display(compact ? 40 : 62),
                            ),
                            const SizedBox(height: 16),
                            const SizedBox(
                              width: 460,
                              child: Text(
                                'Choose the next battlefield. Prepare your brothers.\nThe crusade moves at your command.',
                                style: TextStyle(
                                  color: CrusadeTheme.muted,
                                  height: 1.6,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 38),
                            Flex(
                              direction: compact
                                  ? Axis.vertical
                                  : Axis.horizontal,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _flexCard(
                                  compact,
                                  _HubCard(
                                    number: '01',
                                    title: 'Tactical operations',
                                    subtitle:
                                        '${campaignMaps.length} battlefields  /  Campaign deployment',
                                    image:
                                        'assets/images/maps/map_hive_gate_primus_generated.png',
                                    action: 'CHOOSE A MISSION',
                                    icon: Icons.public,
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            const MissionSelectScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: compact ? 0 : 20,
                                  height: compact ? 20 : 0,
                                ),
                                _flexCard(
                                  compact,
                                  _HubCard(
                                    number: '02',
                                    title: 'The armory',
                                    subtitle:
                                        'Weapons, armor, and squad preparation',
                                    image:
                                        'assets/images/backgrounds/armory_background.png',
                                    action: 'EQUIP YOUR BROTHERS',
                                    icon: Icons.shield_outlined,
                                    onTap: () => showDialog<void>(
                                      context: context,
                                      builder: (_) => const ArmoryScreen(
                                        selectedMarineIndex: 0,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 34),
                            Row(
                              children: [
                                const Kicker('Battle-brothers'),
                                const SizedBox(width: 16),
                                const Expanded(child: Divider()),
                                const SizedBox(width: 16),
                                Text(
                                  '${state.squad.length + state.reserveSquad.length} ROSTER',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: CrusadeTheme.muted,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 76,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    state.squad.length +
                                    state.reserveSquad.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (context, i) {
                                  final roster = [
                                    ...state.squad,
                                    ...state.reserveSquad,
                                  ];
                                  final marine = roster[i];
                                  return Tooltip(
                                    message: '${marine.name} · ${marine.role}',
                                    child: Container(
                                      width: 64,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: CrusadeTheme.line,
                                        ),
                                      ),
                                      child: marine.portrait == null
                                          ? const Icon(Icons.shield_outlined)
                                          : Image.asset(
                                              marine.portrait!,
                                              fit: BoxFit.cover,
                                              alignment: Alignment.topCenter,
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _flexCard(bool compact, Widget child) => compact
      ? SizedBox(width: double.infinity, child: child)
      : Expanded(child: child);
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.action,
    required this.icon,
    required this.onTap,
  });
  final String number, title, subtitle, image, action;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: CrusadeTheme.panel,
    child: InkWell(
      onTap: onTap,
      hoverColor: CrusadeTheme.brass.withValues(alpha: 0.08),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: CrusadeTheme.line)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 148,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(image, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, CrusadeTheme.panel],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Positioned(top: 18, left: 20, child: Kicker(number)),
                  Positioned(
                    bottom: 12,
                    left: 20,
                    child: Icon(icon, color: CrusadeTheme.brass, size: 28),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: CrusadeTheme.display(26)),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: CrusadeTheme.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(child: Kicker(action)),
                      const Icon(
                        Icons.arrow_forward,
                        color: CrusadeTheme.brass,
                        size: 18,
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
  );
}
