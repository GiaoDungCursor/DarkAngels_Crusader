import 'dart:async';
import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/effects.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/animation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/grid_position.dart';
import '../providers/game_state_provider.dart';
import '../providers/settings_provider.dart';
import 'components/bullet_component.dart';
import 'components/cover_component.dart';
import 'components/drop_pod_component.dart';
import 'components/enemy_base_component.dart';
import 'components/enemy_component.dart';
import 'components/grid_overlay_component.dart';
import 'components/marine_component.dart';
import 'components/impact_feedback.dart';

class CrusadeGame extends FlameGame {
  CrusadeGame(this.ref);

  static const double tileSize = 64;
  static final Vector2 boardOrigin = Vector2.zero();

  final WidgetRef ref;

  GameState get gameState => ref.read(gameStateProvider);

  late SpriteComponent _background;
  late GridOverlayComponent _gridOverlay;
  int _lastRevision = -1;
  String _lastCoverKey = '';
  bool _audioReady = false;
  bool _bgmStarted = false;
  bool _bgmStarting = false;
  bool _disposed = false;
  double _lastVolume = -1;

  bool get acceptsInput =>
      !_disposed && _isFullyLoaded && !paused && !_cutsceneActive;

  final Map<int, MarineComponent> _marineComponents = {};
  final Map<String, EnemyComponent> _enemyComponents = {};
  final Map<GridPosition, EnemyBaseComponent> _baseComponents = {};
  final List<CoverComponent> _coverComponents = [];

  bool _cutsceneActive = false;
  bool _hasTriggeredDeployment = false;
  bool _hasSpawnedDropPod = false;
  bool _pendingResetWorld = false;
  bool get isCutsceneActive => _cutsceneActive;

  bool _isFullyLoaded = false;
  bool get isFullyLoaded => _isFullyLoaded;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    unawaited(_loadAudio());

    final state = ref.read(gameStateProvider);
    final mapSprite = await loadSprite(state.map.background);
    _background = SpriteComponent(
      sprite: mapSprite,
      size: Vector2(state.map.width * tileSize, state.map.height * tileSize),
      priority: 0,
    );
    world.add(_background);

    _gridOverlay = GridOverlayComponent()..priority = 1;
    world.add(_gridOverlay);

