import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_state_provider.dart';
import '../models/mission.dart';
import '../models/grid_position.dart';
import '../game/crusade_game.dart';
import '../theme/crusade_theme.dart';
import '../widgets/crusade_chrome.dart';
import 'mission_result_screen.dart';
import 'command/battlefield_frame.dart';
import 'command/right_panel.dart';
import 'command/top_frame.dart';
import 'command/order_bar.dart';
import 'main_menu_screen.dart';

class CommandScreen extends ConsumerStatefulWidget {
  const CommandScreen({
    super.key,
    required this.mission,
    required this.missionIndex,
    this.selectedDropZone,
  });
  final Mission mission;
  final int missionIndex;
  final GridPosition? selectedDropZone;
  @override
  ConsumerState<CommandScreen> createState() => _CommandScreenState();
}

class _CommandScreenState extends ConsumerState<CommandScreen> {
  late final CrusadeGame _game;
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _keyboard = FocusNode(debugLabel: 'Battlefield keyboard');
  bool _missionResultShown = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _game = CrusadeGame(ref);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(gameStateProvider.notifier)
          .startMission(
            widget.missionIndex,
            selectedDropZone: widget.selectedDropZone,
          );
      _game.resetWorld();
    });
  }

  @override
  void dispose() {
    _game.shutdown();
    _keyboard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameStateProvider);
    ref.listen<GameState>(gameStateProvider, (previous, next) {
      if (_missionResultShown ||
          next.missionStatus == MissionStatus.active ||
          previous?.missionStatus == next.missionStatus)
        return;
      _missionResultShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => MissionResultScreen(
              mission: widget.mission,
              missionIndex: widget.missionIndex,
              result: next,
            ),
          ),
        );
      });
    });

    return Focus(
      focusNode: _keyboard,
      autofocus: true,
      onKeyEvent: _handleKey,
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: Drawer(
          backgroundColor: CrusadeTheme.ink,
          width: 320,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Expanded(child: Kicker('Squad & reserves')),
                      IconButton(
                        tooltip: 'Close squad',
                        onPressed: () =>
                            _scaffoldKey.currentState?.closeEndDrawer(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: RightPanel(state: state, onLog: (_) {}),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final compact = box.maxWidth < 1100;
              return Column(
                children: [
                  TopStatusCard(
                    state: state,
                    onPause: _pause,
                    onSquad: compact
                        ? () => _scaffoldKey.currentState?.openEndDrawer()
                        : null,
                  ),
                  ObjectiveBar(objectives: state.objectives),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: BattlefieldFrame(
                            game: _game,
                            state: state,
                            onSetMode: _setMode,
                          ),
                        ),
                        if (!compact)
                          Container(
                            width: 282,
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: CrusadeTheme.ink,
                              border: Border(
                                left: BorderSide(color: CrusadeTheme.line),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: RightPanel(state: state, onLog: (_) {}),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _statusLine(state),
                  OrderBar(
                    state: state,
                    onOrder: _setMode,
                    onEndTurn: _endTurn,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _statusLine(GameState state) => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    color: CrusadeTheme.ink,
    child: Row(
      children: [
        if (state.selectedMarine != null) ...[
          Flexible(
            child: Text(
              state.selectedMarine!.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: CrusadeTheme.brass),
            ),
          ),
          const SizedBox(width: 12),
          for (var i = 0; i < state.selectedMarine!.maxActionPoints; i++)
            Container(
              width: 6,
              height: 10,
              margin: const EdgeInsets.only(right: 4),
              color: i < state.selectedMarine!.actionPoints
                  ? CrusadeTheme.brass
                  : CrusadeTheme.line,
            ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: Text(
            state.statusMessage,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: CrusadeTheme.muted),
          ),
        ),
        IconButton(
          tooltip: 'Battle log',
          onPressed: () => _showLog(state),
          icon: const Icon(Icons.history, size: 17),
        ),
      ],
    ),
  );

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent ||
        _paused ||
        ModalRoute.of(context)?.isCurrent != true ||
        (_scaffoldKey.currentState?.isEndDrawerOpen ?? false))
      return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape) {
      _pause();
      return KeyEventResult.handled;
    }
    if (_game.isCutsceneActive || !_game.isFullyLoaded)
      return KeyEventResult.ignored;
    final state = ref.read(gameStateProvider);
    if (key == LogicalKeyboardKey.space) {
      _endTurn();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyF) {
      _game.focusSelected();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      for (var step = 1; step <= state.squad.length; step++) {
        final i = (state.selectedMarineIndex + step) % state.squad.length;
        if (state.squad[i].hp > 0 && state.squad[i].actionPoints > 0) {
          _game.selectMarine(i);
          _game.focusSelected();
          break;
        }
      }
      return KeyEventResult.handled;
    }
    const digits = [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit9,
    ];
    final index = digits.indexOf(key);
    if (index >= 0) {
      _game.selectMarine(index);
      return KeyEventResult.handled;
    }
    const modes = {
      LogicalKeyboardKey.keyQ: ActionMode.move,
      LogicalKeyboardKey.keyW: ActionMode.shoot,
      LogicalKeyboardKey.keyE: ActionMode.melee,
      LogicalKeyboardKey.keyR: ActionMode.ability,
      LogicalKeyboardKey.keyO: ActionMode.overwatch,
      LogicalKeyboardKey.keyB: ActionMode.deployBeacon,
      LogicalKeyboardKey.keyX: ActionMode.plantBomb,
    };
    final mode = modes[key];
    if (mode != null) {
      _setMode(mode);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _setMode(ActionMode mode) {
    if (_paused ||
        _game.isCutsceneActive ||
        !OrderBar.canIssue(ref.read(gameStateProvider), mode))
      return;
    final notifier = ref.read(gameStateProvider.notifier);
    notifier.setActionMode(mode);
    if (mode == ActionMode.overwatch) notifier.setOverwatch();
  }

  void _endTurn() {
    if (_paused ||
        _game.isCutsceneActive ||
        !_game.isFullyLoaded ||
        !ref.read(gameStateProvider).isMarinePhase)
      return;
    ref.read(gameStateProvider.notifier).endSquadTurn();
    _game.playTurnCue();
  }

  Future<void> _pause() async {
    if (_paused) return;
    _paused = true;
    _game.pauseEngine();
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tactical pause', style: CrusadeTheme.display(30)),
        content: const Text('Your brothers await your command.'),
        actions: [
          TextButton(
            onPressed: () => showFieldManual(ctx),
            child: const Text('FIELD MANUAL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('LEAVE BATTLE'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('RESUME'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    _paused = false;
    if (leave == true) {
      Navigator.of(context).pop();
    } else {
      _game.resumeEngine();
      _keyboard.requestFocus();
    }
  }

  void _showLog(GameState state) => showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Battle record', style: CrusadeTheme.display(28)),
      content: SizedBox(
        width: 560,
        height: 300,
        child: ListView.separated(
          itemCount: state.events.length,
          separatorBuilder: (_, _) => const Divider(height: 24),
          itemBuilder: (_, i) => Text(
            state.events[i].message,
            style: TextStyle(
              fontSize: 13,
              color: state.events[i].important
                  ? CrusadeTheme.brass
                  : CrusadeTheme.muted,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('CLOSE'),
        ),
      ],
    ),
  );
}
