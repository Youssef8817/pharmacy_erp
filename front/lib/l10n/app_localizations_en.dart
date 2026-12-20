// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Pharmacy Management System';

  @override
  String get login => 'Sign in';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get requiredField => 'Required';

  @override
  String get logout => 'Sign out';

  @override
  String get navPos => 'Point of Sale';

  @override
  String get navInventory => 'Inventory';

  @override
  String get navReports => 'Reports';

  @override
  String get navReservations => 'Reservations';

  @override
  String get navInsights => 'Insights';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navPharmacies => 'Pharmacies';

  @override
  String get navProducts => 'Products';

  @override
  String get navPurchases => 'Purchases';

  @override
  String get navSuppliers => 'Suppliers';

  @override
  String get navReturns => 'Returns';

  @override
  String get navStocktaking => 'Stocktaking';

  @override
  String get navCashbox => 'Cashbox & Shifts';

  @override
  String get navFinancials => 'Financials';

  @override
  String get navUsers => 'Users';

  @override
  String get navSettings => 'Settings';

  @override
  String get searchOrBarcode => 'Search / Barcode';

  @override
  String get searchHint => 'Enter drug name or barcode';

  @override
  String get noResultsFound => 'No results found';

  @override
  String get cartTitle => 'Shopping Cart';

  @override
  String get cartEmpty => 'Cart is empty';

  @override
  String get quantity => 'Qty';

  @override
  String get totals => 'Totals';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get discountLabel => 'Discount';

  @override
  String get totalLabel => 'Total';

  @override
  String get amountPaidLabel => 'Amount paid';

  @override
  String get changeLabel => 'Change';

  @override
  String get generalDiscount => 'General discount';

  @override
  String get payAndPrint => 'Pay & Print Receipt (F9)';

  @override
  String get clearCart => 'Clear cart';

  @override
  String get cash => 'Cash';

  @override
  String get cardPayment => 'Card';

  @override
  String get mixedPayment => 'Mixed';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get saleCompleted => 'Sale completed successfully';

  @override
  String get saleQueuedOffline =>
      'No internet connection. Sale saved for later sync.';

  @override
  String get saleFailedPrefix => 'Failed to complete sale';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get amountPaidLessThanTotal => 'Amount paid is less than the total';

  @override
  String get address => 'Address';

  @override
  String get phone => 'Phone';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get syncCompleted => 'Sync completed';

  @override
  String get neverSynced => 'Never';

  @override
  String get queuedSales => 'Queued sales waiting to sync';

  @override
  String get searchInsightsTitle => 'Search Insights';

  @override
  String get periodDays => 'Period (days)';

  @override
  String get searchQuery => 'Query';

  @override
  String get searchCount => 'Searches';

  @override
  String get successfulSearches => 'Successful';

  @override
  String get successRate => 'Success rate';

  @override
  String get noInsights => 'No insights for this period';

  @override
  String get reservationsTitle => 'Reservations';

  @override
  String get reservationId => 'Reservation ID';

  @override
  String get enterReservationId => 'Enter a reservation ID to look it up';

  @override
  String get lookup => 'Look up';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get patientName => 'Patient';

  @override
  String get drugIdLabel => 'Drug ID';

  @override
  String get qtyLabel => 'Quantity';

  @override
  String get statusLabel => 'Status';

  @override
  String get expiresAt => 'Expires';

  @override
  String get reservationNotFound => 'Reservation not found';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get salesToday => 'Sales Today';

  @override
  String get salesThisMonth => 'Sales This Month';

  @override
  String get lowStockTitle => 'Low Stock';

  @override
  String get nearExpiryTitle => 'Near Expiry';

  @override
  String get topSellingTitle => 'Top Selling';

  @override
  String get itemMovementTitle => 'Item Movement';

  @override
  String get loadReport => 'Load';

  @override
  String get drugId => 'Drug ID';

  @override
  String get movementType => 'Type';

  @override
  String get qtyChange => 'Qty change';

  @override
  String get dateLabel => 'Date';

  @override
  String get noData => 'No data';

  @override
  String get totalSalesCount => 'Sales';

  @override
  String get revenue => 'Revenue';

  @override
  String get inventoryTitle => 'Inventory';

  @override
  String get receiveStock => 'Receive Stock';

  @override
  String get adjustStock => 'Adjust Stock';

  @override
  String get createPurchase => 'Create Purchase';

  @override
  String get batchNo => 'Batch No.';

  @override
  String get expiryDate => 'Expiry date (YYYY-MM-DD)';

  @override
  String get unitCost => 'Unit cost';

  @override
  String get reason => 'Reason';

  @override
  String get supplierIdOptional => 'Supplier ID (optional)';

  @override
  String get submit => 'Submit';

  @override
  String get stockReceived => 'Stock received';

  @override
  String get adjustmentSaved => 'Adjustment saved';

  @override
  String get purchaseCreated => 'Purchase created';

  @override
  String get invalidNumber => 'Invalid number';

  @override
  String get invalidDate => 'Invalid date (YYYY-MM-DD)';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get genericError => 'Something went wrong';

  @override
  String get sessionExpired => 'Session expired, please sign in again';

  @override
  String get receiptTitle => 'Sales Receipt';

  @override
  String get invoiceNo => 'Invoice';

  @override
  String get item => 'Item';

  @override
  String get price => 'Price';

  @override
  String get paid => 'Paid';

  @override
  String get thankYou => 'Thank you for your business';

  @override
  String get expiryShort => 'Expiry';

  @override
  String get batchShort => 'Batch';

  @override
  String get onboardingTitle => 'Pharmacy Onboarding';

  @override
  String get close => 'Close';

  @override
  String get operationFailedPrefix => 'Operation failed';

  @override
  String get myPharmacy => 'My Pharmacy';

  @override
  String get shiftOpen => 'Shift Open';

  @override
  String get shiftClosed => 'Shift Closed';

  @override
  String get since => 'Since';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get globalSearchHint => 'Search system... (F2)';

  @override
  String get notifications => 'Notifications';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get rememberMe => 'Remember me on this device';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get resetPassword => 'Set new password';

  @override
  String get resetCode => 'Reset code from the email';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get welcomeTitle => 'Welcome to Pharmacy Management System';

  @override
  String get welcomeSubtitle =>
      'Everything you need to manage your pharmacy smartly and efficiently';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get clear => 'Clear';

  @override
  String get noOpenShift => 'No open shift';

  @override
  String get openCashbox => 'Open cashbox';

  @override
  String get type => 'Type';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get resetLinkSent => 'Reset link sent';

  @override
  String get resetFailed => 'Reset failed';

  @override
  String get adjustmentBelowZero =>
      'Adjustment would deplete stock below current quantity';

  @override
  String get alerts => 'Alerts';

  @override
  String get deleteItem => 'Delete';

  @override
  String get statusOutOfStock => 'Out of stock';

  @override
  String statusLowStock(Object qty) {
    return 'Low stock ($qty)';
  }

  @override
  String statusAvailable(Object qty) {
    return 'Available ($qty)';
  }

  @override
  String cartItemCountOne(Object count) {
    return '$count item';
  }

  @override
  String cartItemCountOther(Object count) {
    return '$count items';
  }

  @override
  String get noOpenShiftMessage => 'No open shift — cash sales not available';

  @override
  String get tabSalesToday => 'Sales Today';

  @override
  String get tabSalesMonth => 'Sales This Month';

  @override
  String get tabLowStock => 'Low Stock';

  @override
  String get tabNearExpiry => 'Near Expiry';

  @override
  String get tabTopSelling => 'Top Selling';

  @override
  String get tabItemMovement => 'Item Movement';

  @override
  String get copiedClipboard => 'Copied to clipboard';

  @override
  String copyFailed(Object error) {
    return 'Copy failed: $error';
  }

  @override
  String get copyCsv => 'Copy CSV';

  @override
  String get noLowStock => 'No low stock';

  @override
  String get enterItemIdLoad =>
      'Enter item ID and press Load to view item movement';

  @override
  String expiryQty(Object expiry, Object qty) {
    return 'Expiry: $expiry · Qty: $qty';
  }

  @override
  String get shiftClosedSuccess => 'Shift closed successfully';

  @override
  String errorPrefix(Object error) {
    return 'Error: $error';
  }

  @override
  String get closeShift => 'Close Shift';

  @override
  String get confirmCloseShift => 'Confirm Close';

  @override
  String get errorLoading => 'Error loading';

  @override
  String get inventoryAlerts => 'Inventory Alerts';

  @override
  String get noRecentActivities => 'No recent activities';

  @override
  String get recentActivities => 'Recent Activities';

  @override
  String get promoTitle => 'Better health .. for a better life';

  @override
  String get promoSubtitle => 'With your smart pharmacy';

  @override
  String get ownerSummary => 'Owner Summary';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get statusActive => 'Active';

  @override
  String get availableCurrently => 'Currently available';

  @override
  String batchQty(Object batch, Object qty) {
    return 'Batch $batch — Qty: $qty';
  }

  @override
  String get deleteProduct => 'Delete Product';

  @override
  String availableQty(Object inactive, Object qty) {
    return 'Available: $qty$inactive';
  }

  @override
  String invoiceTotal(Object id, Object status, Object total) {
    return 'Invoice #$id · Total: $total · Status: $status';
  }

  @override
  String get selectPurchaseInvoice =>
      'Select a purchase invoice to view its items';

  @override
  String get dailySalesReport => 'Daily Sales Report';

  @override
  String get saveSchedule => 'Save Schedule';

  @override
  String scheduleSaved(Object name) {
    return 'Report schedule saved: $name';
  }

  @override
  String get scheduleDeleted => 'Scheduled report deleted';

  @override
  String get statusColon => 'Status: ';

  @override
  String get userInitialsDefault => 'AE';

  @override
  String get offlineIndicator => 'Offline — changes will sync when reconnected';

  @override
  String get onlineIndicator => 'Online';

  @override
  String get pullToRefresh => 'Pull to refresh';

  @override
  String get nearExpiryExpired => 'Expired';

  @override
  String nearExpiryCritical(Object days) {
    return 'Expires in $days days';
  }

  @override
  String nearExpirySafe(Object days) {
    return '$days days left';
  }

  @override
  String batchDrugTitle(Object batch, Object id) {
    return 'Drug $id · Batch $batch';
  }

  @override
  String batchExpirySubtitle(Object expiry, Object qty) {
    return 'Expires: $expiry · Qty: $qty';
  }

  @override
  String get notSpecified => 'Not specified';

  @override
  String get kpiProductsCount => 'Products Count';

  @override
  String get kpiExpectedProfit => 'Expected Profit';

  @override
  String get kpiActiveReservations => 'Active Reservations';

  @override
  String get alertItemNeedsAction => 'Item needs action';

  @override
  String get alertItemsNeedAction => 'Items need action';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get invoice => 'Invoice';

  @override
  String get invoiceDate => 'Date';

  @override
  String get invoiceCashier => 'Cashier';

  @override
  String get invoicePayment => 'Payment';

  @override
  String get invoiceStatus => 'Status';

  @override
  String get invoiceStatusCompleted => 'Completed';

  @override
  String get invoiceStatusReturned => 'Returned';

  @override
  String get invoiceItem => 'Item';

  @override
  String get invoiceQty => 'Qty';

  @override
  String get invoiceUnitPrice => 'Unit Price';

  @override
  String get invoiceLineTotal => 'Line Total';

  @override
  String get invoiceSubtotal => 'Subtotal';

  @override
  String get invoiceDiscount => 'Discount';

  @override
  String get invoiceTax => 'Tax';

  @override
  String get invoiceTotalAmount => 'Total';

  @override
  String get invoicePaid => 'Paid';

  @override
  String get invoiceCash => 'Cash';

  @override
  String get invoiceCard => 'Card';

  @override
  String get invoiceItems => 'Items';

  @override
  String get invoiceItemsEmpty => 'No items on this invoice';

  @override
  String get invoicePrintOrReprint => 'Print / Reprint';

  @override
  String get invoiceShareExport => 'Share / Export';

  @override
  String get invoiceShareFailed => 'Share failed';

  @override
  String get invoicePrintFailed => 'Print failed';

  @override
  String get invoicePreview => 'Preview';

  @override
  String get invoiceLoadMore => 'Load more';

  @override
  String get invoiceEnd => 'End of list';

  @override
  String get invoiceSearchHint => 'Search invoices...';

  @override
  String get invoiceSearchAction => 'Search';

  @override
  String invoiceShowing(Object count, Object total) {
    return 'Showing $count of $total';
  }

  @override
  String get invoiceOpenPos => 'Open POS';

  @override
  String get invoiceOpenRegistry => 'Open reports';

  @override
  String get noInvoices => 'No invoices';

  @override
  String get noInvoicesMessage =>
      'There are no sales yet. Create a sale at the Point of Sale.';

  @override
  String get invoicesLoadError => 'Could not load invoices';

  @override
  String get invoiceLoadError => 'Could not load invoice';

  @override
  String get invoiceNotFound => 'Invoice not found';

  @override
  String get invoiceView => 'View invoice';

  @override
  String get newSale => 'New sale';

  @override
  String get fromDate => 'From date';

  @override
  String get toDate => 'To date';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get salesHistoryTitle => 'Sales history';

  @override
  String get salesHistoryLoadError => 'Could not load sales';

  @override
  String salesHistoryShowing(Object count, Object total) {
    return 'Showing $count of $total';
  }

  @override
  String get noSales => 'No sales';

  @override
  String get noSalesMessage =>
      'There are no sales yet. Create a sale at the Point of Sale.';

  @override
  String get unifiedInventoryTitle => 'Inventory';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get importCsv => 'Import CSV';

  @override
  String get searchProducts => 'Search products...';

  @override
  String get filterByCategory => 'Category';

  @override
  String get filterByStatus => 'Status';

  @override
  String get filterBySupplier => 'Supplier';

  @override
  String get tabProducts => 'Products';

  @override
  String get tabStockBatches => 'Stock batches';

  @override
  String get tabExpiredItems => 'Expired items';

  @override
  String get tabPurchases => 'Purchases';

  @override
  String get tabSuppliers => 'Suppliers';

  @override
  String get tabReturns => 'Returns';

  @override
  String get tabStocktaking => 'Stocktaking';

  @override
  String get tabStockHealth => 'Stock health';

  @override
  String get addProduct => 'Add product';

  @override
  String get addPurchase => 'Add purchase';

  @override
  String get addSupplier => 'Add supplier';

  @override
  String get createStocktake => 'New stocktake';

  @override
  String get totalProducts => 'Total products';

  @override
  String get totalQuantity => 'Total quantity';

  @override
  String get stockValue => 'Stock value';

  @override
  String get lowStockCount => 'Low stock';

  @override
  String get outOfStockCount => 'Out of stock';

  @override
  String get nearExpiryCount => 'Near expiry';

  @override
  String get expiredCount => 'Expired';

  @override
  String get stockHealthSummary => 'Stock health summary';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get noProducts => 'No products';

  @override
  String get batchLabel => 'Batch';

  @override
  String get purchasedAtLabel => 'Purchased at';

  @override
  String get expiryLabel => 'Expiry';

  @override
  String get noBatches => 'No stock batches';

  @override
  String get invoiceNoLabel => 'Invoice no.';

  @override
  String get amountLabel => 'Amount';

  @override
  String get noPurchases => 'No purchases';

  @override
  String get noSuppliers => 'No suppliers';

  @override
  String get availableQtyLabel => 'Available qty';

  @override
  String get noReturns => 'No returns';

  @override
  String get returnedLabel => 'Returned';

  @override
  String get statusInStock => 'In stock';

  @override
  String get statusLowStockLabel => 'Low stock';

  @override
  String get noStocktakes => 'No stocktakes';

  @override
  String get expiryTimeline => 'Expiry timeline';

  @override
  String get daysUntilExpiry => 'days left';

  @override
  String get statusOutOfStockLabel => 'Out of stock';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusNearExpiry => 'Near expiry';
}
