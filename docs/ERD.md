# ERD — نظام إدارة الصيدلية (Pharmacy ERP MVP)

## Mermaid ER Diagram

```mermaid
erDiagram
    pharmacies ||--o{ users : "contains"
    pharmacies ||--o{ suppliers : "has"
    pharmacies ||--o{ purchase_invoices : "issues"
    pharmacies ||--o{ stock_batches : "holds"
    pharmacies ||--o{ stock_movements : "logs"
    pharmacies ||--o{ sales : "makes"
    pharmacies ||--o{ availability_state : "publishes"
    pharmacies ||--o{ reservations : "receives"

    users }o--|| pharmacies : "belongs to"
    suppliers }o--|| pharmacies : "belongs to"

    purchase_invoices ||--|{ purchase_items : "contains"
    purchase_invoices }o--|| suppliers : "from"

    purchase_items }o--|| drugs : "references"
    purchase_items }o--|| purchase_invoices : "part of"

    drugs ||--o{ stock_batches : "has batches"
    drugs ||--o{ stock_movements : "moves"
    drugs ||--o{ sale_items : "sold in"
    drugs ||--o{ availability_state : "status in"
    drugs ||--o{ reservations : "reserved in"

    stock_batches ||--|{ purchase_items : "received as"
    stock_batches ||--|{ stock_movements : "moves in"
    stock_batches ||--|{ sale_items : "sold from (FEFO)"
    stock_batches }o--|| drugs : "of"
    stock_batches }o--|| pharmacies : "at"

    stock_movements }o--|| drugs : "for"
    stock_movements }o--|| stock_batches : "batch ref"
    stock_movements }o--|| pharmacies : "at"

    sales ||--|{ sale_items : "contains"
    sales }o--|| pharmacies : "at"
    sales }o--|| users : "by"

    sale_items }o--|| sales : "in"
    sale_items }o--|| drugs : "of"
    sale_items }o--|| stock_batches : "batch (FEFO)"

    availability_state }o--|| pharmacies : "at"
    availability_state }o--|| drugs : "of"

    reservations }o--|| pharmacies : "at"
    reservations }o--|| drugs : "for"
    reservations }o--|| stock_batches : "batch reserved"

    api_clients ||--o{ reservations : "makes"
```

## Tables & Columns

### pharmacies
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| name | varchar | not null | اسم الصيدلية |
| address | text | | العنوان |
| lat | decimal(10,7) | | خط عرض |
| lng | decimal(10,7) | | خط طول |
| phone | varchar | | رقم الهاتف |
| is_24h | boolean | default false | تعمل 24 ساعة |
| working_hours | json | | ساعات العمل per day |
| is_published | boolean | default false | منشورة في تطبيق المرضى |
| last_activity_at | datetime | | آخر نشاط للـ feed |
| created_at | datetime | | |
| updated_at | datetime | | |

### users
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | الصيدلية |
| name | varchar | not null | اسم المستخدم |
| email | varchar | unique | البريد الإلكتروني |
| password | varchar | not null | كلمة المرور (hashed) |
| role | enum | owner/pharmacist/cashier | الدور |
| created_at | datetime | | |
| updated_at | datetime | | |

### drugs
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | الصيدلية (tenant) |
| name_ar | varchar | not null | الاسم بالعربية |
| name_en | varchar | | الاسم بالإنجليزية |
| active_ingredient | varchar | | المادة الفعالة |
| form | varchar | | الشكل (tablet, capsule, syrup) |
| strength | varchar | | التركيز (مثل 500mg) |
| price | decimal(12,2) | | سعر البيع |
| barcodes | json | | قائمة الباركودات |
| deleted | boolean | default false | حذف ناعم |
| created_at | datetime | | |
| updated_at | datetime | | |

### suppliers
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | |
| name | varchar | not null | اسم المورد |
| phone | varchar | | |
| address | text | | |
| created_at | datetime | | |
| updated_at | datetime | | |

### purchase_invoices
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | |
| supplier_id | bigint | FK→suppliers | |
| total | decimal(12,2) | | الإجمالى |
| received_at | datetime | | تاريخ الاستلام |
| status | varchar | | pending/received |
| created_at | datetime | | |
| updated_at | datetime | | |

### purchase_items
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| purchase_invoice_id | bigint | FK→purchase_invoices | |
| drug_id | bigint | FK→drugs | |
| qty | int | | الكمية |
| unit_cost | decimal(12,2) | | تكلفة الوحدة |
| expiry_date | date | | تاريخ الانتهاء |
| batch_no | varchar | | رقم الدفعة |
| created_at | datetime | | |

