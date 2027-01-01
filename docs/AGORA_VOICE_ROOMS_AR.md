# ربط الغرف الصوتية Agora

Agora مناسب لأن الخطة المجانية تشمل 10,000 دقيقة مشارك شهريًا وقت إعداد هذا الدليل؛ تحقق من صفحة الأسعار قبل الإطلاق.

## الإعداد
1. أنشئ مشروعًا في Agora Console وفعّل RTC.
2. خد **App ID** فقط للتطبيق.
3. **App Certificate** سر خادم: لا تضعه في APK أو GitHub. ضعه في Cloudflare Worker Secrets باسم `AGORA_APP_CERTIFICATE`، و`AGORA_APP_ID` كمتغير Worker أيضًا.
4. انشر Worker يولد RTC Token قصير العمر باستخدام مكتبة Agora Token الرسمية، ويتحقق أولًا من Firebase ID Token وعضوية الغرفة وحد 10 مشاركين.
5. عقد نقطة النهاية الذي يتوقعه التطبيق:

```http
POST /agora/token
Content-Type: application/json
Authorization: Bearer FIREBASE_ID_TOKEN

{"channel":"room123","uid":123456}
```

```json
{"token":"..."}
```

6. ابنِ التطبيق:

```bash
flutter build apk --release --split-per-abi --target-platform android-arm64 \
  --dart-define=AGORA_APP_ID=YOUR_APP_ID \
  --dart-define=AGORA_TOKEN_ENDPOINT=https://YOUR_WORKER/agora/token
```

## الحالة الحالية
من غير القيمتين التطبيق يعرض الغرف والحضور في Firebase بوضع اختبار واضح، ولا يدّعي أن الصوت يعمل. بعد الربط يعمل الدخول والخروج والكتم ومؤشر المتحدث وإعادة الاتصال عبر Agora RTC.
