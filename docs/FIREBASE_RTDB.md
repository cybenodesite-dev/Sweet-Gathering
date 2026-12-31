# Firebase — اللمة الحلوة

## المشروع الذي حدده محمود
- Firebase project ID: `group-afc70`
- Realtime Database: `group-afc70-default-rtdb`
- الحساب: CybeNode (`cybenode.site@gmail.com` بحسب سجل المشروع)
- Firestore: **غير مؤكد التفعيل**، لذلك التصميم الأساسي لا يعتمد عليه.

## القرار
استخدام **Firebase Authentication + Realtime Database** أساسًا. لا حاجة لتفعيل Firestore للنسخة الأولى. ملف `firebase/firestore.rules` اختياري فقط إذا قرر محمود تفعيل Firestore لاحقًا.

الربط الفعلي غير مكتمل حتى يتوفر `google-services.json` الصحيح لتطبيق Android `com.cybenode.sweetgathering` وتفعيل Google provider وإضافة SHA-1/SHA-256. لا توجد أسرار في المستودع.

## نموذج بيانات RTDB
```text
users/{uid}
  name, username, email, photoUrl, bio
  role: member | publisher | admin
  followersCount, followingCount, createdAt

albums/{albumId}
  title, subtitle, coverPath, postsCount, createdAt

posts/{postId}
  authorId, albumId, title, body
  mediaKind: image | video
  mediaPath              // مسار خاص، ليس رابطًا عامًا دائمًا
  status: pending | approved | rejected
  likesCount, lovesCount, commentsCount
  createdAt, reviewedAt, reviewedBy

comments/{postId}/{commentId}
  authorId, text, createdAt

reactions/{postId}/{uid}
  like: boolean
  love: boolean

savedPosts/{uid}/{postId}: true
follows/{uid}/following/{targetUid}: true

publisherRequests/{requestId}
  userId, reason
  status: pending | approved | rejected
  createdAt, reviewedAt, reviewedBy

notifications/{uid}/{notificationId}
  type, title, body, postId, read, createdAt

auditLogs/{logId}        // Backend فقط للكتابة
```

## القواعد
القواعد الجاهزة في `firebase/database.rules.json`:

- الزائر يقرأ الألبومات والمنشورات المعتمدة فقط.
- العضو المسجل يعلّق ويتفاعل ويحفظ ويتابع.
- الناشر أو الأدمن فقط ينشئ منشورًا، ويبدأ دائمًا `pending`.
- الناشر لا يستطيع اعتماد منشوره بنفسه.
- الأدمن فقط يعتمد/يرفض المنشورات وطلبات النشر ويغيّر الأدوار.
- المستخدم لا يستطيع رفع دوره بنفسه.
- المحفوظة والإشعارات خاصة بصاحبها.
- `auditLogs` لا تُكتب من التطبيق؛ Backend/Worker فقط.

## خطوات التفعيل
1. في Firebase Console لمشروع `group-afc70`: تفعيل Authentication ثم Google.
2. إضافة Android app بالحزمة `com.cybenode.sweetgathering`.
3. إضافة SHA-1 وSHA-256 لمفاتيح debug/release.
4. تنزيل `google-services.json` ووضعه في `android/app/` أو حقنه في CI من Secret.
5. نشر قواعد `firebase/database.rules.json` على `group-afc70-default-rtdb`.
6. إنشاء حساب محمود ثم تعيين `users/{uid}/role = admin` من Console أو Backend فقط.
7. إضافة حزم Firebase وGoogle Sign-In وتنفيذ `FirebaseRtdbRepository` بنفس واجهة `GatheringRepository`.
8. ضبط Worker بأسراره خارج APK، ومنها رابط RTDB الكامل كما يظهر في Console؛ لا تخمّن المنطقة/الرابط.

## حدود RTDB التي يجب مراعاتها
- الاستعلامات والفلترة أبسط من Firestore؛ لذلك نستخدم فهارس `status` و`authorId` و`albumId` و`createdAt` وعدّادات محفوظة.
- تحديث العدّادات والاعتماد وتغيير الأدوار يجب أن يتم بمعاملات آمنة أو عبر Backend لتجنب التلاعب والتعارض.
- الوسائط نفسها لا تُحفظ داخل RTDB؛ تُحفظ في Storage خاص ويُحفظ المسار فقط.