### stock_batches
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | |
| drug_id | bigint | FK→drugs | |
| batch_no | varchar | | رقم الدفعة |
| expiry_date | date | | تاريخ الانتهاء |
| qty | int | | الكمية المتاحة |
| unit_cost | decimal(12,2) | | تكلفة الوحدة |
| created_at | datetime | | |
| updated_at | datetime | | |

### stock_movements
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | |
| drug_id | bigint | FK→drugs | |
| stock_batch_id | bigint | FK→stock_batches | nullable |
| type | enum | receive/sale/return/adjust | نوع الحركة |
| qty_change | int | | تغيير الكمية (+/-) |
| ref | varchar | | مرجع (sale_id, purchase_id, etc.) |
| created_at | datetime | | |

### sales
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | |
| user_id | bigint | FK→users | الكاشير |
| total | decimal(12,2) | | الإجمالى النهائي |
| discount | decimal(12,2) | | الخصم المطبق |
| payment_method | varchar | | cash/card |
| amount_paid | decimal(12,2) | | المبلغ المدفوع |
| change_amount | decimal(12,2) | | الباقي المُردَد |
| created_at | datetime | | |
| updated_at | datetime | | |

### sale_items
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| sale_id | bigint | FK→sales | |
| drug_id | bigint | FK→drugs | |
| stock_batch_id | bigint | FK→stock_batches | FEFO batch |
| qty | int | | الكمية |
| unit_price | decimal(12,2) | | سعر الوحدة |
| discount | decimal(12,2) | | خصم السطر |
| line_total | decimal(12,2) | | إجمالي السطر |
| created_at | datetime | | |

### availability_state
| Column | Type | Constraints | Description |
|---|---|---|---|
| pharmacy_id | bigint | PK (part of) | |
| drug_id | bigint | PK (part of) | |
| status | enum | in_stock/low/out | حالة التوافر |
| price | decimal(12,2) | | سعر البيع الحالي |
| previous_status | enum | | الحالة السابقة (لتتبع التغييرات) |
| updated_at | datetime | | وقت آخر تحديث |
| unique index: (pharmacy_id, drug_id) | | | |

### api_clients
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| key | varchar | unique | مفتاح API للمستهلك |
| consumer_name | varchar | | اسم المستهلك (مثل pharmacy_finder) |
| rate_limit | int | | الحد الأقصى للطلبات في الدقيقة |
| created_at | datetime | | |
| updated_at | datetime | | |

### reservations
| Column | Type | Constraints | Description |
|---|---|---|---|
| id | bigint | PK | |
| pharmacy_id | bigint | FK→pharmacies | |
| drug_id | bigint | FK→drugs | |
| stock_batch_id | bigint | FK→stock_batches | |
| qty | int | | الكمية المطلوبة |
| reserved_qty | int | | الكمية المحجوزة فعلياً |
| patient_name | varchar | | اسم المريض |
| phone | varchar | | هاتف المريض |
| status | enum | pending/accepted/rejected/expired | حالة الحجز |
| expires_at | datetime | | انتهاء الصلاحية (ساعتين) |
| created_at | datetime | | |
| updated_at | datetime | | |

## Business Rules (ERD Level)
1. **كل جدول تشغيلي فيه pharmacy_id** — عزل متعدد العملاء (multi-tenant)
2. **الكمية لا تُعدل مباشرة** — كل تغيير يُسجل في `stock_movements` داخل transaction
3. **الصرف FEFO** — أقدم بانتهاء صالح يُصرف أولاً
4. **availability_state يُحدث في نفس transaction** لأي حركة مخزون
5. **feed يُرسل صف فقط عند تغيير الحالة** (ليس في كل بيع)
6. **(api_clients غير tenant-scoped)** — عالمي لكل المستهلكين

## Relationship Cardinality
- pharmacy 1:N users (every user belongs to exactly one pharmacy)
- pharmacy 1:N suppliers
- pharmacy 1:N purchase_invoices
- pharmacy 1:N stock_batches
- pharmacy 1:N stock_movements
- pharmacy 1:N sales
- pharmacy 1:N availability_state (via unique composite key)
- pharmacy 1:N reservations
- drug 1:N stock_batches
- drug 1:N stock_movements
- drug 1:N sale_items
- drug 1:N availability_state
- drug 1:N reservations
- purchase_invoice 1:N purchase_items
- stock_batch 1:N purchase_items (received as)
- stock_batch 1:N stock_movements
- stock_batch 1:N sale_items (FEFO source)
- sale 1:N sale_items
- api_client 1:N reservations (Should)