# Mobil regresyon raporu: `9.0.0` → `main`

**Okundu, çalıştırılmadı.** (Read, not run.) Bu rapor `git diff 9.0.0..origin/main`
(`1484e50e`) ve akışların giriş noktaları okunarak hazırlandı; hiçbir adım cihazda
denenmedi. Cihaz turu için senaryolar: [MANUEL_TEST.md](../MANUEL_TEST.md), "Web geçişi".

Risk: **yok** = akışın geçtiği kod değişmedi · **düşük** = değişiklik görünümle sınırlı ·
**cihazda kontrol** = davranış, platform eklentisi ya da yükleme yolu değişti.

| Akış | Risk | Ana sebep |
|---|---|---|
| Giriş (Google / Apple) | cihazda kontrol | Giriş kodu platform stratejisine taşındı; açılış ve yönlendirme değişti |
| Fotoğraf yükleme | cihazda kontrol | `life_shared` v7.1.0 yüklemelere `ownerUid` yazıyor, oturumsuz yüklemeyi reddediyor |
| Mekan başvurusu | cihazda kontrol | Klavye onay tuşu artık adımı ilerletiyor / başvuruyu gönderiyor |
| Esnaf vitrini | cihazda kontrol (yalnız görsel yükleme); gerisi düşük | Aynı yükleme yolu değişikliği |
| Bildirimler | cihazda kontrol | Firebase / izin eklentileri yükseldi; soğuk açılışta yeni yönlendirme |

## Hepsini etkileyenler

| Dosya | Değişiklik |
|---|---|
| `pubspec.yaml` | `life_shared` v7.0.0 → v7.1.0; `webview_flutter`, `responsive_framework`, `material_symbols_icons` kaldırıldı; `package_info_plus`, `uuid`, `web`, `flutter_web_plugins` eklendi; `assets/images/` listeden çıktı (`lib/` içinde kullanan yok). `android/` ve `ios/` altında değişiklik yok |
| `assets/` | `tr.json` / `en.json` yeni anahtarlar; kullanılmayan üç görsel silindi |
| `pubspec.lock` | `firebase_core` 4.14→4.15, `firebase_auth` 6.6→6.7, `firebase_messaging` 16.6→16.7, `firebase_storage` 13.5→13.6, `firebase_app_check` 0.4.7→0.4.8, `google_sign_in_ios` 6.3.0→6.3.5, `sign_in_with_apple` 8.1→8.2, `image_picker_android/ios` yama, `permission_handler` 13.0.0→13.0.2, `go_router` 17.4→17.5, `hive_ce` 2.19→2.20 |
| `lib/product/init/application_init.dart` | App Check ve hata yakalayıcılar io/web dosyalarına ayrıldı (io tarafı okundu, aynı sağlayıcılar); `usePathUrlStrategy` eklendi; `DeviceUtility.initPackageInfo()` kalktı (paket bilgisini okuyan tek yer artık `package_info_plus`; `DeviceUtility` yalnız cihaz kimliği için kullanılıyor) |
| `lib/product/feature/cache/hive_v2/hive_cache.dart` | Hive klasörü platform sınıfından geliyor; mobilde yine uygulama belgeleri klasörü |
| `lib/product/navigation/router_notifier.dart` | Ürün verisi yüklenmeden açılan her rota splash'a (`from` ile) yönlendiriliyor; mobilde de geçerli |
| `lib/product/app_builder.dart` | `responsive_framework` sarmalayıcısı kalktı. `WebShell` (kart + sidebar) yalnız `kIsWeb`: tabletlerde alt menü, + butonu ve zil yerinde |
| `lib/core/theme/app_theme.dart` | Sayfa geçişleri açıkça tanımlandı (Android predictive back, iOS Cupertino); butonlara klavye odak halkası |
| `lib/features/app.dart`, `product/utility/scroll/app_scroll_behavior.dart` | Fare ile sürükleme eklendi (dokunmaya etkisi yok) |
| `lib/product/widget/builder/keyboard_focus_control_widget.dart` | Boşluğa dokununca odak bir `FocusScopeNode` ise bırakılmıyor |

## 1 · Giriş

| Dosya (`lib/`) | Ne değişti |
|---|---|
| `core/service/auth/firebase_auth_service.dart` | Sağlayıcı çağrıları `SignInStrategy`'ye taşındı; yönlendirme sonucu eklendi |
| `core/service/auth/sign_in_strategy/sign_in_strategy{,_io,_web}.dart` | Yeni. io tarafı eski sırayı koruyor |
| `core/service/auth/sign_in_error_mapper.dart` | Hata eşlemesi ayrıldı (`SocketException` io stratejisinde) |
| `core/service/auth/auth_service.dart`, `product/model/auth/*` | `supports`, `completeRedirectSignIn` ve sonuç tipleri |
| `features/auth/view/login_view.dart`, `mixin/login_view_mixin.dart` | Tablet genişlik sınırı; Apple butonu `supports` ile (mobilde yine yalnız iOS) |
| `features/auth/view_model/auth_{state,view_model}.dart` | Hata metni ve analitik yeniden düzenlendi; sağlayıcısız hata için genel mesaj |
| `features/splash/*` | `from` ile geri dönüş; `appProvider.init` kalktı; sürüm kontrolü async (`package_info_plus`) |
| `product/navigation/app_router.dart` | Splash `from` parametresi; bazı rotaların yeri değişti |
| `features/main/profile/view/widget/profile_menu_card.dart` | Menü satırları `push` yerine `go` (geri davranışı) |
| `firebase_options.dart` | Web ayarları eklendi; **`iosClientId` değişti**. Yeni değer, `9.0.0`'dan beri değişmeyen `GoogleService-Info.plist` ve `Info.plist` ile aynı |

