# BLT Inventory & Accounting — proje paketi

## İçindekiler
- `uygulama/hali-stok.html` — şu ana kadarki tüm özellikleri içeren tek dosyalık uygulama (stok, giriş, satış, sipariş, müşteri, muhasebe, taksit/senet, marka kataloğu, adres, raporlar).
- `veri/enn-hali-yedek.json` — ENN HALI kayıtları (müşteri, satış, sipariş, borç, ödeme, defter). **Kişisel veri içerir (telefon, adres, olası TC no); güvenli saklayın, paylaşmayın.**
- `backend/supabase_schema.sql` — çok firmalı veritabanı taslağı (her firma ayrı `tenant_id`, satır düzeyinde güvenlik).
- `tasarim/blt-logo.webp` — BLT logosu.

## Mevcut uygulama neye bağlı
Kod, Claude'un barındırdığı ortak veritabanını `claude.use('db')` ile kullanıyor. Kullanılan çağrılar: `collection(ad).onSnapshot / add / doc(id).set / update / delete / where().get() / orderBy().limit()` ve `db.doc('settings/x')`. Taşırken bu çağrıları aynı arayüzü sunan küçük bir bağdaştırıcı (adapter) katmanına çevirmek, kodun geri kalanını değiştirmeden Supabase'e geçmenin en kısa yoludur.

## Çok firmalı sistem için yapılacaklar
1. Supabase (ya da benzeri) projesi aç, `supabase_schema.sql` dosyasını çalıştır.
2. Giriş: e-posta + şifre, çok adımlı doğrulama (MFA) zorunlu, şifre ilkeleri, deneme sınırı. Şifreleri kendin saklama, kimlik sağlayıcıya bırak.
3. Yeni firma açma: `tenants` kaydı + sahibi `memberships` içine `owner` olarak ekleyen yönetici paneli.
4. Katalog: her firmanın kataloğu kendi `tenant_id`'si altında saklanır. PDF/Excel yükleme ekranı gerekir.
5. Arayüzde sol üste BLT logosu, giriş ekranı, çıkış ve oturum süresi.
6. Yayın: HTTPS, alan adı, otomatik günlük yedek, hata izleme.
7. KVKK: aydınlatma metni, veri silme/dışa aktarma talebi, erişim kayıtları.

## Güvenlik hakkında dürüst not
Hiçbir sistem "erişilemez" olamaz. Hedef, saldırıyı çok pahalı ve zor hale getirmektir: veritabanı düzeyinde firma izolasyonu (RLS), güçlü şifre + MFA, HTTPS, yedekler, denetim kaydı, bağımlılık güncellemeleri ve bağımsız bir güvenlik testi. Canlıya almadan önce bir yazılımcı ve mümkünse bir güvenlik uzmanı bu taslağı incelemelidir.
