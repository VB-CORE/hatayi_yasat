# CLAUDE.md — hatayi_yasat Konvansiyonları

> Bu dosya, projede iş yapan herkes (ve Claude) için **tek doğru kaynaktır**.
> `.claude/skills/*` ve `.claude/agents/*` bu kurallara referans verir; kuralları
> tekrar etmez. Bir konvansiyon değişecekse önce burada değişir.

Proje: Hatay **hatayi_yasat** — Flutter + Firebase mobil uygulaması.
Stack: Flutter, `flutter_riverpod` (v3, `@riverpod` codegen), `get_it`, `go_router` +
`go_router_builder`, Firebase (Firestore/Functions/Messaging), `hive_ce`,
`easy_localization`, `very_good_analysis`.

---

## 1. Mimari

**Feature-first + paylaşılan `product/` katmanı.**

```
lib/
├── core/            # DI (project_dependency*.dart), düşük seviye altyapı
├── features/        # ana feature'lar (her biri kendi viewmodel+view)
│   └── sub_feature/ # ikincil/modüler feature'lar
├── sub_feature/     # uygulama kabuğu (main_tab, onboard, ...)
├── product/         # paylaşılan: navigation, init, widget, utility, model
└── main.dart
```

Bir feature'ın iç yapısı:

```
lib/features/<feature>/
├── provider/                 # (veya view_model/) state mantığı
│   ├── <feature>_view_model.dart
│   ├── <feature>_view_model.g.dart    # üretilen (commit EDİLMEZ)
│   └── <feature>_state.dart
├── view/
│   ├── <feature>_view.dart
│   ├── mixin/                # initState/dispose/iş mantığı mixin'leri
│   └── widget/               # parçalanmış alt widget'lar
```

İsimlendirme: `*_view_model.dart`, `*_state.dart`, `*_view.dart`, mixin `*_mixin.dart`,
model `*_model.dart`. Sınıf isimleri `XViewModel`, `XState`, `XView`, `XModel`.

---

## 2. State Management — Riverpod `@riverpod` Notifier

**Freezed YOK.** State = `Equatable` + manuel `copyWith()`. Async için `AsyncValue`
yerine **açık `isLoading` / `isFetching` / `isError` flag'leri**.

### ViewModel

```dart
part 'home_view_model.g.dart';

@riverpod
final class HomeViewModel extends _$HomeViewModel with ProjectDependencyMixin {
  @override
  HomeState build() {
    final categories = ref.read(productProviderState).categoryItems;
    return HomeState(categories: categories);
  }

  void changeHomeViewCardType() {
    state = state.copyWith(isGridView: !state.isGridView);
  }

  Future<void> fetchStoreModel(String id) async {
    state = state.copyWith(isFetching: true);
    final result = await firestoreService.getSingleData<StoreModel>(/* ... */);
    state = switch (result) {
      FirebaseSuccess(:final data) =>
        state.copyWith(storeModel: data, isFetching: false, isError: data == null),
      FirebaseFailure() => state.copyWith(isFetching: false, isError: true),
    };
  }
}
```

- `@riverpod final class XViewModel extends _$XViewModel with ProjectDependencyMixin`.
- `build()` initial state'i kurar (provider/cache'ten okuyarak).
- Mutasyon **daima** `state = state.copyWith(...)` ile. Asla doğrudan alan ataması yok.
- İstisnayı yutma; hata flag'ine çevir (`isError: true`).

Referans: [home_view_model.dart](lib/features/main/home/provider/home_view_model.dart),
[place_detail_view_model.dart](lib/features/place_detail/view_model/place_detail_view_model.dart).

### State

```dart
final class HomeState extends Equatable {
  const HomeState({
    required this.categories,
    this.isGridView = false,
    this.isLoading = false,
  });

  final List<CategoryModel> categories;
  final bool isGridView;
  final bool isLoading;

  @override
  List<Object> get props => [categories, isGridView, isLoading];

  HomeState copyWith({
    List<CategoryModel>? categories,
    bool? isGridView,
    bool? isLoading,
  }) {
    return HomeState(
      categories: categories ?? this.categories,
      isGridView: isGridView ?? this.isGridView,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
```

- `final class XState extends Equatable`, tüm alanlar `final`, varsayılan değerli.
- `props` tüm alanları içerir. `copyWith` manuel.

Referans: [home_state.dart](lib/features/main/home/provider/home_state.dart).

---

## 3. Dependency Injection — GetIt + Riverpod hibrit

- Servisler/global provider'lar GetIt'te kurulur: [project_dependency.dart](lib/core/dependency/project_dependency.dart),
  `ApplicationInit.start()` içinde `ProjectDependency.setup()`.
