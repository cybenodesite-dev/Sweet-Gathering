# اللمة الحلوة — Sweet Gathering

تطبيق Android حقيقي (APK) اجتماعي خاص للمناسبات، عربي RTL، مع مراجعة محتوى ولوحة تحكم أدمن داخل التطبيق.

## الحالة الحالية

نسخة v0.3.0 مربوطة فعليًا بـ **Firebase Auth + Realtime Database** (مشروع `group-afc70`) مع محتوى احتياطي مدمج عند غياب الشبكة:

- الرئيسية والمنشورات والصفحات/الألبومات.
- تسجيل دخول Google تجريبي وتصفح كزائر.
- متابعة، إشعارات، إعجاب، حب، تعليق، حفظ وقسم «المحفوظة».
- طلب أن يصبح العضو ناشرًا، يصل إلى محمود المدير/CEO.
- لوحة تحكم أدمن: إحصائيات، طلبات النشر، مراجعة المنشورات والوسائط، إدارة المستخدمين والأدوار.
- المنشور الجديد يبقى `pending` ولا يظهر للجمهور قبل اعتماد الأدمن.
- معاينة الأدوار من صفحة الحساب لتجربة الزائر والعضو والناشر والمدير من APK واحد.
- إعادة تصميم v3 فوتوغرافية فاخرة: صور مناسبات حقيقية المظهر داخل التطبيق، واجهة اجتماعية حديثة، قصص دائرية، تنقل عائم، ورموز Flutter vector برمجية دون إيموجي.
- ثيمات موسمية: تلقائي بالتاريخ، عادي، رمضان (هلال وفوانيس ونجوم)، عيد الفطر وعيد الأضحى، مع إعداد يدوي في الإعدادات والأدمن.
- ملف شخصي كامل قابل للتعديل (اسم/صورة/نبذة/روابط سوشيال/عام أو خاص)، منشورات وألبومات ومتابِعون ومن يتابعهم.
- إعدادات إشعارات بطلب سماح وحالة وتفعيل/إيقاف، ومعرض صور بزوم وسحب، ومشغل فيديو تجريبي بجودة وسرعة وملء شاشة.
- رسائل داخل التطبيق للمستخدمين المسجلين مع قراءة وحظر وإبلاغ، وإنشاء منشور بمعاينة وحالة مراجعة.
- نظام التصميم والحركة والحالات والافتراضات في `docs/DESIGN_SYSTEM.md`.

> مشروع Firebase هو `group-afc70` وقاعدة Realtime Database هي `group-afc70-default-rtdb`. `google-services.json` موجود محليًا ومستثنى من Git. قبل التجربة على جهاز: انشر `firebase/database.rules.json`، وأضف بصمات SHA الموثقة في `docs/STATUS_REPORT.md`، وعيّن دور المدير من Firebase Console.

## القرار المعماري: هل نحتاج سيرفر/رابط وسيط؟

**نعم، نحتاج Backend/Cloudflare Worker وسيطًا للعمليات السرية والإدارية.**

- يمكن للتطبيق الاتصال مباشرة بـ **Firebase Auth/Realtime Database** إذا كانت قواعد الأمان صارمة. Firestore غير مؤكد التفعيل ولا تعتمد عليه النسخة الأولى.
- العمليات التالية يجب أن تمر عبر الوسيط فقط:
  - Telegram bot token وإشعارات الأدمن.
  - Supabase service-role key.
  - مراجعة الوسائط ونقلها من التخزين المؤقت إلى النهائي.
  - إصدار روابط عرض موقعة ومؤقتة.
  - تغيير الأدوار والعمليات الإدارية الحساسة وسجل التدقيق.
- **لا تضع أي توكن أو service key أو Firebase service-account key داخل APK.** أي سر داخل التطبيق يمكن استخراجه.

الوسيط الجاهز موجود في `backend/`، وهو يفشل مغلقًا حتى يتم توصيل التحقق الحقيقي من Firebase ID Token بعد اختيار المشروع.

## التقنية

