import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application title shown by the operating system.
  ///
  /// In en, this message translates to:
  /// **'Save It'**
  String get appTitle;

  /// Explore tab label.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// Orders tab label.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get tabOrders;

  /// Profile tab label.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Empty Explore tab while discovery is not built yet.
  ///
  /// In en, this message translates to:
  /// **'Nearby surplus will show up here.'**
  String get explorePlaceholder;

  /// Empty Orders tab while orders are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Your reservations will show up here.'**
  String get ordersPlaceholder;

  /// Empty Profile tab while the account screens are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your account.'**
  String get profilePlaceholder;

  /// Semantics label for the supplied La Logo.png mark.
  ///
  /// In en, this message translates to:
  /// **'Save It logo'**
  String get logoSemantics;

  /// Title of the dev-flavor widget gallery.
  ///
  /// In en, this message translates to:
  /// **'Widget gallery'**
  String get galleryTitle;

  /// Dev-flavor Profile action that opens the widget gallery.
  ///
  /// In en, this message translates to:
  /// **'Widget gallery'**
  String get galleryOpen;

  /// No description provided for @gallerySectionButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get gallerySectionButtons;

  /// No description provided for @gallerySectionInputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get gallerySectionInputs;

  /// No description provided for @gallerySectionCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get gallerySectionCard;

  /// No description provided for @gallerySectionBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get gallerySectionBadges;

  /// No description provided for @gallerySectionStates.
  ///
  /// In en, this message translates to:
  /// **'States'**
  String get gallerySectionStates;

  /// No description provided for @buttonPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get buttonPrimary;

  /// No description provided for @buttonSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get buttonSecondary;

  /// No description provided for @buttonText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get buttonText;

  /// No description provided for @buttonDestructive.
  ///
  /// In en, this message translates to:
  /// **'Destructive'**
  String get buttonDestructive;

  /// No description provided for @buttonDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get buttonDisabled;

  /// Semantics label while a button is busy.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get buttonLoading;

  /// No description provided for @fieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldLabel;

  /// No description provided for @fieldHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get fieldHint;

  /// No description provided for @fieldError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email.'**
  String get fieldError;

  /// No description provided for @fieldDisabledLabel.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get fieldDisabledLabel;

  /// No description provided for @cardTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get cardTitle;

  /// No description provided for @cardBody.
  ///
  /// In en, this message translates to:
  /// **'Surplus meals available for pickup today.'**
  String get cardBody;

  /// No description provided for @badgeReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get badgeReserved;

  /// No description provided for @badgeCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get badgeCollected;

  /// No description provided for @badgeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get badgeCancelled;

  /// No description provided for @badgeExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get badgeExpired;

  /// No description provided for @badgeDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get badgeDraft;

  /// No description provided for @badgeLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get badgeLive;

  /// No description provided for @badgeSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get badgeSoldOut;

  /// No description provided for @badgeHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get badgeHidden;

  /// No description provided for @galleryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get galleryEmptyTitle;

  /// No description provided for @galleryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'This is the empty state.'**
  String get galleryEmptyBody;

  /// No description provided for @galleryErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get galleryErrorTitle;

  /// No description provided for @galleryErrorBody.
  ///
  /// In en, this message translates to:
  /// **'This is the error state.'**
  String get galleryErrorBody;

  /// No description provided for @errorRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorRetry;

  /// Semantics label for the skeleton loading state.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// Banner shown when the phone has no connection.
  ///
  /// In en, this message translates to:
  /// **'You are offline. A saved pickup pass still opens.'**
  String get offlineBanner;

  /// Fallback when an RPC returns a code the app does not recognise yet.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String errorUnknown(String code);

  /// No description provided for @errorSi001.
  ///
  /// In en, this message translates to:
  /// **'You cannot do that with this account.'**
  String get errorSi001;

  /// No description provided for @errorSi002.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended.'**
  String get errorSi002;

  /// No description provided for @errorSi002Contact.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended. Contact {email}.'**
  String errorSi002Contact(String email);

  /// No description provided for @errorSi003.
  ///
  /// In en, this message translates to:
  /// **'You already have the maximum number of active orders.'**
  String get errorSi003;

  /// No description provided for @errorSi003Max.
  ///
  /// In en, this message translates to:
  /// **'You can have {max} active orders at a time.'**
  String errorSi003Max(int max);

  /// No description provided for @errorSi004.
  ///
  /// In en, this message translates to:
  /// **'That quantity is over the limit for this listing.'**
  String get errorSi004;

  /// No description provided for @errorSi004Max.
  ///
  /// In en, this message translates to:
  /// **'You can reserve at most {max} from one listing.'**
  String errorSi004Max(int max);

  /// No description provided for @errorSi005.
  ///
  /// In en, this message translates to:
  /// **'There is not enough of that item left.'**
  String get errorSi005;

  /// No description provided for @errorSi005Available.
  ///
  /// In en, this message translates to:
  /// **'Only {available} left of that item.'**
  String errorSi005Available(int available);

  /// No description provided for @errorSi006.
  ///
  /// In en, this message translates to:
  /// **'That item is no longer available.'**
  String get errorSi006;

  /// No description provided for @errorSi007.
  ///
  /// In en, this message translates to:
  /// **'A basket can only hold items from one restaurant.'**
  String get errorSi007;

  /// No description provided for @errorSi010.
  ///
  /// In en, this message translates to:
  /// **'Choose a pickup time inside the allowed hours.'**
  String get errorSi010;

  /// No description provided for @errorSi011.
  ///
  /// In en, this message translates to:
  /// **'The pickup window has to be today.'**
  String get errorSi011;

  /// No description provided for @errorSi012.
  ///
  /// In en, this message translates to:
  /// **'That pickup window clashes with orders already reserved.'**
  String get errorSi012;

  /// No description provided for @errorSi013.
  ///
  /// In en, this message translates to:
  /// **'This restaurant is suspended.'**
  String get errorSi013;

  /// No description provided for @errorSi013Contact.
  ///
  /// In en, this message translates to:
  /// **'This restaurant is suspended. Contact {email}.'**
  String errorSi013Contact(String email);

  /// No description provided for @errorSi020.
  ///
  /// In en, this message translates to:
  /// **'The discount is below the minimum.'**
  String get errorSi020;

  /// No description provided for @errorSi021.
  ///
  /// In en, this message translates to:
  /// **'The quantity cannot be lower than the amount already reserved.'**
  String get errorSi021;

  /// No description provided for @errorSi021Reserved.
  ///
  /// In en, this message translates to:
  /// **'The quantity cannot be lower than the {reserved} already reserved.'**
  String errorSi021Reserved(int reserved);

  /// No description provided for @errorSi030.
  ///
  /// In en, this message translates to:
  /// **'That code does not match an order at this restaurant.'**
  String get errorSi030;

  /// No description provided for @errorSi031.
  ///
  /// In en, this message translates to:
  /// **'This order was already collected.'**
  String get errorSi031;

  /// No description provided for @errorSi032.
  ///
  /// In en, this message translates to:
  /// **'This order has expired.'**
  String get errorSi032;

  /// No description provided for @errorSi033.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled.'**
  String get errorSi033;

  /// No description provided for @errorSi034.
  ///
  /// In en, this message translates to:
  /// **'Pickup has not started yet.'**
  String get errorSi034;

  /// No description provided for @errorSi035.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Wait a minute and try again.'**
  String get errorSi035;

  /// No description provided for @errorSi035Wait.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Try again in {seconds} seconds.'**
  String errorSi035Wait(int seconds);

  /// No description provided for @errorSi040.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason for the cancellation.'**
  String get errorSi040;

  /// No description provided for @errorSi041.
  ///
  /// In en, this message translates to:
  /// **'This order cannot be cancelled.'**
  String get errorSi041;

  /// No description provided for @errorSi050.
  ///
  /// In en, this message translates to:
  /// **'Too many codes were sent. Try again later.'**
  String get errorSi050;

  /// No description provided for @errorSi050Wait.
  ///
  /// In en, this message translates to:
  /// **'Too many codes were sent. Try again in {minutes} minutes.'**
  String errorSi050Wait(int minutes);

  /// No description provided for @errorSi051.
  ///
  /// In en, this message translates to:
  /// **'Add your name, phone, and acceptance of the terms to continue.'**
  String get errorSi051;

  /// No description provided for @errorSi060.
  ///
  /// In en, this message translates to:
  /// **'This account cannot be deleted while an order is still reserved.'**
  String get errorSi060;

  /// No description provided for @errorSi070.
  ///
  /// In en, this message translates to:
  /// **'An admin cannot reset or deactivate their own account.'**
  String get errorSi070;

  /// C-29 first slide title.
  ///
  /// In en, this message translates to:
  /// **'Save food, Save money!'**
  String get walkthrough1Title;

  /// C-29 first slide body.
  ///
  /// In en, this message translates to:
  /// **'Join many others in reducing food waste as food venues around Abu Dhabi share their surplus food every evening at a discounted rate! Why let good food go to waste?'**
  String get walkthrough1Body;

  /// C-29 second slide title.
  ///
  /// In en, this message translates to:
  /// **'Make your reservation'**
  String get walkthrough2Title;

  /// C-29 second slide body.
  ///
  /// In en, this message translates to:
  /// **'Select what you want and get a unique pick up code, in just a few taps!'**
  String get walkthrough2Body;

  /// C-29 third slide title.
  ///
  /// In en, this message translates to:
  /// **'Collect and pay at location'**
  String get walkthrough3Title;

  /// C-29 third slide body.
  ///
  /// In en, this message translates to:
  /// **'Simply go to your selected food venue, show your unique code between the pick up time & collect your order!'**
  String get walkthrough3Body;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get actionGetStarted;

  /// C-02 location sheet title.
  ///
  /// In en, this message translates to:
  /// **'See food venues near you.'**
  String get locationSheetTitle;

  /// C-02 location sheet body.
  ///
  /// In en, this message translates to:
  /// **'Allow location to see all the food venues with discounts available today!'**
  String get locationSheetBody;

  /// No description provided for @actionAllowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get actionAllowLocation;

  /// No description provided for @actionChooseAreaInstead.
  ///
  /// In en, this message translates to:
  /// **'Choose area instead'**
  String get actionChooseAreaInstead;

  /// No description provided for @chooseAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your area'**
  String get chooseAreaTitle;

  /// No description provided for @searchAreasHint.
  ///
  /// In en, this message translates to:
  /// **'Search areas'**
  String get searchAreasHint;

  /// No description provided for @areasHeader.
  ///
  /// In en, this message translates to:
  /// **'Abu Dhabi areas'**
  String get areasHeader;

  /// No description provided for @actionShowRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Show restaurants'**
  String get actionShowRestaurants;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @currentLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Current location isn\'t available. Choose an area.'**
  String get currentLocationUnavailable;

  /// No description provided for @areasLoadError.
  ///
  /// In en, this message translates to:
  /// **'The area list could not be loaded.'**
  String get areasLoadError;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionContinueWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Continue with email'**
  String get actionContinueWithEmail;

  /// No description provided for @actionSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get actionSendCode;

  /// No description provided for @actionResendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get actionResendCode;

  /// No description provided for @signUpGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up to reserve.'**
  String get signUpGateTitle;

  /// No description provided for @signUpGateBody.
  ///
  /// In en, this message translates to:
  /// **'You can keep browsing as a guest. Enter your email to reserve; there\'s no password.'**
  String get signUpGateBody;

  /// No description provided for @emailAppBar.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get emailAppBar;

  /// No description provided for @emailHeading.
  ///
  /// In en, this message translates to:
  /// **'What\'s your email?'**
  String get emailHeading;

  /// No description provided for @emailBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code. New to Save It? You\'ll add your details next.'**
  String get emailBody;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'That email is already registered. Requesting a new code failed. Try again in a few minutes.'**
  String get emailAlreadyRegistered;

  /// No description provided for @actionExportLogs.
  ///
  /// In en, this message translates to:
  /// **'Export logs'**
  String get actionExportLogs;

  /// No description provided for @fieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// No description provided for @codeAppBar.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get codeAppBar;

  /// No description provided for @codeHeading.
  ///
  /// In en, this message translates to:
  /// **'Check your email.'**
  String get codeHeading;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to {maskedEmail}.'**
  String codeSentTo(String maskedEmail);

  /// No description provided for @codeDidntGetIt.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it?'**
  String get codeDidntGetIt;

  /// No description provided for @codeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Incorrect or expired code'**
  String get codeErrorTitle;

  /// No description provided for @codeErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Check the code or request a new one.'**
  String get codeErrorBody;

  /// No description provided for @codeResendWait.
  ///
  /// In en, this message translates to:
  /// **'Try again in {minutes} min'**
  String codeResendWait(int minutes);

  /// No description provided for @codeResendLimit.
  ///
  /// In en, this message translates to:
  /// **'You can request up to 3 codes per hour.'**
  String get codeResendLimit;

  /// No description provided for @profileSetupAppBar.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get profileSetupAppBar;

  /// No description provided for @profileSetupHeading.
  ///
  /// In en, this message translates to:
  /// **'Almost done.'**
  String get profileSetupHeading;

  /// No description provided for @profileSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us who\'s collecting the food.'**
  String get profileSetupBody;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldFullName;

  /// No description provided for @fieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldPhone;

  /// No description provided for @phonePrefix.
  ///
  /// In en, this message translates to:
  /// **'Include the country code, for example +44 7911 123456'**
  String get phonePrefix;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number.'**
  String get phoneInvalid;

  /// No description provided for @termsAgreePrefix.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get termsAgreePrefix;

  /// No description provided for @termsAgreeJoin.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get termsAgreeJoin;

  /// No description provided for @termsLink.
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsLink;

  /// No description provided for @privacyLink.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyLink;

  /// No description provided for @guestTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re browsing as a guest.'**
  String get guestTitle;

  /// No description provided for @guestBody.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up to reserve food and see your orders.'**
  String get guestBody;

  /// No description provided for @guestOrdersTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up to see your orders'**
  String get guestOrdersTitle;

  /// No description provided for @guestOrdersBody.
  ///
  /// In en, this message translates to:
  /// **'Your reservations and pickup passes appear here.'**
  String get guestOrdersBody;

  /// No description provided for @actionLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get actionLogOut;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @emailLocked.
  ///
  /// In en, this message translates to:
  /// **'Your email is your login and can\'t be changed.'**
  String get emailLocked;

  /// No description provided for @actionSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get actionSaveChanges;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @businessModeEntry.
  ///
  /// In en, this message translates to:
  /// **'Restaurant? Log in to Business mode.'**
  String get businessModeEntry;

  /// No description provided for @businessModeBadge.
  ///
  /// In en, this message translates to:
  /// **'BUSINESS MODE'**
  String get businessModeBadge;

  /// No description provided for @bizLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant log in'**
  String get bizLoginTitle;

  /// No description provided for @bizLoginBody.
  ///
  /// In en, this message translates to:
  /// **'Use your restaurant\'s login email. We\'ll send a 6-digit code.'**
  String get bizLoginBody;

  /// No description provided for @fieldRestaurantEmail.
  ///
  /// In en, this message translates to:
  /// **'Restaurant email'**
  String get fieldRestaurantEmail;

  /// No description provided for @bizAccountsNotePrefix.
  ///
  /// In en, this message translates to:
  /// **'Restaurant accounts are set up by Save It. Contact '**
  String get bizAccountsNotePrefix;

  /// No description provided for @bizAccountsNoteSuffix.
  ///
  /// In en, this message translates to:
  /// **' to join.'**
  String get bizAccountsNoteSuffix;

  /// No description provided for @bizAccountMissing.
  ///
  /// In en, this message translates to:
  /// **'No restaurant account uses that email.'**
  String get bizAccountMissing;

  /// No description provided for @actionBackToCustomerApp.
  ///
  /// In en, this message translates to:
  /// **'Back to the customer app'**
  String get actionBackToCustomerApp;

  /// No description provided for @termsTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant terms'**
  String get termsTitle;

  /// No description provided for @termsIntro.
  ///
  /// In en, this message translates to:
  /// **'Please read and accept before using Business mode for {restaurant}.'**
  String termsIntro(String restaurant);

  /// No description provided for @termsDocTitle.
  ///
  /// In en, this message translates to:
  /// **'Save It Restaurant Terms'**
  String get termsDocTitle;

  /// No description provided for @termsPending.
  ///
  /// In en, this message translates to:
  /// **'Final legal text supplied by Arise Ltd.'**
  String get termsPending;

  /// No description provided for @termsAccept.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the Restaurant Terms on behalf of {restaurant}'**
  String termsAccept(String restaurant);

  /// No description provided for @actionAcceptAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Accept and continue'**
  String get actionAcceptAndContinue;

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabListings.
  ///
  /// In en, this message translates to:
  /// **'Listings'**
  String get tabListings;

  /// No description provided for @tabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tabScan;

  /// No description provided for @tabReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// No description provided for @businessAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get businessAccount;

  /// No description provided for @todayPickupWindow.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S PICKUP WINDOW'**
  String get todayPickupWindow;

  /// No description provided for @todayWindowRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String todayWindowRange(String start, String end);

  /// No description provided for @todayWindowShared.
  ///
  /// In en, this message translates to:
  /// **'All of today\'s listings use this window'**
  String get todayWindowShared;

  /// No description provided for @todayWindowPaused.
  ///
  /// In en, this message translates to:
  /// **'Reserved orders can still be collected'**
  String get todayWindowPaused;

  /// No description provided for @pausedBannerBody.
  ///
  /// In en, this message translates to:
  /// **'Your restaurant is paused by Save It. Existing orders can still be collected. Contact '**
  String get pausedBannerBody;

  /// No description provided for @todayLiveListings.
  ///
  /// In en, this message translates to:
  /// **'Live listings'**
  String get todayLiveListings;

  /// No description provided for @todayItemsLeft.
  ///
  /// In en, this message translates to:
  /// **'Items left'**
  String get todayItemsLeft;

  /// No description provided for @todayReservedOrders.
  ///
  /// In en, this message translates to:
  /// **'Reserved orders'**
  String get todayReservedOrders;

  /// No description provided for @todayCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get todayCollected;

  /// No description provided for @todayWindowMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Set today\'s pickup window'**
  String get todayWindowMissingTitle;

  /// No description provided for @todayWindowMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Listings can\'t go live until it\'s set.'**
  String get todayWindowMissingBody;

  /// No description provided for @actionSetPickupWindow.
  ///
  /// In en, this message translates to:
  /// **'Set pickup window'**
  String get actionSetPickupWindow;

  /// No description provided for @actionAddListing.
  ///
  /// In en, this message translates to:
  /// **'Add listing'**
  String get actionAddListing;

  /// No description provided for @actionRepeatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Repeat yesterday'**
  String get actionRepeatYesterday;

  /// No description provided for @businessHomeError.
  ///
  /// In en, this message translates to:
  /// **'Today\'s summary could not be loaded.'**
  String get businessHomeError;

  /// No description provided for @businessListingsPending.
  ///
  /// In en, this message translates to:
  /// **'Today\'s listings will show up here.'**
  String get businessListingsPending;

  /// No description provided for @businessScanPending.
  ///
  /// In en, this message translates to:
  /// **'Pickup scanning will show up here.'**
  String get businessScanPending;

  /// No description provided for @businessOrdersPending.
  ///
  /// In en, this message translates to:
  /// **'Today\'s orders will show up here.'**
  String get businessOrdersPending;

  /// No description provided for @statCollectedOrders.
  ///
  /// In en, this message translates to:
  /// **'Collected orders'**
  String get statCollectedOrders;

  /// No description provided for @statSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get statSales;

  /// No description provided for @reportCommission.
  ///
  /// In en, this message translates to:
  /// **'Save It commission'**
  String get reportCommission;

  /// No description provided for @amountDue.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get amountDue;

  /// No description provided for @actionDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get actionDownloadPdf;

  /// No description provided for @actionDownloadCsv.
  ///
  /// In en, this message translates to:
  /// **'Download CSV'**
  String get actionDownloadCsv;

  /// No description provided for @reportEmpty.
  ///
  /// In en, this message translates to:
  /// **'No orders were collected this month.'**
  String get reportEmpty;

  /// No description provided for @reportLoadError.
  ///
  /// In en, this message translates to:
  /// **'This month’s report could not be loaded.'**
  String get reportLoadError;

  /// No description provided for @reportShareError.
  ///
  /// In en, this message translates to:
  /// **'Could not share the report. Please try again.'**
  String get reportShareError;

  /// No description provided for @restaurantAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant account'**
  String get restaurantAccountTitle;

  /// No description provided for @accountReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get accountReadOnly;

  /// No description provided for @accountAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get accountAddress;

  /// No description provided for @accountManagerPhone.
  ///
  /// In en, this message translates to:
  /// **'Manager phone'**
  String get accountManagerPhone;

  /// No description provided for @accountManagerEmail.
  ///
  /// In en, this message translates to:
  /// **'Manager email (login)'**
  String get accountManagerEmail;

  /// No description provided for @accountOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get accountOpeningHours;

  /// No description provided for @accountHoursRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String accountHoursRange(String start, String end);

  /// No description provided for @accountContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Save It to change these details.'**
  String get accountContact;

  /// No description provided for @accountLoadError.
  ///
  /// In en, this message translates to:
  /// **'Restaurant details could not be loaded.'**
  String get accountLoadError;

  /// No description provided for @accountMailError.
  ///
  /// In en, this message translates to:
  /// **'Could not open your email app.'**
  String get accountMailError;

  /// No description provided for @accountLogoutError.
  ///
  /// In en, this message translates to:
  /// **'Could not log out. Check your connection and try again.'**
  String get accountLogoutError;

  /// No description provided for @pickupWindowTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup window'**
  String get pickupWindowTitle;

  /// No description provided for @repeatYesterdayTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeat yesterday'**
  String get repeatYesterdayTitle;

  /// No description provided for @listingFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get listingFormTitle;

  /// No description provided for @pickupWindowToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String pickupWindowToday(String date);

  /// No description provided for @pickupOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get pickupOpenLabel;

  /// No description provided for @pickupClosedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get pickupClosedToday;

  /// No description provided for @pickupAllowedLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup allowed'**
  String get pickupAllowedLabel;

  /// No description provided for @pickupStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get pickupStartLabel;

  /// No description provided for @pickupEndLabel.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get pickupEndLabel;

  /// No description provided for @pickupWindowHint.
  ///
  /// In en, this message translates to:
  /// **'Only times inside both ranges can be picked. Same day only. One window per day; all of today\'s listings use it.'**
  String get pickupWindowHint;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @listingNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add listing'**
  String get listingNewTitle;

  /// No description provided for @listingEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get listingEditTitle;

  /// No description provided for @listingPhotoOptional.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get listingPhotoOptional;

  /// No description provided for @actionTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get actionTakePhoto;

  /// No description provided for @actionGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get actionGallery;

  /// No description provided for @fieldListingName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldListingName;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldDietaryTags.
  ///
  /// In en, this message translates to:
  /// **'Dietary tags'**
  String get fieldDietaryTags;

  /// No description provided for @fieldOriginalPrice.
  ///
  /// In en, this message translates to:
  /// **'Original price'**
  String get fieldOriginalPrice;

  /// No description provided for @fieldDiscountedPrice.
  ///
  /// In en, this message translates to:
  /// **'Discounted price'**
  String get fieldDiscountedPrice;

  /// No description provided for @percentOff.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String percentOff(int percent);

  /// No description provided for @discountTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Discount must be at least {percent}%'**
  String discountTooSmall(int percent);

  /// No description provided for @discountMaxPrice.
  ///
  /// In en, this message translates to:
  /// **'For {original}, the price can be {maximum} or less.'**
  String discountMaxPrice(String original, String maximum);

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// No description provided for @alreadyReserved.
  ///
  /// In en, this message translates to:
  /// **'{count} already reserved'**
  String alreadyReserved(int count);

  /// No description provided for @quantityTooLow.
  ///
  /// In en, this message translates to:
  /// **'Quantity can\'t be lower than {count} already reserved'**
  String quantityTooLow(int count);

  /// No description provided for @quantityTooLowHint.
  ///
  /// In en, this message translates to:
  /// **'Set {count} or more, or remove the listing (reserved orders stay active).'**
  String quantityTooLowHint(int count);

  /// No description provided for @actionSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get actionSaveDraft;

  /// No description provided for @listingFormError.
  ///
  /// In en, this message translates to:
  /// **'The listing form could not be loaded.'**
  String get listingFormError;

  /// No description provided for @listingDateError.
  ///
  /// In en, this message translates to:
  /// **'A listing can only be offered today.'**
  String get listingDateError;

  /// No description provided for @actionPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get actionPublish;

  /// No description provided for @listingsError.
  ///
  /// In en, this message translates to:
  /// **'Today\'s listings could not be loaded.'**
  String get listingsError;

  /// No description provided for @listingsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No listings yet'**
  String get listingsEmptyTitle;

  /// No description provided for @listingsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add today\'s surplus, or repeat yesterday.'**
  String get listingsEmptyBody;

  /// No description provided for @listingsLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} left'**
  String listingsLeft(int left, int total);

  /// No description provided for @removeListingTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removeListingTitle(String name);

  /// No description provided for @removeListingReserved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reserved order stays active. The customer can still collect it today.} other{{count} reserved orders stay active. The customer can still collect them today.}}'**
  String removeListingReserved(int count);

  /// No description provided for @removeListingPlain.
  ///
  /// In en, this message translates to:
  /// **'This listing will be hidden from customers.'**
  String get removeListingPlain;

  /// No description provided for @actionRemoveListing.
  ///
  /// In en, this message translates to:
  /// **'Remove listing'**
  String get actionRemoveListing;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @repeatYesterdayError.
  ///
  /// In en, this message translates to:
  /// **'Yesterday\'s listings could not be copied.'**
  String get repeatYesterdayError;

  /// No description provided for @repeatYesterdayEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to repeat'**
  String get repeatYesterdayEmptyTitle;

  /// No description provided for @repeatYesterdayEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Yesterday had no live listings.'**
  String get repeatYesterdayEmptyBody;

  /// No description provided for @repeatYesterdayBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Yesterday\'s listing is copied as a draft. Review it, then publish.} other{Yesterday\'s {count} listings are copied as drafts. Review them, then publish.}}'**
  String repeatYesterdayBanner(int count);

  /// No description provided for @actionPublishAll.
  ///
  /// In en, this message translates to:
  /// **'Publish all ({count})'**
  String actionPublishAll(int count);

  /// No description provided for @showingFoodNear.
  ///
  /// In en, this message translates to:
  /// **'Showing food near'**
  String get showingFoodNear;

  /// No description provided for @searchRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Search restaurants'**
  String get searchRestaurants;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @restaurantsWithin.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 restaurant within {radius}} other{{count} restaurants within {radius}}}'**
  String restaurantsWithin(int count, String radius);

  /// No description provided for @nearestFirst.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get nearestFirst;

  /// No description provided for @pickupRange.
  ///
  /// In en, this message translates to:
  /// **'Pickup {start} to {end}'**
  String pickupRange(String start, String end);

  /// No description provided for @fromPrice.
  ///
  /// In en, this message translates to:
  /// **'From {price}'**
  String fromPrice(String price);

  /// No description provided for @itemsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String itemsLeft(int count);

  /// No description provided for @filterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// No description provided for @filterChooseOne.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get filterChooseOne;

  /// No description provided for @filterDietary.
  ///
  /// In en, this message translates to:
  /// **'Dietary'**
  String get filterDietary;

  /// No description provided for @filterChooseAny.
  ///
  /// In en, this message translates to:
  /// **'Choose any'**
  String get filterChooseAny;

  /// No description provided for @filterNoNuts.
  ///
  /// In en, this message translates to:
  /// **'No nuts'**
  String get filterNoNuts;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionShowResults.
  ///
  /// In en, this message translates to:
  /// **'Show results ({count})'**
  String actionShowResults(int count);

  /// No description provided for @emptyNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'No food near you right now'**
  String get emptyNearbyTitle;

  /// No description provided for @emptyNearbyBody.
  ///
  /// In en, this message translates to:
  /// **'Restaurants post surplus food each day. Check back later or try another area.'**
  String get emptyNearbyBody;

  /// No description provided for @actionChangeArea.
  ///
  /// In en, this message translates to:
  /// **'Change area'**
  String get actionChangeArea;

  /// No description provided for @emptySearchTitle.
  ///
  /// In en, this message translates to:
  /// **'No restaurants match'**
  String get emptySearchTitle;

  /// No description provided for @emptySearchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another name, or clear your filters.'**
  String get emptySearchBody;

  /// No description provided for @actionClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get actionClearSearch;

  /// No description provided for @openingHoursToday.
  ///
  /// In en, this message translates to:
  /// **'Opening hours today {open} to {close}'**
  String openingHoursToday(String open, String close);

  /// No description provided for @closedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get closedToday;

  /// No description provided for @pickupToday.
  ///
  /// In en, this message translates to:
  /// **'Pickup today'**
  String get pickupToday;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @availableToday.
  ///
  /// In en, this message translates to:
  /// **'Available today'**
  String get availableToday;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @maxPerOrder.
  ///
  /// In en, this message translates to:
  /// **'Max {count} per order'**
  String maxPerOrder(int count);

  /// No description provided for @addToBasket.
  ///
  /// In en, this message translates to:
  /// **'Add to basket · {price}'**
  String addToBasket(String price);

  /// No description provided for @newBasketTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new basket?'**
  String get newBasketTitle;

  /// No description provided for @newBasketBody.
  ///
  /// In en, this message translates to:
  /// **'Your basket has items from {restaurant}. Clear it to add {item} from {next}.'**
  String newBasketBody(String restaurant, String item, String next);

  /// No description provided for @actionClearAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Clear and add'**
  String get actionClearAndAdd;

  /// No description provided for @basketBar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item · {total}} other{{count} items · {total}}}'**
  String basketBar(int count, String total);

  /// No description provided for @viewBasket.
  ///
  /// In en, this message translates to:
  /// **'View basket'**
  String get viewBasket;

  /// No description provided for @basketTitle.
  ///
  /// In en, this message translates to:
  /// **'Basket'**
  String get basketTitle;

  /// No description provided for @basketEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your basket is empty.'**
  String get basketEmpty;

  /// No description provided for @aedEach.
  ///
  /// In en, this message translates to:
  /// **'{price} each'**
  String aedEach(String price);

  /// No description provided for @totalToPay.
  ///
  /// In en, this message translates to:
  /// **'Total to pay at the counter'**
  String get totalToPay;

  /// No description provided for @inclVat.
  ///
  /// In en, this message translates to:
  /// **'incl. VAT'**
  String get inclVat;

  /// No description provided for @payAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Pay at the counter when you collect. There\'s no payment in the app.'**
  String get payAtCounter;

  /// No description provided for @activeOrderLimit.
  ///
  /// In en, this message translates to:
  /// **'You have {count} active orders. Collect one before reserving again.'**
  String activeOrderLimit(int count);

  /// No description provided for @actionReserve.
  ///
  /// In en, this message translates to:
  /// **'Reserve'**
  String get actionReserve;

  /// No description provided for @actionViewOrders.
  ///
  /// In en, this message translates to:
  /// **'View my orders'**
  String get actionViewOrders;

  /// No description provided for @confirmReservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm reservation'**
  String get confirmReservationTitle;

  /// No description provided for @confirmReservation.
  ///
  /// In en, this message translates to:
  /// **'Confirm reservation'**
  String get confirmReservation;

  /// No description provided for @pickupWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup window'**
  String get pickupWindowLabel;

  /// No description provided for @itemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsLabel;

  /// No description provided for @pickupTodayRange.
  ///
  /// In en, this message translates to:
  /// **'Today, {start} to {end}'**
  String pickupTodayRange(String start, String end);

  /// No description provided for @itemTimes.
  ///
  /// In en, this message translates to:
  /// **'{name} × {count}'**
  String itemTimes(String name, int count);

  /// No description provided for @noShowWarning.
  ///
  /// In en, this message translates to:
  /// **'Please collect during the pickup window. Missed pickups count as no-shows and can pause your reservations.'**
  String get noShowWarning;

  /// No description provided for @stockChanged.
  ///
  /// In en, this message translates to:
  /// **'Sorry, {name} now has only {count} left.'**
  String stockChanged(String name, int count);

  /// No description provided for @stockChangedGone.
  ///
  /// In en, this message translates to:
  /// **'Sorry, {name} is no longer available.'**
  String stockChangedGone(String name);

  /// No description provided for @nothingReserved.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been reserved yet.'**
  String get nothingReserved;

  /// No description provided for @onlyCountLeft.
  ///
  /// In en, this message translates to:
  /// **'Only {count} left'**
  String onlyCountLeft(int count);

  /// No description provided for @updateBasket.
  ///
  /// In en, this message translates to:
  /// **'Update basket'**
  String get updateBasket;

  /// No description provided for @reservationsPaused.
  ///
  /// In en, this message translates to:
  /// **'Reservations are paused on your account because of missed pickups.'**
  String get reservationsPaused;

  /// No description provided for @pickupPassTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup pass'**
  String get pickupPassTitle;

  /// No description provided for @orderDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Order details'**
  String get orderDetailsTitle;

  /// No description provided for @statusReserved.
  ///
  /// In en, this message translates to:
  /// **'RESERVED'**
  String get statusReserved;

  /// No description provided for @showCode.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code or tell staff this code'**
  String get showCode;

  /// No description provided for @pickupQrSemantics.
  ///
  /// In en, this message translates to:
  /// **'Pickup QR code'**
  String get pickupQrSemantics;

  /// No description provided for @toPayAtCounter.
  ///
  /// In en, this message translates to:
  /// **'To pay at the counter'**
  String get toPayAtCounter;

  /// No description provided for @closesInHours.
  ///
  /// In en, this message translates to:
  /// **'Closes in {hours} h {minutes} min'**
  String closesInHours(int hours, int minutes);

  /// No description provided for @closesInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Closes in {minutes} min'**
  String closesInMinutes(int minutes);

  /// No description provided for @windowClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get windowClosed;

  /// No description provided for @offlinePass.
  ///
  /// In en, this message translates to:
  /// **'Offline: showing saved pass'**
  String get offlinePass;

  /// No description provided for @ordersActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ordersActive;

  /// No description provided for @ordersPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get ordersPast;

  /// No description provided for @ordersLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more orders'**
  String get ordersLoadMore;

  /// No description provided for @ordersEmptyPast.
  ///
  /// In en, this message translates to:
  /// **'No past orders.'**
  String get ordersEmptyPast;

  /// No description provided for @ordersLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load orders.'**
  String get ordersLoadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @todayPickupRange.
  ///
  /// In en, this message translates to:
  /// **'Today · {start} to {end}'**
  String todayPickupRange(String start, String end);

  /// No description provided for @orderCardMeta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 item} other{{count} items}} · {total}'**
  String orderCardMeta(int count, String total);

  /// No description provided for @statusCollected.
  ///
  /// In en, this message translates to:
  /// **'COLLECTED'**
  String get statusCollected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'CANCELLED'**
  String get statusCancelled;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get statusExpired;

  /// No description provided for @cancelledByRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by restaurant: {reason}'**
  String cancelledByRestaurant(String reason);

  /// No description provided for @nothingToPay.
  ///
  /// In en, this message translates to:
  /// **'There\'s nothing to pay.'**
  String get nothingToPay;

  /// No description provided for @expiredNoShow.
  ///
  /// In en, this message translates to:
  /// **'Not collected in time; counts as a no-show'**
  String get expiredNoShow;

  /// No description provided for @windowEndedAt.
  ///
  /// In en, this message translates to:
  /// **'The pickup window ended at {time}.'**
  String windowEndedAt(String time);

  /// No description provided for @reasonSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get reasonSoldOut;

  /// No description provided for @reasonClosingEarly.
  ///
  /// In en, this message translates to:
  /// **'Closing early'**
  String get reasonClosingEarly;

  /// No description provided for @reasonCustomerRequest.
  ///
  /// In en, this message translates to:
  /// **'Customer request'**
  String get reasonCustomerRequest;

  /// No description provided for @missedPickups.
  ///
  /// In en, this message translates to:
  /// **'You\'ve missed {count} pickups. One more and reservations will be paused.'**
  String missedPickups(int count);

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @reservationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Reservation confirmed'**
  String get reservationConfirmed;

  /// No description provided for @remindBeforePickup.
  ///
  /// In en, this message translates to:
  /// **'Get reminded before pickup'**
  String get remindBeforePickup;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll remind you 30 min before your pickup window closes, and tell you if your order changes.'**
  String get reminderBody;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allowNotifications;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @reservationsPausedContact.
  ///
  /// In en, this message translates to:
  /// **'Reservations are paused on your account because of missed pickups. Contact {email}.'**
  String reservationsPausedContact(String email);

  /// No description provided for @offlineLastLoaded.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Showing what was last loaded.'**
  String get offlineLastLoaded;

  /// No description provided for @offlineEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get offlineEmptyTitle;

  /// No description provided for @offlineEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get offlineEmptyBody;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan pickup code'**
  String get scanTitle;

  /// No description provided for @scanInstruction.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the customer\'s QR code'**
  String get scanInstruction;

  /// No description provided for @actionEnterCodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Enter code instead'**
  String get actionEnterCodeInstead;

  /// No description provided for @torch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get torch;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter pickup code'**
  String get enterCodeTitle;

  /// No description provided for @enterCodeBody.
  ///
  /// In en, this message translates to:
  /// **'Type the 6-character code from the customer\'s pass.'**
  String get enterCodeBody;

  /// No description provided for @enterCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Letters and numbers. Not case-sensitive.'**
  String get enterCodeHelp;

  /// No description provided for @actionConfirmCode.
  ///
  /// In en, this message translates to:
  /// **'Confirm code'**
  String get actionConfirmCode;

  /// No description provided for @pickupResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup result'**
  String get pickupResultTitle;

  /// No description provided for @resultCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get resultCollected;

  /// No description provided for @collectAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Collect at the counter'**
  String get collectAtCounter;

  /// No description provided for @resultMeta.
  ///
  /// In en, this message translates to:
  /// **'{name} · {items}'**
  String resultMeta(String name, String items);

  /// No description provided for @itemCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 item} other{{count} items}}'**
  String itemCountLabel(int count);

  /// No description provided for @actionScanNext.
  ///
  /// In en, this message translates to:
  /// **'Scan next'**
  String get actionScanNext;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @resultTooEarlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up starts at {time}. Come back again soon!'**
  String resultTooEarlyTitle(String time);

  /// No description provided for @resultInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid code'**
  String get resultInvalidTitle;

  /// No description provided for @resultInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'No order at {restaurant} matches \"{code}\". Check the code and try again.'**
  String resultInvalidBody(String restaurant, String code);

  /// No description provided for @resultInvalidQr.
  ///
  /// In en, this message translates to:
  /// **'No order at {restaurant} matches this QR code. Check it and try again.'**
  String resultInvalidQr(String restaurant);

  /// No description provided for @resultDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Already collected'**
  String get resultDuplicateTitle;

  /// No description provided for @resultCollectedAt.
  ///
  /// In en, this message translates to:
  /// **'Collected at {time}. Don\'t hand over again.'**
  String resultCollectedAt(String time);

  /// No description provided for @resultExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get resultExpiredTitle;

  /// No description provided for @resultCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get resultCancelledTitle;

  /// No description provided for @resultCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'This order was cancelled: {reason}. Don\'t hand it over.'**
  String resultCancelledBody(String reason);

  /// No description provided for @actionBackToScanner.
  ///
  /// In en, this message translates to:
  /// **'Back to scanner'**
  String get actionBackToScanner;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @bizOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Orders may be out of date. Scanning needs a connection.'**
  String get bizOfflineBody;

  /// No description provided for @ordersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today · newest first'**
  String get ordersSubtitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get filterReserved;

  /// No description provided for @filterCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get filterCollected;

  /// No description provided for @filterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get filterCancelled;

  /// No description provided for @filterExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get filterExpired;

  /// No description provided for @orderCode.
  ///
  /// In en, this message translates to:
  /// **'Order code'**
  String get orderCode;

  /// No description provided for @reservedAt.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reservedAt;

  /// No description provided for @reservedTodayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String reservedTodayAt(String time);

  /// No description provided for @pickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupLabel;

  /// No description provided for @itemsHeader.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsHeader;

  /// No description provided for @toCollectAtCounter.
  ///
  /// In en, this message translates to:
  /// **'To collect at the counter'**
  String get toCollectAtCounter;

  /// No description provided for @actionMarkCollected.
  ///
  /// In en, this message translates to:
  /// **'Mark as collected (enter code)'**
  String get actionMarkCollected;

  /// No description provided for @actionCancelOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get actionCancelOrder;

  /// No description provided for @cancelOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel {name}\'s order?'**
  String cancelOrderTitle(String name);

  /// No description provided for @reasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Reason (required)'**
  String get reasonRequired;

  /// No description provided for @cancelNotifyNote.
  ///
  /// In en, this message translates to:
  /// **'{name} will be notified with this reason by push and email.'**
  String cancelNotifyNote(String name);

  /// No description provided for @actionKeepOrder.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get actionKeepOrder;

  /// No description provided for @cancelOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note for the customer'**
  String get cancelOtherHint;

  /// No description provided for @cancellationWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Cancellations are adding up. Another one can pause the restaurant.'**
  String get cancellationWarningBody;

  /// No description provided for @actionDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get actionDeleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently removes your name, email and phone number. Past orders are kept without your details for restaurant reports. This can\'t be undone.'**
  String get deleteAccountBody;

  /// No description provided for @deleteBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'You have an active order.'**
  String get deleteBlockedTitle;

  /// No description provided for @deleteBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'You can delete your account after it\'s collected or the pickup window ends.'**
  String get deleteBlockedBody;

  /// No description provided for @actionViewOrder.
  ///
  /// In en, this message translates to:
  /// **'View order'**
  String get actionViewOrder;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @noOrdersTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders today'**
  String get noOrdersTodayTitle;

  /// No description provided for @noOrdersTodayBody.
  ///
  /// In en, this message translates to:
  /// **'New orders appear here, and you\'ll get a notification for each one.'**
  String get noOrdersTodayBody;

  /// No description provided for @bizOrdersError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load today\'s orders.'**
  String get bizOrdersError;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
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
