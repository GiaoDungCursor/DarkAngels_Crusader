import 'package:flutter/material.dart';
import '../../providers/game_state_provider.dart';
import '../../theme/crusade_theme.dart';

class OrderBar extends StatelessWidget {
  const OrderBar({
    super.key,
    required this.state,
    required this.onOrder,
    required this.onEndTurn,
  });
  final GameState state;
  final ValueChanged<ActionMode> onOrder;
  final VoidCallback onEndTurn;

  static const orders = [
    (
      ActionMode.move,
      'Move',
      'Q',
      Icons.open_with,
      'Advance up to 2 tiles · 1 AP',
    ),
    (
      ActionMode.shoot,
      'Shoot',
      'W',
      Icons.gps_fixed,
      'Fire within 3 tiles · 1 AP',
    ),
    (
      ActionMode.melee,
      'Melee',
      'E',
      Icons.hardware,
      'Attack an adjacent enemy · 1 AP',
    ),
    (
      ActionMode.ability,
      'Ability',
      'R',
      Icons.auto_awesome,
      'Class ability · 1 AP + command points',
    ),
    (
      ActionMode.overwatch,
      'Overwatch',
      'O',
      Icons.visibility_outlined,
      'Cover enemy movement · 1 AP',
    ),
    (
      ActionMode.deployBeacon,
      'Beacon',
      'B',
      Icons.cell_tower,
      'Create a reinforcement drop zone · 1 AP',
    ),
    (
      ActionMode.plantBomb,
      'Bomb',
      'X',
      Icons.timer_outlined,
      'Plant at an adjacent enemy base · 1 AP + 1 CP',
    ),
  ];

  static bool canIssue(GameState state, ActionMode mode) {
    final marine = state.selectedMarine;
    if (!state.isMarinePhase ||
        marine == null ||
        marine.hp <= 0 ||
        marine.actionPoints <= 0)
      return false;
    if (mode == ActionMode.ability) {
      final cost = marine.role.toLowerCase().contains('commander') ? 2 : 1;
      return state.commandPoints >= cost;
    }
    if (mode == ActionMode.plantBomb) return state.commandPoints >= 1;
    if (mode == ActionMode.overwatch) return !marine.isOverwatching;
    return true;
  }

  @override
  Widget build(BuildContext context) => Container(
    height: 84,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: const BoxDecoration(
      color: CrusadeTheme.panel,
      border: Border(top: BorderSide(color: CrusadeTheme.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, i) {
              final (mode, label, keyLabel, icon, hint) = orders[i];
              final enabled = canIssue(state, mode);
              final selected = state.actionMode == mode;
              return Tooltip(
                message: '$hint [$keyLabel]',
                child: Material(
                  color: selected ? CrusadeTheme.raised : Colors.transparent,
                  child: InkWell(
                    onTap: enabled ? () => onOrder(mode) : null,
                    child: Container(
                      width: 78,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selected
                              ? CrusadeTheme.brass
                              : CrusadeTheme.line,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                icon,
                                size: 19,
                                color: enabled
                                    ? CrusadeTheme.brass
                                    : CrusadeTheme.line,
                              ),
                              const SizedBox(width: 9),
                              Text(
                                keyLabel,
                                style: TextStyle(
                                  fontSize: 9,
                                  color: enabled
                                      ? CrusadeTheme.muted
                                      : CrusadeTheme.line,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 10,
                              color: enabled
                                  ? CrusadeTheme.bone
                                  : CrusadeTheme.muted,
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
        const SizedBox(width: 12),
        SizedBox(
          width: MediaQuery.sizeOf(context).width < 600 ? 98 : 148,
          height: double.infinity,
          child: FilledButton(
            key: const ValueKey('end-turn'),
            onPressed: state.isMarinePhase ? onEndTurn : null,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'END TURN',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'SPACE',
                  style: TextStyle(fontSize: 8, letterSpacing: 1.5),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
