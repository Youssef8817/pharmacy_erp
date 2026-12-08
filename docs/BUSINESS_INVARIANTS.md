# Business Invariants — pharmacy_erp

> هذه القواعد **غير قابلة للتخمين**. cheaper model يجب أن يقرأها قبل أي task. أي كود يخالفها = مرفوض في review.

## I1. المخزون (Stock)
- I1.1 الكمية **لا تُعدّل مباشرة أبداً**. كل تغيير = صف في `stock_movements` داخل DB transaction.
- I1.2 الصرف FEFO: الأقرب انتهاء يصرف أولاً. إن تساوت التواريخ، الأقدم إدخالاً.
- I1.3 لا بيع لدفعة منتهية الصلاحية (expiry_date < today).
- I1.4 لا بيع إذا الكمية المطلوبة > المتوفر (sum qty of valid batches).
- I1.5 `availability_state` يتحدث في **نفس transaction** لأي حركة مخزون.
- I1.6 صف في feed يُكتب **فقط عندما تتغير الحالة** (in_stock/low/out)، ليس كل بيعة.

## I2. Multi-tenant
- I2.1 كل جدول تشغيلي فيه `pharmacy_id`.
- I2.2 Global Scope يفلتر تلقائياً حسب pharmacy_id للمستخدم المصادق.
- I2.3 اختبار عزل: صيدلية A لا ترى بيانات صيدلية B (يُختبر).

## I3. المال
- I3.1 جميع المبالغ `decimal(12,2)`. لا float/double.
- I3.2 السيرفر يحسب الإجمالي والخصم والكمية. Flutter للعرض فقط.
- I3.3 حساب POS: total = sum(qty*price) - discount; discount >= 0; discount <= total.

## I4. API عام
- I4.1 لا كميات، لا تكلفة، لا بيانات مبيعات/عملاء. حالات فقط: in_stock/low/out.
- I4.2 cursor opaque (base64 of updated_at+id). التطبيق يحفظه ويعيده كما هو.
- I4.3 الترتيب (updated_at, id). Pagination idempotent.
- I4.4 حذف/إلغاء نشر = `deleted:true` أو `is_published:false` في الـ feed، لا حذف فعلي.
- I4.5 has_more:true → كمل فوراً بدون انتظار 60s.

## I5. التوافر (Availability)
- I5.1 in_stock = qty > threshold; low = 1..threshold; out = 0.
- I5.2 threshold افتراضي = 10 (أو pharmacy setting).
- I5.3 last_activity_at أقدم من 48h → "stale" (قديم).

## I6. الحجز (Should)
- I6.1 pending → accepted|rejected|expired.
- I6.2 المخزون يُحجز فعلياً عند القبول فقط.
- I6.3 انتهاء بعد ساعتين (job).

## I7. Auth & Roles
- I7.1 أدوار: owner, pharmacist, cashier.
- I7.2 cashier لا يفعل inventory adjustment أو publishing.
- I7.3 API key per consumer (public API).

## I8. Testing
- I8.1 كل business logic حرج (FEFO, جرد، حساب POS، availability، tenant isolation، feed cursor/idempotency) له tests.
- I8.2 لا merge بدون tests خضراء.