**Cihazda kontrol.** Eski ve yeni io akışı aynı görünüyor, ama Auth servisi yeniden
yazıldı, giriş eklentileri yükseldi ve `iosClientId` değişti. iOS'ta Google ve Apple
girişi ayrıca denenmeli (L1–L11).

## 2 · Fotoğraf yükleme

| Dosya | Ne değişti |
|---|---|
| `life_shared` `storage_service.dart` (v7.1.0) | Yükleme `ownerUid` metadata'sı yazıyor; oturum yoksa `unauthorized` döner |
| `product/package/photo_picker/photo_picker_manager.dart` | Ayarlar açılamayan platformda erken çıkış (mobilde etkisiz) |
| `features/merchant_panel/view/sub_view/widget/merchant_photo_grid.dart` | `GestureDetector` → `InkWell` katmanı; dokunma/silme sırası değişti |
| `features/sub_feature/forms/request_form.dart` | Geçersiz alana kaydırma |
| `features/sub_feature/forms/merchant_application/*` | Bkz. §3 |
| `features/community/group_detail/wall/view/widget/group_post_composer.dart` | Web için Enter sarmalayıcısı (io tarafı etkisiz) |
| `features/community/create_group/view/create_group_view.dart`, `product/widget/image/hero_photo_view_page.dart`, `features/main/history/widget/history_photo_detail_sheet.dart` | Ortak kapatma butonu |
| `features/main/profile/view/edit/widget/edit_profile_photo.dart` | Avatar seçiminde dokunma efekti (yükleme yok) |

**Cihazda kontrol.** `lib/` içindeki yükleme çağrıları değişmedi, altındaki paket
değişti. Okunan yükleme formları giriş istiyor (proje, burs, esnaf başvurusu, panel),
yani oturum şartı kimseyi dışarıda bırakmamalı. Storage kuralları bu repoda değil
(`life_admin`) ve burada doğrulanmadı (P1–P7).

## 3 · Mekan başvurusu

Kullanıcının ulaştığı akış esnaf başvurusu (`merchantApplication` rotası). Eski
`PlaceRequestFormRoute`'a uygulama içinden giden bir çağrı yok (`9.0.0`'da da yoktu).

| Dosya (`features/sub_feature/forms/`) | Ne değişti |
|---|---|
| `merchant_application/view/merchant_application_view.dart`, `mixin/…_mixin.dart` | Adım odağı, donanım Enter'ı, gönderim sırasında İleri/Geri kilidi |
| `merchant_application/view/sub_view/merchant_{company,media,owner}_step.dart` | `onFieldSubmitted` → sonraki adım; son adımda gönderir |
| `merchant_application/view/widget/*` (adım göstergesi, firma seçimi) | Görünüm / web uyumu |
| `merchant_application/provider/merchant_application_view_model.dart` | Cihaz kimliği `appProvider` state'inden; boşsa gönderim yapılmaz |
| `place_request/provider/place_request_provider.dart` | Aynı cihaz kimliği değişikliği (ekrana erişim yok) |
| `product/utility/state/app_provider.dart` | Kimlik açılışta async okunuyor; okunamazsa sabit `web` yerine rastgele UUID |

**Cihazda kontrol.** Telefonda son alanda klavyenin onay tuşu başvuruyu gönderebilir.
Gönderimden önce tüm adımlar doğrulanıyor, yine de M5–M7 denenmeli.

## 4 · Esnaf vitrini

| Dosya | Ne değişti |
|---|---|
| `features/merchant_panel/view/merchant_panel_view.dart` | Geri butonuna tooltip |
| `features/merchant_panel/view/sub_view/widget/merchant_showcase_module_tile.dart` | Sil butonuna tooltip |
| `features/merchant_panel/view/sub_view/merchant_dashboard_sub_view.dart` | Kuponlar `push` yerine `go` |
| `product/navigation/app_router.dart`, `merchant_guard.dart` | Kupon rotası panelin altına alındı; kullanılmayan `pushReplacement` kalktı |
| `features/place_detail/view/widget/tabs/place_detail_about.dart` | Açıklama `SelectionArea` içinde |

Vitrin editörü, önizleme ve view model değişmedi: **düşük**. Görsel yükleme §2'deki
paket değişikliğinden geçiyor: **cihazda kontrol** (P6, V1–V7).

## 5 · Bildirimler

| Dosya (`lib/`) | Ne değişti |
|---|---|
| `core/service/notification/notification_badge_service.dart`, `product/package/badge/*` | İkon rozeti platform sınıfına taşındı |
| `product/widget/checkbox/notification_permission_checkbox.dart`, `product/package/permission/*` | İzin durumu platform sınıfından (`granted` / `limited` aynı) |
| `product/package/settings/*` | Telefon ayarlarını açma io/web'e ayrıldı |
| `features/main/settings/view/settings_view.dart` | Bildirim bölümü yalnız destekleyen platformda |
| `sub_feature/main_tab/widget/main_app_bar.dart`, `main_tab_view.dart` | Zil, sidebar varken gizli (telefonda sidebar yok) |
| `core/service/permission_service.dart`, `location_permission_service.dart` | Silindi |
| `product/navigation/router_notifier.dart` | Soğuk açılışta erken navigasyon splash'a döner |

`messaging_utility.dart`, `messaging_navigate.dart` ve bildirim ekranları değişmedi.

**Cihazda kontrol.** `firebase_messaging` ve `permission_handler` yükseldi; kapalı
uygulamadan bildirimle açılış yeni yönlendirme ve splash değişikliklerinden geçiyor
(N1–N8).
