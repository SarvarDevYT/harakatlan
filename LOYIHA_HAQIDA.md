# Qadam Qal'a — loyiha papkasi

Yurib hudud egallash o'yini (Flutter + Firebase).

## Nima qayerda

| Papka | Ichida |
|---|---|
| `lib/` | Ilova kodi (Flutter). Ekranlar: `lib/screens`, o'yin qoidalari: `lib/game` |
| `assets/images/` | Xarita va orol rasmlari (Figma AI) |
| `server/` | Server kodi (Vercel + Firebase Admin): `server/api` (hujum, masofa, klan, AI taom skaneri), `server/lib` (o'yin qoidalari) |
| `api/` | `server/api` ga yo'naltiruvchi qisqa fayllar (ildizdagi Vercel loyihasi uchun) |
| `landing/` | Sayt (landing sahifa) |
| `firestore.rules` | Ma'lumotlar bazasi himoyasi |
| `design/` | Dizayn ekranlari (8 ta, HTML). Onlayn nusxasi: https://claude.ai/artifact/9Qy4YnJjHN42pxAt7CNYqJ |
| `ios/`, `android/` | Telefon platformalari sozlamalari |

## Ishga tushirish (kompyuterda)

Kerak: Flutter, Xcode.

```bash
flutter pub get
flutter run
```

Standart: onlayn rejim (`https://harakatlan.vercel.app`).
Oflayn sinov (namunaviy raqiblar): `flutter run --dart-define=ONLINE=false`
Lokal server: `flutter run --dart-define=SERVER=http://localhost:3000`

Push bildirishnomalar uchun Firebase fayllari kerak (git'ga qo'shilmaydi):
`android/app/google-services.json` va `ios/Runner/GoogleService-Info.plist`.

## Server

```bash
cd server && npm install
vercel --prod
firebase deploy --only firestore
```

## Qadamlar qayerdan olinadi
- **iPhone:** Apple Health (qadam + yurilgan masofa).
- **Android:** Health Connect (Google Fit, Samsung Health va telefonning qadam sensori shu yerga yozadi). Health Connect bo'lmasa, telefonning qadam sensori ishlatiladi.
- Telefon birinchi ochilishda bir marta ruxsat so'raydi. Do'konlar maxfiylik siyosatida buni yozishni talab qiladi.
- Google Play'ga chiqarishda Play Console'da "Health Connect" deklaratsiya formasini to'ldirish kerak.

## App Store'dan oldin qilinadigan ishlar
- `ios/Runner/Info.plist` dagi `FLTEnableImpeller = false` qatorini olib tashlash (faqat Intel Mac simulyatori uchun qo'yilgan).
- `GoogleService-Info.plist` ni `ios/Runner/` ga, `google-services.json` ni `android/app/` ga qo'yish.
- Apple Developer hisobida HealthKit imkoniyatini yoqish, ikonka va maxfiylik siyosati.
