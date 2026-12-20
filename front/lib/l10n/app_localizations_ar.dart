// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام إدارة الصيدلية';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get requiredField => 'مطلوب';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get navPos => 'نقطة البيع';

  @override
  String get navInventory => 'المخزون';

  @override
  String get navReports => 'التقارير';

  @override
  String get navReservations => 'الحجوزات';

  @override
  String get navInsights => 'الرؤى';

  @override
  String get navDashboard => 'لوحة التحكم';

  @override
  String get navPharmacies => 'إدارة الصيدليات';

  @override
  String get navProducts => 'المنتجات والأدوية';

  @override
  String get navPurchases => 'المشتريات';

  @override
  String get navSuppliers => 'الموردون';

  @override
  String get navReturns => 'المرتجعات';

  @override
  String get navStocktaking => 'الجرد';

  @override
  String get navCashbox => 'الخزينة والورديات';

  @override
  String get navFinancials => 'الإدارة المالية';

  @override
  String get navUsers => 'المستخدمون';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get searchOrBarcode => 'البحث / الباركود';

  @override
  String get searchHint => 'أدخل اسم الدواء أو الباركود';

  @override
  String get noResultsFound => 'لم يتم العثور على نتائج';

  @override
  String get cartTitle => 'سلة المشتريات';

  @override
  String get cartEmpty => 'السلة فارغة';

  @override
  String get quantity => 'الكمية';

  @override
  String get totals => 'الإجماليات';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get discountLabel => 'الخصم';

  @override
  String get totalLabel => 'الإجمالي';

  @override
  String get amountPaidLabel => 'المبلغ المدفوع';

  @override
  String get changeLabel => 'الباقي';

  @override
  String get generalDiscount => 'خصم عام';

  @override
  String get payAndPrint => 'الدفع وطباعة الإيصال (F9)';

  @override
  String get clearCart => 'مسح السلة';

  @override
  String get cash => 'نقدي';

  @override
  String get cardPayment => 'بطاقة';

  @override
  String get mixedPayment => 'مختلط';

  @override
  String get paymentMethod => 'طريقة الدفع';

  @override
  String get saleCompleted => 'تم إتمام البيع بنجاح';

  @override
  String get saleQueuedOffline =>
      'لا يوجد اتصال بالإنترنت. تم حفظ البيع للمزامنة لاحقاً.';

  @override
  String get saleFailedPrefix => 'فشل إتمام البيع';

  @override
  String get outOfStock => 'غير متوفر في المخزون';

  @override
  String get amountPaidLessThanTotal => 'المبلغ المدفوع أقل من الإجمالي';

  @override
  String get address => 'العنوان';

  @override
  String get phone => 'الهاتف';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get syncCompleted => 'اكتملت المزامنة';

  @override
  String get neverSynced => 'أبداً';

  @override
  String get queuedSales => 'عمليات بيع بانتظار المزامنة';

  @override
  String get searchInsightsTitle => 'رؤى البحث';

  @override
  String get periodDays => 'الفترة (أيام)';

  @override
  String get searchQuery => 'الاستعلام';

  @override
  String get searchCount => 'عمليات البحث';

  @override
  String get successfulSearches => 'ناجحة';

  @override
  String get successRate => 'نسبة النجاح';

  @override
  String get noInsights => 'لا توجد رؤى في هذه الفترة';

  @override
  String get reservationsTitle => 'الحجوزات';

  @override
  String get reservationId => 'رقم الحجز';

  @override
  String get enterReservationId => 'أدخل رقم الحجز للبحث عنه';

  @override
  String get lookup => 'بحث';

  @override
  String get accept => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get patientName => 'المريض';

  @override
  String get drugIdLabel => 'رقم الدواء';

  @override
  String get qtyLabel => 'الكمية';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get expiresAt => 'ينتهي في';

  @override
  String get reservationNotFound => 'الحجز غير موجود';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get salesToday => 'مبيعات اليوم';

  @override
  String get salesThisMonth => 'مبيعات هذا الشهر';

  @override
  String get lowStockTitle => 'مخزون منخفض';

  @override
  String get nearExpiryTitle => 'قرب انتهاء الصلاحية';

  @override
  String get topSellingTitle => 'الأكثر مبيعاً';

  @override
  String get itemMovementTitle => 'حركة الصنف';

  @override
  String get loadReport => 'تحميل';

  @override
  String get drugId => 'رقم الدواء';

  @override
  String get movementType => 'النوع';

  @override
  String get qtyChange => 'تغير الكمية';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get noData => 'لا توجد بيانات';

  @override
  String get totalSalesCount => 'عدد المبيعات';

  @override
  String get revenue => 'الإيرادات';

  @override
  String get inventoryTitle => 'المخزون';

  @override
  String get receiveStock => 'استلام مخزون';

  @override
  String get adjustStock => 'تسوية مخزون';

  @override
  String get createPurchase => 'إنشاء مشتريات';

  @override
  String get batchNo => 'رقم التشغيلة';

  @override
  String get expiryDate => 'تاريخ الانتهاء (YYYY-MM-DD)';

  @override
  String get unitCost => 'تكلفة الوحدة';

  @override
  String get reason => 'السبب';

  @override
  String get supplierIdOptional => 'رقم المورد (اختياري)';

  @override
  String get submit => 'إرسال';

  @override
  String get stockReceived => 'تم استلام المخزون';

  @override
  String get adjustmentSaved => 'تم حفظ التسوية';

  @override
  String get purchaseCreated => 'تم إنشاء المشتريات';

  @override
  String get invalidNumber => 'رقم غير صحيح';

  @override
  String get invalidDate => 'تاريخ غير صحيح (YYYY-MM-DD)';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get refresh => 'تحديث';

  @override
  String get genericError => 'حدث خطأ ما';

  @override
  String get sessionExpired => 'انتهت الجلسة، يرجى تسجيل الدخول مرة أخرى';

  @override
  String get receiptTitle => 'إيصال مبيع';

  @override
  String get invoiceNo => 'رقم الفاتورة';

  @override
  String get item => 'الصنف';

  @override
  String get price => 'السعر';

  @override
  String get paid => 'المدفوع';

  @override
  String get thankYou => 'شكرًا لتعاملكم معنا';

  @override
  String get expiryShort => 'الصلاحية';

  @override
  String get batchShort => 'التشغيلة';

  @override
  String get onboardingTitle => 'تسجيل صيدلية جديدة';

  @override
  String get close => 'إغلاق';

  @override
  String get operationFailedPrefix => 'فشلت العملية';

  @override
  String get myPharmacy => 'صيدليتي';

  @override
  String get shiftOpen => 'الشفت مفتوح';

  @override
  String get shiftClosed => 'الشفت مغلق';

  @override
  String get since => 'منذ';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get globalSearchHint => 'البحث في النظام... (F2)';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get rememberMe => 'تذكر تسجيل الدخول على هذا الجهاز';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get sendResetLink => 'إرسال رابط الاستعادة';

  @override
  String get resetPassword => 'تعيين كلمة مرور جديدة';

  @override
  String get resetCode => 'رمز الاستعادة من البريد الإلكتروني';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get welcomeTitle => 'مرحباً بك في نظام إدارة الصيدلية';

  @override
  String get welcomeSubtitle => 'كل ما تحتاجه لإدارة صيدليتك بذكاء وكفاءة';

  @override
  String get refreshTooltip => 'تحديث';

  @override
  String get clear => 'مسح';

  @override
  String get noOpenShift => 'لا يوجد شفت مفتوح';

  @override
  String get openCashbox => 'فتح الخزينة';

  @override
  String get type => 'النوع';

  @override
  String get decrease => 'تقليل';

  @override
  String get increase => 'زيادة';

  @override
  String get resetLinkSent => 'تم إرسال رابط الاستعادة';

  @override
  String get resetFailed => 'فشل الاستعادة';

  @override
  String get adjustmentBelowZero =>
      'ستقلل التسوية المخزون أقل من الكمية الحالية';

  @override
  String get alerts => 'التنبيهات';

  @override
  String get deleteItem => 'حذف';

  @override
  String get statusOutOfStock => 'غير متوفر في المخزون';

  @override
  String statusLowStock(Object qty) {
    return 'مخزون منخفض ($qty)';
  }

  @override
  String statusAvailable(Object qty) {
    return 'متاح ($qty)';
  }

  @override
  String cartItemCountOne(Object count) {
    return '$count صنف';
  }

  @override
  String cartItemCountOther(Object count) {
    return '$count أصناف';
  }

  @override
  String get noOpenShiftMessage =>
      'لا يوجد شفت مفتوح — لا يمكن إتمام مبيعات نقدية';

  @override
  String get tabSalesToday => 'مبيعات اليوم';

  @override
  String get tabSalesMonth => 'مبيعات هذا الشهر';

  @override
  String get tabLowStock => 'مخزون منخفض';

  @override
  String get tabNearExpiry => 'قرب انتهاء';

  @override
  String get tabTopSelling => 'الأكثر مبيعاً';

  @override
  String get tabItemMovement => 'حركة الصنف';

  @override
  String get copiedClipboard => 'تم النسخ إلى الحافظة';

  @override
  String copyFailed(Object error) {
    return 'فشل النسخ: $error';
  }

  @override
  String get copyCsv => 'نسخ CSV';

  @override
  String get noLowStock => 'لا يوجد مخزون منخفض';

  @override
  String get enterItemIdLoad => 'أدخل معرف الصنف واضغط تحميل لعرض حركة الصنف';

  @override
  String expiryQty(Object expiry, Object qty) {
    return 'انتهاء: $expiry · الكمية: $qty';
  }

  @override
  String get shiftClosedSuccess => 'تم إغلاق الوردية بنجاح';

  @override
  String errorPrefix(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get closeShift => 'إغلاق الوردية';

  @override
  String get confirmCloseShift => 'تأكيد الإغلاق';

  @override
  String get errorLoading => 'خطأ في التحميل';

  @override
  String get inventoryAlerts => 'تنبيهات المخزون';

  @override
  String get noRecentActivities => 'لا توجد أنشطة حديثة';

  @override
  String get recentActivities => 'آخر الأنشطة';

  @override
  String get promoTitle => 'صحة أفضل .. لحياة أجمل';

  @override
  String get promoSubtitle => 'مع صيدليتك الذكية';

  @override
  String get ownerSummary => 'ملخص المالك';

  @override
  String get statusInactive => 'غير فعال';

  @override
  String get statusActive => 'فعال';

  @override
  String get availableCurrently => 'المتاح حالياً';

  @override
  String batchQty(Object batch, Object qty) {
    return 'تشغيلة $batch — الكمية: $qty';
  }

  @override
  String get deleteProduct => 'حذف المنتج';

  @override
  String availableQty(Object inactive, Object qty) {
    return 'متاح: $qty$inactive';
  }

  @override
  String invoiceTotal(Object id, Object status, Object total) {
    return 'فاتورة #$id · الإجمالي: $total · الحالة: $status';
  }

  @override
  String get selectPurchaseInvoice => 'اختر فاتورة الشراء لعرض أصنافها';

  @override
  String get dailySalesReport => 'تقرير المبيعات اليومي';

  @override
  String get saveSchedule => 'حفظ الجدولة';

  @override
  String scheduleSaved(Object name) {
    return 'تم حفظ جدولة التقرير: $name';
  }

  @override
  String get scheduleDeleted => 'تم حذف التقرير المجدول';

  @override
  String get statusColon => 'الحالة: ';

  @override
  String get userInitialsDefault => 'أع';

  @override
  String get offlineIndicator =>
      'غير متصل — ستتم مزامنة التغييرات عند إعادة الاتصال';

  @override
  String get onlineIndicator => 'متصل';

  @override
  String get pullToRefresh => 'اسحب للتحديث';

  @override
  String get nearExpiryExpired => 'منتهية الصلاحية';

  @override
  String nearExpiryCritical(Object days) {
    return 'تنتهي خلال $days أيام';
  }

  @override
  String nearExpirySafe(Object days) {
    return 'يبقى $days أيام';
  }

  @override
  String batchDrugTitle(Object batch, Object id) {
    return 'الدواء $id · الدفعة $batch';
  }

  @override
  String batchExpirySubtitle(Object expiry, Object qty) {
    return 'تنتهي الصلاحية: $expiry · الكمية: $qty';
  }

  @override
  String get notSpecified => 'غير محدد';

  @override
  String get kpiProductsCount => 'عدد المنتجات';

  @override
  String get kpiExpectedProfit => 'الربح المتوقع';

  @override
  String get kpiActiveReservations => 'الحجوزات النشطة';

  @override
  String get alertItemNeedsAction => 'عنصر يحتاج إجراءً';

  @override
  String get alertItemsNeedAction => 'عناصر تحتاج إجراءً';

  @override
  String get invoicesTitle => 'الفواتير';

  @override
  String get invoice => 'فاتورة';

  @override
  String get invoiceDate => 'التاريخ';

  @override
  String get invoiceCashier => 'الكاشير';

  @override
  String get invoicePayment => 'طريقة الدفع';

  @override
  String get invoiceStatus => 'الحالة';

  @override
  String get invoiceStatusCompleted => 'مكتملة';

  @override
  String get invoiceStatusReturned => 'مُرجَّعة';

  @override
  String get invoiceItem => 'الصنف';

  @override
  String get invoiceQty => 'الكمية';

  @override
  String get invoiceUnitPrice => 'سعر الوحدة';

  @override
  String get invoiceLineTotal => 'إجمالي السطر';

  @override
  String get invoiceSubtotal => 'المجموع الفرعي';

  @override
  String get invoiceDiscount => 'الخصم';

  @override
  String get invoiceTax => 'الضريبة';

  @override
  String get invoiceTotalAmount => 'الإجمالي';

  @override
  String get invoicePaid => 'المدفوع';

  @override
  String get invoiceCash => 'النقدي';

  @override
  String get invoiceCard => 'البطاقة';

  @override
  String get invoiceItems => 'الأصناف';

  @override
  String get invoiceItemsEmpty => 'لا توجد أصناف على هذه الفاتورة';

  @override
  String get invoicePrintOrReprint => 'طباعة / إعادة طباعة';

  @override
  String get invoiceShareExport => 'مشاركة / تصدير';

  @override
  String get invoiceShareFailed => 'فشل المشاركة';

  @override
  String get invoicePrintFailed => 'فشل الطباعة';

  @override
  String get invoicePreview => 'معاينة';

  @override
  String get invoiceLoadMore => 'تحميل المزيد';

  @override
  String get invoiceEnd => 'نهاية القائمة';

  @override
  String get invoiceSearchHint => 'ابحث في الفواتير...';

  @override
  String get invoiceSearchAction => 'بحث';

  @override
  String invoiceShowing(Object count, Object total) {
    return 'عرض $count من $total';
  }

  @override
  String get invoiceOpenPos => 'فتح نقطة البيع';

  @override
  String get invoiceOpenRegistry => 'فتح التقارير';

  @override
  String get noInvoices => 'لا توجد فواتير';

  @override
  String get noInvoicesMessage =>
      'لا توجد مبيعات بعد. أنشئ عملية بيع من نقطة البيع.';

  @override
  String get invoicesLoadError => 'تعذّر تحميل الفواتير';

  @override
  String get invoiceLoadError => 'تعذّر تحميل الفاتورة';

  @override
  String get invoiceNotFound => 'الفاتورة غير موجودة';

  @override
  String get invoiceView => 'عرض الفاتورة';

  @override
  String get newSale => 'عملية بيع جديدة';

  @override
  String get fromDate => 'من تاريخ';

  @override
  String get toDate => 'إلى تاريخ';

  @override
  String get applyFilters => 'تطبيق الفلاتر';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get salesHistoryTitle => 'سجل المبيعات';

  @override
  String get salesHistoryLoadError => 'تعذّر تحميل المبيعات';

  @override
  String salesHistoryShowing(Object count, Object total) {
    return 'عرض $count من $total';
  }

  @override
  String get noSales => 'لا توجد مبيعات';

  @override
  String get noSalesMessage =>
      'لا توجد مبيعات بعد. أنشئ عملية بيع من نقطة البيع.';

  @override
  String get unifiedInventoryTitle => 'المخزون';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get importCsv => 'استيراد CSV';

  @override
  String get searchProducts => 'ابحث عن منتج...';

  @override
  String get filterByCategory => 'الفئة';

  @override
  String get filterByStatus => 'الحالة';

  @override
  String get filterBySupplier => 'المورد';

  @override
  String get tabProducts => 'المنتجات';

  @override
  String get tabStockBatches => 'دفعات المخزون';

  @override
  String get tabExpiredItems => 'منتهية الصلاحية';

  @override
  String get tabPurchases => 'المشتريات';

  @override
  String get tabSuppliers => 'الموردين';

  @override
  String get tabReturns => 'المرتجعات';

  @override
  String get tabStocktaking => 'الجرد';

  @override
  String get tabStockHealth => 'صحة المخزون';

  @override
  String get addProduct => 'إضافة منتج';

  @override
  String get addPurchase => 'إضافة مشترى';

  @override
  String get addSupplier => 'إضافة مورد';

  @override
  String get createStocktake => 'جرد جديد';

  @override
  String get totalProducts => 'إجمالي المنتجات';

  @override
  String get totalQuantity => 'إجمالي الكمية';

  @override
  String get stockValue => 'قيمة المخزون';

  @override
  String get lowStockCount => 'مخزون منخفض';

  @override
  String get outOfStockCount => 'نفد من المخزون';

  @override
  String get nearExpiryCount => 'قريب الانتهاء';

  @override
  String get expiredCount => 'منتهي الصلاحية';

  @override
  String get stockHealthSummary => 'ملخص صحة المخزون';

  @override
  String get supplierLabel => 'المورد';

  @override
  String get noProducts => 'لا توجد منتجات';

  @override
  String get batchLabel => 'الدفعة';

  @override
  String get purchasedAtLabel => 'تاريخ الشراء';

  @override
  String get expiryLabel => 'تاريخ الانتهاء';

  @override
  String get noBatches => 'لا توجد دفعات مخزون';

  @override
  String get invoiceNoLabel => 'رقم الفاتورة';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get noPurchases => 'لا توجد مشتريات';

  @override
  String get noSuppliers => 'لا يوجد موردون';

  @override
  String get availableQtyLabel => 'الكمية المتاحة';

  @override
  String get noReturns => 'لا توجد مرتجعات';

  @override
  String get returnedLabel => 'الكمية المرتجعة';

  @override
  String get statusInStock => 'متوفر';

  @override
  String get statusLowStockLabel => 'مخزون منخفض';

  @override
  String get noStocktakes => 'لا توجد عمليات جرد';

  @override
  String get expiryTimeline => 'الجدول الزمني للانتهاء';

  @override
  String get daysUntilExpiry => 'يوم متبقي';

  @override
  String get statusOutOfStockLabel => 'نفد من المخزون';

  @override
  String get statusExpired => 'منتهي الصلاحية';

  @override
  String get statusNearExpiry => 'قريب الانتهاء';
}
