# Görüldü ASO planı

30 Kasım 2026. Uygulama yalnızca Türkiye App Store'unda yayında.

## Durum

Türkiye mağazasında arama sonuçları (ilk 25 sonuç, 30 Kasım):

| Arama | Görüldü'nün sırası | İlk sıradaki |
| --- | --- | --- |
| görüldü | 2 | SEEN - MCF |
| whatsapp istatistik | 17 | NARYA: Chat Wrapped & Recap (2.361 puan) |
| sohbet analizi | yok | NARYA (2.361 puan) |
| sohbet istatistikleri | yok | NARYA, WaRecap (606), XLoger (412) |
| whatsapp analiz | yok | NARYA |
| whatsapp wrapped | yok | NARYA |
| mesaj analizi | yok | Peersona (152), Aynen AI (417) |
| kim çok yazıyor | yok | 2 sonuç var, ikisi de neredeyse puansız |

Sonuçlar:

- **Kategori kalabalık.** NARYA, WaRecap, XLoger ve Aynen AI yüzlerce, binlerce puanla önde. Sıralamayı belirleyen ilk şey indirme ve puan; metin ikinci sırada.
- **Uygulama yeni.** Başlığında "Sohbet Analizi" olduğu hâlde o aramada çıkmıyor. Yeni uygulamaların dizine girmesi 1-2 gün sürebilir; tablo birkaç gün sonra yeniden çekilmeli.
- **Uygulama puan istemiyor.** Kodda `requestReview` yok. Rakiplerle aradaki en büyük fark bu ve en ucuz düzeltme bu.

## Hemen yapılan

Tanıtım metni (incelemesiz değişir, aramaya girmez, sayfaya gelenin indirmesini etkiler):

> Grubun Görüldü Kralı kim? WhatsApp sohbetini yükle; kim çok yazıyor, kim geç dönüyor, kim gece uyumuyor, kart kart gör ve gruba at. Sohbet dosyan telefonunda kalır.

## 1.0.1 ile gidecekler

Başlık, alt başlık ve anahtar kelimeler yalnızca yeni bir sürümle değişir.

### Türkçe

| Alan | Şimdi | Öneri | Uzunluk |
| --- | --- | --- | --- |
| Başlık | Görüldü: Sohbet Analizi | Görüldü: Mesaj, Sohbet Analizi | 30/30 |
| Alt başlık | Karne, sıralama, istatistik | Grup istatistiği, en çok yazan | 30/30 |
| Anahtar kelimeler | whatsapp,grup,mesaj,gece,cevap,ödül,yarış,wrapped,arkadaş,alıntı,hızlı,kelime,chat,rapor,saat,emoji | wrapped,recap,sayaç,arkadaş,kim,yazıyor,cevap,süre,sıralama,karne,özet,kelime,gece,rapor,grubu,chat | 99/100 |

Neden:

- **Apple kelimeleri başlık, alt başlık ve anahtar kelimeler arasında birleştirir.** "mesaj" ve "grup" başlığa ve alt başlığa geçtiği için anahtar kelimelerden çıktı; aynı kelimeyi iki yere yazmak yer israfı.
- **"whatsapp" anahtar kelimelerden çıktı.** Apple'ın 2.3.7 kuralı başka bir şirketin markasını anahtar kelimede kullanmayı yasaklıyor; ilk sürüm geçti ama güncellemede ret sebebi olabilir. Bedeli: "whatsapp analiz" aramalarında görünmek zorlaşır. Açıklama ve tanıtım metninde "WhatsApp sohbeti" demek serbest.
- **Düşük niyetli kelimeler çıktı:** ödül, yarış, alıntı, saat, emoji. Kimse bunlarla bu tür uygulama aramıyor.
- **"kim" ve "yazıyor" eklendi.** "en çok" alt başlıkta olduğu için "kim çok yazıyor", "en çok kim yazıyor" gibi aramalar birleşir; bu aramada rakip neredeyse yok.

### İngilizce (Birleşik Krallık)

Apple'ın tablosu Türkiye'de İngilizce (Birleşik Krallık) listesini de gösteriyor. Bu ikinci bir 100 karakterlik anahtar kelime alanı demek. Bunun Türkiye aramalarına sayıldığını kesin doğrulamadım; deneyip iki hafta sonra arama sırasına bakmak gerekir.

| Alan | Öneri | Uzunluk |
| --- | --- | --- |
| Başlık | Görüldü: Group Chat Stats | 25/30 |
| Alt başlık | Who texts most, who's fastest | 29/30 |
| Anahtar kelimeler | analyzer,analysis,wrapped,recap,message,counter,statistics,friends,report,insights,texting | 90/100 |

Uygulama zaten İngilizce olduğu için bu listenin açıklaması ve ekran görüntüleri de İngilizce yazılabilir.

### Uygulama içi puan isteği

Kullanıcı karnenin son kartına ulaştığında ya da bir kartı paylaştıktan sonra `requestReview` çağrılır. Apple bunu yılda en fazla üç kez gösterir; kötü anda (hata, paywall) asla çağrılmaz.

## Mağaza dışı

ASO bu kategoride tek başına yetmez; rakipler indirme ve puanla önde. Asıl büyüme paylaşılan kartlardan gelir:

- **Kartlar zaten mağaza bağlantısı taşıyor** (`Features/Share/StoreLink.swift`). Bağlantı ülkesiz (`apps.apple.com/app/id…`); Türkiye dışındaki biri tıklarsa "bu ülkede yok" görür.
- **TikTok ve Reels:** örnek karneyle (sentetik "Lise Tayfa") ekran kaydı videoları. En ucuz, en hızlı test.
- **Apple Search Ads:** "sohbet analizi", "whatsapp istatistik", "kim çok yazıyor" kelimelerinde Türkiye'de tıklama ucuz olabilir. Para harcadığı için senin kararın.

## Ölçüm

İki hafta sonra aynı arama tablosu yeniden çekilir; App Store Connect'te "Ürün Sayfası Görüntüleme → İndirme" oranına bakılır.

## 1.0.2 (5 Aralık 2026)

Arama sırası (Türkiye, ilk 50): görüldü 2, kim çok yazıyor 3, mesaj sayacı 6, en çok yazan 1, sohbet analizi 25, chat analizi 29, mesaj analizi 43. "whatsapp istatistik" 1.0.1'de 17'den listeden çıktı: "whatsapp" anahtar kelimelerden çıkarılınca en çok aranan sorgular kaybedildi.

| Alan | 1.0.1 | 1.0.2 |
| --- | --- | --- |
| Alt başlık | Grup istatistiği, en çok yazan | Kim çok yazar? Grup istatistik |
| Anahtar kelimeler | wrapped,recap,sayaç,arkadaş,kim,yazıyor,cevap,süre,sıralama,karne,özet,kelime,gece,rapor,grubu,chat | whatsapp,analiz,wrapped,recap,sayacı,arkadaş,cevap,karne,yazıyor,yazan,chat,özet,rapor,sıralama |
| İngilizce anahtar kelimeler | analyzer,…,texting | whatsapp,analyzer,…,texting |

- **"whatsapp" geri eklendi.** 2.3.7 ret riski bilerek alındı; ret gelirse yalnızca bu kelime çıkarılıp yeniden gönderilir.
- **"istatistik" ekli değil, yalın.** Apple Türkçe ekleri çözmüyor; "istatistiği" "grup istatistik" aramasına sayılmıyordu.
- Açıklama ve tanıtım metni yeniden yazıldı: `docs/magaza-metni.md`.