- Flutter + Material 3، Android APK، عربي RTL.
- `lib/data/repository.dart`: طبقة Repository وDemo data.
- `lib/state/app_state.dart`: حالة التطبيق والصلاحيات والمراجعة.
- `lib/screens/home_screens.dart`: الدخول والرئيسية والألبومات والمحفوظة والإشعارات والحساب.
- `lib/screens/admin_screen.dart`: لوحة تحكم المدير.
- `lib/screens/profile_media_messages.dart`: الملف الشخصي والتعديل والإعدادات ومعرض الصور ومشغل الفيديو والرسائل.
- `lib/design/`: الثيمات الموسمية والرموز البرمجية وDesign Tokens.
- `backend/`: Cloudflare Worker وسيط.
- `firebase/`: قواعد Realtime Database أساسًا، وقواعد Storage، وFirestore اختياري فقط.
- `.github/workflows/build-apk.yml`: تحليل واختبار وبناء APK ورفعه Artifact.

## البناء محليًا

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

الناتج:

```text
build/app/outputs/flutter-apk/app-debug.apk
build/app/outputs/flutter-apk/app-release.apk
```

إصدار release الحالي يستخدم توقيع debug للمراجعة فقط. قبل النشر الرسمي يجب إنشاء keystore خاص وحفظه خارج المستودع.

## خطوات ربط Firebase وGoogle Sign-In

1. المشروع المحدد: `group-afc70`، وقاعدة البيانات `group-afc70-default-rtdb` على حساب CybeNode.
2. تفعيل Firebase Authentication وGoogle provider.
3. إضافة تطبيق Android بالحزمة `com.cybenode.sweetgathering`.
4. إضافة SHA-1/SHA-256 لمفتاح التوقيع في Firebase.
5. تنزيل `google-services.json` ووضعه في `android/app/` محليًا أو عبر GitHub Secret، وعدم رفع أسرار إضافية.
6. إضافة حزم `firebase_core` و`firebase_auth` و`firebase_database` و`google_sign_in`.
7. تنفيذ `FirebaseRtdbRepository` بنفس واجهة `GatheringRepository`.
8. نشر `firebase/database.rules.json` على RTDB. ملف Firestore اختياري فقط إن فعّله محمود لاحقًا.
9. تعيين محمود `users/{uid}/role = admin` من Firebase Console أو Backend فقط، وليس من التطبيق.
10. التفاصيل ونموذج البيانات في `docs/FIREBASE_RTDB.md`.

## خطوات Supabase والوسائط

1. إنشاء bucket خاص للمراجعة، وليس عامًا.
2. رفع الوسائط بمسار `review/{uid}/{postId}/...`.
3. الأدمن يراجع عبر روابط موقعة قصيرة العمر من Worker.
4. بعد الاعتماد ينقل Worker الملف إلى التخزين النهائي ويضغط/يحوّل الفيديو لجودات بث مناسبة.
5. Telegram للنسخ الاحتياطي أو إشعارات الأدمن فقط، وليس لبث فيديو 500MB؛ Bot API القياسي محدود في الرفع والتنزيل.

## تشغيل Worker

```bash
cd backend
npm install
npx wrangler secret put FIREBASE_PROJECT_ID
npx wrangler secret put SUPABASE_URL
npx wrangler secret put SUPABASE_SERVICE_ROLE_KEY
npx wrangler secret put SUPABASE_MEDIA_BUCKET
npx wrangler secret put TELEGRAM_BOT_TOKEN
npx wrangler secret put TELEGRAM_ADMIN_CHAT_ID
npx wrangler secret put MEDIA_SIGNING_SECRET
npm run dev
```

لا تنشر Worker أو GitHub Release قبل اعتماد محمود للصور والتعديلات.

---

# Sweet Gathering (English summary)

A real Android APK for private occasions, Arabic RTL, with Google sign-in planned, follow/like/love/comment/save, saved posts, publisher requests, admin review and an in-app admin panel. The first review build runs fully in local Demo mode. Firebase Auth/Realtime Database (project `group-afc70`, database `group-afc70-default-rtdb`) may be called from the APK with strict rules; Firestore is not assumed enabled, but Telegram, Supabase service-role operations, signed media URLs and privileged admin actions must go through the Cloudflare Worker in `backend/`. Never embed secrets in the APK.
