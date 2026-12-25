@TestOn('vm')
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_image_compress_platform_interface/flutter_image_compress_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/product/model/picked_item.dart';
import 'package:lifeclient/product/package/photo_picker/photo_pick_support.dart';
import 'package:lifeclient/product/package/photo_picker/photo_picker_manager.dart';
import 'package:lifeclient/product/widget/dialog/approve_dialog.dart';

final class _FakePicker extends ImagePickerPlatform {
  XFile? file;
  PlatformException? error;
  ImageSource? source;
  VoidCallback? onPicked;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    this.source = source;
    onPicked?.call();
    if (error case final error?) throw error;
    return file;
  }
}

final class _FakeSupport implements PhotoPickSupport {
  LostDataResponse? lostData;
  CroppedFile? cropped;
  int lostDataCalls = 0;
  String? croppedSource;
  List<CropAspectRatioPreset>? presets;

  @override
  Future<LostDataResponse?> retrieveLostData(ImagePicker picker) async {
    lostDataCalls++;
    return lostData;
  }

  @override
  Future<CroppedFile?> crop(
    BuildContext context, {
    required String sourcePath,
    required List<CropAspectRatioPreset> aspectRatioPresets,
  }) async {
    croppedSource = sourcePath;
    presets = aspectRatioPresets;
    return cropped;
  }
}

/// Answers from memory: file reads never complete in the fake async zone of
/// `testWidgets`.
final class _FakeCroppedFile extends CroppedFile {
  _FakeCroppedFile(this.bytes) : super('cropped.jpg');

  final Uint8List bytes;

  @override
  Future<Uint8List> readAsBytes() async => bytes;
}

final class _FakeCompress extends FlutterImageCompressPlatform {
  Uint8List? input;
  int? quality;
  final Uint8List output = Uint8List.fromList([9, 9]);

  @override
  Future<Uint8List> compressWithList(
    Uint8List image, {
    int minWidth = 1920,
    int minHeight = 1080,
    int quality = 95,
    int rotate = 0,
    int inSampleSize = 1,
    bool autoCorrectionAngle = true,
    CompressFormat format = CompressFormat.jpeg,
    bool keepExif = false,
  }) async {
    input = image;
    this.quality = quality;
    return output;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakePicker picker;
  late _FakeSupport support;
  late _FakeCompress compress;
  final source = Uint8List.fromList([1, 2, 3]);

  setUp(() {
    ImagePickerPlatform.instance = picker = _FakePicker();
    FlutterImageCompressPlatform.instance = compress = _FakeCompress();
    support = _FakeSupport()..cropped = _FakeCroppedFile(source);
  });

  Future<Future<PickedPhoto?>> pick(
    WidgetTester tester, {
    PhotoPickType type = PhotoPickType.gallery,
  }) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final result = PhotoPickerManager(
      context: tester.element(find.byType(Scaffold)),
      support: support,
    ).pickPhoto(type: type);
    await tester.pump();
    return result;
  }

  testWidgets('returns the compressed bytes of the cropped photo', (
    tester,
  ) async {
    picker.file = XFile('picked.jpg');

    final photo = await (await pick(tester));

    expect(picker.source, ImageSource.gallery);
    expect(support.croppedSource, 'picked.jpg');
    expect(support.presets, const [CropAspectRatioPreset.ratio4x3]);
    expect(compress.input, same(source));
    expect(compress.quality, FileQualities.medium.value);
    expect(photo?.bytes, same(compress.output));
  });

  testWidgets('cancelled gallery pick never asks for lost data', (
    tester,
  ) async {
    expect(await (await pick(tester)), isNull);
    expect(support.lostDataCalls, 0);
    expect(support.croppedSource, isNull);
  });

  testWidgets('cancelled camera pick without lost data returns null', (
    tester,
  ) async {
    expect(await (await pick(tester, type: PhotoPickType.camera)), isNull);
    expect(support.lostDataCalls, 1);
    expect(support.croppedSource, isNull);
  });

  testWidgets('camera photo lost with the activity is recovered', (
    tester,
  ) async {
    support.lostData = LostDataResponse(file: XFile('lost.jpg'));

    final photo = await (await pick(tester, type: PhotoPickType.camera));

    expect(support.croppedSource, 'lost.jpg');
    expect(photo?.bytes, same(compress.output));
  });

  testWidgets('cancelled crop skips compression', (tester) async {
    picker.file = XFile('picked.jpg');
    support.cropped = null;

    expect(await (await pick(tester)), isNull);
    expect(compress.input, isNull);
  });

  testWidgets('screen closed while picking does not open the cropper', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    final manager = PhotoPickerManager(
      context: tester.element(find.byType(Scaffold)),
      support: support,
    );
    await tester.pumpWidget(const SizedBox());
    picker.file = XFile('picked.jpg');

    expect(await manager.pickPhoto(type: PhotoPickType.gallery), isNull);
    expect(support.croppedSource, isNull);
  });

  group('permission denied', () {
    const channel = MethodChannel('com.spencerccf.app_settings/methods');
    late List<String> settingsCalls;

    setUp(() {
      settingsCalls = [];
      picker.error = PlatformException(code: 'photo_access_denied');
    });

    void recordSettings(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        settingsCalls.add(call.method);
        return null;
      });
    }

    for (final (button, calls) in [
      (ElevatedButton, 1),
      (TextButton, 0),
    ]) {
      testWidgets('$button opens the settings $calls time(s)', (tester) async {
        recordSettings(tester);
        final result = await pick(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(ApproveDialog), findsOneWidget);

        await tester.tap(find.byType(button));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(await result, isNull);
        expect(settingsCalls, hasLength(calls));
        expect(support.croppedSource, isNull);
      });
    }

    testWidgets('an unknown error code shows no dialog', (tester) async {
      picker.error = PlatformException(code: 'other');

      expect(await (await pick(tester)), isNull);
      expect(find.byType(ApproveDialog), findsNothing);
    });
  });
}
