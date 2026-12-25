import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:lifeclient/core/dependency/project_dependency.dart';
import 'package:lifeclient/core/service/analytics/analytics_service.dart';
import 'package:lifeclient/core/service/auth/auth_service.dart';
import 'package:lifeclient/core/service/user/user_service.dart';
import 'package:lifeclient/core/theme/app_theme.dart';
import 'package:lifeclient/features/auth/view/login_view.dart';
import 'package:lifeclient/product/feature/cache/shared_operation/shared_cache.dart';
import 'package:lifeclient/product/model/auth/auth_provider.dart';
import 'package:lifeclient/product/utility/decorations/empty_box.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _FakeAuthService extends Fake implements AuthService {
  bool isAppleSupported = false;

  @override
  Stream<Never> get userStream => const Stream.empty();

  @override
  Null get cachedUser => null;

  @override
  bool supports(AuthProvider provider) =>
      provider == AuthProvider.google || isAppleSupported;
}

/// The real ones reach for Firebase while being constructed.
final class _FakeAnalyticsService extends Fake implements AnalyticsService {}

final class _FakeUserService extends Fake implements UserService {}

final class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader(this.translations);

  final Map<String, dynamic> translations;

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      translations;
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

void main() {
  late _FakeAuthService auth;
  late Map<String, dynamic> translations;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await SharedCache.instance.init();
    await EasyLocalization.ensureInitialized();
    ProjectDependency.setup();
    auth = _FakeAuthService();
    GetIt.I
      ..unregister<AnalyticsService>()
      ..registerSingleton<AnalyticsService>(_FakeAnalyticsService())
      ..unregister<UserService>()
      ..registerSingleton<UserService>(_FakeUserService())
      ..unregister<AuthService>()
      ..registerSingleton<AuthService>(auth);
    translations =
        jsonDecode(File('assets/translations/tr.json').readAsStringSync())
            as Map<String, dynamic>;
    await _loadFont('PlusJakartaSans', [
      'PlusJakartaSans-Regular.ttf',
      'PlusJakartaSans-Medium.ttf',
      'PlusJakartaSans-SemiBold.ttf',
      'PlusJakartaSans-Bold.ttf',
      'PlusJakartaSans-ExtraBold.ttf',
    ]);
    await _loadFont('DMSerifDisplay', [
      'DMSerifDisplay-Regular.ttf',
      'DMSerifDisplay-Italic.ttf',
    ]);
  });

  for (final (size, isApple) in const [
    (Size(320, 568), false),
    (Size(320, 568), true),
    (Size(390, 844), false),
    (Size(390, 844), true),
  ]) {
    testWidgets('fits ${size.width}x${size.height}, apple: $isApple', (
      tester,
    ) async {
      auth.isAppleSupported = isApple;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('tr', 'TR')],
          path: 'assets/translations',
          startLocale: const Locale('tr', 'TR'),
          useOnlyLangCode: true,
          assetLoader: _FileAssetLoader(translations),
          child: ProviderScope(
            child: Builder(
              builder: (context) => MaterialApp(
                theme: ApplicationTheme.build().themeData,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
                home: const LoginView(),
              ),
            ),
          ),
        ),
      );
      // The header shimmer never settles.
      await tester.pump();
      await tester.pump();

      expect(find.text('TOPLULUK'), findsOneWidget);
      expect(tester.takeException(), isNull);

      Finder inView(Type type) => find.descendant(
        of: find.byType(LoginView),
        matching: find.byType(type),
      );
      final maxScroll = tester
          .state<ScrollableState>(inView(Scrollable))
          .position
          .maxScrollExtent;
      if (size.height < 600) {
        expect(maxScroll, greaterThan(0));
      } else {
        expect(maxScroll, 0);
        // Bottom anchored: only the column's trailing box is below the text.
        final legal = find.text(
          (translations['auth'] as Map<String, dynamic>)['legal'] as String,
        );
        expect(
          size.height - tester.getRect(legal).bottom,
          closeTo(tester.getSize(inView(EmptyBox).last).height, 0.5),
        );
      }
    });
  }
}
