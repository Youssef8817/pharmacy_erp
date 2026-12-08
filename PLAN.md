# سيستم إدارة الصيدلية (Mini ERP / SaaS) — MVP

> الإصدار: v0.3 (قرارات محسومة)
> Stack: Laravel API + Flutter Windows Desktop
> الملف المكمل: `pharmacy-finder-app-mvp.md` (فريق تاني، باك منفصل)

---

## 1. الفكرة

أي صيدلية تسجّل (SaaS) وتدير **المخزون والمشتريات والمبيعات**. ولو وافقت، حالة التوافر (متوفر / قليل / مش متوفر) بتتنشر لتطبيق المرضى.

**شعار المشروع: دقة المخزون.** كل حاجة فوقه (النشر، الحجز) قيمتها من دقته.

---

## 2. القرارات المحسومة

| # | القرار | السبب |
|---|---|---|
| D1 | **باكين منفصلين، فريقين**، والتواصل بينهم عن طريق API Contract بس | الواقع، وكل فريق يشتغل بدون ما يستنى التاني |
| D2 | **Contract-first:** الـ API يتكتب كـ OpenAPI قبل أي كود، وكل فريق يعمل Mock منه | بيمنع 90% من مشاكل التكامل |
| D3 | التطبيق التاني **بيسحب التغييرات (Delta Sync) كل دقيقة** ويخزنها عنده. مفيش Webhooks | بسيط، ويجاوب سؤال "لو السيستم وقع؟": التطبيق يفضل شغال بآخر بيانات |
| D4 | Multi-tenant: عمود `pharmacy_id` + Global Scope | الأبسط للـ SaaS في الـ MVP |
| D5 | المخزون = باتشات + سجل حركة، وصرف FEFO | سهل الشرح وصحيح تجاريًا |
| D6 | الـ API ما بيرجّعش كميات دقيقة أبدًا | خصوصية تجارية، ومش محتاجينها |
| D7 | Flutter: Riverpod + go_router + dio | قسم 8 |

---

## 3. المعمارية

```
 [Flutter Windows]
   (صيدلي/كاشير)
        |
        v
 [Laravel API]  ---->  [MySQL]
        ^
        |  X-API-Key  (Delta Sync كل 60 ث)
 [باك تطبيق المرضى]  (الفريق التاني)
```

**مصطلحات للتيم:** Tenant = صيدلية · Batch = شحنة بتاريخ انتهاء · FEFO = الأقرب انتهاء يتباع أول · Stock Movement = سجل أي تغيير في الكمية · Opt-in = الصيدلية بتختار تنشر.

---

## 4. الـ Features

### Must
1. **الحسابات:** تسجيل صيدلية + مالك، أدوار (Owner / Pharmacist / Cashier)
2. **كتالوج الأدوية (عام):** الاسم عربي/إنجليزي، المادة الفعالة، الشكل، التركيز، السعر، باركود. بحث + استيراد CSV (300–500 دواء) + لوحة أدمن
3. **المخزون:** باتشات + انتهاء، نواقص، قرب انتهاء (90 يوم)، منع بيع المنتهي، تسوية جرد بسبب إجباري
4. **المشتريات:** موردين + فاتورة شراء (استلامها بيزوّد المخزون)
5. **POS:** بحث/باركود ← سلة ← خصم ← كاش ← إيصال PDF، FEFO تلقائي، مرتجع
6. **التقارير (5):** مبيعات اليوم/الشهر، نواقص، قرب انتهاء، أكتر أصناف مبيعًا، حركة صنف
7. **النشر:** Toggle "اعرض مخزوني في التطبيق" (الافتراضي مقفول) + API عام (قسم 5)

### Should
- طلبات الحجز من المرضى (قبول/رفض)
- بيع بالشريط/العلبة، ورديات، Dashboard

### Future Work (اكتبها في التقرير)
Webhooks، Offline POS، فروع، تأمين، فاتورة إلكترونية، دفع أونلاين.

---

## 5. الـ API Contract

**Base:** `/api/public/v1` · Header: `X-API-Key` (بيطلعه الأدمن لكل Consumer)

| Endpoint | الوصف |
|---|---|
| `GET /drugs?cursor=` | الكتالوج (Snapshot ثم Delta) |
| `GET /pharmacies?cursor=` | الصيدليات (المنشورة، وأي تغيير بما فيه إلغاء النشر) |
| `GET /availability/changes?cursor=&limit=500` | **Feed التغييرات** لحالة التوافر |
| `POST /reservations` (Should) | إنشاء حجز |
| `GET /reservations/{id}` (Should) | حالة الحجز |