    if (_disposed) return;
    _isFullyLoaded = true;
    if (_pendingResetWorld) {
      _pendingResetWorld = false;
      await resetWorld();
    } else {
      _syncFromState(force: true);
    }
  }

  Future<void> changeBackground(String imageName) async {
    final mapSprite = await loadSprite(imageName);
    _background.sprite = mapSprite;
  }

  Vector2 gridToWorld(GridPosition tile) {
    return Vector2(
      boardOrigin.x + tile.x * tileSize + tileSize / 2,
      boardOrigin.y + tile.y * tileSize + tileSize / 2,
    );
  }

  Vector2 gridToTileTopLeft(GridPosition tile) {
    return Vector2(
      boardOrigin.x + tile.x * tileSize,
      boardOrigin.y + tile.y * tileSize,
    );
  }

  GridPosition? worldToGrid(Vector2 worldPosition) {
    final local = worldPosition - boardOrigin;
    if (local.x < 0 || local.y < 0) return null;
    final x = local.x ~/ tileSize;
    final y = local.y ~/ tileSize;
    final tile = GridPosition(x, y);
    return ref.read(gameStateProvider).isInside(tile) ? tile : null;
  }

  void panCamera(Vector2 delta) {
    if (!acceptsInput) return;
    camera.viewfinder.position += delta / camera.viewfinder.zoom;
    _clampCamera();
  }

  void zoomCamera(double delta) {
    if (!acceptsInput) return;
    camera.viewfinder.zoom = (camera.viewfinder.zoom + delta).clamp(0.35, 2.2);
    _clampCamera();
  }

  void focusSelected() {
    if (!acceptsInput) return;
    final marine = gameState.selectedMarine;
    if (marine == null) return;
    camera.viewfinder.position = gridToWorld(marine.gridPosition);
    _clampCamera();
  }

  void fitBattlefield() {
    if (!acceptsInput || size.x <= 0 || size.y <= 0) return;
    final state = gameState;
    camera.viewfinder.zoom =
        math.min(
          size.x / (state.map.width * tileSize),
          size.y / (state.map.height * tileSize),
        ) *
        0.94;
    camera.viewfinder.position = _mapCenter(state);
  }

  void _clampCamera() {
    final state = gameState;
    final halfWidth = size.x / camera.viewfinder.zoom / 2;
    final halfHeight = size.y / camera.viewfinder.zoom / 2;
    final width = state.map.width * tileSize;
    final height = state.map.height * tileSize;
    final p = camera.viewfinder.position;
    camera.viewfinder.position = Vector2(
      width <= halfWidth * 2
          ? width / 2
          : p.x.clamp(halfWidth, width - halfWidth),
      height <= halfHeight * 2
          ? height / 2
          : p.y.clamp(halfHeight, height - halfHeight),
    );
  }

  void selectMarine(int index) {
    if (!acceptsInput) return;
    final before = gameState;
    ref.read(gameStateProvider.notifier).selectMarine(index);
    if (gameState.selectedMarineIndex == index && before.isMarinePhase) {
      _playSfx('select.wav');
    }
    _syncFromState(force: true);
  }

  void handleTileTap(GridPosition tile) {
    if (!acceptsInput) return;
    final before = gameState;
    final mode = before.actionMode;
    final attacker = before.selectedMarine;
    final accepted = ref.read(gameStateProvider.notifier).handleTileTap(tile);
    if (!accepted) {
      _syncFromState(force: true);
      return;
    }
    final after = gameState;
    if (mode == ActionMode.move) {
      _playSfx('move.wav');
    } else if (mode == ActionMode.deployReserve ||
        mode == ActionMode.deployBeacon ||
        mode == ActionMode.plantBomb) {
      _playSfx('turn.wav');
    } else if (attacker != null &&
        (mode == ActionMode.shoot ||
            mode == ActionMode.melee ||
            mode == ActionMode.ability)) {
      _playSfx('attack.wav');
      _marineComponents[before.selectedMarineIndex]?.pulseAttack();
      var launched = false;
      for (final enemy in before.enemies) {
        final survivors = after.enemies.where((e) => e.id == enemy.id);
        final hpAfter = survivors.isEmpty ? 0 : survivors.first.hp;
        final damage = enemy.hp - hpAfter;
        if (damage <= 0) continue;
        _enemyComponents[enemy.id]?.pulseHit();
        world.add(
          ImpactFeedback(
            position: gridToWorld(enemy.position),
            damage: damage,
            delay: mode == ActionMode.melee ? 0 : 0.18,
          ),
        );
        if (!launched && mode != ActionMode.melee) {
          _spawnProjectile(attacker.gridPosition, enemy.position);
          launched = true;
        }
      }
    }
    _syncFromState(force: true);
  }

  void attackEnemy(String enemyId) {
    if (!acceptsInput) return;
    final targets = gameState.enemies.where((enemy) => enemy.id == enemyId);
    if (targets.isEmpty) return;
    handleTileTap(targets.first.position);
  }

  void addRequisitionPoints(int amount) {
    ref.read(gameStateProvider.notifier).addRP(amount);
  }

  void playTurnCue() {
    _playSfx('turn.wav');
  }

  void _spawnProjectile(GridPosition from, GridPosition to) {
    final start = gridToWorld(from);
    final target = gridToWorld(to);
    world.add(
      BulletComponent(position: start, target: target, damage: 0)..priority = 6,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_isFullyLoaded || _disposed) return;

    Future.microtask(() {
      if (_disposed || paused) return;
      final state = ref.read(gameStateProvider);
      if (state.activationPhase == ActivationPhase.marines &&
          !_hasTriggeredDeployment) {
        _hasTriggeredDeployment = true;
        _cutsceneActive = true;

        final dropZone = state.selectedDropZones.isNotEmpty
            ? state.selectedDropZones.first
            : (state.squad.isNotEmpty ? state.squad.first.gridPosition : null);
        final dropFocus = dropZone == null
            ? _mapCenter(state)
            : gridToWorld(dropZone);

        camera.viewfinder.add(
          MoveEffect.to(
            dropFocus,
            EffectController(duration: 1.15, curve: Curves.easeOutCubic),
            onComplete: () {
              _cutsceneActive = false;
              _clampCamera();
            },
          ),
        );
        camera.viewfinder.add(
          ScaleEffect.to(
            Vector2.all(1.15),
            EffectController(duration: 1.7, curve: Curves.easeOutCubic),
          ),
        );
      }

      final volume = ref.read(settingsProvider).volume;
      if (volume != _lastVolume && _audioReady) {
        _lastVolume = volume;
        unawaited(
          FlameAudio.bgm.audioPlayer
              .setVolume(volume * 0.12)
              .catchError((Object _) {}),
        );
      }
      ref.read(gameStateProvider.notifier).tickSimulation(dt);
      _syncFromState();
    });
  }

  void _syncFromState({bool force = false}) {
    if (!_isFullyLoaded || _disposed) return;
    final state = ref.read(gameStateProvider);
    if (!force && state.revision == _lastRevision) return;
    _lastRevision = state.revision;
    _gridOverlay.state = state;
    _gridOverlay.size = Vector2(
      state.map.width * tileSize,
      state.map.height * tileSize,
    );
    _background.size = Vector2(
      state.map.width * tileSize,
      state.map.height * tileSize,
    );

    _syncCover(state);
    _syncBases(state);
    _syncMarines(state);
    _syncEnemies(state);
  }

  void _syncBases(GameState state) {
    // Remove destroyed bases
    final staleBases = _baseComponents.keys
        .where((pos) => !state.activeEnemyBases.contains(pos))
        .toList();
    for (final pos in staleBases) {
      _baseComponents.remove(pos)?.destroyBase();
    }

    // Add new or update existing bases
    for (final pos in state.activeEnemyBases) {
      final component = _baseComponents[pos];
      if (component == null) {
        final newComponent = EnemyBaseComponent(gridPosition: pos)
          ..priority = 2;
        _baseComponents[pos] = newComponent;
        world.add(newComponent);
      }

      // If a bomb is planted, show the indicator
      if (state.plantedBombs.containsKey(pos)) {
        _baseComponents[pos]?.showPlantedBomb();
      }
    }
  }

  void _syncCover(GameState state) {
    final coverKey = state.coverTiles.map((tile) => '$tile').join(',');
    if (_lastCoverKey == coverKey) return;
    _lastCoverKey = coverKey;
    for (final component in _coverComponents) {
      component.removeFromParent();
    }
    _coverComponents.clear();
    for (final tile in state.coverTiles) {
      final component = CoverComponent(gridPosition: tile)..priority = 2;
      _coverComponents.add(component);
      world.add(component);
    }
  }

  void _syncMarines(GameState state) {
    // Determine if this is the initial deployment drop (all marines are new)
    final isInitialDrop = _marineComponents.isEmpty && state.squad.isNotEmpty;
    final initialDropZone = state.selectedDropZones.isNotEmpty
        ? state.selectedDropZones.first
        : (state.squad.isNotEmpty ? state.squad.first.gridPosition : null);
    final initialDropWorld = initialDropZone == null
        ? null
        : gridToWorld(initialDropZone);

    // Add any new marine components (hidden initially during drop pod animation)
    for (var i = 0; i < state.squad.length; i++) {
      final marine = state.squad[i];
      final component = _marineComponents[i];
      if (component == null) {
        final newComponent = MarineComponent(
          index: i,
          marine: marine,
          position: isInitialDrop && initialDropWorld != null
              ? initialDropWorld.clone()
              : gridToWorld(marine.gridPosition),
        )..priority = 4;
        _marineComponents[i] = newComponent;
        world.add(newComponent);
        if (!isInitialDrop) {
          newComponent.sync(marine, selected: i == state.selectedMarineIndex);
        }
        // Hide all marines initially – they reveal on pod landing
        if (isInitialDrop) newComponent.opacity = 1;
      } else {
        component.sync(marine, selected: i == state.selectedMarineIndex);
      }
    }

    // Spawn exactly ONE drop pod at the selectedDropZone (or squad leader position)
    // only on the very first sync where marines appear.
    if (isInitialDrop && !_hasSpawnedDropPod) {
      _hasSpawnedDropPod = true;
      final dropZone = initialDropZone;

      if (dropZone != null) {
        final pod = DropPodComponent(
          gridPosition: dropZone,
          targetPosition: gridToWorld(dropZone),
          onLanded: () {
            // Reveal marines at the pod, then animate them out to their
            // planned insertion tiles.
            for (var i = 0; i < state.squad.length; i++) {
              final component = _marineComponents[i];
              if (component == null) continue;
              component.opacity = 1.0;
              component.sync(
                state.squad[i],
                selected: i == state.selectedMarineIndex,
              );
            }
          },
        )..priority = 5;
        world.add(pod);
      } else {
        // No drop zone – reveal marines immediately
        for (final c in _marineComponents.values) {
          c.opacity = 1.0;
        }
      }
    }
  }

  void _syncEnemies(GameState state) {
    final activeIds = state.enemies.map((enemy) => enemy.id).toSet();
    final staleIds = _enemyComponents.keys
        .where((enemyId) => !activeIds.contains(enemyId))
        .toList();
    for (final enemyId in staleIds) {
      _enemyComponents.remove(enemyId)?.removeFromParent();
    }

    for (final enemy in state.enemies) {
      final component = _enemyComponents[enemy.id];
      if (component == null) {
        final newComponent = EnemyComponent(
          enemyId: enemy.id,
          enemy: enemy,
          position: gridToWorld(enemy.position),
        )..priority = 3;
        _enemyComponents[enemy.id] = newComponent;
        world.add(newComponent);
      } else {
        component.sync(enemy);
      }
    }
  }

  Future<void> _loadAudio() async {
    try {
      await FlameAudio.audioCache.loadAll([
        'select.wav',
        'move.wav',
        'attack.wav',
        'turn.wav',
        'ambient.wav',
      ]);
      if (_disposed) return;
      _audioReady = true;
      await FlameAudio.bgm.initialize();
      if (_disposed) return;
      await _startBgm();
    } catch (_) {
      _audioReady = false;
    }
  }

  Future<void> _startBgm() async {
    if (_disposed || _bgmStarted || _bgmStarting) return;
    _bgmStarting = true;
    try {
      await FlameAudio.bgm.play(
        'ambient.wav',
        volume: ref.read(settingsProvider).volume * 0.12,
      );
      if (_disposed) {
        await FlameAudio.bgm.stop();
      } else {
        _bgmStarted = true;
      }
    } catch (_) {
      // Web browsers may require the first player gesture before audio starts.
      _bgmStarted = false;
    } finally {
      _bgmStarting = false;
    }
  }

  Future<void> _playSfx(String fileName) async {
    if (!_audioReady || _disposed) return;
    final volume = ref.read(settingsProvider).volume;
    if (volume <= 0) return;
    unawaited(_startBgm());
    try {
      await FlameAudio.play(fileName, volume: volume * 0.55);
    } catch (_) {
      // Audio must never interrupt tactical input.
    }
  }

  void shutdown() {
    if (_disposed) return;
    _disposed = true;
    pauseEngine();
    if (_audioReady) {
      unawaited(FlameAudio.bgm.stop().catchError((Object _) {}));
    }
  }

  @override
  void onRemove() {
    shutdown();
    super.onRemove();
  }

  /// Called from CommandScreen after startMission() updates the state.
  /// Clears all existing entity components and re-syncs from scratch.
  Future<void> resetWorld() async {
    if (_disposed) return;
    if (!_isFullyLoaded) {
      _pendingResetWorld = true;
      return;
    }

    // Clear all existing unit components
    for (final c in _marineComponents.values) {
      c.removeFromParent();
    }
    _marineComponents.clear();
    for (final c in _enemyComponents.values) {
      c.removeFromParent();
    }
    _enemyComponents.clear();
    for (final c in _baseComponents.values) {
      c.removeFromParent();
    }
    _baseComponents.clear();
    for (final c in _coverComponents) {
      c.removeFromParent();
    }
    _coverComponents.clear();
    _lastCoverKey = '';
    _lastRevision = -1;
    _hasTriggeredDeployment = false;
    _hasSpawnedDropPod = false;

    final state = ref.read(gameStateProvider);

    // Update background to match new map
    final newBackground = await loadSprite(state.map.background);
    if (_disposed) return;
    _background.sprite = newBackground;
    _background.size = Vector2(
      state.map.width * tileSize,
      state.map.height * tileSize,
    );

    final dropZone = state.selectedDropZones.isNotEmpty
        ? state.selectedDropZones.first
        : (state.squad.isNotEmpty ? state.squad.first.gridPosition : null);
    final centerPos = dropZone == null
        ? _mapCenter(state)
        : gridToWorld(dropZone);

    // Start wide above the insertion point so the player sees the orbital
    // impact before the camera settles into command zoom.
    camera.viewfinder.position = Vector2(centerPos.x, centerPos.y - 420);
    camera.viewfinder.zoom = 0.55;

    // Now sync all components from the fresh state
    _syncFromState(force: true);
  }

  Vector2 _mapCenter(GameState state) {
    return Vector2(
      state.map.width * tileSize / 2,
      state.map.height * tileSize / 2,
    );
  }
}
