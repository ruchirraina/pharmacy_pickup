// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'जयपुर फ़ार्मेसी पिकअप';

  @override
  String get storeSubtitle => 'जौहरी बाज़ार, जयपुर • काउंटर पिकअप';

  @override
  String get demoBanner =>
      'केवल डेमो • कोई भुगतान नहीं • कोई प्रिस्क्रिप्शन नहीं';

  @override
  String get signInTitle => 'स्वागत है';

  @override
  String get signInSubtitle =>
      'ओटीसी उत्पाद देखने और काउंटर पिकअप बुक करने के लिए साइन इन करें।';

  @override
  String get emailLabel => 'ईमेल पता';

  @override
  String get emailHint => 'asha@jaipur.in';

  @override
  String get emailValidationError => 'कृपया एक मान्य ईमेल पता दर्ज करें';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get passwordHint => 'कम से कम 6 अक्षर';

  @override
  String get passwordValidationError =>
      'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए';

  @override
  String get signInButton => 'साइन इन करें';

  @override
  String get signInDemoHint =>
      'डेमो साइन-इन: कोई भी मान्य ईमेल और 6+ अक्षरों का पासवर्ड काम करेगा।';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get signOutConfirmTitle => 'साइन आउट करें?';

  @override
  String get signOutConfirmBody =>
      'आपका कार्ट और पिकअप अनुरोध इस डिवाइस पर सुरक्षित रहेंगे।';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get navCatalogue => 'सूची';

  @override
  String get navSearch => 'खोजें';

  @override
  String get navCart => 'कार्ट';

  @override
  String get navRequests => 'मेरे अनुरोध';

  @override
  String get catalogueTitle => 'ओटीसी उत्पाद सूची';

  @override
  String get allCategories => 'सभी';

  @override
  String get inStock => 'उपलब्ध';

  @override
  String get outOfStock => 'स्टॉक में नहीं';

  @override
  String get addToCart => 'कार्ट में जोड़ें';

  @override
  String addedToCart(String productName) {
    return '$productName कार्ट में जोड़ा गया';
  }

  @override
  String get viewCart => 'कार्ट देखें';

  @override
  String get toggleViewMode => 'ग्रिड या सूची दृश्य बदलें';

  @override
  String get refreshCatalogue => 'सूची रीफ़्रेश करें';

  @override
  String get loadingMessage => 'उत्पाद लोड हो रहे हैं...';

  @override
  String get errorGenericTitle => 'कुछ गलत हो गया';

  @override
  String get retry => 'पुनः प्रयास करें';

  @override
  String get emptyCatalogueTitle => 'कोई उत्पाद उपलब्ध नहीं';

  @override
  String get emptyCatalogueSubtitle =>
      'फ़ार्मेसी सूची लोड करने के लिए पुनः प्रयास करें।';

  @override
  String get searchTitle => 'उत्पाद खोजें';

  @override
  String get searchHint => 'पैरासिटामोल, एंटासिड, पट्टी खोजें...';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get searchPromptTitle => 'ज़रूरी ओटीसी उत्पाद खोजें';

  @override
  String get searchPromptSubtitle =>
      'पिकअप के लिए उपलब्ध आइटम फ़िल्टर करने के लिए नाम या श्रेणी लिखें।';

  @override
  String get searchNoResultsTitle => 'कोई उत्पाद नहीं मिला';

  @override
  String get searchNoResultsSubtitle =>
      'कृपया दूसरा शब्द आज़माएँ जैसे ओआरएस, विटामिन या क्रीम।';

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count उत्पाद मिले',
      one: '1 उत्पाद मिला',
    );
    return '$_temp0';
  }

  @override
  String get productDetailsTitle => 'उत्पाद विवरण';

  @override
  String get packSizeLabel => 'पैक आकार';

  @override
  String get priceLabel => 'कीमत';

  @override
  String get quantityLabel => 'मात्रा';

  @override
  String get productNotFound => 'उत्पाद नहीं मिला';

  @override
  String get cartTitle => 'पिकअप कार्ट';

  @override
  String get emptyCartTitle => 'आपका पिकअप कार्ट खाली है';

  @override
  String get emptyCartSubtitle =>
      'पिकअप के लिए बुक करने हेतु सूची से उत्पाद जोड़ें।';

  @override
  String get browseCatalogue => 'सूची देखें';

  @override
  String decreaseQuantity(String productName) {
    return '$productName की मात्रा कम करें';
  }

  @override
  String increaseQuantity(String productName) {
    return '$productName की मात्रा बढ़ाएँ';
  }

  @override
  String removeItem(String productName) {
    return '$productName हटाएँ';
  }

  @override
  String get totalPayableAtCounter => 'अनुमानित कुल (दुकान काउंटर पर भुगतान)';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आइटम',
      one: '1 आइटम',
    );
    return '$_temp0';
  }

  @override
  String get proceedToPickup => 'पिकअप के लिए बुक करें';

  @override
  String get pickupFormTitle => 'पिकअप विवरण';

  @override
  String get pickupFormSubtitle =>
      'बताएँ कि कौन और कब जौहरी बाज़ार काउंटर से सामान लेगा।';

  @override
  String get customerNameLabel => 'पूरा नाम';

  @override
  String get customerNameHint => 'जैसे, आरव शर्मा';

  @override
  String get customerNameError =>
      'कृपया अपना पूरा नाम दर्ज करें (कम से कम 2 अक्षर)';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get phoneHint => '10 अंकों का भारतीय मोबाइल नंबर';

  @override
  String get phoneError => 'मान्य 10 अंकों का भारतीय मोबाइल नंबर दर्ज करें';

  @override
  String get pickupDateTimeLabel => 'पिकअप दिनांक और समय';

  @override
  String get choosePickupDateTime => 'पिकअप दिनांक और समय चुनें';

  @override
  String get pickupDateTimeError => 'कृपया भविष्य का पिकअप दिनांक और समय चुनें';

  @override
  String get orderSummaryTitle => 'अनुरोध सारांश';

  @override
  String get submitReservation => 'पिकअप अनुरोध की पुष्टि करें';

  @override
  String reservationSubmitted(String id) {
    return 'पिकअप अनुरोध $id बुक हो गया!';
  }

  @override
  String get requestsTitle => 'मेरे अनुरोध';

  @override
  String get emptyRequestsTitle => 'अभी तक कोई पिकअप अनुरोध नहीं';

  @override
  String get emptyRequestsSubtitle =>
      'कार्ट से आइटम बुक करने के बाद आपकी पिकअप रसीद यहाँ दिखेगी।';

  @override
  String reservationIdLabel(String id) {
    return 'अनुरोध #$id';
  }

  @override
  String get statusConfirmed => 'पुष्ट';

  @override
  String get statusReadyForPickup => 'पिकअप के लिए तैयार';

  @override
  String get pickupAtLabel => 'पिकअप समय';

  @override
  String get customerLabel => 'नाम';

  @override
  String get switchLanguage => 'भाषा बदलें (EN / हिं)';

  @override
  String get languageCodeBadge => 'हिं';

  @override
  String get toggleTheme => 'लाइट या डार्क थीम बदलें';

  @override
  String productImageSemantics(String productName) {
    return '$productName का चित्र';
  }

  @override
  String get offlineCacheNotice => 'ऑफ़लाइन कैश सक्रिय • सहेजा गया डेटा';

  @override
  String get refreshFailedMessage =>
      'सूची रीफ़्रेश नहीं हो सकी। सहेजे गए उत्पाद दिखाए जा रहे हैं।';
}
