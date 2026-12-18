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
  String get branchesTitle => 'الفروع';

  @override
  String get addBranch => 'إضافة فرع';

  @override
  String get editBranch => 'تعديل فرع';

  @override
  String get deleteBranch => 'حذف فرع';

  @override
  String get branchName => 'اسم الفرع';

  @override
  String get address => 'العنوان';

  @override
  String get phone => 'الهاتف';

  @override
  String get is24h => 'يعمل 24 ساعة';

  @override
  String get published => 'منشور';

  @override
  String get generateApiKey => 'إنشاء مفتاح API';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get confirmDeleteBranch => 'حذف هذا الفرع؟';

  @override
  String get noBranches => 'لا توجد فروع بعد';

  @override
  String get syncStatusTitle => 'حالة المزامنة';

  @override
  String get lastSyncedAt => 'آخر مزامنة';

  @override
  String get pendingChanges => 'تغييرات معلقة';

  @override
  String get statusSynced => 'تمت المزامنة';

  @override
  String get statusNotSynced => 'غير متزامن';

  @override
  String get syncNow => 'مزامنة الآن';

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
  String get selectBranch => 'اختيار الفرع';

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
}
