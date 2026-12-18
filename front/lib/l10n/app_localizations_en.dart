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
  String get branchesTitle => 'Branches';

  @override
  String get addBranch => 'Add branch';

  @override
  String get editBranch => 'Edit branch';

  @override
  String get deleteBranch => 'Delete branch';

  @override
  String get branchName => 'Branch name';

  @override
  String get address => 'Address';

  @override
  String get phone => 'Phone';

  @override
  String get is24h => 'Open 24 hours';

  @override
  String get published => 'Published';

  @override
  String get generateApiKey => 'Generate API key';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get confirmDeleteBranch => 'Delete this branch?';

  @override
  String get noBranches => 'No branches yet';

  @override
  String get syncStatusTitle => 'Sync Status';

  @override
  String get lastSyncedAt => 'Last synced';

  @override
  String get pendingChanges => 'Pending changes';

  @override
  String get statusSynced => 'Synced';

  @override
  String get statusNotSynced => 'Not synced';

  @override
  String get syncNow => 'Sync now';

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
  String get invoiceNo => 'Invoice #';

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
  String get selectBranch => 'Select branch';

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
}
