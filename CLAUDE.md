# pharmacy_erp — تعليمات الـ AI

أنت بتبني **سيستم إدارة الصيدلية (Mini ERP / SaaS)** لمشروع تخرج كلية، فريق اسمه `no_one`.
المستخدم (Youssef) بيتكلم **مصري عامية**، ومستوى فني عالي (Senior)، وعايز رأي مباشر وصريح مش تجميل.

## اقرا الأول
1. `PLAN.md` في الفولدر ده هو المرجع الوحيد للنطاق والقرارات (D1–D7) والـ API Contract.
2. لو حاجة مش واضحة أو بتتعارض مع الـ PLAN، **اسأل قبل ما تبني**.

## الهيكل
- `back/` → Laravel (API) + MySQL
- `front/` → Flutter Windows Desktop (Riverpod + go_router + dio، Feature-first)

## قواعد غير قابلة للتفاوض
1. **النطاق = الـ Must فقط.** الـ Should بعد ما الـ Must يخلص ويتختبر. الـ Future Work **ممنوع** تبنيه، بس تكتب عنه في التوثيق.
2. **Contract-first:** اكتب `back/docs/openapi.yaml` للـ endpoints العامة (`/api/public/v1`) **قبل** أي كود ليها، وحدّثه مع أي تغيير.
3. **المخزون:** الكمية ما بتتعدلش مباشرة أبدًا. كل تغيير = سجل في `stock_movements` داخل DB transaction. الصرف FEFO.
4. **`availability_state`** بيتحدث في نفس الـ transaction بتاعة أي حركة مخزون، ويكتب صف في الـ feed **لما الحالة تتغير فقط**.
5. **Multi-tenant:** كل جدول تشغيلي فيه `pharmacy_id` + Global Scope. اختبر إن صيدلية ما تشوفش بيانات صيدلية تانية.
6. **السيرفر هو اللي بيحسب** الإجمالي والخصم والكمية، والـ Flutter للعرض بس.
7. الـ API العام **ما بيرجّعش كميات ولا تكلفة ولا بيانات مبيعات/عملاء**. الحالات: `in_stock / low / out` بس.
8. الفلوس `decimal(12,2)`. مفيش float.
9. الـ UI في Flutter ما بتكلمش dio مباشرة: UI ← Provider ← Repository ← API. عربي RTL من اليوم الأول.
10. بسّط. لو في حل أبسط يحقق نفس الـ Must، اختاره. المطلوب "احترافي وبسيط"، مش معقد.

## طريقة الشغل
- اشتغل بالترتيب الأسبوعي في PLAN (قسم 9). في بداية كل مرحلة اكتب خطة قصيرة، وفي آخرها قول إيه اتعمل وإيه المتبقي.
- اكتب Migrations + Seeders + Tests للـ Business Logic الحرجة: **FEFO، الجرد، حساب POS، حالة التوافر، عزل الـ tenants، الـ feed (cursor/idempotency)**.
- Demo data: 3 صيدليات + 300 دواء حقيقي الأسماء + حركة مبيعات (Seeder).
- Commit صغيرة بمعنى واضح. ما تعملش commit لـ `.env` أو أي secrets.

## ملفات لازم تفضل محدثة أثناء الشغل
- `back/docs/openapi.yaml` ← الـ contract الفعلي
- `docs/DECISIONS.md` ← أي قرار أو انحراف عن الـ PLAN وسببه (سطرين لكل واحد)

## الخطوة الأخيرة (مهمة)
لما المشروع يخلص (أو لما الـ API العام يثبت)، نفّذ `FINAL_PROMPT.md` لإنتاج `API_HANDOFF.md` للـ AI اللي شغال على `pharmacy_finder`.
