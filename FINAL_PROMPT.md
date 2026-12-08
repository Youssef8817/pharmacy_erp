# FINAL_PROMPT — إنتاج API_HANDOFF.md

> شغّل ده في الآخر، لما الـ API العام يثبت. انسخ البرومبت اللي تحت للـ AI وهو جوه فولدر `pharmacy_erp/`.

---

## البرومبت

```
مهمتك: تنتج ملف `pharmacy_erp/API_HANDOFF.md` موجّه لـ AI تاني بيبني تطبيق المريض (`pharmacy_finder`)، عشان يظبط الـ Sync بتاعه على الـ API الفعلي بتاعنا.

مصدر الحقيقة = الكود الفعلي في back/ (routes, controllers, resources, migrations) + back/docs/openapi.yaml.
مش PLAN.md. لو اختلفوا، الكود هو الصح، واكتب الفرق صراحة في قسم "الفروق عن الـ PLAN".

شغّل التطبيق محليًا (أو الـ tests) واجلب ردود حقيقية من كل endpoint عام، وحط أمثلة JSON حقيقية (مش مؤلفة).

الملف لازم يحتوي بالترتيب:
1. Base URL (local + staging لو موجود) وطريقة الـ Auth (X-API-Key) وإزاي ياخد Key (seeder / أمر artisan)، وأي Rate limit.
2. كل endpoint عام: الـ method + path + query params + مثال Request + مثال Response حقيقي + أكواد الأخطاء الممكنة وشكل رسالة الخطأ.
3. **قواعد الـ Sync بدقة:** شكل الـ cursor (opaque)، الترتيب، حجم الصفحة الافتراضي والأقصى، معنى has_more، إزاي الحذف وإلغاء النشر بيتمثلوا (deleted / is_published)، وإن الـ Snapshot الأول = طلب من غير cursor.
4. معنى حالات التوافر (in_stock / low / out) وإمتى الصف بيظهر في الـ feed، ومعنى last_activity_at وحد الـ 48 ساعة.
5. الحجز (reservations) لو اتنفذ: الـ Request/Response، الحالات (pending/accepted/rejected/expired)، ومدة الانتهاء. لو ما اتنفذش، قول كده صراحة.
6. **الفروق عن الـ PLAN:** جدول (البند | الـ PLAN قال | الفعلي).
7. بيانات Sandbox: إزاي تشغّل السيرفر بـ demo data، وبيانات الصيدليات/الأدوية الجاهزة، وأي Key تجريبي.
8. Checklist للـ AI التاني: خطوات محددة يتأكد بيها إن الـ Sync بتاعه شغال (snapshot ← delta ← إلغاء نشر ← صيدلية خاملة ← السيرفر واقع).
9. قيود معروفة ومشاكل متوقعة (Known limitations).

قواعد:
- مفيش أي سر حقيقي (مفاتيح، باسوردات) في الملف. استخدم قيم تجريبية فقط.
- اكتب بالعربي (مصري مبسط) مع الـ code/JSON بالإنجليزي.
- ما تعدّلش أي حاجة في pharmacy_finder. المطلوب الملف بس.
- في الآخر، شغّل فحص: كل مثال JSON في الملف لازم يطابق رد فعلي من الـ API.
```
