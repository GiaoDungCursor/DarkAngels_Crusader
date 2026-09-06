import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_code/models/mission.dart';
import 'package:game_code/models/tactical_map.dart';
import 'package:game_code/screens/main_menu_screen.dart';
import 'package:game_code/screens/hub_screen.dart';
import 'package:game_code/screens/mission_select_screen.dart';
import 'package:game_code/screens/mission_briefing_screen.dart';
import 'package:game_code/theme/crusade_theme.dart';

const _assets = [
  'assets/portraits/cpt_varro.png',
  'assets/portraits/iolan.png',
  'assets/portraits/marek.png',
  'assets/portraits/soren.png',
  'assets/portraits/rusk.png',
  'assets/portraits/galen.png',
  'assets/portraits/titus.png',
  'assets/portraits/nero.png',
  'assets/portraits/cassian.png',
  'assets/portraits/sevran.png',
  'assets/images/backgrounds/hub_spaceship.png',
  'assets/images/backgrounds/armory_background.png',
  'assets/images/maps/map_drop_zone_epsilon_generated.png',
  'assets/images/maps/map_hive_gate_primus_generated.png',
  'assets/images/maps/map_ash_basilica_generated.png',
];

Future<GlobalKey> mountScreen(
  WidgetTester tester,
  Widget screen,
  Size size,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final boundary = GlobalKey();
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: CrusadeTheme.data,
        home: screen,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: RepaintBoundary(key: boundary, child: child!),
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    for (final asset in _assets) {
      await precacheImage(AssetImage(asset), boundary.currentContext!);
    }
  });
  await tester.pumpAndSettle();
  return boundary;
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  expect(
    tester.takeException(),
    isNull,
    reason: 'No overflow or framework error in $name',
  );
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory('build/review')..createSync(recursive: true);
    File(
      '${directory.path}/$name.png',
    ).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['CrusadeSerif', 'CrusadeSans']) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$family.ttf'))).load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  final map = campaignMaps.last;
  final mission = Mission(
    map.name,
    map.subtitle,
    map.icon,
    map.control,
    map.threat,
    map.rewardRP,
  );
  final screens = <String, Widget>{
    'menu': const MainMenuScreen(),
    'strategium': const HubScreen(),
    'missions': const MissionSelectScreen(),
    'briefing': MissionBriefingScreen(
      mission: mission,
      missionIndex: campaignMaps.length - 1,
    ),
  };

  for (final size in [
    const Size(1440, 900),
    const Size(390, 844),
    const Size(844, 390),
  ]) {
    for (final entry in screens.entries) {
      testWidgets(
        '${entry.key} fits ${size.width.toInt()} × ${size.height.toInt()}',
        (tester) async {
          final key = await mountScreen(tester, entry.value, size);
          await capture(
            tester,
            key,
            '${entry.key}-${size.width.toInt()}x${size.height.toInt()}',
          );
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }

  testWidgets('campaign navigation returns to a live main menu', (
    tester,
  ) async {
    await mountScreen(tester, const MainMenuScreen(), const Size(1440, 900));
    await tester.tap(find.byKey(const ValueKey('begin-crusade')));
    await tester.pumpAndSettle();
    expect(find.byType(HubScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('begin-crusade')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected mission supplies its own briefing objectives', (
    tester,
  ) async {
    await mountScreen(
      tester,
      const MissionSelectScreen(),
      const Size(1440, 900),
    );
    await tester.tap(find.byKey(const ValueKey('mission-2')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('review-briefing')));
    await tester.tap(find.byKey(const ValueKey('review-briefing')));
    await tester.pumpAndSettle();
    expect(find.byType(MissionBriefingScreen), findsOneWidget);
    for (final objective in campaignMaps[2].objectives) {
      expect(find.text(objective.label), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });
}
