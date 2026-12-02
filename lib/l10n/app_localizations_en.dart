// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Jaipur Pharmacy Pickup';

  @override
  String get storeSubtitle => 'Johari Bazar, Jaipur • OTC Counter Pickup';

  @override
  String get demoBanner => 'Demo Only • No Payments • No Prescriptions';

  @override
  String get signInTitle => 'Welcome Back';

  @override
  String get signInSubtitle =>
      'Sign in to browse OTC items and reserve a quick counter pickup.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'asha@jaipur.in';

  @override
  String get emailValidationError => 'Please enter a valid email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => '6+ characters';

  @override
  String get passwordValidationError =>
      'Password must be at least 6 characters';

  @override
  String get signInButton => 'Sign In';

  @override
  String get signInDemoHint =>
      'Demo sign-in: any valid email and 6+ character password works.';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmBody =>
      'Your saved cart and pickup requests stay cached on this device.';

  @override
  String get cancel => 'Cancel';

  @override
  String get navCatalogue => 'Catalogue';

  @override
  String get navSearch => 'Search';

  @override
  String get navCart => 'Cart';

  @override
  String get navRequests => 'My Requests';

  @override
  String get catalogueTitle => 'OTC Catalogue';

  @override
  String get allCategories => 'All';

  @override
  String get inStock => 'In stock';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get addToCart => 'Add to Cart';

  @override
  String addedToCart(String productName) {
    return '$productName added to cart';
  }

  @override
  String get viewCart => 'View Cart';

  @override
  String get toggleViewMode => 'Switch grid or list view';

  @override
  String get refreshCatalogue => 'Refresh catalogue';

  @override
  String get loadingMessage => 'Loading items...';

  @override
  String get errorGenericTitle => 'Something went wrong';

  @override
  String get retry => 'Retry';

  @override
  String get emptyCatalogueTitle => 'No products available';

  @override
  String get emptyCatalogueSubtitle =>
      'Pull down or tap Retry to load the pharmacy catalogue.';

  @override
  String get searchTitle => 'Search Products';

  @override
  String get searchHint => 'Search paracetamol, antacid, bandages...';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get searchPromptTitle => 'Find OTC essentials';

  @override
  String get searchPromptSubtitle =>
      'Type a product name or category to filter items available for pickup.';

  @override
  String get searchNoResultsTitle => 'No matching products';

  @override
  String get searchNoResultsSubtitle =>
      'Try another keyword such as ORS, vitamin, or cream.';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items found',
      one: '1 item found',
    );
    return '$_temp0';
  }

  @override
  String get productDetailsTitle => 'Product Details';

  @override
  String get packSizeLabel => 'Pack size';

  @override
  String get priceLabel => 'Price';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get productNotFound => 'Product not found';

  @override
  String get cartTitle => 'Pickup Cart';

  @override
  String get emptyCartTitle => 'Your pickup cart is empty';

  @override
  String get emptyCartSubtitle =>
      'Add over-the-counter items from the catalogue to reserve them for pickup.';

  @override
  String get browseCatalogue => 'Browse Catalogue';

  @override
  String decreaseQuantity(String productName) {
    return 'Decrease quantity of $productName';
  }

  @override
  String increaseQuantity(String productName) {
    return 'Increase quantity of $productName';
  }

  @override
  String removeItem(String productName) {
    return 'Remove $productName';
  }

  @override
  String get totalPayableAtCounter => 'Estimated total (pay at store counter)';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get proceedToPickup => 'Reserve for Pickup';

  @override
  String get pickupFormTitle => 'Pickup Details';

  @override
  String get pickupFormSubtitle =>
      'Tell us who is picking up and when you will visit our Johari Bazar counter.';

  @override
  String get customerNameLabel => 'Full name';

  @override
  String get customerNameHint => 'e.g., Aarav Sharma';

  @override
  String get customerNameError =>
      'Please enter your full name (at least 2 characters)';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => '10-digit Indian mobile number';

  @override
  String get phoneError => 'Enter a valid 10-digit Indian mobile number';

  @override
  String get pickupDateTimeLabel => 'Pickup date & time';

  @override
  String get choosePickupDateTime => 'Choose pickup date & time';

  @override
  String get pickupDateTimeError =>
      'Please select a future pickup date and time';

  @override
  String get orderSummaryTitle => 'Reservation Summary';

  @override
  String get submitReservation => 'Confirm Pickup Request';

  @override
  String reservationSubmitted(String id) {
    return 'Pickup request $id reserved!';
  }

  @override
  String get requestsTitle => 'My Requests';

  @override
  String get emptyRequestsTitle => 'No pickup requests yet';

  @override
  String get emptyRequestsSubtitle =>
      'Once you reserve items from your cart, your pickup slips will appear here.';

  @override
  String reservationIdLabel(String id) {
    return 'Request #$id';
  }

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusReadyForPickup => 'Ready for Pickup';

  @override
  String get pickupAtLabel => 'Pickup slot';

  @override
  String get customerLabel => 'Name';

  @override
  String get switchLanguage => 'Switch language (EN / हिं)';

  @override
  String get languageCodeBadge => 'EN';

  @override
  String get toggleTheme => 'Toggle light or dark theme';

  @override
  String productImageSemantics(String productName) {
    return 'Image of $productName';
  }

  @override
  String get offlineCacheNotice => 'Offline cache active • Showing saved data';

  @override
  String get refreshFailedMessage =>
      'Could not refresh catalogue. Showing saved products.';
}
