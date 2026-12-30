# مشروع ليان — نسخة البداية

هذه حزمة مصدر أولية لتطبيق دردشة أندرويد بواجهة Flutter وخادم Node.js. ليست APK جاهزة؛ يلزم إعداد الخادم وبناء التطبيق على جهاز/خدمة فيها Flutter وAndroid SDK.

## 1) الخادم الآمن
1. ثبّت Node.js 20 أو أحدث على جهاز كمبيوتر أو استضافة تدعم Node.
2. ادخل مجلد `backend` ثم نفّذ `npm install`.
3. انسخ `.env.example` إلى `.env` وضع مفتاحك في `OPENAI_API_KEY` داخل الخادم فقط.
4. شغّل `npm start`.
5. انشر الخادم على عنوان HTTPS عام. لا تستخدم عنوان localhost داخل التطبيق المنشور.

## 2) تطبيق أندرويد
1. ثبّت Flutter وAndroid Studio على كمبيوتر.
2. من مجلد `flutter_app` نفّذ `flutter create .` إذا احتجت ملفات منصة Android.
3. نفّذ `flutter pub get`.
4. افتح `lib/main.dart` وغيّر `backendUrl` إلى عنوان HTTPS للخادم.
5. نفّذ `flutter build apk --release`.
6. ستجد APK عادةً في `build/app/outputs/flutter-apk/app-release.apk`.

## تنبيهات
- لا تضع مفتاح OpenAI داخل Flutter أو APK أو ترسله في المحادثات.
- الاستعمال عبر API قد يتطلب تفعيل الفوترة/رصيد منفصل عن اشتراك ChatGPT.
- الحفظ الحالي محلي على نفس الجهاز فقط، ولا يوجد تسجيل دخول أو مزامنة سحابية بعد.
- غيّر `OPENAI_MODEL` في `.env` إلى نموذج متاح في مشروع API إذا لم يكن النموذج الافتراضي متاحاً لك.
