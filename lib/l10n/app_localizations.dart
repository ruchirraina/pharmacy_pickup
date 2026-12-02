import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Jaipur Pharmacy Pickup'**
  String get appTitle;

  /// No description provided for @storeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Johari Bazar, Jaipur • OTC Counter Pickup'**
  String get storeSubtitle;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo Only • No Payments • No Prescriptions'**
  String get demoBanner;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to browse OTC items and reserve a quick counter pickup.'**
  String get signInSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'asha@jaipur.in'**
  String get emailHint;

  /// No description provided for @emailValidationError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get emailValidationError;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'6+ characters'**
  String get passwordHint;

  /// No description provided for @passwordValidationError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordValidationError;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// No description provided for @signInDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo sign-in: any valid email and 6+ character password works.'**
  String get signInDemoHint;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved cart and pickup requests stay cached on this device.'**
  String get signOutConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @navCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Catalogue'**
  String get navCatalogue;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navCart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get navCart;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get navRequests;

  /// No description provided for @catalogueTitle.
  ///
  /// In en, this message translates to:
  /// **'OTC Catalogue'**
  String get catalogueTitle;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get addToCart;

  /// No description provided for @addedToCart.
  ///
  /// In en, this message translates to:
  /// **'{productName} added to cart'**
  String addedToCart(String productName);

  /// No description provided for @viewCart.
  ///
  /// In en, this message translates to:
  /// **'View Cart'**
  String get viewCart;

  /// No description provided for @toggleViewMode.
  ///
  /// In en, this message translates to:
  /// **'Switch grid or list view'**
  String get toggleViewMode;

  /// No description provided for @refreshCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalogue'**
  String get refreshCatalogue;

  /// No description provided for @loadingMessage.
  ///
  /// In en, this message translates to:
  /// **'Loading items...'**
  String get loadingMessage;

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGenericTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @emptyCatalogueTitle.
  ///
  /// In en, this message translates to:
  /// **'No products available'**
  String get emptyCatalogueTitle;

  /// No description provided for @emptyCatalogueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pull down or tap Retry to load the pharmacy catalogue.'**
  String get emptyCatalogueSubtitle;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Products'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search paracetamol, antacid, bandages...'**
  String get searchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searchPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Find OTC essentials'**
  String get searchPromptTitle;

  /// No description provided for @searchPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type a product name or category to filter items available for pickup.'**
  String get searchPromptSubtitle;

  /// No description provided for @searchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching products'**
  String get searchNoResultsTitle;

  /// No description provided for @searchNoResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword such as ORS, vitamin, or cream.'**
  String get searchNoResultsSubtitle;

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item found} other{{count} items found}}'**
  String searchResultsCount(int count);

  /// No description provided for @productDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetailsTitle;

  /// No description provided for @packSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pack size'**
  String get packSizeLabel;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get priceLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get productNotFound;

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup Cart'**
  String get cartTitle;

  /// No description provided for @emptyCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Your pickup cart is empty'**
  String get emptyCartTitle;

  /// No description provided for @emptyCartSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add over-the-counter items from the catalogue to reserve them for pickup.'**
  String get emptyCartSubtitle;

  /// No description provided for @browseCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Browse Catalogue'**
  String get browseCatalogue;

  /// No description provided for @decreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity of {productName}'**
  String decreaseQuantity(String productName);

  /// No description provided for @increaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity of {productName}'**
  String increaseQuantity(String productName);

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {productName}'**
  String removeItem(String productName);

  /// No description provided for @totalPayableAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Estimated total (pay at store counter)'**
  String get totalPayableAtCounter;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @proceedToPickup.
  ///
  /// In en, this message translates to:
  /// **'Reserve for Pickup'**
  String get proceedToPickup;

  /// No description provided for @pickupFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup Details'**
  String get pickupFormTitle;

  /// No description provided for @pickupFormSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us who is picking up and when you will visit our Johari Bazar counter.'**
  String get pickupFormSubtitle;

  /// No description provided for @customerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get customerNameLabel;

  /// No description provided for @customerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Aarav Sharma'**
  String get customerNameHint;

  /// No description provided for @customerNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name (at least 2 characters)'**
  String get customerNameError;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit Indian mobile number'**
  String get phoneHint;

  /// No description provided for @phoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Indian mobile number'**
  String get phoneError;

  /// No description provided for @pickupDateTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup date & time'**
  String get pickupDateTimeLabel;

  /// No description provided for @choosePickupDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose pickup date & time'**
  String get choosePickupDateTime;

  /// No description provided for @pickupDateTimeError.
  ///
  /// In en, this message translates to:
  /// **'Please select a future pickup date and time'**
  String get pickupDateTimeError;

  /// No description provided for @orderSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservation Summary'**
  String get orderSummaryTitle;

  /// No description provided for @submitReservation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Pickup Request'**
  String get submitReservation;

  /// No description provided for @reservationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Pickup request {id} reserved!'**
  String reservationSubmitted(String id);

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get requestsTitle;

  /// No description provided for @emptyRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'No pickup requests yet'**
  String get emptyRequestsTitle;

  /// No description provided for @emptyRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Once you reserve items from your cart, your pickup slips will appear here.'**
  String get emptyRequestsSubtitle;

  /// No description provided for @reservationIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Request #{id}'**
  String reservationIdLabel(String id);

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusReadyForPickup.
  ///
  /// In en, this message translates to:
  /// **'Ready for Pickup'**
  String get statusReadyForPickup;

  /// No description provided for @pickupAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup slot'**
  String get pickupAtLabel;

  /// No description provided for @customerLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get customerLabel;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language (EN / हिं)'**
  String get switchLanguage;

  /// No description provided for @languageCodeBadge.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageCodeBadge;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle light or dark theme'**
  String get toggleTheme;

  /// No description provided for @productImageSemantics.
  ///
  /// In en, this message translates to:
  /// **'Image of {productName}'**
  String productImageSemantics(String productName);

  /// No description provided for @offlineCacheNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline cache active • Showing saved data'**
  String get offlineCacheNotice;

  /// No description provided for @refreshFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh catalogue. Showing saved products.'**
  String get refreshFailedMessage;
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
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