- **ViewModel içinde** servise erişim → `ProjectDependencyMixin`
  ([project_dependency_mixin.dart](lib/core/dependency/project_dependency_mixin.dart)):
  `firestoreService`, `storageService`, `appProvider`, `productProvider`, `productCache`,
  `appProviderState`, `productProviderState`.

### Firebase servisleri (geçiş dönemi)

life_shared v5.4.17 ile Firebase erişimi ikiye ayrıldı; **iki servis bir süre yan yana yaşayacak**:

| | Yeni (kullan) | Eski (deprecated) |
|---|---|---|
| Firestore | `firestoreService` → `CustomFirestoreService` | `firebaseService` → `FirebaseCustomService` |
| Storage | `storageService` → `CustomStorageService` | `FirebaseStorageService()` (inline) |

- **Yeni yazılan her şey `firestoreService` / `storageService` kullanır.** Eski servis yalnızca
  henüz migrate edilmemiş çağrı yerleri için ayakta; yeni kodda kullanılırsa deprecation uyarısı verir.
- Yeni servisler `FirestoreResult<T>` / `StorageResult<T>` döner (`FirebaseSuccess` | `FirebaseFailure`).
  Hata artık yutulmuyor: timeout, permission, parse hataları `FirestoreError` / `StorageError`
  enum'ıyla geliyor. `switch` ile ayrıştır; `dataOrNull` sadece hatayı gerçekten önemsemediğin
  yerde kullanılır.
- Toplu migrasyon **yapılmıyor**; bir dosyaya zaten dokunuyorsan o dosyayı çevirmek serbest.

### Firestore rules ve index'ler bu repoda değil

`firestore.rules` ve `firestore.indexes.json` **life_admin** reposunda yaşar
(`firebase/` altında) ve oradan deploy edilir; iki uygulama aynı `savehatay`
projesini paylaştığı için tek kaynak olmak zorundalar. Bu repodaki kopyalar
bilerek silindi.

Client'ta yeni bir yazma yolu açan her değişiklik (yeni koleksiyon, soft-delete,
sayaç, alan) **aynı PR'da life_admin'deki rules'a taşınmalı**, `firebase/test/`
altına testi eklenmeli ve deploy edilmeli. Aksi halde kod prod'da
permission-denied alır.
- **Widget içinde** global state erişimi → `AppProviderMixin<T>` (ConsumerStatefulWidget) /
  `AppProviderStateMixin` (ConsumerWidget)
  ([app_provider_mixin.dart](lib/product/utility/mixin/app_provider_mixin.dart)):
  `appProvider`, `appState`, `productProvider`, `productState`, `productStateWatch`.
- **View dosyasında `GetIt.I` çağrısı YASAK.** Daima mixin üstünden.

---

## 4. View

- `ConsumerStatefulWidget` / `ConsumerWidget` (asla düz `StatefulWidget`).
- State sınıfı `AppProviderMixin<XView>` + feature mixin'leriyle karışır.
- State'i `ref.watch(xViewModelProvider)` ile izle, aksiyonu
  `ref.read(xViewModelProvider.notifier).method()` ile çağır.
- Koşullu render: `isError` → hata widget'ı, yükleniyor → shimmer, dolu → içerik.

```dart
final class _PlaceDetailViewState extends ConsumerState<PlaceDetailView>
    with AppProviderMixin<PlaceDetailView>, PlaceDetailViewMixin {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(placeDetailViewModelProvider);
    if (state.isError) return Scaffold(body: GeneralNotFoundWidget(...));
    if (state.isFetching) return const Scaffold(body: PlaceShimmerList());
    return Scaffold(/* content */);
  }
}
```

---

## 5. Routing — go_router_builder (typed)

`@TypedGoRoute<XRoute>` + `final class XRoute extends GoRouteData with $XRoute`,
`build()` widget'ı döner. Karmaşık nesne geçişi `$extra` ile. Codegen sonrası
`app_router.g.dart` üretilir (commit edilmez). Referans: [app_router.dart](lib/product/navigation/app_router.dart).

### `go` vs `push` (sert kural)

- **Guard'lı (redirect'li) rotalara daima `go`.** `push` imperative'dir: declarative
  URI değişmez, `refreshListenable` tetiklendiğinde go_router yalnızca declarative
  location'ı yeniden değerlendirir — pushed sayfanın redirect'i bir daha çalışmaz.
  (Örnek bug: push ile açılan login, girişten sonra ekranda takılı kalır.)
