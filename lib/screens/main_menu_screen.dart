import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mission.dart';
import '../models/tactical_map.dart';
import '../providers/settings_provider.dart';
import '../theme/crusade_theme.dart';
import '../widgets/crusade_chrome.dart';
import 'command_screen.dart';
import 'hub_screen.dart';

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        const CampaignBackdrop(
          asset: 'assets/portraits/cpt_varro.png',
          character: true,
        ),
        const Positioned.fill(child: EmberField()),
        SafeArea(
          child: Column(
            children: [
              CampaignHeader(
                section: 'CRUSADE COMMAND',
                trailing: IconButton(
                  tooltip: 'Settings',
                  icon: const Icon(Icons.tune, size: 20),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const SettingsDialog(),
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final compact = box.maxWidth < 760;
                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 28 : 72,
                        vertical: 32,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (box.maxHeight - 64).clamp(
                            0,
                            double.infinity,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox(
                            width: compact ? 460 : 510,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Kicker('I Legion  /  The Unforgiven'),
                                const SizedBox(height: 24),
                                Text(
                                  'DARK\nANGELS',
                                  style: CrusadeTheme.display(
                                    compact ? 60 : 88,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Row(
                                  children: [
                                    SizedBox(
                                      width: 32,
                                      child: Divider(color: CrusadeTheme.brass),
                                    ),
                                    SizedBox(width: 14),
                                    Kicker('Crusade Command'),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                const SizedBox(
                                  width: 350,
                                  child: Text(
                                    'Command the few. Defy the darkness.',
                                    style: TextStyle(
                                      fontSize: 17,
                                      color: CrusadeTheme.bone,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const SizedBox(
                                  width: 350,
                                  child: Text(
                                    'A tactical campaign of brotherhood, sacrifice, and the hunt for the Fallen.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.6,
                                      color: CrusadeTheme.muted,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                SizedBox(
                                  width: 336,
                                  child: FilledButton(
                                    key: const ValueKey('begin-crusade'),
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const HubScreen(),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('BEGIN CRUSADE'),
                                        Icon(Icons.arrow_forward, size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: 336,
                                  child: OutlinedButton(
                                    key: const ValueKey('quick-deploy'),
                                    onPressed: () {
                                      final map = campaignMaps.first;
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => CommandScreen(
                                            mission: Mission(
                                              map.name,
                                              map.subtitle,
                                              map.icon,
                                              map.control,
                                              map.threat,
                                              map.rewardRP,
                                            ),
                                            missionIndex: 0,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('QUICK DEPLOY'),
                                        Icon(Icons.flight_land, size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                TextButton.icon(
                                  onPressed: () => showFieldManual(context),
                                  icon: const Icon(
                                    Icons.menu_book_outlined,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'FIELD MANUAL',
                                    style: TextStyle(
                                      fontSize: 11,
                                      letterSpacing: 1.7,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Kicker(
                        'Repent. For tomorrow you die.',
                        color: CrusadeTheme.muted,
                      ),
                    ),
                    Kicker('I / III'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void showFieldManual(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text('Field manual', style: CrusadeTheme.display(28)),
    content: const SizedBox(
      width: 470,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Kicker('Your orders'),
            SizedBox(height: 14),
            Text(
              'Select a battle-brother, choose an order, then select a highlighted tile. Each brother starts a round with 2 action points.',
            ),
            SizedBox(height: 16),
            Text(
              'Use cover to break line of sight. Gold tiles are firing positions; green, amber, and red movement tiles show increasing exposure.',
            ),
            SizedBox(height: 16),
            Text(
              'Spend command points on abilities and reinforcements. Complete every objective to secure victory.',
            ),
            SizedBox(height: 24),
            Kicker('Keyboard & camera'),
            SizedBox(height: 12),
            Text(
              '1–9  Select squad member\nTab  Next available brother\nQ / W / E / R  Move / Shoot / Melee / Ability\nO / B / X  Overwatch / Beacon / Bomb\nF  Focus selected brother\nSpace  End squad turn\nEsc  Pause\nMiddle mouse drag  Pan\nMouse wheel  Zoom',
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('UNDERSTOOD'),
      ),
    ],
  ),
);

class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return AlertDialog(
      title: Text('Campaign settings', style: CrusadeTheme.display(26)),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Kicker('Difficulty'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final difficulty in Difficulty.values)
                    ChoiceChip(
                      label: Text(difficulty.name.toUpperCase()),
                      selected: settings.difficulty == difficulty,
                      onSelected: (_) => ref
                          .read(settingsProvider.notifier)
                          .setDifficulty(difficulty),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Difficulty applies when a mission starts.',
                style: TextStyle(fontSize: 12, color: CrusadeTheme.muted),
              ),
              const SizedBox(height: 24),
              const Kicker('Battle audio'),
              Slider(
                value: settings.volume,
                label: '${(settings.volume * 100).round()}%',
                onChanged: ref.read(settingsProvider.notifier).setVolume,
              ),
              Text(
                settings.volume == 0
                    ? 'Muted'
                    : 'Volume ${(settings.volume * 100).round()}%',
                style: const TextStyle(fontSize: 12, color: CrusadeTheme.muted),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CLOSE'),
        ),
      ],
    );
  }
}
