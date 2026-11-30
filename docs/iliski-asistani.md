# İlişki mesaj analizi ve cevap asistanı

Çalışma adı: **Ne Yazsam**. Durum: fikir, 29 Kasım 2026. Henüz kod yok.

## Tek cümle

Birebir sohbetini analiz edip ilişkinin karnesini çıkaran ve gelen mesaja Türkçe, doğal üç cevap öneren uygulama.

## Hangi anda açılır

1. **"Buna ne yazsam?"** Mesaj geldi, kullanıcı cevap yazamıyor. Ekran görüntüsünü ya da mesajı verir, 10 saniyede üç öneri alır. Günde birkaç kez tekrarlanan an budur; aboneliği taşıyan da bu.
2. **"Bu ilişki nereye gidiyor?"** Kullanıcı WhatsApp sohbetini dışa aktarır, kim daha çok yazıyor, kim önce yazıyor, ilgi ne zaman düştü görür. Seyrek ama paylaşılan an budur; yeni kullanıcıyı bu getirir.

İki an birbirini besler: karne merakla indirtir, cevap asistanı her gün geri getirir.

## İki mod

### Cevap

- **Girdi:** sohbet ekran görüntüsü, ya da yapıştırılan metin.
- **Ton seçimi:** samimi, esprili, flörtöz, mesafeli, net. Varsayılan: karşı tarafın tonuna uyan.
- **Çıktı:** üç kısa cevap, her biri tek dokunuşla kopyalanır. "Daha kısa", "daha cesur", "yeniden yaz" düğmeleri.
- **Bağlam:** kullanıcı isterse tek satır ekler ("iki haftadır konuşuyoruz", "dün tartıştık").
- **Türkçe farkı:** küçük harfle yazım, "ya", "valla", "aynen" gibi gündelik dil, emoji dozu, sen/siz ayrımı. Global uygulamaların çeviri kokan Türkçesi ana zayıflıkları.

### Analiz (ilişki karnesi)

Görüldü'nün birebir sohbete uyarlanmış hâli. Kartlar:

| Kart | Ne gösterir | Ücretsiz mi |
| --- | --- | --- |
| Kim daha çok yazıyor | Mesaj ve kelime payı | Evet |
| Kim önce yazıyor | Günün ilk mesajını atan, sohbeti başlatan | Evet |
| Cevap süresi | İki tarafın ortalaması ve zaman içindeki değişimi | Evet |
| İlgi grafiği | Aylara göre mesaj yoğunluğu, kırılma noktaları | Ücretli |
| Kim bitiriyor | Sohbeti cevapsız bırakan, "görüldü" bırakan | Ücretli |
| Dil | "Özür", "canım", "tamam" gibi kelimelerin dağılımı | Ücretli |
| Okuma | Yapay zekanın ilişki üzerine kısa yorumu | Ücretli |

Sayılar telefonda hesaplanır. Yorum bir teşhis ya da tavsiye değildir; eğlence amaçlı olduğu her kartta belli olur.

## Rakipler

"Türkiye'de rakibi yok" doğru değil; bu kategori kalabalık.

- **Karizma - AI Flört Asistanı:** App Store'da Türkçe adla yayında, abonelikli. En doğrudan rakip. Kalitesine ve Türkçesine henüz bakılmadı.
- **Rizz, Plug AI, WingmanX, Wing AI:** hepsi ekran görüntüsünden cevap öneriyor, global, İngilizce odaklı.
- **Gelir:** RizzGPT için üçüncü taraf bir izleyicide (TrustMRR) Haziran 2026'da aylık yaklaşık 200 bin dolar görünüyor; fiyatı haftalık 3,99, yıllık 44,99 dolar. Rakam beyana dayalı, bağımsız doğrulanmadı.

Hiçbir rakipte görmediğim şey iki modun birleşimi: sohbet dışa aktarımından analiz ile günlük cevap asistanı aynı yerde. Bu, rakiplere tek tek bakılarak doğrulanmalı.

## Görüldü'den ne taşınır

| Parça | Durum |
| --- | --- |
| Sohbet ayrıştırıcı, zip okuyucu, metin kuralları (`Core/`) | Aynen taşınır |
| Karne motoru | Birebir sohbete göre yeni kurallar yazılır |
| Kart, hikâye ve paylaşım ekranları | Tasarım dili değişir, yapı taşınır |
| Paywall ve StoreKit | Aynen taşınır, ürün kimlikleri yeni |
| Yapay zeka izni (`AIConsentStore`) | Aynen taşınır |
| API (`Goruldu-Api`) | Yeni uç: `POST /v1/replies` |

Yeni yazılacaklar: ekran görüntüsünden metin okuma, cevap ekranı, ton seçimi, günlük kullanım sayacı.

## Veri ve gizlilik

Görüldü'de öğrenilen ders: söz ile kodun aynı şeyi söylemesi gerekir ve izin baştan sorulur.

- **Ekran görüntüsü sunucuya gitmez.** Metin telefonda Apple'ın Vision çatısıyla okunur, yalnızca metin gönderilir. Görseldeki profil fotoğrafı, saat, bildirimler telefonda kalır.
- **Cevap modu mesaj metni gönderir.** Bu kaçınılmaz; "mesajın telefondan çıkmaz" denmez. Söz şudur: yalnızca gösterdiğin mesajlar gider, saklanmaz.
- **İzin ilk kullanımda sorulur.** Apple'ın 5.1.2(i) kuralı kişisel veriyi üçüncü taraf yapay zekaya göndermeden önce açık izin istiyor; gizlilik politikasında yazması yetmiyor. Geliştiriciler izin ekranını incelemeci görmediği için ret aldığını bildiriyor, o yüzden ekran ilk yapay zeka isteğinden hemen önce ve atlanamaz olmalı.
- **Gizlilik etiketi:** "User Content → Emails or Text Messages" baştan beyan edilir.
- **Karşı taraf:** sohbetteki diğer kişinin rızası yok. Paylaşım kartlarında isim varsayılan olarak gizli olur.
- **Sunucu:** veritabanı ve içerik logu yok, Görüldü API'sindeki kuralın aynısı.

