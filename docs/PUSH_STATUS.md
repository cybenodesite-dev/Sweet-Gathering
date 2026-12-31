# حالة الرفع والبناء — 2027-01-01

- محمود اعتمد تصميم v3.
- المستودع: cybenodesite-dev/Sweet-Gathering (أعطاه محمود 2027-01-01).
- الرفع: 49 ملفًا نصيًا؛ الصور والأيقونات وGradle jar مشفرة
  base64 في `encoded-assets/` وتُفك في Actions عبر `tools/decode_assets.sh`)،
  فيعمل Workflow البناء وينشر Release بـAPK مباشر.

## ما ينقص لربط Firebase/Google فعليًا
- `google-services.json` من مشروع `group-afc70` (cybenode.site@gmail.com)
  بعد تسجيل تطبيق Android بحزمة `com.cybenode.sweetgathering`.
- تفعيل Google provider في Firebase Auth.
- بصمات SHA-1/SHA-256 لمفتاح التوقيع في إعدادات المشروع.
- نشر قواعد RTDB من `firebase/database.rules.json` على
  `group-afc70-default-rtdb`.
- Cloudflare: اتصال الموصل منتهٍ؛ إعادة الربط مطلوبة قبل إنشاء Worker
  الوسيط، وأسرار Supabase/Telegram توضع في Worker فقط لا في APK.
