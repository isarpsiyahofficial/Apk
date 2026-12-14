# İslami Hayat: Android yayın öncesi teslim listesi

**Karar: mağaza yayınına hazır değil.** Bu kontrol listesi bir yükleme
talimatı veya yayın onayı değildir. GitHub'ın `android-release-verification`
çıktısı doğrulama amaçlıdır; Play için onaylı üretim paketi değildir.

## 1. PRO / reklam

- Flutter'daki mağaza adaptörü, satın alma/restore kuralları ve güvenli cache
  test edilebilir. Profildeki PRO sayfası bilgi amaçlıdır; uygulama içinden
  gerçek satın alma ve geri yükleme akışı bağlı değildir. Doğrulanmamış kullanıcıya
  PRO verilmiş sayılmaz, fiyat veya aktif tasarım kataloğu gösterilmez.
- Önce Play Console uygulama kaydında kesin Android application ID ve
  `islami_hayat_lifetime_pro` tek seferlik ürünü eşleştir. Ardından erişimi
  yalnız uygun test hesabıyla aç. [Play Billing test kurulumu](https://developer.android.com/google/play/billing/test/setup).
- Gerçek cihazda satın alma, iptal, gecikmeli/bekleyen ödeme (PRO açılmaz),
  onaylama, aynı hesapla yeniden kurulum/restore, önceki doğrulanmış PRO'nun
  uçak modunda açılması ve test satın alımı iade/iptali sonrası online
  yenileme kanıtı kaydet. [Tek seferlik ürün senaryoları](https://developer.android.com/google/play/billing/test/one-time);
  [repo billing matrisi](QA_T0358_BILLING_MATRIX.md).
- Doğrulama manifestindeki AdMob uygulama kimliği Google'ın örnek kimliğidir.
  Test hesabında yalnız test reklamı kullan. Üretim açılışında bu uygulamaya ait
  doğru AdMob kayıtları, gerçek reklam birimleri, consent ve veri akışı
  doğrulaması gerekir. Testte başarılı/iptal/no-fill ve PRO'da reklam çağrısının
  olmaması ayrı kanıtlanır. [AdMob test reklamları](https://developers.google.com/admob/flutter/test-ads).

## 2. Android paket ve cihaz kanıtı

- Doğrulanmış release kaynağı ve paket kimliğiyle AAB oluştur; Play'e yükleme
  için ilgili **upload key** ile imzala. Üretimde beklenen upload
  sertifikasının SHA-256 parmak iziyle AAB imzasını doğrula; AAB dosya hash'i
  farklı bir kontroldür. Özel anahtar/parola ChatGPT'ye veya depoya gönderilmez.
  [Android uygulama imzalama](https://developer.android.com/studio/publish/app-signing).
- Build SHA, application ID, sürüm/versiyon kodu, APK/AAB SHA-256 ve
  sertifika parmak izi kanıtını ayrı kaydet. CI emülatörünü fiziksel telefon
  testi olarak işaretleme.
- Telefon testinde ilk açılış TR/EN/AR, Android bildirim iznini reddetme,
  bildirim kurma/iptal ve cihaz yeniden başlatılınca yeniden kurulum, FREE
  çevrimdışı engeli, lisanslı görsellerle dört gerçek paylaşım denemesi ve
  kaynak metni/RTL görünümü kontrol edilir.

## 3. Mağaza ve diğer yayın engelleri

- Final gizlilik, şartlar ve kaynak bağlantılarının sahibi ile herkese açık
  sürümlerini doğrula. [Mevcut gizlilik taslağı](PRIVACY_POLICY_DRAFT.md) final
  değildir. Data safety ve reklam beyanlarını paketlenen SDK ve gerçek akış
  üzerinden doldur. [Play App content rehberi](https://support.google.com/googleplay/android-developer/answer/9859455).
- Son gerçek derlemeden TR/EN/AR ekran görüntüleri ve mağaza metnini hazırla.
  Hazır olmayan dua/tarih içeriklerini, 100 tasarımı, satın alma veya tamamen
  çevrimdışı FREE kullanımı mağazada varmış gibi anlatma.
- İngilizce QuranEnc 1.0.19 → 1.0.22 sürüm farkı, dinî/dil onayları ve paylaşım
  görsellerinin dosya bazlı yeniden kullanım kanıtı çözülmeden ilgili yayın
  kapıları açık kalır. Başarılı Android derlemesi bu kontrollerin yerine geçmez.
- Her test için cihaz/OS, uygulama sürümü ve Git commit'i, gözlenen davranış ve
  geçme/kalma durumunu kaydet; ekran görüntülerinde hesap veya işlem kimliği
  bırakma. Hazır olduğunda yalnız sahibi son yayın kararını verir.
