# Bişir Düşür — backend-ə qoşulmağa hazır MVP

Bu Expo / React Native layihəsi Android və iPhone üçün nəzərdə tutulub. İstifadəçi eyni hesabla həm alıcı, həm də satıcı ola bilər.

## 1. Lazım olanlar
- Node.js 20.19.4 və ya daha yeni
- Supabase hesabı və yeni project
- Expo Go (telefonla sınaq üçün)

## 2. Supabase qurulması
1. Supabase-də project yarat.
2. SQL Editor bölməsində `supabase/schema.sql` faylının bütün mətnini işə sal.
3. Project Settings → API bölməsindən Project URL və `anon` public key götür.
4. Layihə qovluğunda `.env` adlı fayl yarat və `.env.example` içindəki iki dəyəri doldur.
5. Supabase Authentication → Providers bölməsində Email və Phone provider aktiv olsun.
6. Telefonla SMS təsdiqi üçün Authentication → Providers → Phone bölməsində SMS provayderini (məsələn, Twilio və ya Supabase-in dəstəklədiyi provayder) konfiqurasiya et. SMS provayderinin hesabı və tarifləri ayrıca tələb oluna bilər.
7. Telefon nömrələrini beynəlxalq formatda daxil et: `+994501234567`.

## 3. Tətbiqi başlat
```bash
npm install
npx expo start
```
QR kodu Expo Go ilə skan et. iOS və Android eyni layihədən işləyir.

## 4. Bu versiyada
- Eyni hesabdan həm alıcı, həm satıcı istifadəsi
- Email + şifrə ilə qeydiyyat / giriş / çıxış
- Telefon nömrəsi + SMS OTP ilə qeydiyyat / giriş
- Profil yaratmaq və profil adını yeniləmək
- Məhsul lentini Supabase-dən oxumaq
- Şəkil seçmək və Supabase Storage-a yükləmək
- Məhsul yaratmaq və bazada saxlamaq
- Satıcı ilə söhbət açmaq və mesajları bazada saxlamaq
- Realtime mesaj yenilənməsi
- Sifariş yaratmaq, alıcı/satıcı sifarişlərini görmək və status dəyişmək

## Vacib
Bu, inteqrasiya olunmuş MVP kodudur; Supabase layihəsinin URL/key-i əlavə edilmədən real hesab, şəkil, mesaj və sifariş funksiyaları işləməyəcək. Burada Supabase layihəsi yaradılmayıb və canlı backend sizin adınızdan qurulmayıb. Telefonla SMS girişinin işləməsi üçün SMS provayderi də sənin Supabase layihəndə konfiqurasiya edilməlidir. Heç vaxt `service_role` açarını mobil tətbiqə yerləşdirməyin; yalnız `anon` public key istifadə edin.

İstehsal buraxılışından əvvəl RLS siyasətlərini, sifariş qiymətinin serverdə etibarlı hesablanmasını, spam/moderasiya, qida təhlükəsizliyi, vergi, çatdırılma və şəxsi məlumatların qorunması tələblərini ayrıca audit edin. Hazırkı schema ilkin MVP üçündür; order insert-də qiymət serverdə yoxlanılan RPC-yə köçürülməlidir.
