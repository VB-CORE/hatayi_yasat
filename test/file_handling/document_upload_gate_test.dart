import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeclient/product/package/file_picker/file_picker_manager.dart';
import 'package:lifeclient/product/widget/general/document_upload_gate.dart';
import 'package:lifeclient/product/widget/general/empty_state_view.dart';

import 'fake_document_handler.dart';

final class _Form extends StatefulWidget {
  const _Form({required this.onInit});

  final VoidCallback onInit;

  @override
  State<_Form> createState() => _FormState();
}

final class _FormState extends State<_Form> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const Placeholder();
}

void main() {
  for (final isSupported in [true, false]) {
    testWidgets('upload supported: $isSupported', (tester) async {
      FilePickerManager.overridePlatform(
        FakeDocumentHandler(isUploadSupported: isSupported),
      );
      addTearDown(FilePickerManager.resetPlatform);
      var isFormStarted = false;

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => DocumentUploadGate(
                  titleKey: 'title',
                  child: _Form(onInit: () => isFormStarted = true),
                ),
              ),
            ],
          ),
        ),
      );

      expect(isFormStarted, isSupported);
      expect(find.byType(_Form), isSupported ? findsOne : findsNothing);
      expect(
        find.byType(EmptyStateView),
        isSupported ? findsNothing : findsOne,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
