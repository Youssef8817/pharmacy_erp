import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy Management System'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logout;

  /// No description provided for @navPos.
  ///
  /// In en, this message translates to:
  /// **'Point of Sale'**
  String get navPos;

  /// No description provided for @navInventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get navInventory;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navReservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get navReservations;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navPharmacies.
  ///
  /// In en, this message translates to:
  /// **'Pharmacies'**
  String get navPharmacies;

  /// No description provided for @navProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// No description provided for @navPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get navPurchases;

  /// No description provided for @navSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get navSuppliers;

  /// No description provided for @navReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get navReturns;

  /// No description provided for @navStocktaking.
  ///
  /// In en, this message translates to:
  /// **'Stocktaking'**
  String get navStocktaking;

  /// No description provided for @navCashbox.
  ///
  /// In en, this message translates to:
  /// **'Cashbox & Shifts'**
  String get navCashbox;

  /// No description provided for @navFinancials.
  ///
  /// In en, this message translates to:
  /// **'Financials'**
  String get navFinancials;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @searchOrBarcode.
  ///
  /// In en, this message translates to:
  /// **'Search / Barcode'**
  String get searchOrBarcode;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Enter drug name or barcode'**
  String get searchHint;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping Cart'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get cartEmpty;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get quantity;

  /// No description provided for @totals.
  ///
  /// In en, this message translates to:
  /// **'Totals'**
  String get totals;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// No description provided for @amountPaidLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get amountPaidLabel;

  /// No description provided for @changeLabel.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeLabel;

  /// No description provided for @generalDiscount.
  ///
  /// In en, this message translates to:
  /// **'General discount'**
  String get generalDiscount;

  /// No description provided for @payAndPrint.
  ///
  /// In en, this message translates to:
  /// **'Pay & Print Receipt (F9)'**
  String get payAndPrint;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear cart'**
  String get clearCart;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @cardPayment.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get cardPayment;

  /// No description provided for @mixedPayment.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get mixedPayment;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @saleCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sale completed successfully'**
  String get saleCompleted;

  /// No description provided for @saleQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Sale saved for later sync.'**
  String get saleQueuedOffline;

  /// No description provided for @saleFailedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Failed to complete sale'**
  String get saleFailedPrefix;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @amountPaidLessThanTotal.
  ///
  /// In en, this message translates to:
  /// **'Amount paid is less than the total'**
  String get amountPaidLessThanTotal;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @syncCompleted.
  ///
  /// In en, this message translates to:
  /// **'Sync completed'**
  String get syncCompleted;

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get neverSynced;

  /// No description provided for @queuedSales.
  ///
  /// In en, this message translates to:
  /// **'Queued sales waiting to sync'**
  String get queuedSales;

  /// No description provided for @searchInsightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Insights'**
  String get searchInsightsTitle;

  /// No description provided for @periodDays.
  ///
  /// In en, this message translates to:
  /// **'Period (days)'**
  String get periodDays;

  /// No description provided for @searchQuery.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get searchQuery;

  /// No description provided for @searchCount.
  ///
  /// In en, this message translates to:
  /// **'Searches'**
  String get searchCount;

  /// No description provided for @successfulSearches.
  ///
  /// In en, this message translates to:
  /// **'Successful'**
  String get successfulSearches;

  /// No description provided for @successRate.
  ///
  /// In en, this message translates to:
  /// **'Success rate'**
  String get successRate;

  /// No description provided for @noInsights.
  ///
  /// In en, this message translates to:
  /// **'No insights for this period'**
  String get noInsights;

  /// No description provided for @reservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationsTitle;

  /// No description provided for @reservationId.
  ///
  /// In en, this message translates to:
  /// **'Reservation ID'**
  String get reservationId;

  /// No description provided for @enterReservationId.
  ///
  /// In en, this message translates to:
  /// **'Enter a reservation ID to look it up'**
  String get enterReservationId;

  /// No description provided for @lookup.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get lookup;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @patientName.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patientName;

  /// No description provided for @drugIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Drug ID'**
  String get drugIdLabel;

  /// No description provided for @qtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get qtyLabel;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @expiresAt.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expiresAt;

  /// No description provided for @reservationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Reservation not found'**
  String get reservationNotFound;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @salesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales Today'**
  String get salesToday;

  /// No description provided for @salesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales This Month'**
  String get salesThisMonth;

  /// No description provided for @lowStockTitle.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get lowStockTitle;

  /// No description provided for @nearExpiryTitle.
  ///
  /// In en, this message translates to:
  /// **'Near Expiry'**
  String get nearExpiryTitle;

  /// No description provided for @topSellingTitle.
  ///
  /// In en, this message translates to:
  /// **'Top Selling'**
  String get topSellingTitle;

  /// No description provided for @itemMovementTitle.
  ///
  /// In en, this message translates to:
  /// **'Item Movement'**
  String get itemMovementTitle;

  /// No description provided for @loadReport.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get loadReport;

  /// No description provided for @drugId.
  ///
  /// In en, this message translates to:
  /// **'Drug ID'**
  String get drugId;

  /// No description provided for @movementType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get movementType;

  /// No description provided for @qtyChange.
  ///
  /// In en, this message translates to:
  /// **'Qty change'**
  String get qtyChange;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @totalSalesCount.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get totalSalesCount;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @inventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventoryTitle;

  /// No description provided for @receiveStock.
  ///
  /// In en, this message translates to:
  /// **'Receive Stock'**
  String get receiveStock;

  /// No description provided for @adjustStock.
  ///
  /// In en, this message translates to:
  /// **'Adjust Stock'**
  String get adjustStock;

  /// No description provided for @createPurchase.
  ///
  /// In en, this message translates to:
  /// **'Create Purchase'**
  String get createPurchase;

  /// No description provided for @batchNo.
  ///
  /// In en, this message translates to:
  /// **'Batch No.'**
  String get batchNo;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (YYYY-MM-DD)'**
  String get expiryDate;

  /// No description provided for @unitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit cost'**
  String get unitCost;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @supplierIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Supplier ID (optional)'**
  String get supplierIdOptional;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @stockReceived.
  ///
  /// In en, this message translates to:
  /// **'Stock received'**
  String get stockReceived;

  /// No description provided for @adjustmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Adjustment saved'**
  String get adjustmentSaved;

  /// No description provided for @purchaseCreated.
  ///
  /// In en, this message translates to:
  /// **'Purchase created'**
  String get purchaseCreated;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get invalidNumber;

  /// No description provided for @invalidDate.
  ///
  /// In en, this message translates to:
  /// **'Invalid date (YYYY-MM-DD)'**
  String get invalidDate;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericError;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired, please sign in again'**
  String get sessionExpired;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales Receipt'**
  String get receiptTitle;

  /// No description provided for @invoiceNo.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceNo;

  /// No description provided for @item.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get item;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your business'**
  String get thankYou;

  /// No description provided for @expiryShort.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiryShort;

  /// No description provided for @batchShort.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batchShort;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy Onboarding'**
  String get onboardingTitle;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @operationFailedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Operation failed'**
  String get operationFailedPrefix;

  /// No description provided for @myPharmacy.
  ///
  /// In en, this message translates to:
  /// **'My Pharmacy'**
  String get myPharmacy;

  /// No description provided for @shiftOpen.
  ///
  /// In en, this message translates to:
  /// **'Shift Open'**
  String get shiftOpen;

  /// No description provided for @shiftClosed.
  ///
  /// In en, this message translates to:
  /// **'Shift Closed'**
  String get shiftClosed;

  /// No description provided for @since.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get since;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// No description provided for @globalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search system... (F2)'**
  String get globalSearchHint;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me on this device'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get resetPassword;

  /// No description provided for @resetCode.
  ///
  /// In en, this message translates to:
  /// **'Reset code from the email'**
  String get resetCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Pharmacy Management System'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Everything you need to manage your pharmacy smartly and efficiently'**
  String get welcomeSubtitle;

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @noOpenShift.
  ///
  /// In en, this message translates to:
  /// **'No open shift'**
  String get noOpenShift;

  /// No description provided for @openCashbox.
  ///
  /// In en, this message translates to:
  /// **'Open cashbox'**
  String get openCashbox;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent'**
  String get resetLinkSent;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset failed'**
  String get resetFailed;

  /// No description provided for @adjustmentBelowZero.
  ///
  /// In en, this message translates to:
  /// **'Adjustment would deplete stock below current quantity'**
  String get adjustmentBelowZero;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @deleteItem.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteItem;

  /// No description provided for @statusOutOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get statusOutOfStock;

  /// No description provided for @statusLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock ({qty})'**
  String statusLowStock(Object qty);

  /// No description provided for @statusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available ({qty})'**
  String statusAvailable(Object qty);

  /// No description provided for @cartItemCountOne.
  ///
  /// In en, this message translates to:
  /// **'{count} item'**
  String cartItemCountOne(Object count);

  /// No description provided for @cartItemCountOther.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String cartItemCountOther(Object count);

  /// No description provided for @noOpenShiftMessage.
  ///
  /// In en, this message translates to:
  /// **'No open shift — cash sales not available'**
  String get noOpenShiftMessage;

  /// No description provided for @tabSalesToday.
  ///
  /// In en, this message translates to:
  /// **'Sales Today'**
  String get tabSalesToday;

  /// No description provided for @tabSalesMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales This Month'**
  String get tabSalesMonth;

  /// No description provided for @tabLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low Stock'**
  String get tabLowStock;

  /// No description provided for @tabNearExpiry.
  ///
  /// In en, this message translates to:
  /// **'Near Expiry'**
  String get tabNearExpiry;

  /// No description provided for @tabTopSelling.
  ///
  /// In en, this message translates to:
  /// **'Top Selling'**
  String get tabTopSelling;

  /// No description provided for @tabItemMovement.
  ///
  /// In en, this message translates to:
  /// **'Item Movement'**
  String get tabItemMovement;

  /// No description provided for @copiedClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedClipboard;

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'Copy failed: {error}'**
  String copyFailed(Object error);

  /// No description provided for @copyCsv.
  ///
  /// In en, this message translates to:
  /// **'Copy CSV'**
  String get copyCsv;

  /// No description provided for @noLowStock.
  ///
  /// In en, this message translates to:
  /// **'No low stock'**
  String get noLowStock;

  /// No description provided for @enterItemIdLoad.
  ///
  /// In en, this message translates to:
  /// **'Enter item ID and press Load to view item movement'**
  String get enterItemIdLoad;

  /// No description provided for @expiryQty.
  ///
  /// In en, this message translates to:
  /// **'Expiry: {expiry} · Qty: {qty}'**
  String expiryQty(Object expiry, Object qty);

  /// No description provided for @shiftClosedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Shift closed successfully'**
  String get shiftClosedSuccess;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorPrefix(Object error);

  /// No description provided for @closeShift.
  ///
  /// In en, this message translates to:
  /// **'Close Shift'**
  String get closeShift;

  /// No description provided for @confirmCloseShift.
  ///
  /// In en, this message translates to:
  /// **'Confirm Close'**
  String get confirmCloseShift;

  /// No description provided for @errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading'**
  String get errorLoading;

  /// No description provided for @inventoryAlerts.
  ///
  /// In en, this message translates to:
  /// **'Inventory Alerts'**
  String get inventoryAlerts;

  /// No description provided for @noRecentActivities.
  ///
  /// In en, this message translates to:
  /// **'No recent activities'**
  String get noRecentActivities;

  /// No description provided for @recentActivities.
  ///
  /// In en, this message translates to:
  /// **'Recent Activities'**
  String get recentActivities;

  /// No description provided for @promoTitle.
  ///
  /// In en, this message translates to:
  /// **'Better health .. for a better life'**
  String get promoTitle;

  /// No description provided for @promoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'With your smart pharmacy'**
  String get promoSubtitle;

  /// No description provided for @ownerSummary.
  ///
  /// In en, this message translates to:
  /// **'Owner Summary'**
  String get ownerSummary;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @availableCurrently.
  ///
  /// In en, this message translates to:
  /// **'Currently available'**
  String get availableCurrently;

  /// No description provided for @batchQty.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} — Qty: {qty}'**
  String batchQty(Object batch, Object qty);

  /// No description provided for @deleteProduct.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get deleteProduct;

  /// No description provided for @availableQty.
  ///
  /// In en, this message translates to:
  /// **'Available: {qty}{inactive}'**
  String availableQty(Object inactive, Object qty);

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Invoice #{id} · Total: {total} · Status: {status}'**
  String invoiceTotal(Object id, Object status, Object total);

  /// No description provided for @selectPurchaseInvoice.
  ///
  /// In en, this message translates to:
  /// **'Select a purchase invoice to view its items'**
  String get selectPurchaseInvoice;

  /// No description provided for @dailySalesReport.
  ///
  /// In en, this message translates to:
  /// **'Daily Sales Report'**
  String get dailySalesReport;

  /// No description provided for @saveSchedule.
  ///
  /// In en, this message translates to:
  /// **'Save Schedule'**
  String get saveSchedule;

  /// No description provided for @scheduleSaved.
  ///
  /// In en, this message translates to:
  /// **'Report schedule saved: {name}'**
  String scheduleSaved(Object name);

  /// No description provided for @scheduleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Scheduled report deleted'**
  String get scheduleDeleted;

  /// No description provided for @statusColon.
  ///
  /// In en, this message translates to:
  /// **'Status: '**
  String get statusColon;

  /// No description provided for @userInitialsDefault.
  ///
  /// In en, this message translates to:
  /// **'AE'**
  String get userInitialsDefault;

  /// No description provided for @offlineIndicator.
  ///
  /// In en, this message translates to:
  /// **'Offline — changes will sync when reconnected'**
  String get offlineIndicator;

  /// No description provided for @onlineIndicator.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineIndicator;

  /// No description provided for @pullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get pullToRefresh;

  /// No description provided for @nearExpiryExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get nearExpiryExpired;

  /// No description provided for @nearExpiryCritical.
  ///
  /// In en, this message translates to:
  /// **'Expires in {days} days'**
  String nearExpiryCritical(Object days);

  /// No description provided for @nearExpirySafe.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String nearExpirySafe(Object days);

  /// No description provided for @batchDrugTitle.
  ///
  /// In en, this message translates to:
  /// **'Drug {id} · Batch {batch}'**
  String batchDrugTitle(Object batch, Object id);

  /// No description provided for @batchExpirySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Expires: {expiry} · Qty: {qty}'**
  String batchExpirySubtitle(Object expiry, Object qty);

  /// No description provided for @notSpecified.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get notSpecified;

  /// No description provided for @kpiProductsCount.
  ///
  /// In en, this message translates to:
  /// **'Products Count'**
  String get kpiProductsCount;

  /// No description provided for @kpiExpectedProfit.
  ///
  /// In en, this message translates to:
  /// **'Expected Profit'**
  String get kpiExpectedProfit;

  /// No description provided for @kpiActiveReservations.
  ///
  /// In en, this message translates to:
  /// **'Active Reservations'**
  String get kpiActiveReservations;

  /// No description provided for @alertItemNeedsAction.
  ///
  /// In en, this message translates to:
  /// **'Item needs action'**
  String get alertItemNeedsAction;

  /// No description provided for @alertItemsNeedAction.
  ///
  /// In en, this message translates to:
  /// **'Items need action'**
  String get alertItemsNeedAction;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @invoiceDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get invoiceDate;

  /// No description provided for @invoiceCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get invoiceCashier;

  /// No description provided for @invoicePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get invoicePayment;

  /// No description provided for @invoiceStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get invoiceStatus;

  /// No description provided for @invoiceStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get invoiceStatusCompleted;

  /// No description provided for @invoiceStatusReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get invoiceStatusReturned;

  /// No description provided for @invoiceItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get invoiceItem;

  /// No description provided for @invoiceQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get invoiceQty;

  /// No description provided for @invoiceUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get invoiceUnitPrice;

  /// No description provided for @invoiceLineTotal.
  ///
  /// In en, this message translates to:
  /// **'Line Total'**
  String get invoiceLineTotal;

  /// No description provided for @invoiceSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get invoiceSubtotal;

  /// No description provided for @invoiceDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get invoiceDiscount;

  /// No description provided for @invoiceTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get invoiceTax;

  /// No description provided for @invoiceTotalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoiceTotalAmount;

  /// No description provided for @invoicePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicePaid;

  /// No description provided for @invoiceCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get invoiceCash;

  /// No description provided for @invoiceCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get invoiceCard;

  /// No description provided for @invoiceItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get invoiceItems;

  /// No description provided for @invoiceItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items on this invoice'**
  String get invoiceItemsEmpty;

  /// No description provided for @invoicePrintOrReprint.
  ///
  /// In en, this message translates to:
  /// **'Print / Reprint'**
  String get invoicePrintOrReprint;

  /// No description provided for @invoiceShareExport.
  ///
  /// In en, this message translates to:
  /// **'Share / Export'**
  String get invoiceShareExport;

  /// No description provided for @invoiceShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Share failed'**
  String get invoiceShareFailed;

  /// No description provided for @invoicePrintFailed.
  ///
  /// In en, this message translates to:
  /// **'Print failed'**
  String get invoicePrintFailed;

  /// No description provided for @invoicePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get invoicePreview;

  /// No description provided for @invoiceLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get invoiceLoadMore;

  /// No description provided for @invoiceEnd.
  ///
  /// In en, this message translates to:
  /// **'End of list'**
  String get invoiceEnd;

  /// No description provided for @invoiceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search invoices...'**
  String get invoiceSearchHint;

  /// No description provided for @invoiceSearchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get invoiceSearchAction;

  /// No description provided for @invoiceShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {count} of {total}'**
  String invoiceShowing(Object count, Object total);

  /// No description provided for @invoiceOpenPos.
  ///
  /// In en, this message translates to:
  /// **'Open POS'**
  String get invoiceOpenPos;

  /// No description provided for @invoiceOpenRegistry.
  ///
  /// In en, this message translates to:
  /// **'Open reports'**
  String get invoiceOpenRegistry;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices'**
  String get noInvoices;

  /// No description provided for @noInvoicesMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no sales yet. Create a sale at the Point of Sale.'**
  String get noInvoicesMessage;

  /// No description provided for @invoicesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load invoices'**
  String get invoicesLoadError;

  /// No description provided for @invoiceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load invoice'**
  String get invoiceLoadError;

  /// No description provided for @invoiceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Invoice not found'**
  String get invoiceNotFound;

  /// No description provided for @invoiceView.
  ///
  /// In en, this message translates to:
  /// **'View invoice'**
  String get invoiceView;

  /// No description provided for @newSale.
  ///
  /// In en, this message translates to:
  /// **'New sale'**
  String get newSale;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From date'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To date'**
  String get toDate;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @salesHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales history'**
  String get salesHistoryTitle;

  /// No description provided for @salesHistoryLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load sales'**
  String get salesHistoryLoadError;

  /// No description provided for @salesHistoryShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing {count} of {total}'**
  String salesHistoryShowing(Object count, Object total);

  /// No description provided for @noSales.
  ///
  /// In en, this message translates to:
  /// **'No sales'**
  String get noSales;

  /// No description provided for @noSalesMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no sales yet. Create a sale at the Point of Sale.'**
  String get noSalesMessage;

  /// No description provided for @unifiedInventoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get unifiedInventoryTitle;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @importCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get importCsv;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get searchProducts;

  /// No description provided for @filterByCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterByCategory;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterByStatus;

  /// No description provided for @filterBySupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get filterBySupplier;

  /// No description provided for @tabProducts.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get tabProducts;

  /// No description provided for @tabStockBatches.
  ///
  /// In en, this message translates to:
  /// **'Stock batches'**
  String get tabStockBatches;

  /// No description provided for @tabExpiredItems.
  ///
  /// In en, this message translates to:
  /// **'Expired items'**
  String get tabExpiredItems;

  /// No description provided for @tabPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get tabPurchases;

  /// No description provided for @tabSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get tabSuppliers;

  /// No description provided for @tabReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get tabReturns;

  /// No description provided for @tabStocktaking.
  ///
  /// In en, this message translates to:
  /// **'Stocktaking'**
  String get tabStocktaking;

  /// No description provided for @tabStockHealth.
  ///
  /// In en, this message translates to:
  /// **'Stock health'**
  String get tabStockHealth;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @addPurchase.
  ///
  /// In en, this message translates to:
  /// **'Add purchase'**
  String get addPurchase;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get addSupplier;

  /// No description provided for @createStocktake.
  ///
  /// In en, this message translates to:
  /// **'New stocktake'**
  String get createStocktake;

  /// No description provided for @totalProducts.
  ///
  /// In en, this message translates to:
  /// **'Total products'**
  String get totalProducts;

  /// No description provided for @totalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total quantity'**
  String get totalQuantity;

  /// No description provided for @stockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock value'**
  String get stockValue;

  /// No description provided for @lowStockCount.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get lowStockCount;

  /// No description provided for @outOfStockCount.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStockCount;

  /// No description provided for @nearExpiryCount.
  ///
  /// In en, this message translates to:
  /// **'Near expiry'**
  String get nearExpiryCount;

  /// No description provided for @expiredCount.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredCount;

  /// No description provided for @stockHealthSummary.
  ///
  /// In en, this message translates to:
  /// **'Stock health summary'**
  String get stockHealthSummary;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products'**
  String get noProducts;

  /// No description provided for @batchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get batchLabel;

  /// No description provided for @purchasedAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Purchased at'**
  String get purchasedAtLabel;

  /// No description provided for @expiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry'**
  String get expiryLabel;

  /// No description provided for @noBatches.
  ///
  /// In en, this message translates to:
  /// **'No stock batches'**
  String get noBatches;

  /// No description provided for @invoiceNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice no.'**
  String get invoiceNoLabel;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @noPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get noPurchases;

  /// No description provided for @noSuppliers.
  ///
  /// In en, this message translates to:
  /// **'No suppliers'**
  String get noSuppliers;

  /// No description provided for @availableQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Available qty'**
  String get availableQtyLabel;

  /// No description provided for @noReturns.
  ///
  /// In en, this message translates to:
  /// **'No returns'**
  String get noReturns;

  /// No description provided for @returnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returnedLabel;

  /// No description provided for @statusInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get statusInStock;

  /// No description provided for @statusLowStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get statusLowStockLabel;

  /// No description provided for @noStocktakes.
  ///
  /// In en, this message translates to:
  /// **'No stocktakes'**
  String get noStocktakes;

  /// No description provided for @expiryTimeline.
  ///
  /// In en, this message translates to:
  /// **'Expiry timeline'**
  String get expiryTimeline;

  /// No description provided for @daysUntilExpiry.
  ///
  /// In en, this message translates to:
  /// **'days left'**
  String get daysUntilExpiry;

  /// No description provided for @statusOutOfStockLabel.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get statusOutOfStockLabel;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusNearExpiry.
  ///
  /// In en, this message translates to:
  /// **'Near expiry'**
  String get statusNearExpiry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
