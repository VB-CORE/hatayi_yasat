# Esnaf Paneli — Manuel Test Senaryoları

> Geçici doküman. Emülatör üzerinde elle test için; iş bitince silinebilir.
> Sondaki **Web geçişi — mobil regresyon** bölümü kalıcıdır (WEB-44, #517), silinmez.

Beklenen değerler `mobile-emulator-kit/seed_merchant.mjs` verisine göre birebir yazıldı.

## Hazırlık

```bash
kill 92998                                    # port 3000'i tutan eski emülatör (varsa)
cd mobile-emulator-kit && ./start-emulator.sh
node seed_merchant.mjs                        # ikinci terminal
cd .. && flutter run
```

Hesaplar (şifre hepsinde `123456`):

| Hesap | Rol |
|---|---|
| `merchant@hatay.test` | Onaylı esnaf — Künefeci Saim Usta'nın sahibi |
| `other@hatay.test` | Başka mekanın (Antakya Kahvaltı Evi) sahibi |
| `ayse@ / mehmet@ / zeynep@hatay.test` | Yorum bırakmış ziyaretçiler |
| `admin@hatay.test` | `adminList/config` içinde |

Emülatör UI: http://localhost:3002 · Auth 3000 · Firestore 3004 · Storage 3005

---

## A · Erişim ve yetki

| # | Adım | Beklenen |
|---|---|---|
| A1 | `merchant@hatay.test` ile gir → Profil | "Esnaf Panelim" bannerı **Onaylandı** durumunda görünür |
| A2 | Bannera bas | Esnaf Paneli açılır, alt menüde 4 sekme: Panel / Yorumlar / Vitrin / Mekan |
| A3 | Çıkış yap, `ayse@hatay.test` ile gir → Profil | Banner "başvuru yap" halinde; panele erişilemez |
| A4 | `other@hatay.test` ile gir → panele gir | **Antakya Kahvaltı Evi** açılır — Künefeci Saim Usta'nın verisi görünmemeli |
| A5 | Emülatör UI'dan `approvedApplications/store_kunefeci_saim.ownerId` değerini `uid_baska` yap, paneli yeniden aç | "Bu panele erişim yetkiniz yok" ekranı. **Sonra değeri `uid_merchant`'a geri al** |

## B · Panel özeti

| # | Adım | Beklenen |
|---|---|---|
| B1 | Panel sekmesi | Başlık "Künefeci Saim Usta", kategori "Tatlıcı", yeşil **Onaylı** rozeti, ★ 4.0 |
| B2 | Özet kartları | Görüntülenme **1248** · Puan **4.0** · Yorum **3** |
| B3 | Yönet listesi | "Yorumları yönet" satırında **2** rozeti + "2 yorum yanıtı bekliyor" |
| B4 | "İndirim kuponları" satırına bas | İndirim Kuponları sayfası açılır (Aktif 1 / Pasif 1) |

## C · Yorum yönetimi ve yanıt

| # | Adım | Beklenen |
|---|---|---|
| C1 | Yorumlar sekmesi | Varsayılan filtre "Yanıt bekleyen (2)"; Ayşe ve Mehmet listelenir |
| C2 | "Tümü (3)" | Zeynep de gelir, altında gri "Senin yanıtın" bloğu var |
| C3 | "Yanıtlandı (1)" | Sadece Zeynep |
| C4 | Ayşe'nin yorumunda **Yanıtla** → metin yaz → Yanıtla | "Yanıtın yayınlandı", kart "Yanıtlandı" olur, filtre sayıları 1/3/2'ye döner |
| C5 | Panel sekmesine dön | Rozet **1**, alt menüdeki Yorumlar rozeti de 1 |
| C6 | Zeynep'in kartında **Yanıtı kaldır** → Eminim | "Yanıtın kaldırıldı"; yorum ve 3★ puanı yerinde kalır, kart tekrar "Yanıt bekliyor" |
| C7 | Çıkış → `ayse@hatay.test` → mekana git → Yorumlar sekmesi | Kendi yorumunun altında **İşletme yanıtı** bloğu görünür (C4'te yazdığın metin) |
| C8 | Ayşe kendi yorumunu sil (⋮ → Sil) | Yorum listeden kalkar, esnafın yanıtı da onunla birlikte gider |

## D · Mekan bilgisi düzenleme

| # | Adım | Beklenen |
|---|---|---|
| D1 | Mekan sekmesi | 3 fotoğraf, ilkinde **Kapak** etiketi; ad/kategori/açıklama/telefon/adres/saatler dolu gelir |
| D2 | Mekan adını "Künefeci Saim Usta 1949" yap → Kaydet | "Mekan bilgileri güncellendi"; Panel sekmesindeki başlık da değişir |
| D3 | Kategoriyi "Kahvaltı" seç → Kaydet | Panel başlığındaki kategori değişir |
| D4 | Fotoğraf ekle (+) ve bir tanesini sil → Kaydet | Kaydedilir; mekan detayında galeri güncellenir |
| D5 | Tüm fotoğrafları sil → Kaydet | "En az bir fotoğraf gerekli." — kayıt yapılmaz |
| D6 | Açıklamayı boşalt → Kaydet | Alan altında doğrulama hatası, kayıt yapılmaz |
| D7 | **Yorumlara açık** anahtarını kapat → Kaydet → mekan detayı | Yorum listesi ve "Yorum ekle" butonu hiç görünmez. Sonra tekrar aç |

## E · Vitrin (kampanya / duyuru / etkinlik)

| # | Adım | Beklenen |
|---|---|---|
| E1 | Vitrin sekmesi | 3 kart: Künefe Festivali İndirimi · Bayramda çalışma saatleri · Künefe atölyesi (sonuncusu **Pasif**) |
| E2 | En alttaki kartı sürükleyip en üste taşı | Sıra anında değişir |
| E3 | Emülatörü Ctrl+C ile kapat → `./start-emulator.sh` → uygulamayı aç | Sıra **korunmuş** olmalı (kalıcılık) |
| E4 | **Önizleme** | Sadece yayındaki 2 kart, ziyaretçi görünümüyle. Pasif atölye kartı **görünmemeli** |
| E5 | **+** → tür "Duyuru", başlık/açıklama, görsel ekle, Yayınla | Liste başına eklenir, "Vitrin güncellendi" |
| E6 | Bitiş tarihi **dün** olan bir modül oluştur → Önizleme | Editörde görünür, önizlemede görünmez |
| E7 | Bir kartın anahtarını kapat | "Pasif" yazısına döner, önizlemeden düşer |
| E8 | Bir kartı sil → Eminim | Listeden kalkar |
| E9 | Ana akış → Künefeci Saim Usta → Hakkında | **Kampanya ve duyurular** bölümü en üstte, yayındaki kartlar aynı sırada |
| E10 | Tüm modülleri pasifleştir → mekan detayı | Bölüm tamamen kaybolur (boş başlık kalmaz) |

## F · Kuponlar

| # | Adım | Beklenen |
|---|---|---|
| F1 | Panel > İndirim kuponları | **Aktif (1)**: Künefe %20 · **Pasif (1)**: Kış kampanyası %10 |
| F2 | Aktif kupondaki ✎ ikonu | Form "Kuponu Düzenle" başlığıyla, alanlar dolu açılır |
| F3 | Oranı %30 yap → Kaydet | "Kupon güncellendi", kartta %30 |
| F4 | Limiti boşalt → Kaydet | Kullanım satırı "4 Kullanıldı" (limitsiz) olur |
| F5 | **+ Yeni** ile kupon oluştur | Aktif listeye eklenir |
| F6 | Pasif sekmesindeki kupon | **Kullandır** butonu görünmez (süresi geçmiş kupon kullandırılamaz) |

## G · QR ile kullandırma

Okutmak için ikinci cihaz şart değil: `hatayiyasat://user/uid_ayse` veya `hatayiyasat://user/uid_mehmet` metnini herhangi bir QR üreticiyle ekranda oluşturup kameraya gösterebilirsin. Gerçek akış için ikinci cihazda `ayse@hatay.test` ile girip Profil > QR sayfasını aç.

| # | Adım | Beklenen |
|---|---|---|
| G1 | Aktif kuponda **Kullandır** | Kamera açılır, altta "Kullanıcının QR kodunu kameraya gösterin" |
| G2 | **Mehmet**'in QR'ını okut | Yeşil **Kupon tanımlandı**; geri dönünce kullanım sayısı 4 → **5** |
| G3 | "Yeni QR okut" → aynı QR'ı tekrar okut | Kırmızı **Hakkı dolu** + kullanım tarihi; sayaç artmaz |
| G4 | **Ayşe**'nin QR'ını okut | Doğrudan **Hakkı dolu** (seed'de 2 gün önce kullanmış) |
| G5 | Rastgele bir QR okut (ör. bir web sitesi QR'ı) | "Bu QR bir kullanıcı kodu değil." |
| G6 | Emülatör UI'dan kuponun `usageLimit`'ini `usageCount` ile eşitle → Kullandır | "Kuponun kullanım limiti dolmuş." |
| G7 | `other@hatay.test` ile gir, kendi kuponunu oluştur, Mehmet'in QR'ını okut | Çalışır — kuponlar mekan bazında bağımsız |

## H · Güvenlik

17'si otomatik test edildi:

```bash
cd mobile-emulator-kit/rules-test && npm install && ./run.sh
```

Elle doğrulamak istersen (Emülatör UI'da `merchant@hatay.test` oturumuyla):

- `approvedApplications/store_kunefeci_saim.isApproved` → false yapma **reddedilir**
- `.ownerId` başkasına devretme **reddedilir**
- Başka mekanın (`store_antakya_kahvalti`) herhangi bir alanı **yazılamaz**
- `votes/uid_zeynep.score` değiştirme **reddedilir** (sadece `merchantReply` yazılabilir)
- `coupons/coupon_kunefe_20/redemptions/uid_ayse` ikinci kez oluşturma **reddedilir**

---

## Kapsam dışı (eksik değil, bilerek yapılmadı)

- Dashboard'da **favori sayısı ve haftalık grafik yok** — sunucuda karşılığı yok, mock veri konmadı.
- Fotoğraflarda **sürükle-bırak sıralama yok** — kapağı değiştirmek için silip yeniden ekle.
- Kampanyanın **kullanıcı tarafındaki QR gösterimi** ayrı iş.
- Dart tarafında **unit test yok** (kurallar test edildi).

---

# Web geçişi — mobil regresyon

Web geçişi PR'larında ve her epic sonunda **gerçek telefonda** yapılır. CI yalnızca
`flutter analyze`, `flutter test` ve web build'i koşar; aşağıdakilerin hiçbirini görmez.
`9.0.0` sonrası nelerin değiştiği ve hangi adımların neden riskli olduğu:
[docs/mobile_regression_9.0.0_main.md](docs/mobile_regression_9.0.0_main.md).

## Hazırlık

- Bir Android ve bir iOS **gerçek cihaz** (Apple girişi ve push simülatörde doğrulanmış sayılmaz).
- Gerçek Firebase projesine (`savehatay`) bağlı build. Yukarıdaki emülatör hesapları burada geçmez.
- Mağazadaki `9.0.0` kurulu bir cihazda **üzerine güncelleme** de denenir (oturum, favoriler, ayarlar).
- Test için Google ve Apple hesabı; esnaf başvurusu olmayan bir hesap ve onaylı mekan sahibi bir hesap.
- **Dikkat:** bu adımlar canlı veriye yazar. Başvuru, proje talebi ve vitrin kartlarında adı
  `TEST` ile başlat, sonra admin panelinden reddet / sil.

## L · Giriş (Google / Apple)

| # | Ön koşul | Adım | Beklenen |
|---|---|---|---|
| L1 | Temiz kurulum | Uygulamayı aç, tanıtım ekranlarını geç | Giriş ekranı gelir; iOS'ta Google + Apple, Android'de yalnızca Google butonu |
| L2 | Küçük ekranlı telefon ve (varsa) tablet | Giriş ekranını TR ve EN dilinde kontrol et | Buton metinleri kesilmiyor; tablette içerik ortada, sınırlı genişlikte |
| L3 | Çıkış yapılmış | **Google ile devam et** → hesap seç | Ana sayfa açılır; Profil'de ad ve e-posta görünür |
| L4 | Çıkış yapılmış, iOS | **Apple ile devam et** | Ana sayfa açılır; Profil dolu gelir |
| L5 | Çıkış yapılmış | Hesap seçme penceresini kapat | Giriş ekranında kalır, hata mesajı çıkmaz |
| L6 | Uçak modu | Google ile dene | İnternet uyarısı; uygulama kilitlenmez |
| L7 | Çıkış yapılmış | **Misafir olarak devam et** → + menüsü → **Yeni Proje Talebi** | Giriş ekranı açılır; giriş yapınca proje talebi formuna döner |
| L8 | Giriş yapılmış | Uygulamayı tamamen kapatıp aç | Giriş ekranı gelmeden ana sayfa açılır, oturum korunur |
| L9 | Giriş yapılmış | Profil → **Çıkış Yap**, sonra Google ile tekrar gir | Çıkış yapılır; tekrar girişte hesap yeniden seçilebilir |
| L10 | Giriş yapılmış | Profil → Favorilerim / Kaydedilen Haberler / Reklamlar / Ayarlar / Geliştiriciler, her birinden **geri** | Her seferinde Profil sekmesine döner (uygulama kapanmaz, başka sekmeye atmaz) |
| L11 | `9.0.0` kurulu, giriş yapılmış, favori eklenmiş | Yeni build'i üzerine kur | Oturum, favoriler ve tema aynen durur; tanıtım ekranı tekrar gelmez |

## P · Fotoğraf yükleme

| # | Ön koşul | Adım | Beklenen |
|---|---|---|---|
| P1 | Giriş yapılmış | + menüsü → **Yeni Proje Talebi** → fotoğrafı galeriden seç → gönder | Yüklenir, başarı mesajı; izin / "unauthorized" hatası yok |
| P2 | Giriş yapılmış | Aynı adımda fotoğrafı **kamera** ile çek | İzin sorulur, fotoğraf forma gelir ve yüklenir |
| P3 | Fotoğraf izni reddedilmiş | Galeriden seçmeyi dene → izin penceresinde ayarlara git | Telefonun uygulama ayarları açılır |
| P4 | Giriş yapılmış | + menüsü → **Yeni Burs Talebi** → dosya ekle → gönder | Dosya yüklenir, başarı mesajı |
| P5 | Onaylı mekan sahibi | Esnaf Paneli → **Mekan** → fotoğraf ekle, birine dokun, birini sil → Kaydet | Ekleme, dokunma ve silme ayrı ayrı çalışır; kayıt sonrası galeri güncel |
| P6 | Onaylı mekan sahibi | Esnaf Paneli → **Vitrin** → yeni kart → **Görsel ekle** → Yayınla | Görsel yüklenir ve kartta görünür |
| P7 | Topluluk yetkisi olan hesap | Grup duvarına fotoğraflı gönderi at; yetki varsa **Grup Oluştur** kapak fotoğrafı ekle | İkisi de yüklenir ve görünür |

## M · Mekan başvurusu (Esnaf Başvurusu)

Kullanıcının gördüğü başvuru akışı budur: + menüsündeki **Yeni İşletme Talebi** ya da
Profil'deki "Mekanın var mı? Esnaf olarak başvur." kartı.

| # | Ön koşul | Adım | Beklenen |
|---|---|---|---|
| M1 | Çıkış yapılmış | + menüsü → **Yeni İşletme Talebi** | Giriş ekranı açılır |
| M2 | Başvurusu olmayan hesap | Profil kartından başvuruyu aç, boş halde **Devam et** | Adım ilerlemez; eksik alan ya da uyarı görünür |
| M3 | 〃 | **Firma** adımını doldur → **Devam et**; **Geri** ile dön | Girilen değerler durur |
| M4 | 〃 | **Görünüm & Konum**: fotoğraf ekle, haritadan konum seç, saatleri gir | Fotoğraflar ve konum formda görünür |
| M5 | 〃 | Açıklama (Firma) ve adres alanında klavyedeki onay tuşuna bas | Klavyenin onay tuşu **Devam et** gibi davranır: eksik varsa uyarır, tamsa sonraki adıma geçer |
| M6 | 〃, **Yetkili Bilgisi** adımı, yalnız Android (iOS telefon klavyesinde onay tuşu yok) | Aidiyet belgesi eksikken telefon alanında klavyedeki onay tuşuna bas | Başvuru **gönderilmez**, eksik alan gösterilir |
| M7 | Tüm adımlar dolu | **Başvuruyu Gönder**, gönderilirken tekrar ve **Geri**'ye bas | Tek başvuru oluşur; "İnceleniyor" ekranı açılır |
| M8 | Başvuru beklemede | Uygulamayı kapatıp aç → Profil kartı | "Başvurunuz inceleniyor"; kart durum ekranını açar |

## V · Esnaf vitrini

Emülatörde ayrıntılı senaryolar yukarıdaki **E · Vitrin** (E1–E10) ve **D4**'tedir.
(`mobile-emulator-kit` repoda yok; o bölümler için yerelde bulunması gerekir.)
Gerçek cihazda kısa tur:

| # | Ön koşul | Adım | Beklenen |
|---|---|---|---|
| V1 | Onaylı mekan sahibi | Profil → **Esnaf Panelim** → **Vitrin** | Mevcut kartlar listelenir |
| V2 | 〃 | Yeni **Duyuru** kartı: başlık, açıklama, görsel → **Yayınla** | "Vitrin güncellendi." ve kart listede |
| V3 | En az 2 kart | Kartı sürükleyip sırayı değiştir, paneli kapatıp aç | Sıra korunur |
| V4 | 〃 | **Önizleme** → **Düzenlemeye dön** | Yalnızca yayındaki kartlar; dönüş çalışır |
| V5 | Ziyaretçi | Mekan detayı → Hakkında | Yayındaki kartlar görünür; açıklama metni uzun basınca seçilebilir |
| V6 | Onaylı mekan sahibi | Panel → **İndirim kuponları** → geri | Kupon sayfası açılır, geri panele döner |
| V7 | V2'deki kart | Kartı sil | Listeden ve mekan detayından kalkar |

## N · Bildirimler

N4–N7 için data alanı olan bir FCM mesajı gerekir: mekan `id`, etkinlik `campaignId`,
haber `newsId`, duyuru `advertiseId`, bağlantı `id` + `link` (değer: ilgili belge id'si / URL).
Admin panelinin tek bir token'a gönderip gönderemediği bu repodan doğrulanmadı; olmazsa
Firebase Console → Messaging → "Send test message" ile token'a gönder.

| # | Ön koşul | Adım | Beklenen |
|---|---|---|---|
| N1 | Temiz kurulum | Ana sayfaya ilk kez gel | Sistem bildirim izni sorulur |
| N2 | İzin verilmiş | Profil → **Ayarlar** → Bildirim | Anahtar açık ve soluk (dokunulamaz) |
| N3 | 〃 | Telefon ayarlarından izni kapat, uygulamaya dön, anahtara dokun → onayla | Anahtar kapalı görünür; onay penceresinden sonra telefonun bildirim ayarları açılır, izni açıp dönünce anahtar açılır |
| N4 | İzin verilmiş, uygulama **açık** | Test cihazına bildirim gönder | Uygulama içi uyarı çıkar; **Aç** doğru detaya götürür |
| N5 | Uygulama **arka planda** | Bildirim gönder, dokun | Doğru detay açılır |
| N6 | Uygulama **tamamen kapalı** | Bildirim gönder, dokun | Splash → ana sayfa → doğru detay; splash'ta takılmaz |
| N7 | 〃 | Detaydan **geri** | Ana sayfaya döner |
| N8 | Okunmamış bildirim | Zil ikonu → listeden birine dokun → geri → **Tümü okundu** | Detay açılır; rozet ve uygulama ikonu sayacı sıfırlanır |

> N4–N6 canlı kullanıcılara da gidebilir. Toplu konu yerine yalnızca test cihazının
> token'ına gönder.

## Web duman testi

```bash
flutter run -d chrome                  # geliştirme
flutter run -d chrome --dart-define-from-file=.env   # haritalı (W8 için gerekli)
bash scripts/deploy_web.sh local       # release önizleme (deploy yok), http://localhost:5050
```

| # | Adım | Beklenen |
|---|---|---|
| W1 | Uygulamayı aç | Tanıtım ekranı **yok**; giriş ya da ana sayfa açılır |
| W2 | **Google ile devam et** | Popup açılır, giriş olur; Apple butonu **yok** |
| W3 | Bir mekan detayı aç → sayfayı yenile → geri | Detay yeniden yüklenir, geri çalışır |
| W4 | Pencereyi daralt / genişlet | Geniş ekranda kart + sidebar; sayfa sıfırlanmaz |
| W5 | Proje talebinde fotoğraf yükle | Foto seçilir, Cropper.js penceresinde kırpılır, talep gönderilince yüklenir |
| W6 | Giriş yap → burs başvurusu formu → 100 KB altında PDF seç → gönder | Başvuru gider; Storage'da `scholarship/` altında nesne oluşur, `ownerUid` metadata'sı ve `application/pdf` türü var |
| W7 | Burs ve esnaf başvurusu formlarında sınırın üstünde PDF seç (esnaf başvurusu gönderilmeden önce) | Dosya boyutu uyarısı (snackbar) çıkar, belge forma eklenmez |
| W8 | Başvurusu olmayan hesap → esnaf başvurusu → konumu haritadan seç → 1000 KB altında PDF seç → gönder | Başvuru gider; Storage'da `pending/` altında fotoğrafların yanında PDF nesnesi oluşur, `ownerUid` metadata'sı ve `application/pdf` türü var |

W8 için kök dizindeki `.env` dosyasında `MAPS_WEB_API_KEY` olmalı: yeni işletme
başvurusunda konum zorunludur ve anahtar yokken harita açılmaz. Başvuru gittikten
sonra hesap beklemeye geçer ve form bir daha açılmaz; bu yüzden W7 önce yapılır.

Web'de **bilerek** çalışmayanlar (hata sayılmaz):

- CLAUDE.md §9 tablosu: Crashlytics raporlama, FCM topic aboneliği, uygulama içi WebView
  (sayfa yeni sekmede açılır), uygulama içi PDF görüntüleme (belge yeni sekmede açılır),
  haritada "konumum" butonu; `MAPS_WEB_API_KEY` verilmediyse haritanın kendisi
  (yerine "Harita şu anda kullanılamıyor" görünür).
- Koddaki `_web` dosyaları: "Bizi Değerlendirin", uygulama ikonu rozeti, bildirim izni
  bölümü ve telefon ayarlarını açma, tanıtım ekranı.

## Maestro

CI'da koşmaz (emülatör / simülatör ister); epic sonunda elle çalıştırılır.

```bash
# iOS simülatör açık ve uygulama kurulu olmalı
flutter run -d <simulator_id>          # bir kez kur, sonra q
maestro test maestro/flows/regression/basic_test.yaml
```

| Akış | Maestro kapsıyor mu |
|---|---|
| Giriş (Google / Apple) | Hayır |
| Fotoğraf yükleme | Hayır |
| Mekan başvurusu | Hayır |
| Esnaf vitrini | Hayır |
| Bildirimler | Hayır |

Mevcut akışlar yalnızca açılış, tanıtım ekranı, splash, "Yenilikler" penceresi ve alt
menü geçişlerine bakar. Yani **beş akışın tamamı elle test edilir**.

Dosyalardan okunarak görülen sorunlar (burada çalıştırılmadı):

- `maestro/run_tests.sh` repoda olmayan akışlara işaret ediyor (`features/*`,
  `core/navigation.yaml`, `regression/full_app_test.yaml`).
- `regression/smoke_tests.yaml` `output.home.*` kullanıyor, `elements/common.js`
  yalnızca `output.common` tanımlıyor.
- `run_basic.sh` uygulama ve akış yollarını farklı klasörlere göre veriyor.
- `basic_test.yaml` giriş ekranını geçmiyor; giriş yapılmamış temiz kurulumda
  "Mekanlar!" adımında kalması beklenir.
