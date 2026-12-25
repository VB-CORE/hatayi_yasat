import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/core/theme/app_theme.dart';
import 'package:lifeclient/product/utility/extension/web_size_extension.dart';
import 'package:lifeclient/product/widget/builder/web_layout_scope.dart';
import 'package:lifeclient/product/widget/card/event_card.dart';
import 'package:lifeclient/product/widget/divider/sheet_gap_divider.dart';
import 'package:lifeclient/product/widget/general/qr_image/general_qr_image.dart';
import 'package:lifeclient/product/widget/sheet/general_select_sheet.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// `WebShell` hands its child the card size as `MediaQuery` size, so the web
/// cases pump the card (768 px wide on a 1440 px window), not the window.
const _phone = Size(390, 844);
const _card = Size(768, 868);
const _shortCard = Size(720, 450);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required Size size,
  required bool web,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final app = MaterialApp(
    theme: ApplicationTheme.buildAppTheme(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
  await tester.pumpWidget(
    web ? WebLayoutScope(isSidebarVisible: false, child: app) : app,
  );
}

void main() {
  group('WebSizeExtension', () {
    Future<(double, double)> measure(
      WidgetTester tester, {
      required Size size,
      required bool web,
    }) async {
      late (double, double) result;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            result = (
              context.webCappedWidth(.5),
              context.webFlooredHeight(.5),
            );
            return const SizedBox.shrink();
          },
        ),
        size: size,
        web: web,
      );
      return result;
    }

    testWidgets('keeps the plain ratio on mobile, tablets included', (
      tester,
    ) async {
      expect(await measure(tester, size: _phone, web: false), (195, 422));
      expect(
        await measure(tester, size: const Size(1024, 600), web: false),
        (512, 300),
      );
    });

    testWidgets('keeps the plain ratio for a phone browser', (tester) async {
      expect(await measure(tester, size: _phone, web: true), (195, 422));
    });

    testWidgets('bounds the card and the short window on web', (tester) async {
      expect(await measure(tester, size: _shortCard, web: true), (240, 350));
    });
  });

  group('event tile', () {
    Widget tile() => Builder(
      builder: (context) => SizedBox(
        width: MediaQuery.sizeOf(context).width / 2,
        height: EventCard.gridExtent(context),
        child: EventCard(
          campaignModel: CampaignModel(
            name: 'A campaign title long enough to wrap onto a second line',
          ),
          onTap: () {},
        ),
      ),
    );

    for (final (size, web) in [
      (_phone, false),
      (_phone, true),
      (_card, true),
      (_shortCard, true),
    ]) {
      testWidgets('does not overflow at $size web: $web', (tester) async {
        await _pump(tester, tile(), size: size, web: web);

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('keeps the phone height', (tester) async {
      await _pump(tester, tile(), size: _phone, web: false);

      expect(tester.getSize(find.byType(EventCard)).height, 844 * .24);
    });
  });

  group('SheetGapDivider', () {
    Future<Divider> pumpInSheet(
      WidgetTester tester, {
      required Size size,
      required double sheetWidth,
      required bool web,
    }) async {
      await _pump(
        tester,
        Center(
          child: SizedBox(width: sheetWidth, child: const SheetGapDivider()),
        ),
        size: size,
        web: web,
      );
      return tester.widget<Divider>(find.byType(Divider));
    }

    testWidgets('keeps the screen ratio on mobile', (tester) async {
      final divider = await pumpInSheet(
        tester,
        size: const Size(1024, 1366),
        sheetWidth: 640,
        web: false,
      );

      expect(divider.indent, 1024 * .4);
    });

    testWidgets('follows the sheet width on web', (tester) async {
      final divider = await pumpInSheet(
        tester,
        size: _card,
        sheetWidth: 640,
        web: true,
      );

      expect(divider.indent, 640 * .4);
    });

    testWidgets('falls back to the screen width when unbounded', (
      tester,
    ) async {
      await _pump(
        tester,
        const Row(children: [SheetGapDivider()]),
        size: _card,
        web: true,
      );

      expect(tester.takeException(), isNull);
      expect(tester.widget<Divider>(find.byType(Divider)).indent, 768 * .4);
    });
  });

  testWidgets('SheetGapDivider lays out inside the select sheet', (
    tester,
  ) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => GeneralSelectSheet.show(context, items: const []),
          child: const Text('open'),
        ),
      ),
      size: _phone,
      web: false,
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.widget<Divider>(find.byType(Divider)).indent, 390 * .4);
  });

  group('GeneralQrImage', () {
    for (final (size, web, side) in [
      (_phone, false, 390 * .7),
      (_card, true, 480 * .7),
    ]) {
      testWidgets('is $side wide at $size web: $web', (tester) async {
        await _pump(
          tester,
          const Center(child: GeneralQrImage(data: 'https://example.com')),
          size: size,
          web: web,
        );

        expect(tester.takeException(), isNull);
        expect(tester.widget<QrImageView>(find.byType(QrImageView)).size, side);
      });
    }
  });
}
