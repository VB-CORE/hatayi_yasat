@TestOn('vm')
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:life_shared/life_shared.dart';
import 'package:lifeclient/core/dependency/project_dependency.dart';
import 'package:lifeclient/core/dependency/project_dependency_items.dart';
import 'package:lifeclient/core/service/analytics/analytics_service.dart';
import 'package:lifeclient/core/service/auth/auth_service.dart';
import 'package:lifeclient/core/service/user/user_service.dart';
import 'package:lifeclient/features/sub_feature/forms/merchant_application/provider/merchant_application_view_model.dart';
import 'package:lifeclient/product/model/picked_item.dart';
import 'package:lifeclient/product/package/file_picker/file_picker_manager.dart';
import 'package:lifeclient/product/utility/state/items/app_provider_state.dart';

import 'fake_document_handler.dart';

final class _FakeAnalytics implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

final class _FakeUserService implements UserService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeAuthService implements AuthService {
  @override
  Stream<UserModel?> get userStream => const Stream.empty();

  @override
  UserModel? get cachedUser => const UserModel(uid: 'owner');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _CountingStorage implements CustomStorageService {
  int photoUploads = 0;

  @override
  Future<StorageResult<String>> uploadImage({
    required RootStorageName root,
    required String key,
    required Uint8List fileBytes,
    StorageTypes type = StorageTypes.image,
  }) async {
    photoUploads++;
    return const FirebaseSuccess('https://photo');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final storage = _CountingStorage();
  late final ProviderContainer container;

  void replace<T extends Object>(T fake) => GetIt.I
    ..unregister<T>()
    ..registerSingleton<T>(fake);

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    ProjectDependency.setup();
    replace<AnalyticsService>(_FakeAnalytics());
    replace<UserService>(_FakeUserService());
    replace<AuthService>(_FakeAuthService());
    replace<CustomStorageService>(storage);
    // One container for the file: the app registers its AppProvider notifier as
    // a singleton and Riverpod refuses to attach it to a second container.
    container = ProviderContainer(
      overrides: [
        ProjectDependencyItems.appProviderState.overrideWithBuild(
          (ref, notifier) => const AppProviderState(deviceID: 'device'),
        ),
      ],
    );
  });

  tearDownAll(() => container.dispose());

  setUp(() => storage.photoUploads = 0);

  Future<UserApplicationModel?> submit(FakeDocumentHandler handler) async {
    FilePickerManager.overridePlatform(handler);
    addTearDown(FilePickerManager.resetPlatform);
    final subscription = container.listen(
      merchantApplicationViewModelProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    final viewModel =
        container.read(merchantApplicationViewModelProvider.notifier)
          ..selectCategory(const CategoryModel(name: 'c', value: 1))
          ..selectTown(const RegionalTownSubItem(code: 1, name: 't'))
          ..setLocation(const LatLng(36, 36))
          ..addOrReplacePhoto(0, PickedPhoto(Uint8List(1)))
          ..setDocument(
            const PickedDocument(path: 'a.pdf', name: 'a.pdf', size: 1),
          );

    final result = await viewModel.submit();
    expect(subscription.read().isError, isTrue);
    expect(subscription.read().isSubmitting, isFalse);
    return result;
  }

  test('uploads no photo where the document cannot be uploaded', () async {
    final handler = FakeDocumentHandler(isUploadSupported: false);

    expect(await submit(handler), isNull);
    expect(storage.photoUploads, 0);
    expect(handler.uploadCalls, 0);
  });

  test('uploads the photo first where documents are supported', () async {
    final handler = FakeDocumentHandler(isUploadSupported: true);

    expect(await submit(handler), isNull);
    expect(storage.photoUploads, 1);
    expect(handler.uploadCalls, 1);
  });
}
