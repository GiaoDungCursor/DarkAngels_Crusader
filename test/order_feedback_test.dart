import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_code/models/grid_position.dart';
import 'package:game_code/models/equipment.dart';
import 'package:game_code/providers/game_state_provider.dart';

void main() {
  late ProviderContainer container;
  late GameStateNotifier notifier;
  setUp(() {
    container = ProviderContainer();
    notifier = container.read(gameStateProvider.notifier);
    notifier.startMission(0, selectedDropZone: const GridPosition(2, 2));
  });
  tearDown(() => container.dispose());

  test(
    'rejected shot reports failure without spending AP or command points',
    () {
      notifier.setActionMode(ActionMode.shoot);
      final before = container.read(gameStateProvider);
      expect(notifier.handleTileTap(const GridPosition(-1, -1)), isFalse);
      final after = container.read(gameStateProvider);
      expect(
        after.selectedMarine!.actionPoints,
        before.selectedMarine!.actionPoints,
      );
      expect(after.commandPoints, before.commandPoints);
      expect(after.enemies.map((e) => e.hp), before.enemies.map((e) => e.hp));
    },
  );

  test('overwatch cannot be purchased twice by repeated input', () {
    expect(notifier.setOverwatch(), isTrue);
    final ap = container.read(gameStateProvider).selectedMarine!.actionPoints;
    expect(notifier.setOverwatch(), isFalse);
    expect(container.read(gameStateProvider).selectedMarine!.actionPoints, ap);
  });

  test('newly dropped reserves cannot use abilities with zero AP', () {
    expect(notifier.deployReserveMarine(0), isTrue);
    notifier.selectMarine(container.read(gameStateProvider).squad.length - 1);
    notifier.setActionMode(ActionMode.ability);
    final before = container.read(gameStateProvider);
    expect(before.selectedMarine!.actionPoints, 0);
    expect(notifier.handleTileTap(before.enemies.first.position), isFalse);
    final after = container.read(gameStateProvider);
    expect(after.commandPoints, before.commandPoints);
    expect(after.enemies.map((e) => e.hp), before.enemies.map((e) => e.hp));
  });

  test('mission completion rejects further orders', () {
    notifier.completeMission();
    notifier.setActionMode(ActionMode.move);
    expect(notifier.handleTileTap(const GridPosition(3, 3)), isFalse);
    expect(notifier.setOverwatch(), isFalse);
  });
  test('armory loadouts survive deployment to the next mission', () {
    const weapon = Weapon(
      name: 'Plasma Gun',
      type: WeaponType.plasma,
      damage: 30,
      range: 3,
      fireRate: 0.5,
    );
    notifier.upgradeWeapon(0, weapon);
    final name = container.read(gameStateProvider).squad.first.name;
    notifier.startMission(1);
    final marine = container
        .read(gameStateProvider)
        .squad
        .firstWhere((m) => m.name == name);
    expect(marine.weapon, same(weapon));
    expect(marine.hp, marine.maxHp);
  });
}