- `push` yalnızca guard'sız, geçici overlay sayfalar için kullanılabilir.
- `go` stack'i route ağacından türettiği için geri tuşunun çalışması istenen rotalar
  parent'ın `routes:` listesinde alt-rota olarak tanımlanır (örn. `/groups/create-group`).
- Auth navigasyon politikası router'dadır (`AuthGuard` + route `redirect`'leri);
  view içinden auth amaçlı `context.go/push` yazılmaz. Login dönüş adresi resmi
  go_router deseniyle `from` query parametresi üzerinden taşınır.

---

## 6. Styling (sert kurallar — lint/review reddeder)

### Renk
- Daima `context.general.colorScheme.*` (primary/secondary/surface/onSurface/...).
- Sabit palet: `ColorsCustom` ([colors_custom.dart](lib/product/utility/decorations/colors_custom.dart)) —
  `sambacus`, `endless`, `brandeisBlue`, `lightGray`, `warmGrey`, `royalPeacock`, ...
- View içinde `Color(0x...)` / `Colors.<name>` / `Theme.of(context)` **yasak** (tema tanım dosyaları hariç).
- Eksik renk gerekiyorsa çağrı yerine değil, **temaya** ekle.

### Spacing & boyut
- Padding: `PagePadding.*` (örn. `PagePadding.defaultPadding()`, `vertical12Symmetric()`). Ham `EdgeInsets` yasak.
- Dikey boşluk: `EmptyBox.*` (`smallHeight`/`middleHeight`/`largeHeight`) veya `VerticalSpace.*`.
- Ölçek: `WidgetSizes.spacing*` (life_shared). Hardcoded piksel yasak.
- **Yeni `context.sized.dynamicHeight/Width(...)` kullanımı yasak.** `WidgetSizes.*`,
  `LayoutBuilder` / `Expanded` / `AspectRatio` kullanılır. Mevcut kullanımlar donmuş
  tabandır, bkz. §9 Web → Layout.

### Radius
- `CustomRadius.*` ([custom_radius.dart](lib/product/utility/decorations/custom_radius.dart)):
  `small`(8) / `medium`(12) / `large`(16) / `extraLarge`(24) / `xxLarge`(32). Ham `BorderRadius.circular(<int>)` yerine bunlar.

### Tipografi
- Bundle'lanmış aileler: gövde `PlusJakartaSans`, başlık `DMSerifDisplay` — tema üstünden
  ([app_theme.dart](lib/core/theme/app_theme.dart), [app_text.dart](lib/core/theme/app_text.dart)).
  `google_fonts` kullanılmıyor.
- Ham `Text` + manuel `TextStyle` yerine semantic widget'lar: `GeneralBodyTitle`,
  `GeneralContentTitle`, `GeneralContentSubTitle`, `GeneralContentSmallTitle`.

### Bileşenler
- Buton: `GeneralButtonV2.active()` / `.async()`. Input: `CustomTextFormField`.
- Önce [lib/product/widget/](lib/product/widget/) kataloğuna bak; yeniden implement etme.

### Tema
- light / dark / system → `AppProviderState.theme`. `MaterialApp.router` hem `theme` hem `darkTheme` alır.

---

## 7. Localization
- `LocaleKeys.*.tr()` (`easy_localization`). Hardcoded UI string **yasak**.
- Çeviriler `assets/translations/{tr,en}.json`; key üretimi `lang` script'i ile
  `lib/product/init/language/locale_keys.g.dart`.
- Not: TR bir metni kodda ararken literal yerine **locale key**'i ara.

---

## 8. Kod kalitesi & codegen

- Lint: `very_good_analysis` ([analysis_options.yaml](analysis_options.yaml)) —
  `prefer_single_quotes`, `sort_constructors_first`, `always_declare_return_types`,
  `prefer_const_constructors`, `avoid_print`. **Üretilen dosyalar exclude DEĞİL** — commit
  edilmedikleri için `flutter analyze` onların generator'ıyla uyumsuz kalmasını yakalayan
  tek kapı. Lint gürültüsü `--no-fatal-infos --no-fatal-warnings` ile CI'ı düşürmez.
- `final class` tercih edilir; `const` mümkün olan her yerde; trailing comma çok satırlı literallerde.
- **Yorum politikası**: narration/bölüm-ayracı yorum yok. Sadece public API'de `///`, ve yalnızca aşikar
  olmayan mantıkta satır içi yorum. Kod isimlendirmeyle kendini anlatır.
