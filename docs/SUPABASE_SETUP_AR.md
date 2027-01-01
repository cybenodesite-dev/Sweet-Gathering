# ربط Supabase بـ«اللمة الحلوة»

## اللي هتعمله مرة واحدة
1. ادخل https://supabase.com وسجل دخولك، ثم **New project** وسمّه `sweet-gathering` واختر منطقة قريبة وكلمة مرور قاعدة قوية واحفظها في مدير كلمات مرور، مش في الشات.
2. من **Storage** اعمل Bucket اسمه `sweet-gathering-media`. للصور العامة للمنشورات المعتمدة وصور الملفات اختر **Public bucket**. لو عايز خصوصية كاملة خليه Private، لكن التطبيق الحالي يعرض روابط عامة؛ الخاص يحتاج Signed URLs من وسيط لاحقًا.
3. من **SQL Editor** شغّل ملف `supabase/storage-policies.sql`. السياسات تسمح بالقراءة العامة، والرفع/التعديل/الحذف للمستخدمين المسجلين في Supabase Auth فقط.
4. من **Project Settings > API** خد **Project URL** و**anon public key** فقط. ممنوع وضع `service_role` في التطبيق نهائيًا.
5. ابنِ التطبيق بالقيم كـ dart-define:

```bash
flutter build apk --release --split-per-abi --target-platform android-arm64 \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY \
  --dart-define=SUPABASE_BUCKET=sweet-gathering-media
```

القيم دي Public config، لكن الأمان الحقيقي من Policies. لا تحط anon key في GitHub لو مش عايز ظهوره؛ مرره وقت البناء أو من GitHub Actions Secrets/Variables.

## ملحوظة مهمة عن تسجيل الدخول
التطبيق يستخدم Firebase Auth، وSupabase Storage policies بصيغة `authenticated` تحتاج Supabase Auth JWT. الـ anon key لوحده دوره `anon`، لذلك الرفع قد يترفض مع السياسات الآمنة. الحلول:
- الأفضل: Cloudflare Worker وسيط يتحقق من Firebase ID token ويرفع/يوقع الرفع بمفتاح خادم محفوظ في Worker Secrets.
- أو تفعيل Supabase Auth وربط جلسة المستخدم به.
- لا تفتح الرفع للعامة `anon` في الإنتاج؛ أي حد يقدر يملأ التخزين أو يرفع محتوى مسيئًا قبل المراجعة.

## التحقق
1. ارفع صورة ملف شخصي من التطبيق.
2. افتح Supabase > Storage > sweet-gathering-media > profiles وتأكد من الملف.
3. افتح Firebase RTDB > users/{uid}/photoUrl وتأكد أن الرابط اتحفظ.
4. أنشئ منشورًا بصور، وتأكد من `posts/{id}/imageUrls` ومن ظهور الصور بعد اعتماد المنشور.
