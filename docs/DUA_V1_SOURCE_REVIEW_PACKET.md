# Dua V1: Kur’an kaynaklı dört ilk aday

**Durum: inceleme bekliyor (2026-12-14).** Bu belge yalnız inceleme
referansıdır; çeviri/metin içermez ve uygulama, kart, widget, bildirim veya
paylaşım verisi olarak okunmaz. Ayet adresinin doğrulanması ilmî/dil onayı değildir.

| Aday adresi | İncelenecek bağlam | İngilizce 1.0.19 → 1.0.22 |
|---|---|---|
| 2:201 | Önceki ayetle birlikte (2:200–202); dua ile anlatı girişinin ayrımı | Meal ve dipnot değişti |
| 7:23 | 7:19–25; ayetteki konuşmacılar ve tövbe bağlamı | Meal ve dipnotta fark yok |
| 14:41 | 14:35–41; dua akışı ve konuşmacı | Meal ve dipnotta fark yok |
| 23:118 | 23:115–118; ayetin başındaki emir ile dua sözünün ayrımı | Meal değişti |

## Kanıt ve sürüm

- Dört adresin tamamı depo içindeki 6.236 ayetlik Tanzil Uthmani 1.1 ve
  iki QuranEnc meal varlığında bulundu. Arapça manifest SHA-256:
  `bf4f57b968d03f4131c070b1e285da9be0e0a108a21c910e872801ca273312c8`.
  [Tanzil kaynak ve aynen koruma şartı](https://tanzil.net/docs/Text_License).
- [Türkçe Rowad](https://quranenc.com/tr/browse/turkish_rwwad) 1.0.4,
  SHA-256 `a0c001b1e690cc022351d55b9951a7410fde4a6266638766c553fa91f401b1b7`.
- [İngilizce Rowwad](https://quranenc.com/en/browse/english_rwwad) depoda
  1.0.19; bu tablodaki değişiklik işaretleri, resmi 1.0.22
  CSV'sinden oluşturulan canonical kayıtlara karşı text/dipnot alanlarının
  ayrı ayrı bire bir karşılaştırmasına dayanır. 1.0.22 henüz paketlenmedi.
- Yeniden kullanımda [meal kaynak kararı](MEAL_SOURCE_DECISION.md) geçerli.
  Bağlam veya dua cümlesinin tek başına gösterimi lisans açısından
  doğrulanmazsa meal kısaltılmaz: tam ayete yönlendirme tercih edilir.
  Ayet dışı açıklama, ilişkilendirilen metinden görsel olarak ayrı tutulur.

## Yayına geçiş ön koşulları

1. Dinî inceleme: Kur’an kaynak türü, ayet, bağlam ve sunum sınırları
   gözden geçirilir. Bu liste belirli zaman, tekrar adedi veya ibadet
   üstünlüğü önermez.
2. Her aday için ayrı TR, EN ve AR dil incelemesi: doğru kaynak, uygun sürüm,
   aktarım, bağlam, etiket ve atıf. Yeni meal sürümüyle içerik değişirse
   eski onay taşınmaz.
3. Gerçek inceleme kanıtları exact `duaId + contentVersion` ile kaydedilir.
   Yalnız `DuaDatasetReviewGate` ve mevcut lisans/paketleme kontrolleri
   birlikte geçtiğinde kütüphane/günlük içerik için kullanılabilir.
