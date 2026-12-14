# Günün Ayeti bildirimi: fiziksel Android doğrulaması

**Durum: uygulanmadı, fiziksel Android cihaz bağlı değil.** Test için
geçerli commit'e ait Android doğrulama APK'sı ve test cihazı gerekir.
Önceki İngilizce meal içeren CI APK'sı mağaza paketi değildir.

## Kanıt

Her satır için Android sürümü, cihaz modeli, uygulama sürümü ve Git commit'i,
bildirim izni, saat dilimi, beklenen yerel tarih/saat, gerçek teslim zamanı ve
bildirimde/ekranda görülen sure–ayet adresini kaydet. Android bildirimi
dakikası kesin alarm olarak planlanmaz; gecikmeyi ölç, sonucu örtme.

| Senaryo | Geçme ölçütü |
| --- | --- |
| İlk açılış ve izin | Kendiliğinden sistem izni istemez. Açık tercih/izin sonrası kurulur; red sonrası normal kullanım sürer. |
| Ekran kilitli, uygulama arka planda | Ayet bildirimi gelir. Normal şekilde arka plana alma ile Android ayarlarındaki zorla durdurmayı birbirine karıştırma. |
| Dokunma | Gösterilen sure ve ayet tam olarak açılır. İlgili çevrimiçi/çevrimdışı erişim kuralı bozulmaz. |
| Ertesi gün, yeniden açmadan | İkinci bildirim gelir; farklı günün doğru ayetine gider. |
| Telefonu yeniden başlatma | Yeniden başlatma ve kilit açma sonrası planlı bildirim bir kez gelir. |
| Ayarlardan kapatma | Sonraki ayet bildirimleri iptal olur; diğer bildirim türleri etkilenmez. |
| 14 → 15. planlı teslim | Uygulamayı açmadan 14. ve 15. günü ayrı kaydet. Mevcut 14 tarihli kuyruk için 15. gün yeni teslim beklenmez; bu ürün sınırıdır. |

15. teslim senaryosu için cihaz saatini değiştirerek alınan hızlı denemeyi
yalnız tanı amaçlı etiketle; gerçek arka plan 15 günlük kanıt yerine sayma.
Uygulamayı açmadan 14 günden uzun bildirim şartsa yayın öncesi çözüm gerekir.
Olası bir seçenek, eski ayeti tekrar eden bildirim yerine o günün kartını
açan tekrarlı genel hatırlatmadır; ürün davranışını değiştirir ve ayrıca
cihazda doğrulanmalıdır.
