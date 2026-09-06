import 'package:flutter/material.dart';
import '../../models/tactical_map.dart';
import '../../providers/game_state_provider.dart';
import '../../theme/crusade_theme.dart';
import '../../widgets/crusade_chrome.dart';

class TopStatusCard extends StatelessWidget {
  const TopStatusCard({
    super.key,
    required this.state,
    this.onPause,
    this.onSquad,
  });
  final GameState state;
  final VoidCallback? onPause, onSquad;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final compact = box.maxWidth < 760;
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 24,
          vertical: 12,
        ),
        decoration: const BoxDecoration(
          color: CrusadeTheme.panel,
          border: Border(bottom: BorderSide(color: CrusadeTheme.line)),
        ),
        child: Row(
          children: [
            if (!compact) ...[
              const ChapterMark(size: 32),
              const SizedBox(width: 18),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.map.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'CrusadeSerif',
                      fontSize: compact ? 15 : 19,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    state.isMarinePhase
                        ? 'YOUR ORDERS · ROUND ${state.activationRound}'
                        : state.missionStatus.name.toUpperCase(),
                    style: const TextStyle(
                      color: CrusadeTheme.green,
                      fontSize: 9,
                      letterSpacing: 1.8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _resource('${state.commandPoints}', 'CP', CrusadeTheme.brass),
            if (!compact) ...[
              const SizedBox(width: 26),
              _resource('${state.requisitionPoints}', 'RP', CrusadeTheme.green),
            ],
            const SizedBox(width: 12),
            if (onSquad != null)
              IconButton(
                tooltip: 'Squad & reserves',
                onPressed: onSquad,
                icon: const Icon(Icons.groups_outlined, size: 22),
              ),
            IconButton(
              tooltip: 'Pause (Esc)',
              onPressed: onPause,
              icon: const Icon(Icons.pause, size: 22),
            ),
          ],
        ),
      );
    },
  );

  Widget _resource(String value, String label, Color color) => Column(
    children: [
      Text(
        value,
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          color: CrusadeTheme.muted,
          letterSpacing: 1.5,
        ),
      ),
    ],
  );
}

class ObjectiveBar extends StatelessWidget {
  const ObjectiveBar({super.key, required this.objectives});
  final List<MissionObjective> objectives;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 18),
    decoration: const BoxDecoration(
      color: CrusadeTheme.ink,
      border: Border(bottom: BorderSide(color: CrusadeTheme.line)),
    ),
    child: Row(
      children: [
        const Icon(Icons.flag_outlined, color: CrusadeTheme.brass, size: 16),
        const SizedBox(width: 12),
        Expanded(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: objectives.length,
            separatorBuilder: (_, _) => const SizedBox(width: 26),
            itemBuilder: (context, i) {
              final obj = objectives[i];
              return Row(
                children: [
                  Icon(
                    obj.completed
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    color: obj.completed
                        ? CrusadeTheme.green
                        : CrusadeTheme.muted,
                    size: 12,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${obj.label}${obj.requiredValue > 1 ? '  ${obj.progress}/${obj.requiredValue}' : ''}',
                    style: TextStyle(
                      fontSize: 11,
                      color: obj.completed
                          ? CrusadeTheme.green
                          : CrusadeTheme.bone,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    ),
  );
}