## Güvenlik sınırları

Cevap üreten bir uygulama kötüye kullanılabilir. Sunucudaki istem şunları reddeder ya da yumuşatır:

- Israr, baskı, suçluluk duygusu yaratma, kıskandırma taktikleri.
- "Hayır" demiş ya da cevap vermeyi bırakmış birine yeniden yazdırma.
- Karşı tarafın reşit olmadığını gösteren sohbetler.
- Tehdit, ifşa, takip.

Bu hem App Store incelemesi (1.1, 1.2) hem de ürünün itibarı için gerekli.

## Para

- **Ücretsiz:** günde 3 cevap, karnenin ilk üç kartı.
- **Ücretli:** sınırsız cevap, tüm kartlar, ton ve yeniden yazma seçenekleri.
- **Planlar:** haftalık ve yıllık. Fiyat koda yazılmaz, mağazadan okunur.
- **Maliyet:** her cevap bir model çağrısı. Görüldü'de kullanıcı başına birkaç çağrı vardı; burada günde onlarca olabilir. Çağrı başına maliyet ölçülmeden ücretsiz sınır kesinleştirilmemeli.
- **Sunucu:** Render'ın ücretsiz planı bu ürün için uygun değil; cevap 10 saniyeden uzun sürerse ürün işe yaramaz.

## Açık kararlar

1. ~~Ayrı uygulama mı, Görüldü'nün içinde mod mu?~~ **Karar (29 Kasım 2026): tek ayrı uygulama.** Cevap ve analiz aynı uygulamada olur; karnenin getirdiği kullanıcı doğrudan cevap asistanına geçer. Bedeli: Görüldü'ye benzeyen ikinci bir uygulama Apple'ın 4.3 (kopya) kuralına takılabilir. Bunu azaltmak için:
   - Uygulamanın ilk ekranı ve mağaza görsellerinin ilk üçü cevap asistanı olur; karne ikinci sekmedir.
   - Yalnızca birebir sohbet kabul edilir. Grup sohbeti yüklenirse Görüldü'ye yönlendirilir.
   - Kartlar, renkler ve metinler Görüldü'den farklı tasarlanır; ortak olan yalnızca görünmeyen motor.
   - Görüldü'ye "ikili sohbet" modu eklenmez; iki uygulamanın işi ayrı kalır.
2. ~~Hedef: flört edenler mi, ilişkisi olanlar mı?~~ **Karar (29 Kasım 2026): flört edenler.** Yeni tanışmış ya da konuşma aşamasındaki kişiler. Sonuçları:
   - Varsayılan ton "esprili"; "flörtöz" ikinci sırada. "Mesafeli" ve "net" tonları kalır, çünkü ilgilenmediğini kibarca söylemek de bu kitlenin ihtiyacı.
   - Karne kartlarının dili ilişki değil ilgi üzerine: "kim daha hevesli", "kim önce yazıyor", "cevap süresi nasıl değişti".
   - Sohbetler kısa olur (günler ya da haftalar). Karne az mesajla da anlamlı çıkmalı; Görüldü'deki en az mesaj eşiği düşürülür.
   - Mağaza metni ve görseller Tinder, Bumble, Instagram ve WhatsApp ekran görüntüleri üzerinden anlatır.
3. **Model sağlayıcı:** Görüldü'deki gibi OpenAI mi? Türkçe gündelik dil kalitesi birkaç modelde yan yana denenmeli.
4. **Android:** baştan mı, iOS tutunursa mı?
5. **İsim:** "Ne Yazsam" çalışma adı; mağazada ve alan adında boş olup olmadığı kontrol edilmedi.

## İlk sürümün kapsamı

İçinde:

- Cevap modu: ekran görüntüsü ya da metin, beş ton, üç öneri, kopyala, yeniden yaz.
- Yapay zeka izni, paywall, günlük sayaç.
- Türkçe ve İngilizce arayüz; cevaplar sohbetin dilinde.

Dışında (sonraya):

- Klavye eklentisi. En iyi deneyim bu, ama Apple'ın "tam erişim" izni ve inceleme yükü ağır.
- Profil ve açılış cümlesi yazma.
- Hesap, senkronizasyon, sohbet geçmişi.

## Sıradaki adımlar

1. Karizma'yı ve iki global rakibi indirip aynı beş Türkçe sohbetle dene; çıktıları yan yana koy.
2. Açık kararlardan 1 ve 2'yi ver.
3. `POST /v1/replies` için istemi yaz, 20 gerçekçi Türkçe sohbetle kaliteyi ve çağrı maliyetini ölç.
4. Cevap ekranını Görüldü projesinin kopyası üzerinde kur.

## Kaynaklar

- [Karizma - AI Flört Asistanı (App Store)](https://apps.apple.com/us/app/-/id6502566821)
- [RizzGPT gelir kaydı (TrustMRR)](https://trustmrr.com/startup/ai-dating-assistant-1)
- [Apple'ın yapay zeka veri paylaşımı kuralı (TechCrunch)](https://techcrunch.com/2025/11/13/apples-new-app-review-guidelines-clamp-down-on-apps-sharing-personal-data-with-third-party-ai)
- [İzin ekranına rağmen 5.1.2 reddi (Apple geliştirici forumu)](https://developer.apple.com/forums/thread/820209)
