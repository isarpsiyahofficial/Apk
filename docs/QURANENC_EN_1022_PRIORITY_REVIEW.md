# İngilizce meal 1.0.22: Öncelikli inceleme listesi

**Durum: inceleme bekliyor. Paketli çeviri değişmedi.**

Günün Ayeti ekranındaki 25 ayetten **13**, dört dua adayından **2**
tanesinde İngilizce meal veya dipnot farklı. İlk inceleme 29 ayrı ayeti kapsar;
tüm mealin doğrulaması veya dinî/dil onayı değildir.

- Tam veri: 114 sure, 6.236 ayet. 3.027 meal alanı, 2.124 dipnot alanı, toplam
  **3.036** farklı ayet kaydı. Türkçe sürüm 1.0.4; bu karşılaştırma İngilizce.
- Paketli 1.0.19 SHA-256: `24c81ccfa5818e417b96f3b457955d34308a95d006a65c894ac69eaba580a3c0`.
- [Resmî 1.0.22 CSV](https://quranenc.com/downloads/csv/english_rwwad_v1.0.22-csv.1.csv) yeniden indirildi ve karşılaştırıldı. Alanlar değiştirilmeden elde edilen canonical SHA-256: `2d1d9df5f3c39253df42d8baba18827be3ed7994182358a8d322437fd3dadba2`.
- Yeni hash [canlı meal işindeki](https://github.com/isarpsiyahofficial/Apk/actions/runs/49249592529/job/151516032263) hash ile aynı. [Yeşil Android derlemesi](https://github.com/isarpsiyahofficial/Apk/actions/runs/49249592714/job/151516033316) eski 1.0.19 paketledi.

| Kullanım | Ayet | İngilizce meal | İngilizce dipnot |
| --- | --- | --- | --- |
| Günün Ayeti | 1:5 | Aynı | Aynı |
| Günün Ayeti | 2:152 | Değişti | Değişti |
| Günün Ayeti | 2:153 | Değişti | Değişti |
| Günün Ayeti | 2:186 | Değişti | Değişti |
| Günün Ayeti | 2:286 | Değişti | Değişti |
| Günün Ayeti | 3:139 | Aynı | Aynı |
| Günün Ayeti | 3:159 | Değişti | Değişti |
| Günün Ayeti | 3:200 | Değişti | Değişti |
| Günün Ayeti | 8:46 | Aynı | Aynı |
| Günün Ayeti | 9:51 | Aynı | Aynı |
| Günün Ayeti | 12:87 | Değişti | Değişti |
| Günün Ayeti | 13:28 | Aynı | Aynı |
| Günün Ayeti | 14:7 | Aynı | Aynı |
| Günün Ayeti | 16:97 | Değişti | Değişti |
| Günün Ayeti | 20:46 | Aynı | Aynı |
| Günün Ayeti | 21:87 | Değişti | Değişti |
| Günün Ayeti | 29:69 | Değişti | Değişti |
| Günün Ayeti | 33:3 | Aynı | Aynı |
| Günün Ayeti | 39:53 | Değişti | Değişti |
| Günün Ayeti | 40:60 | Aynı | Aynı |
| Günün Ayeti | 41:34 | Değişti | Aynı |
| Günün Ayeti | 65:3 | Aynı | Aynı |
| Günün Ayeti | 93:5 | Aynı | Aynı |
| Günün Ayeti | 94:5 | Değişti | Değişti |
| Günün Ayeti | 94:6 | Aynı | Aynı |
| Dua adayı | 2:201 | Değişti | Değişti |
| Dua adayı | 7:23 | Aynı | Aynı |
| Dua adayı | 14:41 | Aynı | Aynı |
| Dua adayı | 23:118 | Değişti | Aynı |

## İnceleme sırası

1. İlk olarak değişen satırları aç. Depodaki 1.0.19 ve resmî CSV'deki 1.0.22
   kayıtlarını aynı sure/ayet adresinden karşılaştır. Meal ve dipnot ayrı
   değerlendirilir; varsa dipnot bağlantısı, bağlam, Bugün görünümü ve
   bildirim önizlemesini de kontrol et.
2. Dua adayları için [ayrı kaynak incelemesini](DUA_V1_SOURCE_REVIEW_PACKET.md)
   ve dinî + TR/EN/AR dil onaylarını sürdür. Değişmemiş alan, onay demek değildir.
3. Öncelikli çalışmanın ardından tüm 3.036 değişen kaydın fark incelemesini
   bitir. Sonra tam resmî dosya, görünür kaynak/sürüm ve exact hash aynı
   değişiklikte doğrulanır. [Meal kaynak kararı](MEAL_SOURCE_DECISION.md)
   ve paket denetimi gevşetilmez.