### قواعد الـ Sync
- من غير `cursor` = Snapshot كامل بصفحات. بعد كده بيبعت `next_cursor` ويكمل منه.
- الترتيب بـ `(updated_at, id)`. الـ `cursor` قيمة opaque، التطبيق ما يفهمهاش، بس يحفظها ويبعتها.
- الحذف/إلغاء النشر بيجي كـ `deleted: true` أو `is_published: false`، **ومش بيتحذف من الـ feed**.
- `has_more: true` يعني كمل فورًا بدون ما تستنى 60 ث.
- **Idempotent:** نفس الصفحة مرتين ما تضرش.

#### مثال: `GET /availability/changes`
```json
{
  "items": [
    { "pharmacy_id": 42, "drug_id": 1001, "status": "in_stock",
      "price": 85.0, "updated_at": "2026-12-08T12:29:41Z" },
    { "pharmacy_id": 42, "drug_id": 2044, "status": "out",
      "price": 120.5, "updated_at": "2026-12-08T12:29:50Z" }
  ],
  "next_cursor": "eyJ1IjoiMjAyNi0xMi0wOFQxMjoyOTo1MFoiLCJpIjo5OTF9",
  "has_more": false
}
```

#### مثال: `GET /pharmacies` item
```json
{ "id": 42, "name": "صيدلية ...", "address": "...", "lat": 31.2001, "lng": 29.9187,
  "phone": "+20...", "is_24h": false,
  "working_hours": { "sat": ["09:00", "23:00"] },
  "is_published": true, "last_activity_at": "2026-12-08T12:30:00Z" }
```

#### مثال: `GET /drugs` item
```json
{ "id": 1001, "name_ar": "...", "name_en": "...",
  "active_ingredient": "paracetamol", "form": "tablet", "strength": "500mg",
  "barcodes": ["6221..."], "deleted": false, "updated_at": "2026-12-05T10:00:00Z" }
```

### حالة التوافر
- `in_stock` أكبر من حد التنبيه · `low` من 1 لحد التنبيه · `out` صفر
- بتتحسب من الباتشات **الصالحة** بس
- الـ feed بيبعت صف **لما الحالة تتغير فقط** (مش كل بيعة)
- المستهلك يعتبر الصيدلية "قديمة" لو `last_activity_at` أقدم من 48 ساعة

### الأمان
- API Key per consumer، Rate limit، HTTPS
- ممنوع: كميات، تكلفة، بيانات مبيعات أو عملاء

### الحجز (Should)
`POST /reservations` { `pharmacy_id`, `drug_id`, `qty`, `patient_name`, `phone` } ← يظهر في شاشة "طلبات الحجز" والصيدلي يقبل/يرفض.
الحالات: `pending → accepted | rejected | expired` (بيتحجز المخزون فعليًا عند القبول فقط، وبينتهي بعد ساعتين).

---

## 6. الجداول

```
pharmacies ─< users
pharmacies ─< suppliers
pharmacies ─< purchase_invoices ─< purchase_items >─ drugs
pharmacies ─< stock_batches >─ drugs ─< stock_movements
pharmacies ─< sales ─< sale_items >─ stock_batches
availability_state (pharmacy_id, drug_id, status, price, updated_at)   ← مصدر الـ feed
api_clients · reservations (Should)
```

**3 قواعد:** (1) الكمية ما بتتعدلش مباشرة، كل تغيير = سجل `stock_movements`. (2) كل جدول تشغيلي فيه `pharmacy_id`. (3) الفلوس `decimal(12,2)`.

`availability_state` بيتحدث في نفس الـ transaction بتاعة أي حركة مخزون، وده اللي بيخلي الـ feed دقيق وبسيط.

---

## 7. ليه صيدلية تستخدمه؟ (إجابة للمناقشة)

- **السيستم له قيمة لوحده** (حتى من غير التطبيق): تنبيه انتهاء ونواقص، جرد، تقارير. الصيدلية تتبناه عشان ده.
- النشر **ميزة إضافية بتجيب عملاء**، مش شرط للاستخدام، وبإيد الصيدلية.
- التسجيل مجاني في الـ MVP، والـ SaaS (اشتراك) خطوة بعد التخرج.

