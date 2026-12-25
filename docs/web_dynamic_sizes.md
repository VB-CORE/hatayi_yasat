# WEB-12 — `dynamicWidth` / `dynamicHeight` denetimi

> Issue: [#489](https://github.com/VB-CORE/hatayi_yasat/issues/489) · Bağımlılık: WEB-10 (#497, `WebShell`) · Denetim tabanı: `main` @ `1484e50e`

## Yöntem

```bash
git grep -oE 'dynamic(Width|Height)\(' -- lib
```

Sonuç **64 kullanım, 47 dosya**.

## Değerler neye göre hesaplanıyor

Pencereye göre değil, **karta göre**. `web_shell.dart` çocuğuna
`MediaQuery(data: media.copyWith(size: constraints.biggest))` verir; `kartal`'ın
`dynamicWidth/Height`'ı da `MediaQuery.sizeOf`'u okur. Navigator kartın içinde olduğu
için sheet, dialog ve overlay'ler aynı boyutu görür: pencere oranı yüzünden kabuk
dışına taşan kullanım yok.

Web'de yeni olan iki durum:

- **Geniş kart (768px):** genişlik oranları telefonun yaklaşık iki katı çıkar
  (iPad'e yakın). Çoğu yalnızca büyük görünür; avatar, logo ve QR orantısız kalır.
- **Kısa pencere** (1440×600, tarayıcı zoom'u): mobil dikeye kilitli olduğundan
  bu boyut pratikte web'e özgü. İçeriği sabit yükseklikli kutular taşar
  (etkinlik kartı 720×450'de 12px taşıyordu).

## Çözüm

[web_size_extension.dart](../lib/product/utility/extension/web_size_extension.dart):

- `webCappedWidth(f)` — web'de referans genişlik en fazla 480px.
- `webFlooredHeight(f)` — web'de referans yükseklik en az 700px. Yalnızca kayan içerikte.

İkisi de `WebShell` yoksa (iOS/Android, tablet dahil) düz oranı döner.

## Sınıflandırma

Kararlar: **Düzeltildi** · **Kalır** (web'de kırılma yok, en fazla oran olarak büyük) ·
**Mobil** (web'de erişilmiyor). Yollar `lib/` altındadır.

| Dosya | Adet | Karar | Not |
|---|---|---|---|
| `features/main/profile/view/edit/widget/edit_profile_photo.dart` | 1 | Düzeltildi | Avatar çapı 214px oluyordu; `webCappedWidth` |
| `features/main/profile/view/widget/header/profile_authenticated_header.dart` | 1 | Düzeltildi | Avatar çapı 154px; `webCappedWidth` |
| `features/main/profile/view/widget/header/profile_guest_header.dart` | 1 | Düzeltildi | Logo 115px; `webCappedWidth` |
| `features/place_detail/view/widget/place_summary_card.dart` | 1 | Düzeltildi | Başlık görseli 115px; `webCappedWidth` |
| `features/onboarding/view/widget/onboarding_welcome.dart (logo)` | 1 | Düzeltildi | `WelcomeHeader` splash'ta da çizilir, 192px logo; `webCappedWidth` |
| `product/widget/speed_dial/custom_speed_dial.dart (genişlik)` | 1 | Düzeltildi | 460px menü düğmesi; `webCappedWidth` |
| `product/widget/general/qr_image/general_qr_image.dart` | 1 | Düzeltildi | QR 538px, kısa pencereye sığmıyordu; `webCappedWidth` |
| `features/sub_feature/user_qr/view/user_qr_view.dart` | 1 | Düzeltildi | QR ortasındaki logo, QR ile aynı referans |
| `product/widget/divider/sheet_gap_divider.dart` | 2 | Düzeltildi | 768px oranı 640px sheet'te tutamacı 26px'e indiriyordu; web'de sheet genişliği (`LayoutBuilder`); mobilde oran yine ekran genişliğinden (`MediaQuery.sizeOf`) hesaplanır |
| `product/widget/card/event_card.dart` | 1 | Düzeltildi | Kısa pencerede taşma; `webFlooredHeight` |
| `features/main/event/view/widget/event_grid_builder.dart` | 1 | Düzeltildi | Aynı taşma; `EventCard.gridExtent` |
| `features/community/groups/view/widget/group_card.dart (yükseklik)` | 1 | Düzeltildi | Sabit yükseklikte metin + rozetler; `webFlooredHeight` |
| `features/community/groups/view/widget/group_card.dart (genişlik)` | 1 | Kalır | Kapak görseli, `BoxFit.cover` |
| `features/community/create_group/view/widget/cover_image_picker.dart` | 1 | Kalır | Görsel kutusu |
| `features/community/group_detail/wall/view/widget/group_post_card.dart` | 1 | Kalır | Görsel kutusu |
| `features/community/group_detail/wall/view/widget/group_post_composer.dart` | 1 | Kalır | `Image.file` önizlemesi; web akışı WEB-40 |
| `features/details/view/link_detail_view.dart` | 1 | Kalır | Sheet `maxHeight`, kart içinde |
| `features/main/history/widget/history_favorite_view.dart` | 1 | Kalır | Gövde yüksekliği, içerik listede kayar |
| `features/main/history/widget/history_photo_detail_sheet.dart` | 2 | Kalır | Sheet oranı ve açıklama `maxHeight`; görsel `Expanded` |
| `features/main/profile/view/edit/edit_profile_view.dart` | 1 | Kalır | Dekoratif mozaik |
| `features/main/profile/view/widget/profile_store_banner.dart` | 1 | Kalır | Banner yan şeridi, web'de geniş görünür |
| `features/merchant_panel/view/widget/merchant_module_form_sheet.dart` | 1 | Kalır | Görsel önizleme |
| `features/merchant_panel/view/widget/merchant_panel_header.dart` | 1 | Kalır | Kartla birlikte ölçeklenen görsel |
| `features/merchant_panel/view/widget/merchant_showcase_card.dart` | 1 | Kalır | Görsel kutusu |
| `features/onboarding/view/onboarding_view.dart` | 2 | Mobil | Web'de onboarding yok |
| `features/onboarding/view/widget/onboarding_indicator_grid.dart` | 1 | Mobil | Web'de onboarding yok |
| `features/onboarding/view/widget/onboarding_welcome.dart (metin, boşluk)` | 2 | Mobil | Web'de onboarding yok |
| `features/splash/splash_view.dart` | 1 | Kalır | İlerleme çubuğu genişliği |
| `features/sub_feature/developers/view/widget/developers_bubble_chart.dart` | 2 | Kalır | Dekoratif mozaik ve filigran |
| `features/sub_feature/forms/merchant_application/view/widget/merchant_company_sheet.dart` | 2 | Kalır | Sheet'te liste `Flexible`; küçük görsel |
| `features/sub_feature/notifications/view/widget/notification_tile.dart` | 1 | Kalır | `minHeight`, taşamaz |
| `features/sub_feature/notifications/view/widget/notifications_skeleton_list.dart` | 4 | Kalır | İskelet blokları |
| `features/sub_feature/search/place_search_delegate.dart` | 1 | Kalır | Lottie yüksekliği |
| `features/sub_feature/search/view/place_search_empty_result.dart` | 1 | Kalır | Lottie yüksekliği |
| `product/package/image/custom_circle_network_image.dart` | 1 | Kalır | Yalnızca yükleme shimmer'ı |
| `product/widget/card/general_place_card.dart` | 1 | Kalır | Liste kartı görseli, kartla orantılı |
| `product/widget/card/news_card.dart` | 1 | Kalır | Görsel; web'de daha geniş kırpılır |
| `product/widget/container/circle_image_with_text_container.dart` | 1 | Kalır | `maxWidth` |
| `product/widget/general/dotted/general_dotted_photo_add.dart` | 2 | Kalır | `min/maxHeight` |
| `product/widget/general/dropdown/custom_dropdown_form_field.dart` | 1 | Kalır | Menü `maxHeight` |
| `product/widget/general/general_not_found_widget.dart` | 3 | Kalır | Ortalanmış boş durum, kutu içeriğe göre büyük |
| `product/widget/image/custom_image_with_view_dialog.dart` | 1 | Kalır | Varsayılan görsel yüksekliği |
| `product/widget/mosaic_page/view/widget/mosaic_collapsing_header.dart` | 1 | Kalır | Extent içerikten ölçülür |
| `product/widget/sheet/general_error_sheet.dart` | 2 | Kalır | `mainAxisSize.min` sheet'te ikon |
| `product/widget/sheet/in_app_web_page_sheet.dart` | 1 | Mobil | Web sayfayı yeni sekmede açar |
| `product/widget/sheet/town_category_sheet.dart` | 2 | Kalır | 640px sheet'e sığar |
| `product/widget/skeleton/skeleton_list.dart` | 1 | Kalır | İskelet bloğu |
| `product/widget/spacer/dynamic_vertical_spacer.dart` | 1 | Kalır | Çağıranı yok |
| `product/widget/speed_dial/custom_speed_dial.dart (yükseklik)` | 1 | Kalır | İçerik `FittedBox` ile küçülür |
| `sub_feature/main_tab/mixin/main_tab_view_mixin.dart` | 1 | Kalır | Kaydırma eşiği, boyut değil |

Toplam 64: 13 düzeltildi, 45 kalır, 6 mobil.

## CI koruması

[check_dynamic_sizes.sh](../scripts/check_dynamic_sizes.sh) sayı tabandan **farklıysa** düşer:
artış yasaktır, azaltan da aynı PR'da `BASELINE`'ı indirir. Taban **62**.

**Saydığı:** `lib/` altındaki `.dart` dosyalarında `dynamicWidth(`, `dynamicHeight(`,
`webCappedWidth(`, `webFlooredHeight(`
çağrıları (helper dosyası hariç, `//` ile başlayan satırlar atlanır). Sınırlanan
kullanımlar sayıda kalır, böylece helper'lar yeni kod için kaçış yolu olmaz.

64'ten 62'ye iniş `sheet_gap_divider`'dandır: iki kullanım kaldırılmadı, `LayoutBuilder`
içine taşındı. Mobilde hâlâ ekran genişliğinin oranıdır, yalnızca artık sayılmıyor.

**Saymadığı:** elle yazılan viewport oranları (`MediaQuery.sizeOf(context).height * f`,
`context.sized.height * f` ve benzerleri). Bunlar §6 yasağının ruhuna aykırıdır ama CI
yakalamaz, review'da bakılır. Bu denetimin **kapsamında da değildi**; mevcut örnekler:

| Dosya (`lib/` altında) | Oran |
|---|---|
| `features/main/home/view/widget/home_place_area.dart` | yükseklik × 0.24 (`mainAxisExtent`) |
| `features/sub_feature/favorite/view/widget/favorite_list_builder.dart` | yükseklik × 0.21 (`mainAxisExtent`) |
| `features/main/home/view/widget/place_filter_sheet.dart` | yükseklik × 0.92 |
| `features/place_detail/view/widget/place_address_card.dart` | yükseklik × 0.18 |
| `product/widget/dialog/pdf_preview_dialog.dart` | yükseklik × 0.6 |
| `product/widget/sheet/detail_sheet.dart` | yükseklik × `_maxHeightFactor` |
| `product/widget/spacer/dynamic_horizontal_spacer.dart` | genişlik × yüzde |

### Liste ızgaraları taşma ölçümü

`home_place_area` ve `favorite_list_builder`, etkinlik ızgarasıyla aynı kalıpta olduğu
için `GeneralPlaceGridCard` web kapsamında (`WebLayoutScope`), gerçek fontlarla, uzun ad
ve puan satırıyla (gövde 71px) çizildi. Favori düğmesi kapatıldı; görselin üstünde
durduğu için yüksekliği etkilemez. **Hiçbiri taşmıyor; `lib/` değiştirilmedi.**

| Kart boyutu | Ana sayfa hücresi (× 0.24) | Favori hücresi (× 0.21) | Taşma |
|---|---|---|---|
| 320×568 | 136px | 119px | yok |
| 390×844 | 203px | 177px | yok |
| 720×450 | 108px | 95px | yok |
| 768×552 (1440×600 pencere) | 132px | 116px | yok |

Ana sayfa ızgarası ancak ~370px'in altındaki yükseklikte taşıyor (360px'te 0.6px,
340px'te 5.4px); favori ızgarası 340px'te hâlâ sığıyor. 720×450'de taşma olmasa da
görsel alanı yaklaşık 20px'e iniyor ve üzerindeki etiketler sıkışıyor.

## Bilinen sınır

Etkinlik kartı 320×568 mobil ekranda oran nedeniyle testte 2.6px taşıyor; `group_card`
da aynı tür sıkışmaya açık (testle ölçülmedi). Mobil görünüm bu işte değiştirilmedi.
