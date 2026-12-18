// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Save It';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabProfile => 'Profile';

  @override
  String get explorePlaceholder => 'Nearby surplus will show up here.';

  @override
  String get ordersPlaceholder => 'Your reservations will show up here.';

  @override
  String get profilePlaceholder => 'Sign in to manage your account.';

  @override
  String get logoSemantics => 'Save It logo';

  @override
  String get galleryTitle => 'Widget gallery';

  @override
  String get galleryOpen => 'Widget gallery';

  @override
  String get gallerySectionButtons => 'Buttons';

  @override
  String get gallerySectionInputs => 'Inputs';

  @override
  String get gallerySectionCard => 'Card';

  @override
  String get gallerySectionBadges => 'Badges';

  @override
  String get gallerySectionStates => 'States';

  @override
  String get buttonPrimary => 'Primary';

  @override
  String get buttonSecondary => 'Secondary';

  @override
  String get buttonText => 'Text';

  @override
  String get buttonDestructive => 'Destructive';

  @override
  String get buttonDisabled => 'Disabled';

  @override
  String get buttonLoading => 'Loading';

  @override
  String get fieldLabel => 'Email';

  @override
  String get fieldHint => 'name@example.com';

  @override
  String get fieldError => 'Enter a valid email.';

  @override
  String get fieldDisabledLabel => 'Disabled';

  @override
  String get cardTitle => 'Restaurant';

  @override
  String get cardBody => 'Surplus meals available for pickup today.';

  @override
  String get badgeReserved => 'Reserved';

  @override
  String get badgeCollected => 'Collected';

  @override
  String get badgeCancelled => 'Cancelled';

  @override
  String get badgeExpired => 'Expired';

  @override
  String get badgeDraft => 'Draft';

  @override
  String get badgeLive => 'Live';

  @override
  String get badgeSoldOut => 'Sold out';

  @override
  String get badgeHidden => 'Hidden';

  @override
  String get galleryEmptyTitle => 'Nothing here yet';

  @override
  String get galleryEmptyBody => 'This is the empty state.';

  @override
  String get galleryErrorTitle => 'Something went wrong';

  @override
  String get galleryErrorBody => 'This is the error state.';

  @override
  String get errorRetry => 'Try again';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get offlineBanner =>
      'You are offline. A saved pickup pass still opens.';

  @override
  String errorUnknown(String code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get errorSi001 => 'You cannot do that with this account.';

  @override
  String get errorSi002 => 'This account is suspended.';

  @override
  String errorSi002Contact(String email) {
    return 'This account is suspended. Contact $email.';
  }

  @override
  String get errorSi003 =>
      'You already have the maximum number of active orders.';

  @override
  String errorSi003Max(int max) {
    return 'You can have $max active orders at a time.';
  }

  @override
  String get errorSi004 => 'That quantity is over the limit for this listing.';

  @override
  String errorSi004Max(int max) {
    return 'You can reserve at most $max from one listing.';
  }

  @override
  String get errorSi005 => 'There is not enough of that item left.';

  @override
  String errorSi005Available(int available) {
    return 'Only $available left of that item.';
  }

  @override
  String get errorSi006 => 'That item is no longer available.';

  @override
  String get errorSi007 => 'A basket can only hold items from one restaurant.';

  @override
  String get errorSi010 => 'Choose a pickup time inside the allowed hours.';

  @override
  String get errorSi011 => 'The pickup window has to be today.';

  @override
  String get errorSi012 =>
      'That pickup window clashes with orders already reserved.';

  @override
  String get errorSi013 => 'This restaurant is suspended.';

  @override
  String errorSi013Contact(String email) {
    return 'This restaurant is suspended. Contact $email.';
  }

  @override
  String get errorSi020 => 'The discount is below the minimum.';

  @override
  String get errorSi021 =>
      'The quantity cannot be lower than the amount already reserved.';

  @override
  String errorSi021Reserved(int reserved) {
    return 'The quantity cannot be lower than the $reserved already reserved.';
  }

  @override
  String get errorSi030 =>
      'That code does not match an order at this restaurant.';

  @override
  String get errorSi031 => 'This order was already collected.';

  @override
  String get errorSi032 => 'This order has expired.';

  @override
  String get errorSi033 => 'This order was cancelled.';

  @override
  String get errorSi034 => 'Pickup has not started yet.';

  @override
  String get errorSi035 => 'Too many wrong codes. Wait a minute and try again.';

  @override
  String errorSi035Wait(int seconds) {
    return 'Too many wrong codes. Try again in $seconds seconds.';
  }

  @override
  String get errorSi040 => 'Choose a reason for the cancellation.';

  @override
  String get errorSi041 => 'This order cannot be cancelled.';

  @override
  String get errorSi050 => 'Too many codes were sent. Try again later.';

  @override
  String errorSi050Wait(int minutes) {
    return 'Too many codes were sent. Try again in $minutes minutes.';
  }

  @override
  String get errorSi051 =>
      'Add your name, phone, and acceptance of the terms to continue.';

  @override
  String get errorSi060 =>
      'This account cannot be deleted while an order is still reserved.';

  @override
  String get errorSi070 =>
      'An admin cannot reset or deactivate their own account.';

  @override
  String get walkthrough1Title => 'Save food, Save money!';

  @override
  String get walkthrough1Body =>
      'Join many others in reducing food waste as food venues around Abu Dhabi share their surplus food every evening at a discounted rate! Why let good food go to waste?';

  @override
  String get walkthrough2Title => 'Make your reservation';

  @override
  String get walkthrough2Body =>
      'Select what you want and get a unique pick up code, in just a few taps!';

  @override
  String get walkthrough3Title => 'Collect and pay at location';

  @override
  String get walkthrough3Body =>
      'Simply go to your selected food venue, show your unique code between the pick up time & collect your order!';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionNext => 'Next';

  @override
  String get actionGetStarted => 'Get started';

  @override
  String get locationSheetTitle => 'See food venues near you.';

  @override
  String get locationSheetBody =>
      'Allow location to see all the food venues with discounts available today!';

  @override
  String get actionAllowLocation => 'Allow location';

  @override
  String get actionChooseAreaInstead => 'Choose area instead';

  @override
  String get chooseAreaTitle => 'Choose your area';

  @override
  String get searchAreasHint => 'Search areas';

  @override
  String get areasHeader => 'Abu Dhabi areas';

  @override
  String get actionShowRestaurants => 'Show restaurants';

  @override
  String get currentLocation => 'Current location';

  @override
  String get currentLocationUnavailable =>
      'Current location isn\'t available. Choose an area.';

  @override
  String get areasLoadError => 'The area list could not be loaded.';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionContinueWithEmail => 'Continue with email';

  @override
  String get actionSendCode => 'Send code';

  @override
  String get actionResendCode => 'Resend code';

  @override
  String get signUpGateTitle => 'Log in or sign up to reserve.';

  @override
  String get signUpGateBody =>
      'You can keep browsing as a guest. Enter your email to reserve; there\'s no password.';

  @override
  String get emailAppBar => 'Log in or sign up';

  @override
  String get emailHeading => 'What\'s your email?';

  @override
  String get emailBody =>
      'We\'ll send a 6-digit code. New to Save It? You\'ll add your details next.';

  @override
  String get emailAlreadyRegistered =>
      'That email is already registered. Requesting a new code failed. Try again in a few minutes.';

  @override
  String get actionExportLogs => 'Export logs';

  @override
  String get fieldEmail => 'Email';

  @override
  String get codeAppBar => 'Enter code';

  @override
  String get codeHeading => 'Check your email.';

  @override
  String codeSentTo(String maskedEmail) {
    return 'Code sent to $maskedEmail.';
  }

  @override
  String get codeDidntGetIt => 'Didn\'t get it?';

  @override
  String get codeErrorTitle => 'Incorrect or expired code';

  @override
  String get codeErrorBody => 'Check the code or request a new one.';

  @override
  String codeResendWait(int minutes) {
    return 'Try again in $minutes min';
  }

  @override
  String get codeResendLimit => 'You can request up to 3 codes per hour.';

  @override
  String get profileSetupAppBar => 'Create your account';

  @override
  String get profileSetupHeading => 'Almost done.';

  @override
  String get profileSetupBody => 'Tell us who\'s collecting the food.';

  @override
  String get verified => 'Verified';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get phonePrefix =>
      'Include the country code, for example +44 7911 123456';

  @override
  String get phoneInvalid => 'Enter a valid phone number.';

  @override
  String get termsAgreePrefix => 'I agree to the';

  @override
  String get termsAgreeJoin => 'and';

  @override
  String get termsLink => 'Terms and Conditions';

  @override
  String get privacyLink => 'Privacy Policy';

  @override
  String get guestTitle => 'You\'re browsing as a guest.';

  @override
  String get guestBody =>
      'Log in or sign up to reserve food and see your orders.';

  @override
  String get guestOrdersTitle => 'Log in or sign up to see your orders';

  @override
  String get guestOrdersBody =>
      'Your reservations and pickup passes appear here.';

  @override
  String get actionLogOut => 'Log out';

  @override
  String get actionEdit => 'Edit';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get emailLocked => 'Your email is your login and can\'t be changed.';

  @override
  String get actionSaveChanges => 'Save changes';

  @override
  String get support => 'Support';

  @override
  String get businessModeEntry => 'Restaurant? Log in to Business mode.';

  @override
  String get businessModeBadge => 'BUSINESS MODE';

  @override
  String get bizLoginTitle => 'Restaurant log in';

  @override
  String get bizLoginBody =>
      'Use your restaurant\'s login email. We\'ll send a 6-digit code.';

  @override
  String get fieldRestaurantEmail => 'Restaurant email';

  @override
  String get bizAccountsNotePrefix =>
      'Restaurant accounts are set up by Save It. Contact ';

  @override
  String get bizAccountsNoteSuffix => ' to join.';

  @override
  String get bizAccountMissing => 'No restaurant account uses that email.';

  @override
  String get actionBackToCustomerApp => 'Back to the customer app';

  @override
  String get termsTitle => 'Restaurant terms';

  @override
  String termsIntro(String restaurant) {
    return 'Please read and accept before using Business mode for $restaurant.';
  }

  @override
  String get termsDocTitle => 'Save It Restaurant Terms';

  @override
  String get termsPending => 'Final legal text supplied by Arise Ltd.';

  @override
  String termsAccept(String restaurant) {
    return 'I have read and accept the Restaurant Terms on behalf of $restaurant';
  }

  @override
  String get actionAcceptAndContinue => 'Accept and continue';

  @override
  String get tabToday => 'Today';

  @override
  String get tabListings => 'Listings';

  @override
  String get tabScan => 'Scan';

  @override
  String get tabReports => 'Reports';

  @override
  String get businessAccount => 'Account';

  @override
  String get todayPickupWindow => 'TODAY\'S PICKUP WINDOW';

  @override
  String todayWindowRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get todayWindowShared => 'All of today\'s listings use this window';

  @override
  String get todayWindowPaused => 'Reserved orders can still be collected';

  @override
  String get pausedBannerBody =>
      'Your restaurant is paused by Save It. Existing orders can still be collected. Contact ';

  @override
  String get todayLiveListings => 'Live listings';

  @override
  String get todayItemsLeft => 'Items left';

  @override
  String get todayReservedOrders => 'Reserved orders';

  @override
  String get todayCollected => 'Collected';

  @override
  String get todayWindowMissingTitle => 'Set today\'s pickup window';

  @override
  String get todayWindowMissingBody =>
      'Listings can\'t go live until it\'s set.';

  @override
  String get actionSetPickupWindow => 'Set pickup window';

  @override
  String get actionAddListing => 'Add listing';

  @override
  String get actionRepeatYesterday => 'Repeat yesterday';

  @override
  String get businessHomeError => 'Today\'s summary could not be loaded.';

  @override
  String get businessListingsPending => 'Today\'s listings will show up here.';

  @override
  String get businessScanPending => 'Pickup scanning will show up here.';

  @override
  String get businessOrdersPending => 'Today\'s orders will show up here.';

  @override
  String get statCollectedOrders => 'Collected orders';

  @override
  String get statSales => 'Sales';

  @override
  String get reportCommission => 'Save It commission';

  @override
  String get amountDue => 'Amount due';

  @override
  String get actionDownloadPdf => 'Download PDF';

  @override
  String get actionDownloadCsv => 'Download CSV';

  @override
  String get reportEmpty => 'No orders were collected this month.';

  @override
  String get reportLoadError => 'This month’s report could not be loaded.';

  @override
  String get reportShareError =>
      'Could not share the report. Please try again.';

  @override
  String get restaurantAccountTitle => 'Restaurant account';

  @override
  String get accountReadOnly => 'Read-only';

  @override
  String get accountAddress => 'Address';

  @override
  String get accountManagerPhone => 'Manager phone';

  @override
  String get accountManagerEmail => 'Manager email (login)';

  @override
  String get accountOpeningHours => 'Opening hours';

  @override
  String accountHoursRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get accountContact => 'Contact Save It to change these details.';

  @override
  String get accountLoadError => 'Restaurant details could not be loaded.';

  @override
  String get accountMailError => 'Could not open your email app.';

  @override
  String get accountLogoutError =>
      'Could not log out. Check your connection and try again.';

  @override
  String get pickupWindowTitle => 'Pickup window';

  @override
  String get repeatYesterdayTitle => 'Repeat yesterday';

  @override
  String get listingFormTitle => 'Listing';

  @override
  String pickupWindowToday(String date) {
    return 'Today, $date';
  }

  @override
  String get pickupOpenLabel => 'Open';

  @override
  String get pickupClosedToday => 'Closed today';

  @override
  String get pickupAllowedLabel => 'Pickup allowed';

  @override
  String get pickupStartLabel => 'Start time';

  @override
  String get pickupEndLabel => 'End time';

  @override
  String get pickupWindowHint =>
      'Only times inside both ranges can be picked. Same day only. One window per day; all of today\'s listings use it.';

  @override
  String get actionSave => 'Save';

  @override
  String get listingNewTitle => 'Add listing';

  @override
  String get listingEditTitle => 'Edit listing';

  @override
  String get listingPhotoOptional => 'Photo (optional)';

  @override
  String get actionTakePhoto => 'Take photo';

  @override
  String get actionGallery => 'Gallery';

  @override
  String get fieldListingName => 'Name';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldDietaryTags => 'Dietary tags';

  @override
  String get fieldOriginalPrice => 'Original price';

  @override
  String get fieldDiscountedPrice => 'Discounted price';

  @override
  String percentOff(int percent) {
    return '$percent% off';
  }

  @override
  String discountTooSmall(int percent) {
    return 'Discount must be at least $percent%';
  }

  @override
  String discountMaxPrice(String original, String maximum) {
    return 'For $original, the price can be $maximum or less.';
  }

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String alreadyReserved(int count) {
    return '$count already reserved';
  }

  @override
  String quantityTooLow(int count) {
    return 'Quantity can\'t be lower than $count already reserved';
  }

  @override
  String quantityTooLowHint(int count) {
    return 'Set $count or more, or remove the listing (reserved orders stay active).';
  }

  @override
  String get actionSaveDraft => 'Save draft';

  @override
  String get listingFormError => 'The listing form could not be loaded.';

  @override
  String get listingDateError => 'A listing can only be offered today.';

  @override
  String get actionPublish => 'Publish';

  @override
  String get listingsError => 'Today\'s listings could not be loaded.';

  @override
  String get listingsEmptyTitle => 'No listings yet';

  @override
  String get listingsEmptyBody => 'Add today\'s surplus, or repeat yesterday.';

  @override
  String listingsLeft(int left, int total) {
    return '$left of $total left';
  }

  @override
  String removeListingTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String removeListingReserved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count reserved orders stay active. The customer can still collect them today.',
      one: '1 reserved order stays active. The customer can still collect it today.',
    );
    return '$_temp0';
  }

  @override
  String get removeListingPlain =>
      'This listing will be hidden from customers.';

  @override
  String get actionRemoveListing => 'Remove listing';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get repeatYesterdayError =>
      'Yesterday\'s listings could not be copied.';

  @override
  String get repeatYesterdayEmptyTitle => 'Nothing to repeat';

  @override
  String get repeatYesterdayEmptyBody => 'Yesterday had no live listings.';

  @override
  String repeatYesterdayBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Yesterday\'s $count listings are copied as drafts. Review them, then publish.',
      one:
          'Yesterday\'s listing is copied as a draft. Review it, then publish.',
    );
    return '$_temp0';
  }

  @override
  String actionPublishAll(int count) {
    return 'Publish all ($count)';
  }

  @override
  String get showingFoodNear => 'Showing food near';

  @override
  String get searchRestaurants => 'Search restaurants';

  @override
  String get filters => 'Filters';

  @override
  String restaurantsWithin(int count, String radius) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restaurants within $radius',
      one: '1 restaurant within $radius',
    );
    return '$_temp0';
  }

  @override
  String get nearestFirst => 'Nearest first';

  @override
  String pickupRange(String start, String end) {
    return 'Pickup $start to $end';
  }

  @override
  String fromPrice(String price) {
    return 'From $price';
  }

  @override
  String itemsLeft(int count) {
    return '$count left';
  }

  @override
  String get filterCategory => 'Category';

  @override
  String get filterChooseOne => 'Choose one';

  @override
  String get filterDietary => 'Dietary';

  @override
  String get filterChooseAny => 'Choose any';

  @override
  String get filterNoNuts => 'No nuts';

  @override
  String get actionClear => 'Clear';

  @override
  String actionShowResults(int count) {
    return 'Show results ($count)';
  }

  @override
  String get emptyNearbyTitle => 'No food near you right now';

  @override
  String get emptyNearbyBody =>
      'Restaurants post surplus food each day. Check back later or try another area.';

  @override
  String get actionChangeArea => 'Change area';

  @override
  String get emptySearchTitle => 'No restaurants match';

  @override
  String get emptySearchBody => 'Try another name, or clear your filters.';

  @override
  String get actionClearSearch => 'Clear search';

  @override
  String openingHoursToday(String open, String close) {
    return 'Opening hours today $open to $close';
  }

  @override
  String get closedToday => 'Closed today';

  @override
  String get pickupToday => 'Pickup today';

  @override
  String get directions => 'Directions';

  @override
  String get availableToday => 'Available today';

  @override
  String get quantity => 'Quantity';

  @override
  String maxPerOrder(int count) {
    return 'Max $count per order';
  }

  @override
  String addToBasket(String price) {
    return 'Add to basket · $price';
  }

  @override
  String get newBasketTitle => 'Start a new basket?';

  @override
  String newBasketBody(String restaurant, String item, String next) {
    return 'Your basket has items from $restaurant. Clear it to add $item from $next.';
  }

  @override
  String get actionClearAndAdd => 'Clear and add';

  @override
  String basketBar(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items · $total',
      one: '1 item · $total',
    );
    return '$_temp0';
  }

  @override
  String get viewBasket => 'View basket';

  @override
  String get basketTitle => 'Basket';

  @override
  String get basketEmpty => 'Your basket is empty.';

  @override
  String aedEach(String price) {
    return '$price each';
  }

  @override
  String get totalToPay => 'Total to pay at the counter';

  @override
  String get inclVat => 'incl. VAT';

  @override
  String get payAtCounter =>
      'Pay at the counter when you collect. There\'s no payment in the app.';

  @override
  String activeOrderLimit(int count) {
    return 'You have $count active orders. Collect one before reserving again.';
  }

  @override
  String get actionReserve => 'Reserve';

  @override
  String get actionViewOrders => 'View my orders';

  @override
  String get confirmReservationTitle => 'Confirm reservation';

  @override
  String get confirmReservation => 'Confirm reservation';

  @override
  String get pickupWindowLabel => 'Pickup window';

  @override
  String get itemsLabel => 'Items';

  @override
  String pickupTodayRange(String start, String end) {
    return 'Today, $start to $end';
  }

  @override
  String itemTimes(String name, int count) {
    return '$name × $count';
  }

  @override
  String get noShowWarning =>
      'Please collect during the pickup window. Missed pickups count as no-shows and can pause your reservations.';

  @override
  String stockChanged(String name, int count) {
    return 'Sorry, $name now has only $count left.';
  }

  @override
  String stockChangedGone(String name) {
    return 'Sorry, $name is no longer available.';
  }

  @override
  String get nothingReserved => 'Nothing has been reserved yet.';

  @override
  String onlyCountLeft(int count) {
    return 'Only $count left';
  }

  @override
  String get updateBasket => 'Update basket';

  @override
  String get reservationsPaused =>
      'Reservations are paused on your account because of missed pickups.';

  @override
  String get pickupPassTitle => 'Pickup pass';

  @override
  String get orderDetailsTitle => 'Order details';

  @override
  String get statusReserved => 'RESERVED';

  @override
  String get showCode => 'Show the QR code or tell staff this code';

  @override
  String get pickupQrSemantics => 'Pickup QR code';

  @override
  String get toPayAtCounter => 'To pay at the counter';

  @override
  String closesInHours(int hours, int minutes) {
    return 'Closes in $hours h $minutes min';
  }

  @override
  String closesInMinutes(int minutes) {
    return 'Closes in $minutes min';
  }

  @override
  String get windowClosed => 'Closed';

  @override
  String get offlinePass => 'Offline: showing saved pass';

  @override
  String get ordersActive => 'Active';

  @override
  String get ordersPast => 'Past';

  @override
  String get ordersLoadMore => 'Load more orders';

  @override
  String get ordersEmptyPast => 'No past orders.';

  @override
  String get ordersLoadFailed => 'Couldn\'t load orders.';

  @override
  String get retry => 'Retry';

  @override
  String todayPickupRange(String start, String end) {
    return 'Today · $start to $end';
  }

  @override
  String orderCardMeta(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $total';
  }

  @override
  String get statusCollected => 'COLLECTED';

  @override
  String get statusCancelled => 'CANCELLED';

  @override
  String get statusExpired => 'EXPIRED';

  @override
  String cancelledByRestaurant(String reason) {
    return 'Cancelled by restaurant: $reason';
  }

  @override
  String get nothingToPay => 'There\'s nothing to pay.';

  @override
  String get expiredNoShow => 'Not collected in time; counts as a no-show';

  @override
  String windowEndedAt(String time) {
    return 'The pickup window ended at $time.';
  }

  @override
  String get reasonSoldOut => 'Sold out';

  @override
  String get reasonClosingEarly => 'Closing early';

  @override
  String get reasonCustomerRequest => 'Customer request';

  @override
  String missedPickups(int count) {
    return 'You\'ve missed $count pickups. One more and reservations will be paused.';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String get reservationConfirmed => 'Reservation confirmed';

  @override
  String get remindBeforePickup => 'Get reminded before pickup';

  @override
  String get reminderBody =>
      'We\'ll remind you 30 min before your pickup window closes, and tell you if your order changes.';

  @override
  String get allowNotifications => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String reservationsPausedContact(String email) {
    return 'Reservations are paused on your account because of missed pickups. Contact $email.';
  }

  @override
  String get offlineLastLoaded =>
      'No internet connection. Showing what was last loaded.';

  @override
  String get offlineEmptyTitle => 'No internet connection';

  @override
  String get offlineEmptyBody => 'Check your connection and try again.';

  @override
  String get scanTitle => 'Scan pickup code';

  @override
  String get scanInstruction => 'Point the camera at the customer\'s QR code';

  @override
  String get actionEnterCodeInstead => 'Enter code instead';

  @override
  String get torch => 'Torch';

  @override
  String get enterCodeTitle => 'Enter pickup code';

  @override
  String get enterCodeBody =>
      'Type the 6-character code from the customer\'s pass.';

  @override
  String get enterCodeHelp => 'Letters and numbers. Not case-sensitive.';

  @override
  String get actionConfirmCode => 'Confirm code';

  @override
  String get pickupResultTitle => 'Pickup result';

  @override
  String get resultCollected => 'Collected';

  @override
  String get collectAtCounter => 'Collect at the counter';

  @override
  String resultMeta(String name, String items) {
    return '$name · $items';
  }

  @override
  String itemCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get actionScanNext => 'Scan next';

  @override
  String get actionDone => 'Done';

  @override
  String resultTooEarlyTitle(String time) {
    return 'Pick up starts at $time. Come back again soon!';
  }

  @override
  String get resultInvalidTitle => 'Invalid code';

  @override
  String resultInvalidBody(String restaurant, String code) {
    return 'No order at $restaurant matches \"$code\". Check the code and try again.';
  }

  @override
  String resultInvalidQr(String restaurant) {
    return 'No order at $restaurant matches this QR code. Check it and try again.';
  }

  @override
  String get resultDuplicateTitle => 'Already collected';

  @override
  String resultCollectedAt(String time) {
    return 'Collected at $time. Don\'t hand over again.';
  }

  @override
  String get resultExpiredTitle => 'Expired';

  @override
  String get resultCancelledTitle => 'Cancelled';

  @override
  String resultCancelledBody(String reason) {
    return 'This order was cancelled: $reason. Don\'t hand it over.';
  }

  @override
  String get actionBackToScanner => 'Back to scanner';

  @override
  String get reasonOther => 'Other';

  @override
  String get bizOfflineBody =>
      'Orders may be out of date. Scanning needs a connection.';

  @override
  String get ordersSubtitle => 'Today · newest first';

  @override
  String get filterAll => 'All';

  @override
  String get filterReserved => 'Reserved';

  @override
  String get filterCollected => 'Collected';

  @override
  String get filterCancelled => 'Cancelled';

  @override
  String get filterExpired => 'Expired';

  @override
  String get orderCode => 'Order code';

  @override
  String get reservedAt => 'Reserved';

  @override
  String reservedTodayAt(String time) {
    return 'Today, $time';
  }

  @override
  String get pickupLabel => 'Pickup';

  @override
  String get itemsHeader => 'Items';

  @override
  String get toCollectAtCounter => 'To collect at the counter';

  @override
  String get actionMarkCollected => 'Mark as collected (enter code)';

  @override
  String get actionCancelOrder => 'Cancel order';

  @override
  String cancelOrderTitle(String name) {
    return 'Cancel $name\'s order?';
  }

  @override
  String get reasonRequired => 'Reason (required)';

  @override
  String cancelNotifyNote(String name) {
    return '$name will be notified with this reason by push and email.';
  }

  @override
  String get actionKeepOrder => 'Keep order';

  @override
  String get cancelOtherHint => 'Add a note for the customer';

  @override
  String get cancellationWarningBody =>
      'Cancellations are adding up. Another one can pause the restaurant.';

  @override
  String get actionDeleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'This permanently removes your name, email and phone number. Past orders are kept without your details for restaurant reports. This can\'t be undone.';

  @override
  String get deleteBlockedTitle => 'You have an active order.';

  @override
  String get deleteBlockedBody =>
      'You can delete your account after it\'s collected or the pickup window ends.';

  @override
  String get actionViewOrder => 'View order';

  @override
  String get actionClose => 'Close';

  @override
  String get noOrdersTodayTitle => 'No orders today';

  @override
  String get noOrdersTodayBody =>
      'New orders appear here, and you\'ll get a notification for each one.';

  @override
  String get bizOrdersError => 'We couldn\'t load today\'s orders.';
}