---

## 8. Flutter Windows (اللي هيتسألوا فيه)

### المكتبات
`flutter_riverpod` · `go_router` · `dio` · `json_serializable` (أو `freezed`) · `intl` · `pdf` + `printing` · `window_manager` · `flutter_secure_storage`

### هيكل المشروع (Feature-first)
```
lib/
  core/        # api_client (dio)، theme، router، errors، utils
  features/
    auth/      # data/ (repo + models) · providers/ · ui/
    catalog/
    inventory/
    purchasing/
    pos/
    reports/
    publishing/
```
**قاعدة:** الـ UI ما بتكلمش dio مباشرة. UI ← Provider ← Repository ← API.

### قرارات مهمة
- **Riverpod:** state واضح وقابل للاختبار، من غير boilerplate كتير.
- **باركود سكانر على Windows:** السكانر USB بيتصرف زي كيبورد (بيكتب الرقم + Enter) ← خلي حقل البحث دايمًا Focused في الـ POS، ومفيش مكتبة مطلوبة.
- **اختصارات كيبورد في الـ POS:** `Shortcuts` + `Actions` (مثلاً F2 بحث، F9 دفع). ده فرق كبير في الإحساس "احترافي".
- **الطباعة:** `printing` + `pdf` بإيصال 80mm.
- **الأخطاء:** طبقة واحدة تحوّل أخطاء dio لرسائل مفهومة (401 ← تسجيل دخول، 422 ← أخطاء الحقول، شبكة ← "تحقق من الاتصال").
- **اللغة:** عربي RTL كامل من اليوم الأول (`flutter_localizations`).
- **اختبار:** 5–8 اختبارات فقط على أهم Providers والـ POS calculation (حساب الإجمالي والخصم).

### أسئلة متوقعة في المناقشة
| السؤال | الإجابة |
|---|---|
| ليه Flutter Windows؟ | نفس لغة الموبايل والتيم، ومنتج Desktop مناسب للـ POS |
| ليه Riverpod؟ | state فصل واضح، سهل الاختبار، بيمنع تسرب منطق الـ API للـ UI |
| إزاي بتتعامل مع الباركود؟ | السكانر بيتصرف كيبورد، حقل بحث Focused + Enter |
| لو النت قطع؟ | رسائل واضحة وإعادة محاولة. الـ Offline مكتوب Future Work والـ API متصمم يسمح بيه |
| إزاي بتتأكد إن الحساب صح؟ | الحساب في Provider واحد ومغطى بـ Unit Tests، والسيرفر بيعيد الحساب ويتحقق |

> **لا تنسى:** الحساب النهائي (الإجمالي، الخصم، الكمية) **السيرفر هو اللي بيحسبه ويتحقق منه**. التطبيق للعرض بس.

---

## 9. الجدول الزمني (8 أسابيع)

| الأسبوع | الهدف |
|---|---|
| 1 | OpenAPI contract (يتسلّم للفريق التاني) + ERD + Figma + Auth + Multi-tenant |
| 2 | الكتالوج + الاستيراد + **Sandbox بـ data وهمية للفريق التاني** |
| 3 | المخزون والباتشات والتنبيهات + `availability_state` |
| 4 | المشتريات والموردين |
| 5 | POS + FEFO + المرتجع + الإيصال |
| 6 | التقارير + الـ Feed الحقيقي + API Keys |
| 7 | الحجز (Should) + تكامل مع الفريق التاني + إصلاحات |
| 8 | Demo data + توثيق + بروفة |

---

## 10. التسليم

- [ ] SRS مختصر + Use Cases
- [ ] ERD + المعمارية (قسم 3)
- [ ] **OpenAPI** + Postman Collection
- [ ] Demo data: 3 صيدليات + 300 دواء + حركة مبيعات
- [ ] قسم Future Work (Webhooks، Offline، فروع...)

### سكريبت الـ Demo (7 دقايق)
1. تسجيل صيدلية ← استيراد مخزون افتتاحي
2. فاتورة شراء ← المخزون زاد
3. بيع من الـ POS ← الكمية نقصت من **أقدم باتش**
4. تقرير النواقص وقرب الانتهاء
5. تفعيل النشر
6. من تطبيق المرضى: الدواء "متوفر" ← نبيعه كله ← بعد دقيقة "مش متوفر"
7. (لو الحجز اتعمل) المريض يحجز ← الصيدلي يقبل
