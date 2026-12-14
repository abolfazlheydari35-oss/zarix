# ZARIX — زریکس

اپ اندروید (Flutter) برای قیمت طلا، سکه و ارز با ماشین‌حساب مالی.

## ساخت APK بدون نصب هیچ‌چیز (GitHub)
1. محتوای این پوشه را در یک مخزن GitHub قرار دهید (پوشه‌ی مخفی `.github` هم لازم است).
2. تب **Actions** ← **Build ZARIX APK** ← **Run workflow**.
3. پس از سبز شدن، از بخش **Artifacts** فایل `zarix-apk` را دانلود و `app-release.apk` را روی گوشی نصب کنید.

`app-release.apk` با کلید آزمایشی امضا می‌شود؛ برای نصب شخصی است، نه انتشار در فروشگاه.

## اجرا روی کامپیوتر
```
bash tool/setup_android.sh
flutter pub get
flutter run
```

## تست‌ها
```
cd packages/zarix_core && dart pub get && dart run test/run.dart && dart run tool/live_check.dart
cd ../.. && flutter test
```

## ساختار
- `packages/zarix_core`: منابع داده، اعتبارسنجی، کش، جایگزینی منبع، محاسبات، تاریخ شمسی
- `lib`: رابط کاربری
