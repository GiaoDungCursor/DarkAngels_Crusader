import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../../game/crusade_game.dart';
import '../../providers/game_state_provider.dart';
import '../../theme/crusade_theme.dart';
import '../../widgets/crusade_chrome.dart';

class BattlefieldFrame extends StatelessWidget {
  const BattlefieldFrame({
    super.key,
    required this.game,
    required this.state,
    required this.onSetMode,
  });
  final CrusadeGame game;
  final GameState state;
  final ValueChanged<ActionMode> onSetMode;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Stack(
      children: [
        Positioned.fill(
          child: Listener(
            onPointerMove: (event) {
              if (game.isCutsceneActive) return;
              if ((event.buttons & kMiddleMouseButton) != 0 ||
                  event.kind == PointerDeviceKind.touch) {
                game.panCamera(Vector2(-event.delta.dx, -event.delta.dy));
              }
            },
            onPointerSignal: (event) {
              if (game.isCutsceneActive) return;
              if (event is PointerScrollEvent) {
                game.zoomCamera(event.scrollDelta.dy < 0 ? 0.12 : -0.12);
              }
            },
            child: GameWidget(
              game: game,
              loadingBuilder: (_) => const ColoredBox(
                color: CrusadeTheme.ink,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ChapterMark(size: 52),
                      SizedBox(height: 20),
                      Kicker('Establishing orbital link'),
                      SizedBox(height: 20),
                      SizedBox(
                        width: 180,
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                    ],
                  ),
                ),
              ),
              errorBuilder: (context, error) => const ColoredBox(
                color: CrusadeTheme.ink,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'The battlefield could not be loaded.\nReturn to the menu and deploy again.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          top: 16,
          child: IgnorePointer(
            child: CampaignPanel(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Kicker(
                'Hostiles  ${state.enemies.where((e) => e.hp > 0).length}',
                color: CrusadeTheme.danger,
              ),
            ),
          ),
        ),
        Positioned(right: 12, bottom: 12, child: CameraControls(game: game)),
      ],
    ),
  );
}

class CameraControls extends StatelessWidget {
  const CameraControls({super.key, required this.game});
  final CrusadeGame game;
  @override
  Widget build(BuildContext context) => CampaignPanel(
    padding: const EdgeInsets.all(2),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Zoom out',
          onPressed: () => game.zoomCamera(-0.12),
          icon: const Icon(Icons.remove, size: 18),
        ),
        IconButton(
          tooltip: 'Fit battlefield',
          onPressed: game.fitBattlefield,
          icon: const Icon(Icons.fit_screen, size: 19),
        ),
        IconButton(
          tooltip: 'Focus selected brother (F)',
          onPressed: game.focusSelected,
          icon: const Icon(Icons.my_location, size: 18),
        ),
        IconButton(
          tooltip: 'Zoom in',
          onPressed: () => game.zoomCamera(0.12),
          icon: const Icon(Icons.add, size: 18),
        ),
      ],
    ),
  );
}