- Codegen: `flutter pub run build_runner build --delete-conflicting-outputs`
  (veya pubspec script'leri: `dartBuild`, `watch`, `general`). l10n: `lang` script'i.
- **Üretilen dosyalar commit edilmez** (`*.g.dart`, `*.gen.dart`, `*.freezed.dart`) — gitignore'da.
  Klonladıktan sonra codegen çalıştırmak zorunludur, aksi halde proje derlenmez.
  Otorite `pubspec.lock`'tur: o da commit edilir, böylece üretilen kod ile paket sürümü
  hiçbir makinede ayrışmaz.

---

## 9. Web

Flutter Web hedefi PR #522 ile eklendi. Mobil davranış web yüzünden
değişmez; fark yalnızca aşağıdaki katmanlarda ele alınır.

### Platform ayrımı (sert kural — yeni kod)

- **Yeni çağrı yerinde platform kontrolü yok**: yeni yazılan view, viewmodel ve
  feature servislerinde `kIsWeb`, `dart:io`, `Platform.isX`, `dart:html`
  kullanılmaz.
- Fark `lib/product/` (gerekirse `lib/core/`) altında bir sözleşme + aynı isimli
  `<isim>_io.dart` / `<isim>_web.dart` çiftiyle ayrılır. İki tarafta da sınıf adı
  aynıdır (`PlatformX`), çağrı yeri conditional import kullanır:
  ```dart
  import 'x_io.dart' if (dart.library.js_interop) 'x_web.dart';
  ```
  `dart:io`, `dart:isolate`, `dart:js_interop` ve `package:web` yeni kodda
  yalnızca bu `_io`/`_web` dosyalarında import edilir.
- **Seçilen dosyalar** `File` değil [picked_item.dart](lib/product/model/picked_item.dart)
  tipleriyle taşınır: `PickedPhoto` (kırpılmış + sıkıştırılmış byte'lar,
  `Image.memory` ile gösterilir) ve `PickedDocument` (path + ad + boyut; web'de
  ayrıca byte'lar). Boyut
  sınırı `fits(FileSizes.x)` ile kontrol edilir (WEB-40, #513).
- **Mevcut istisnalar**: bu kural yeni koddan önce yazılmış dosyaları
  bağlamaz; §3'teki toplu migrasyon yapılmama politikası burada da geçerlidir —
  bir dosyaya zaten dokunuyorsan çevirmek serbest, taramaya çıkıp mevcut
  dosyaları toplu değiştirmek değil.
  `google_sign_in_service.dart` ve `apple_sign_in_service.dart` `dart:io`
  import eder ama ihlal değildir: yalnızca `sign_in_strategy_io.dart` üzerinden
  erişilirler, io tarafının bir parçasıdırlar. `pdf_preview_dialog_io.dart` ve
  `custom_path_manager_io.dart` sözleşmesi ve `_web` eşi olmayan `_io`
  dosyalarıdır; yalnızca `document_handler_io.dart` ve `app_share_io.dart`
  üzerinden erişildikleri için ihlal değildir. `firebase_options.dart` üretilmiş
  dosyadır, kapsam dışıdır.
- Referans dosyalar: [app_check_initialize.dart](lib/product/init/app_check/app_check_initialize.dart),
  [error_handler_binder.dart](lib/product/init/error_handler/error_handler_binder.dart),
  [hive_home_path.dart](lib/product/feature/cache/hive_v2/home_path/hive_home_path.dart),
  [device_id_reader.dart](lib/product/utility/device/device_id_reader.dart),
  [sign_in_strategy.dart](lib/core/service/auth/sign_in_strategy/sign_in_strategy.dart),
  [document_handler.dart](lib/product/package/file_picker/document_handler.dart),
  [photo_pick_support.dart](lib/product/package/photo_picker/photo_pick_support.dart).
- Yeni sözleşmeler varsayılan olarak en az 2 üyeyle yazılır. `app_check_initialize.dart`,
  `error_handler_binder.dart`, `hive_home_path.dart` ve `device_id_reader.dart` önceden
  var olan tek üyeli sözleşmelerdir; dördü de `// ignore: one_member_abstracts`
  yorumunu taşır. Tek üyeli bir sözleşme kaçınılmazsa bu örüntü izlenip
  `// ignore: one_member_abstracts` eklenir; `calendar_saver.dart` bu
  şekildedir (yalnızca getter içeren `crashlytics_provider.dart` lint'i tetiklemez). Okunmayan bir üye (örn. hep `true`
  dönen `isSupported`) sadece 2 üye kuralını doldurmak için eklenmez.
- **Plugin facade'ı (WEB-42, #512):** derlenip yalnızca runtime'da web'de patlayan
  plugin'ler aynı `_io`/`_web` kalıbıyla, plugin başına tek facade üzerinden
  çağrılır. Plugin'in import'u yalnızca `_io` dosyasındadır; web'de desteklenmeyen
  aksiyon için sözleşmede `isSupported` bulunur ve UI onu gizler. Facade'ı zaten
  var olan wrapper (`CustomShare`, `CalendarUtility`, `CustomAppSettings`, servis)
  kullanır; çağrı yerleri wrapper'ı çağırmaya devam eder.

  | Plugin | Facade | Web davranışı |
  |---|---|---|
  | app_badge_plus | [app_badge.dart](lib/product/package/badge/app_badge.dart) | No-op |
  | firebase_crashlytics | [crashlytics_provider.dart](lib/product/package/firebase/crashlytics/crashlytics_provider.dart) | `null`; hatalar Analytics'e gider (WEB-35) |
  | app_settings | [app_settings_opener.dart](lib/product/package/settings/app_settings_opener.dart) | No-op |
  | permission_handler (bildirim) | [notification_permission.dart](lib/product/package/permission/notification_permission.dart), wrapper `NotificationPermissionUtility` | Ayarlar'daki bildirim bölümü gizli (WEB-26) |
  | add_2_calendar | [calendar_saver.dart](lib/product/package/calendar/calendar_saver.dart) | `.ics` indirir ([calendar_ics.dart](lib/product/package/calendar/calendar_ics.dart)) |
  | share / path_provider | [app_share.dart](lib/product/package/share/app_share.dart) | Web Share API; dosya bellekte (`XFile.fromData`) |
  | in_app_review | [store_review.dart](lib/product/package/app_review/store_review.dart) | Profil'deki "Bizi değerlendir" gizli |
  | file_picker / syncfusion_flutter_pdfviewer | [document_handler.dart](lib/product/package/file_picker/document_handler.dart), wrapper `FilePickerManager` | Seçilen belge yeni sekmede açılır; yükleme byte'lardan `uploadFileBytes` ile yapılır (WEB-40) |
  | image_cropper | [photo_pick_support.dart](lib/product/package/photo_picker/photo_pick_support.dart), wrapper `PhotoPickerManager` | Cropper.js dialog'u (`web/cropperjs/`) |
  | firebase_messaging (izin, topic) | [push_messaging.dart](lib/product/package/firebase/messaging/push_messaging.dart), wrapper `MessagingUtility` | Topic aboneliği no-op; web push gelene kadar izin istenmez (#508) |

  Metin paylaşımı `kartal`'ın `.ext.share()`'i yerine `CustomShare.shareText` ile
  yapılır (kartal'ın web `share()`'i `UnimplementedError` atar).
  Crashlytics facade'ı bilinçli istisnadır: sözleşme `FirebaseCrashlytics?` döner,
  çünkü tek tüketicisi `firebase_analytics_service.dart` plugin'i zaten doğrudan
  kullanır (log, custom key, collection). Web'de `null` olması Analytics
  `app_error` kanalını açar (WEB-35).

### Web'de no-op / desteklenmeyen akışlar

| Akış | Web davranışı | Ticket |
|---|---|---|
| Crashlytics | Hatalar Analytics `app_error` event'i olarak raporlanır, bkz. [web_error_tracking.md](docs/web_error_tracking.md) | WEB-35 |
| App Check | Aktif: build'e `RECAPTCHA_ENTERPRISE_SITE_KEY` verilirse reCAPTCHA Enterprise, verilmezse kapalı | ticket yok |
| FCM topic aboneliği | No-op (`push_messaging.dart` facade'ı); web push gelene kadar bildirim izni de istenmez (#508) | WEB-26 (bekliyor) |
| InAppWebView | Kullanılmaz; [web_page_opener_web.dart](lib/product/package/web_page/web_page_opener_web.dart) sayfayı yeni sekmede açar. `hatayiyasat.com` `X-Frame-Options: DENY` + CSP `frame-ancestors` gönderdiği için iframe'de gösterilemez | WEB-27 (#499) |
| Google Maps | Destekleniyor; konum (my-location) kapalı, `liteMode` yok sayılır. Key `MAPS_WEB_API_KEY` ile verilir; key yoksa ya da script 5 sn içinde yüklenmezse `MapsSupport.isAvailable` `false` olur ve harita yerine `MapUnavailableView` gösterilir. **Key herkese açıktır; repository variable olarak tanımlanmadan ya da herkese açık bir origin'de kullanılmadan önce HTTP referrer kısıtlaması zorunludur — sahibinin adımı, #507 (bekliyor)** | WEB-24 |
| PDF önizleme (syncfusion) | Kullanılmaz; seçilen belge yeni sekmede açılır | WEB-40 (#513) |
| Belge (PDF) yükleme | Destekleniyor (life_shared 7.2.0, byte ile); gerçek tarayıcıda yükleme elle doğrulanmadı | WEB-40 (#513) |
| Foto kırpma (image_cropper) | Çalışır; Cropper.js 1.6.2 `web/cropperjs/` altından yüklenir (v2 uyumsuz) | WEB-40 (#513) |
| Onboarding | Gösterilmez; splash doğrudan login/ana sayfaya geçer, `/onboard` login'e yönlenir ([onboarding_availability.dart](lib/product/feature/onboarding/onboarding_availability.dart)) | ticket yok |

### App Check (web)

`RECAPTCHA_ENTERPRISE_SITE_KEY` build argümanı [scripts/web_build.sh](scripts/web_build.sh)
üzerinden geçer (`--dart-define`); CI'da aynı isimli repository variable'dan okunur.
Anahtar tarayıcıya inen pakette göründüğü için gizli değildir. Anahtar yoksa App
Check web'de hiç açılmaz — konsolda enforcement'ı bu durumdayken açmak web'i kırar.
Debug build'de web debug provider kullanılır; token konsolda yazdırılır ya da
`APP_CHECK_DEBUG_TOKEN` ile sabitlenir. Yayın akışı, domain ve enforcement sırası:
[docs/web.md](docs/web.md).

### Routing

- Path URL stratejisi aktif (`usePathUrlStrategy`, [application_init.dart](lib/product/init/application_init.dart)).
- Guard'lı rotalara §5'teki kural gereği daima `go`; web'de önemi daha büyük çünkü
  tarayıcının adres çubuğu, geri/ileri tuşu ve yenilemesi yalnızca declarative
  location'ı görür.
- `push` ile açılan sayfalar URL'e yansımaz (`GoRouter.optionURLReflectsImperativeAPIs`
  bilerek kapalı; go_router açılmasını önermiyor). Bu yüzden çağıran sayfanın
  konumu hedefin parent'ıysa `go` kullanılır; mobildeki geri yığını değişmez.
- `go` ile açılan rota tarayıcı geçmişine girer; ileri/yenilemede `$extra` gelmez.
  Bu yüzden `go` ile açılan rotanın `$extra`'sı opsiyonel olmalı ve sayfa veriyi
  path'teki id ile çekebilmeli (örn. `PlaceDetailRoute`).
- Tarayıcı geçmişine yazılan `extra`'yı [route_extra_codec.dart](lib/product/navigation/route_extra_codec.dart)
  serileştirir: codec olmadan go_router model `extra`'yı JSON yazıp `Map` olarak
  geri okur ve typed rotanın cast'i patlar. Codec yalnızca String/num/bool'u
  korur, modelleri düşürür.
- Bilinçli `push` istisnaları:
  - Mobil geri yığını `go` ile korunamayanlar: birden fazla listeden açılan
    detaylar (Favoriler / Kayıtlı haberler / filtre sonucu / arama →
    `PlaceDetailRoute`, `NewsDetailRoute`) ve bildirim tıklaması
    ([messaging_navigate.dart](lib/product/package/firebase/messaging_navigate.dart)).
  - Zorunlu `$extra`'lı, id ile veri çekemeyen rotalar: `NewsDetailRoute`,
    `EventDetailsRoute`, `FilterResultRoute`, `GroupDetailRoute`,
    `DiscussionDetailRoute`.
  - `Navigator.push` ile açılan geçici overlay'ler (foto görüntüleyici, KVKK metni).
- Yenilemede (cold load) `product` init'i bitmemişse üst düzey `redirect`
  ([router_notifier.dart](lib/product/navigation/router_notifier.dart)) her rotayı
  `SplashRoute(from: <orijinal URL>)`'a yönlendirir; splash `_resume` önce auth
  `AuthInitial`'dan çıkmayı (en fazla 20 sn), sonra redirect tamamlanmasını
  (`completeRedirectSignIn()`, en fazla 20 sn) bekler — en kötü ihtimalle toplam
  ~40 sn ([splash_view_mixin.dart](lib/features/splash/splash_view_mixin.dart)),
  ardından `from` konumuna `Router.neglect` ile geri döner. Force-update
  tetiklenirse bu akış hiç çalışmaz, `from` düşer (web'de onboarding
  gösterilmediği için ilk ziyarette de çalışır). Mobilde `from` hep null kalır,
  davranış değişmez.
- `$extra` ile taşınan zorunlu parametreli rotalar tarayıcı yenilemesinde açılamaz
  (`$extra` URL'de yok). Yeni rotalarda zorunlu id'ler path parametresine konur.

### Layout

- Genişlik `AppBreakpoints.webShell` (768 px) üstündeyse uygulama
  [web_shell.dart](lib/product/widget/builder/web_shell.dart) içinde ortalanmış
  bir kartta çizilir; `AppBreakpoints.webSidebar` (1120 px) üstünde ana
  sekmelerde kartın solunda sidebar açılır (WEB-10, #497).
- Navigator kartın içinde olduğu için sheet, dialog ve overlay'ler kendiliğinden
  kart içinde açılır; çağrı yerinde web'e özel ayar yapılmaz. Sheet'ler Material 3
  varsayılanıyla en fazla 640 px genişliktedir.
- Sidebar Navigator'ın dışındadır. Dialog veya sheet açıkken
  ([modal_route_tracker.dart](lib/product/navigation/modal_route_tracker.dart)
  `PopupRoute`'ları izler) sidebar karartılır ve `ExcludeFocus` ile odak dışı
  kalır; sidebar'a veya kartın dışındaki arka plana tıklamak, kartın içindeki
  bariyer gibi en üstteki dialog/sheet'i kapatır (`barrierDismissible: false`
  olanlar açık kalır). Odak dışı kalması şart: pencereye dönüldüğünde Flutter odağı
  traversal'daki ilk widget'a verir; sidebar odaklanabilir kalırsa Esc açık
  sheet'e ulaşmaz (WEB-13, #491).
- §6 yasağını CI korur: [check_dynamic_sizes.sh](scripts/check_dynamic_sizes.sh)
  `lib/` içindeki `dynamic*` / `webCapped*` / `webFloored*` sayısı tabandan farklıysa
  düşer; azaltan PR tabanı da indirir. `WebShell` `MediaQuery.size`'ı karta daraltır; eski bir
  kullanım geniş ya da kısa pencerede bozulursa
  [web_size_extension.dart](lib/product/utility/extension/web_size_extension.dart)
  ile sınırlanır (mobil uygulamada oran değişmez). Denetim:
  [docs/web_dynamic_sizes.md](docs/web_dynamic_sizes.md).

### Metin seçimi, sağ tık ve ölçek (WEB-28, #503)

- Okunan uzun içerik (mekan açıklaması, haber başlığı + gövdesi) `SelectionArea`
  ile sarılır. Bölge içinde `SelectableText` kullanılmaz (iç içe seçim bölgesi
  sürükle-seçimi böler); buton/tile gibi tıklanan alanlar bölgenin dışında kalır.
- Sağ tık için kod yazılmaz: `BrowserContextMenu` varsayılan açık, seçili metinde
  tarayıcının kendi menüsü (Kopyala) çıkar. Mobilde uzun basma menüsü aynı kalır.
- Mac tarayıcısında platform `macOS` sayılır ve varsayılan Cupertino geçişi sol
  kenardan (20 px) sürükleyince sayfayı kapatır; metin 16 px'ten başladığı için
  seçim geri harekete dönüşür. [app_theme.dart](lib/core/theme/app_theme.dart)
  `pageTransitionsTheme`'de `macOS` → `ZoomPageTransitionsBuilder` (Windows/Linux
  ile aynı). macOS uygulaması hedef olmadığından yalnızca web etkilenir; iOS ve
  Android geçişleri değişmez.
- Genişlik `AppBreakpoints.webShell` eşiğini geçtiğinde
  [web_shell.dart](lib/product/widget/builder/web_shell.dart) ağacın yapısını
  değiştirmez, yalnızca parametreleri değişir. Yapı değişirse Router yeniden
  bağlanır, route bilgisini tekrar parse eder ve zorunlu `$extra`'lı sayfalar
  (`NewsDetailRoute` vb.) `null` ile çöker.
- `TextScaler.noScaling` ([app_builder.dart](lib/product/app_builder.dart)) web'de
  de korunur:
  - Tarayıcı zoom'u `textScaler`'dan değil `devicePixelRatio` + pencere
    boyutundan geçer; `noScaling` zoom'u engellemez, metni %200'e büyütme ihtiyacı
    (WCAG 1.4.4) zoom ile karşılanır. Zoom ile genişlik `AppBreakpoints.webShell`
    altına düşünce kabuk tam genişliğe geçer.
  - Yok sayılan tek şey tarayıcının "yazı boyutu" ayarıdır. Tipografi sabit
    ölçekle (`AppText`) tasarlandı ve `noScaling` overflow'u önlemek için
    eklendi; web'e özel ölçek açmak web'i mobilden ayırır ve tüm ekranlarda
    overflow testi gerektirir.

### Mesaj kutularında Enter

- Web'de topluluk mesaj kutuları (tartışma cevabı, grup duvarı) Enter ile
  gönderir, Shift+Enter alt satıra geçer; mobilde Enter alt satırdır.
- Fark [submit_on_enter.dart](lib/product/package/text_input/submit_on_enter.dart)
  sözleşmesi ve `_io`/`_web` çiftindedir. Yeni çok satırlı gönderim alanı aynı
  sarmalayıcıyı kullanır; boş içerik kontrolü gönderim fonksiyonundadır.

### Auth (web)

- Web'de yalnızca Google ile giriş vardır. Giriş `signInWithPopup` ile yapılır
  (`prompt=select_account`); buton tıklaması ile `signInWithPopup` çağrısı arasında
  `await` yoktur (Safari popup engelleyicisi).
- Yalnızca `popup-blocked` hata kodunda `signInWithRedirect`'e düşülür; 5 sn
  beklenip buton serbest bırakılır.
- Redirect sonucu yalnızca splash `_resume` içinde `completeRedirectSignIn()` ile
  tamamlanır (auth stream'iyle yarışmasın diye); hata state'e yazılmaz, tek seferlik
  snackbar gösterilir.
- Tarayıcıya özel hata kodları yalnızca [sign_in_strategy_web.dart](lib/core/service/auth/sign_in_strategy/sign_in_strategy_web.dart)
  içinde eşlenir (`unauthorized-domain` → `providerDisabled`, depolama/ortam
  hataları → `unsupported`); paylaşılan `SignInErrorMapper`'a dokunulmaz.
- `AuthService.supports(provider)` Apple butonunun görünürlüğünü servis üzerinden
  belirler. Apple yalnızca iOS uygulamasında vardır: io stratejisi iOS dışında,
  web stratejisi her zaman `false` döner. Web'de iOS kontrolü yapılmaz, çünkü
  iPhone Safari'de `defaultTargetPlatform` iOS döner ve buton görünürdü.
- iOS/Android davranışı birebir aynı kalır: giriş sırası, hata eşlemeleri,
  analytics, çıkış.
- **Bekliyor (WEB-30, #502)**: `authDomain` (`savehatay.firebaseapp.com`,
  [firebase_options.dart](lib/firebase_options.dart)) uygulamanın çalıştığı
  origin'den farklı olduğu için üçüncü taraf depolamayı bölen tarayıcılarda
  (Safari ITP, Firefox TCP) `signInWithRedirect` sonrası `getRedirectResult()`
  `null` dönebilir ve kullanıcı sessizce `/login`'e düşer; bu da doğrulanmadı.

### Geliştirme

- Google Maps web key'i repoya girmez: kök dizindeki `.env` (gitignore'da)
  dosyasına `MAPS_WEB_API_KEY=...` yazılır, `--dart-define-from-file=.env` ile
  verilir; script [maps_support_web.dart](lib/product/package/maps/maps_support_web.dart)
  içinde yüklenir. Key yoksa script yüklenmez, build yine geçer (CI).
  Key derlenmiş JS'te görünür; asıl koruma GCP'deki referrer kısıtlamasıdır.
- `flutter run -d chrome`. Sabit bir `--web-port` henüz yok — **bekliyor (WEB-30)**;
  port seçilince Google OAuth JS origin ve Storage CORS allowlist'lerine de
  eklenmesi gerekir.
- `main`'e açılan PR'larda CI ([analyze.yml](.github/workflows/analyze.yml))
  `flutter build web --release` çalıştırır; başka bir base branch'e açılan PR'larda
  bu adım tetiklenmez.
- Tarayıcı testleri `flutter test --platform chrome` ile koşulur. CI yalnızca
  `test/file_handling` ve `test/product/package/firebase` altındakileri koşar;
  başka dizine eklenen `@TestOn('browser')` testi için
  [analyze.yml](.github/workflows/analyze.yml)'deki adım güncellenir.

---

## 10. Skill'ler

İş tipine göre `.claude/skills/`:

| İş | Skill |
|---|---|
| Yeni feature / sayfa (viewmodel+state+view) | `hata-feature` |
| Tema/renk/font/spacing — UI tasarım sistemi | `hata-style-guide` |
| Genel mimari uygunluk kontrolü | `hata-architecture-review` |
| PR / diff / branch review | `hata-pr-review` |
| GitHub issue → plan → çözüm | `hata-issue` |

Derin mimari/konvansiyon denetimi `hata-architecture-reviewer` subagent'ına devredilir.
