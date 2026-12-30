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

  /// No description provided for @termsDocument.
  ///
  /// In en, this message translates to:
  /// **'# SAVE IT App\n\n# Terms and Conditions\n\n# Part A: General Terms (All Users).\n\n# 1. Introduction and Definitions:\n\n1.1 These Terms and Conditions (the \"Terms\") govern access to and use of the SAVE IT  mobile application and related services (the \"App/SAVE IT App\"), operated by ARISE Ltd, a company registered in the UAE.\n\n1.2 The SAVE IT App connects restaurants and cafés with customers so that surplus food and beverage items can be listed at a reduced price and reserved for collection.\n\n1.3 In these Terms:\n\n• \"Business\" means a restaurant, café or other food establishment that holds a business account on the SAVE IT App.\n\n• \"Customer\" means an individual who holds a customer account on the SAVE IT App.\n\n• \"Listing\" means an item or bundle offered by a business through the SAVE IT App.\n\n• \"Order\" or \"Reservation\" means a customer\'s reservation of a listing for collection.\n\n• \"Pickup Window\" means the time period set by a business during which an order may be collected.\n\n• \"No-Show\" means a Customer\'s failure to collect an order within its pickup window without cancelling in accordance with the SAVE IT App\'s cancellation process.\n\n• \"Commission\" means the share of each collected order payable to ARISE Ltd under Part B.\n\n# 2. Acceptance of these terms:\n\n2.1 By creating an account or using the SAVE IT App, you confirm that you have read, understood and agree to be bound by these terms. Part A applies to everyone. Part B applies additionally to businesses. Part C applies additionally to customers.\n\n2.2 If you do not agree to these terms, you must not use the SAVE IT App.\n\n2.3 ARISE Ltd provides the final version of the business and customer terms and the Privacy Policy. We may update these documents from time to time. Where changes are material, we will notify you through the SAVE IT App or by email. Continued use after the effective date of an update constitutes acceptance.\n\n# 3. Role of ARISE Ltd:\n\n3.1 ARISE Ltd provides a platform only. The sale of food and beverages is made between the business and the customer. Businesses are solely responsible for the food they prepare, label, handle and hand over.\n\n3.2 ARISE Ltd does not prepare, inspect or guarantee any food or beverage item listed on the SAVE IT App.\n\n# 4. Support and Contact:\n\n4.1 Support is available to customers and businesses by email at contact@arisehub.org. The support contact is also displayed within the SAVE IT App.\n\n# 5. Privacy and Data Protection:\n\n5.1 ARISE Ltd processes personal data in accordance with the SAVE IT App Privacy Policy and applicable data protection law, including UAE Federal Decree-Law No. 45 of 2021 on the Protection of Personal Data. Please read the Privacy Policy alongside these Terms.\n\n# Part B - Business Terms (Restaurants and Cafés).\n\n# 6. Onboarding and Verification:\n\n6.1 Before a business account is created, the following documents must be checked and uploaded:\n\n• Business contact details\n\n• Signatory\'s Emirates ID and proof of authority to sign\n\n• Valid trade licence\n\n• ADAFSA Food Establishment Permit\n\n• Food Hygiene Certificate\n\n• Business bank account verification\n\n• Insurance certificate\n\n• Trademark or brand authorization (where applicable)\n\n• Tax Registration Certificate\n\n6.2 The following details must be provided during onboarding, before full access to the SAVE IT App is granted: business name, logo, address, map pin, opening and closing hours and the email address and phone number of the company manager or supervisor.\n\n6.3 The business acknowledges that its name, logo, address, map pin and opening hours will be displayed publicly on the SAVE IT App so that customers can identify and select it.\n\n6.4 The business warrants that all documents and information supplied are accurate, current and not misleading, and must keep them up to date. The business must promptly upload renewed permits, licenses and certificates before they expire. ARISE Ltd may suspend or restrict an account where documents are missing, expired or inaccurate.\n\n# 7. Listings, Pickup Times and Orders:\n\n7.1 Pickup Window. Businesses may set pickup times only within the window of 15:00pm (earliest) to 23:30pm (latest).\n\n7.2 Order limits. A maximum of TWO (2) items per customer may be reserved per listing. Each customer may hold a maximum of TWO (2) active orders at any one time. Businesses must not circumvent these limits.\n\n7.3 Food categories. Businesses must use food categories that are as accurate as possible for the item or beverage being listed.\n\n7.4 Dietary labelling. Businesses must provide dietary labelling on each listing where applicable, for example: Vegetarian, Vegan, Gluten-free, Contains nuts, Lactose-free. Labels must be accurate. Customers are responsible for choosing items suited to their own dietary needs but the business remains responsible for the accuracy of the information it provides.\n\n7.5 Food safety. The business must ensure that all items comply with applicable UAE and Abu Dhabi food safety laws and ADAFSA requirements at the time of preparation, storage, listing and handover. Items that are unsafe, expired or otherwise unfit for consumption must not be listed or handed over.\n\n7.6 Fulfillment. A business must honour confirmed orders. Where a business cannot fulfil an order, it must notify the customer and ARISE Ltd through the SAVE IT App as soon as possible.\n\n# 8. Pricing and Commission:\n\n8.1 Currency. All prices in the App are shown and charged in UAE Dirhams (AED) only.\n\n8.2 VAT. All prices must be VAT-inclusive and shown as such in the App. The business is responsible for its own VAT compliance.\n\n8.3 Minimum discount. A business must offer a discount of at least 50% against the original price of the item.\n\n8.4 Commission. ARISE Ltd is entitled to a commission of 40% of the value of total orders accrued via the SAVE IT app each month.\n\n8.5 Basis of calculation. Commission is calculated on the discounted price actually paid by the customer, not the original price.\n\n8.6 Commission is payable only on orders that have been collected. Orders that are cancelled or not collected do not attract commission, unless otherwise stated in the SAVE IT App.\n\n# 9. Reporting, Invoicing and Settlement:\n\n9.1 ARISE Ltd operates the SAVE IT App and all commission arrangements are between ARISE Ltd and the business.\n\n9.2 Commission is settled on a monthly basis by invoice.\n\n9.3 Each active Business must generate the full sales and commission report through the business mode of the App, download it and send it directly to ARISE Ltd at contact@arisehub.org on the agreed date each month.\n\n9.4 ARISE Ltd will issue an invoice for the commission shown in the report. Payment terms and the agreed monthly submission date are as set out in the business\'s onboarding confirmation / payment terms within invoice date.\n\n9.5 If a report is late, incomplete or inaccurate, ARISE Ltd may calculate commission from its own platform records which will be final in the absence of manifest error. ARISE Ltd may also suspend the business\'s account until the report is received and any overdue amounts are paid.\n\n# 10. Customer Data and Confidentiality:\n\n10.1 A business that holds or has previously held a SAVE IT app account must not use or share customer details under any circumstances, including for marketing, direct contact or any purpose beyond fulfilling the relevant order through the SAVE IT App.\n\n10.2 The only exception is in exceptional circumstances, such as legal or emergency issues and then only with prior permission from authorized parties from ARISE Ltd.\n\n10.3 This obligation continues after the business\'s account is closed or terminated.\n\n10.4 Breach of this clause may result in immediate termination, claims for damages and referral to the relevant authorities.\n\n# 11. Business Warranties, Responsibility and Indemnity:\n\n11.1 The business warrants that it holds all licenses, permits and insurance needed to operate and to sell the items listed and that it has the right to use the trademarks, logos and brand materials it uploads.\n\n11.2 The business is solely responsible for the quality, safety, preparation, labelling and allergen information of the food it supplies and for any claim arising from it.\n\n11.3 The business and staff members have no legal rights to use ARISE Ltd assets or anything pertaining to ARISE Ltd including the SAVE IT app for it’s own purposes without evident permission or consent from authorized parties from ARISE Ltd.\n\n11.4 The business shall indemnify ARISE Ltd against losses, claims, fines and expenses arising from the business\'s breach of these terms, its breach of law or any claim relating to the food it supplies.\n\n# 12. Suspension and Termination (Businesses):\n\n12.1 ARISE Ltd may suspend or terminate a business account with immediate effect where the business breaches these terms, provides false information, fails food safety standards, receives repeated justified complaints or where required by law.\n\n12.2 A business may close its account by written notice THIRTY (30) days prior to end date and send notice to contact@arisehub.org. Commission due on collected orders remains payable and clause 10 continues to apply.\n\n# Part C - Customer Terms.\n\n# 13. Account Registration:\n\n13.1 Customers must provide their own true full name, mobile number and email address. Providing false details is strictly prohibited.\n\n13.2 You must be at least 16 years old to create an account.\n\n13.3 You are responsible for keeping your login details secure and for all activity on your account.\n\n# 14. Deleting Your Account:\n\n14.1 Customers may delete their account at any time through the App. Any active orders should be collected or cancelled first. Deleting an account does not exempt or remove responsibility for amounts already owed and will remain open on customers account until paid in full.\n\n14.2 ARISE Ltd may cancel or delete a customer account following any breach of these terms or where required for legal reasons.\n\n# 15. Orders and Collection:\n\n15.1 Limits. You may reserve a maximum of TWO (2) items per listing, and hold a maximum of TWO (2) active orders (open reservations) at any one time.\n\n15.2 Pickup reminder. The App will send you a reminder notification THIRTY (30) minutes before the pickup window closes. Failure to receive a reminder (for example, because notifications are switched off) does not excuse a no-show.\n\n15.3 You must collect your order from the business during the pickup window shown in the SAVE IT App and show your order confirmation if requested.\n\n15.4 Items are surplus items offered at a reduced price. Contents and presentation may vary from images shown in the App.\n\n15.5 Prices and payment. All prices are in AED and include VAT. All payments are to be made at the business venue before collection of order.\n\n15.6 Items are non-refundable.\n\n15.7 Cancellations. Any cancellations must be made at least THIRTY (30) minutes prior to collection to avoid a no-show status being applied to customers account.\n\n# 16. Dietary Needs and Allergens:\n\n16.1 Businesses are required to provide dietary labelling on listings (for example Vegetarian, Vegan, Gluten-free, Contains nuts, Lactose-free).\n\n16.2 It is the customers responsibility to choose items suitable for their dietary needs and allergies. In any cases of a severe allergy, customers must check directly with the business before reserving, collecting or consuming an item. ARISE Ltd cannot guarantee that labelling is complete or free of cross-contamination.\n\n# 17. No-Shows and Suspension:\n\n17.1 Warning. If you have TWO (2) no-shows within ONE (1) week, you will receive a warning.\n\n17.2 Cancellation. Any cancellations made after THIRTY (30) minutes prior to collection will result in a no-show status being applied to customers account.\n\n17.3 Suspension. If you have THREE (3) no-shows within THIRTY (30) days, your account will be suspended.\n\n17.4 Duration. A suspension lasts for ONE (1) week and continues until it is reviewed and lifted by an ARISE Ltd administrator.\n\n17.5 During a suspension you will not be able to make new reservations in the SAVE IT App.\n\n# Part D - General Provisions (All Users).\n\n# 18. Acceptable Use:\n\nYou must not:\n\n• Use the SAVE IT App unlawfully or fraudulently.\n\n• Impersonate another person.\n\n• Interfere with the SAVE IT App\'s operation or security.\n\n• Scrape, copy or reverse engineer any part of the SAVE IT App.\n\n• Use the App in a way that harms other users, businesses or ARISE Ltd.\n\n# 19. Intellectual Property:\n\n19.1 The SAVE IT App, its design, software, name and branding belong to ARISE Ltd.\n\n19.2 Businesses grant ARISE Ltd a non-exclusive license to display their names, logos, images and listing content within the SAVE IT App and in related promotion of the service.\n\n# 20. Disclaimers and Limitation of Liability:\n\n20.1 The SAVE IT App is provided \"as is\" and \"as available\". ARISE Ltd does not guarantee uninterrupted or error-free operation.\n\n20.2 To the fullest extent permitted by law, ARISE Ltd is not liable for the quality, safety, legality or labelling of food supplied by businesses, nor for any illness, injury or loss arising from it.\n\n20.3 To the fullest extent permitted by law, ARISE Ltd\'s total liability to you arising from or in connection with the SAVE IT App is limited to what has been agreed to in written agreement. Nothing in these terms excludes liability that cannot be excluded under applicable law, including for fraud or wilful misconduct.\n\n# 21. Force Majeure:\n\nARISE Ltd is not liable for delay or failure caused by events beyond its reasonable control, including outages, network failures, government action or natural events.\n\n# 22. General:\n\n22.1 Entire agreement. These terms, together with the Privacy Policy, form the entire agreement between ALL USERS and ARISE Ltd regarding the SAVE IT App.\n\n22.2 Severability. If any provision is held invalid, the remainder continues in effect.\n\n22.3 No waiver. Failure to enforce a right is not a waiver of it.\n\n22.4 Assignment. ARISE Ltd may assign these terms to a group company or successor. You may not assign your rights without written consent.\n\n22.5 Notices. Notices to ARISE Ltd must be sent to contact@arisehub.org. We may notify you through the App or by the email address on your account.\n\n22.6 Language. In case of conflict between language versions, the English version prevails.\n\n# 23. Governing Law and Disputes:\n\n23.1 These terms are governed by the laws of the Emirate of Abu Dhabi and the federal laws of the United Arab Emirates applicable therein.\n\n23.2 The parties will first try to resolve any dispute in good faith by contacting contact@arisehub.org. If unresolved, the courts of United Arab Emirates- Abu Dhabi shall have exclusive jurisdiction.\n\nEnd.\n\nContact: ARISE Ltd, contact@arisehub.org\n\nARISE Ltd | November 2026 | Version 1.0'**
  String get termsDocument;

  /// No description provided for @privacyDocument.
  ///
  /// In en, this message translates to:
  /// **'# SAVE IT App\n\n# Privacy Policy\n\n# 1. Introduction:\n\n1.1 This Privacy Policy explains how ARISE Ltd (\"ARISE\", \"we\", \"us\", \"our\"), a company registered in the UAE collects, uses, stores and protects personal data through the SAVE IT mobile application (the \"App/SAVE IT App\").\n\n1.2 ARISE Ltd is the data controller of the personal data described in this Policy.\n\n1.3 This Policy applies to customers and to businesses (restaurants, cafés and their authorized representatives) who use the App. It should be read together with the SAVE IT App Terms and Conditions.\n\n1.4 We process personal data in accordance with UAE Federal Decree-Law No. 45 of 2021 on the Protection of Personal Data (the \"PDPL\") and its implementing regulations and any other applicable data protection law.\n\n# 2. Personal Data We Collect:\n\n# 2.1 Customers:\n\n• Account details: Full name, mobile number and email address, which must be customers own true details.\n\n• Order information: Reservations, orders, pickup windows, collection status and order history.\n\n• No-show and account status records: No-Shows, warnings and suspensions applied to customers account.\n\n• Communications: Messages customer send to our support team and vice versa.\n\n• Technical data: Device type, operating system, app version and push-notification token, so notifications such as pickup reminders can be delivered.\n\n• Location data:Customers location to show nearby businesses.\n\n• Payment information: Total amount, description of what is collected, how it is processed payment details once completed.\n\n# 2.2 Businesses:\n\n• Verification documents: Business contact details, the signatory\'s Emirates ID and proof of authority to sign, trade licence, ADAFSA Food Establishment Permit, Food Hygiene Certificate, bank account verification, insurance certificate, trademark or brand authorization and Tax Registration Certificate.\n\n• Business profile details: Name, logo, address, map pin, opening and closing hours and the email address and phone number of the company manager or supervisor.\n\n• Trading data: Listings, orders, sales and commission reports.\n\n# 2.3 Data we do not collect:\n\nWe do not knowingly collect special categories of personal data (such as health, biometric or religious data). Dietary labels on Listings describe food items, not customers.\n\n# 3. How and Why We Use Your Data:\n\nWe use personal data solely for the purpose of operating the SAVE IT App and ARISE Ltd\'s business operations. This includes:\n\n• Creating, verifying and managing accounts.\n\n• Processing reservations and orders and sending related notifications, including pickup reminders.\n\n• Applying the no-show warning and suspension rules in the terms and conditions.\n\n• Verifying businesses, calculating commission and issuing invoices.\n\n• Providing customer support and responding to enquiries.\n\n• Keeping the SAVE IT App secure and preventing fraud or misuse.\n\n• Complying with legal and regulatory obligations.\n\n• Sending news and updates (see section 4).\n\nWe do not use your data for any purpose that is incompatible with the above and we do not sell your personal data.\n\n# 4. News and Updates:\n\n4.1 ARISE Ltd may send news and updates about SAVE IT and ARISE Ltd to customers using the email address provided at registration.\n\n4.2 You can opt out at any time by using the unsubscribe link in any such email or by contacting contact@arisehub.org. Opting out will not affect service messages needed to run your account, such as order confirmations and pickup reminders.\n\n# 5. Legal Basis for Processing:\n\nWe process personal data on one or more of the following grounds recognised under the PDPL:\n\n• Consent for example when you register and agree to receive news and updates.\n\n• Performance of a contract to provide the SAVE IT App and fulfil orders under the terms and conditions.\n\n• Compliance with legal obligations such as tax, accounting and regulatory requirements.\n\n• Legitimate interests permitted by law, such as securing the SAVE IT App and preventing misuse where these are not overridden by your rights.\n\nWhere we rely on consent, you may withdraw it at any time without affecting processing already carried out.\n\n# 6. Sharing of Data:\n\n6.1 We do not share your personal data with any third party. Data is used within ARISE Ltd solely for running the SAVE IT App and ARISE Ltd\'s operations.\n\n6.2 The following limited disclosures are part of how the service works and are not sharing for any third party\'s own purposes:\n\n• Businesses: The business fulfilling customer order may see the information needed to hand over  order, such as customer’s name and order details. Under the business terms, businesses are strictly prohibited from using or sharing Customer details for any other purpose, during or after their use of the SAVE IT App.\n\n• Public Business information: A business\'s name, logo, address, map pin and opening hours are displayed publicly in the SAVE IT App so that customers can find it and order accordingly.\n\n• Legal and emergency situations: We may disclose personal data where required by law, court order or a competent authority or to protect life, safety or rights in an emergency.\n\n6.3 If ARISE Ltd uses service providers to host the SAVE IT App, send emails or deliver push notifications, they act only on our instructions and under confidentiality and data protection obligations.\n\n# 7. Storage and International Transfers:\n\n7.1 Your data is stored securely in the UAE / on servers located in the UAE.\n\n7.2 If personal data is ever transferred outside the UAE, we will do so only in accordance with the PDPL, ensuring that appropriate safeguards are in place.\n\n# 8. Data Retention:\n\n8.1 We keep personal data only for as long as necessary for the purposes in this policy or as required by law.\n\n8.2 Customer account data is retained while their account is active and deleted or anonymized if requested by customer. Essential business records, invoices and commission reports are retained to meet accounting and tax requirements.\n\n8.3 When account is deleted we will delete or anonymize personal data, except data we are required or permitted by law to keep, such as records needed for legal claims, fraud prevention or financial reporting.\n\n# 9. Customer Rights:\n\nSubject to the PDPL and applicable law, customers have the right to:\n\n• Be informed about how own data is processed.\n\n• Access own personal data and obtain a copy.\n\n• Request correction of inaccurate or incomplete data.\n\n• Request deletion of own data.\n\n• Request restriction of processing in certain circumstances.\n\n• Object to processing, including direct marketing.\n\n• Request data portability where applicable.\n\n• Withdraw consent at any time.\n\nTo exercise any right, email contact@arisehub.org. We may need to verify identity first and will respond within the time required by law. Users may delete their account at any time within the SAVE IT App.\n\n# 10. Security:\n\nWe use appropriate technical and organisational measures to protect personal data against unauthorized access, loss, alteration or disclosure, such as encryption, access controls and secure storage. No system is completely secure. If a data breach is likely to affect user rights, all users be will notified and the relevant authority as required by law.\n\n# 11. Children:\n\nThe SAVE IT App is not intended for anyone under 16 years old. We do not knowingly collect personal data from children. If we learn that we have done so, we will delete it. If there is knowledge of a child providing us with data, please contact us.\n\n# 12. Changes to This Policy:\n\nWe may update this Policy from time to time. We will post the updated version in the SAVE IT App and where changes are material, share a notification through the SAVE IT App or by email. The effective date at the top shows when it was last updated.\n\n# 13. Contact Us:\n\nIf you have any questions or concerns about how your data is used or wish to exercise your rights, please contact ARISE Ltd directly:\n\nEmail: contact@arisehub.org\n\nWhere there is a dissatisfaction with our response, users may also raise a complaint with the relevant UAE data protection authority.\n\nEnd.\n\nARISE Ltd, operator of the SAVE IT App.\n\nARISE Ltd | November 2026 | Version 1.0'**
  String get privacyDocument;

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

  /// No description provided for @actionDownloadReport.
  ///
  /// In en, this message translates to:
  /// **'Download report'**
  String get actionDownloadReport;

  /// No description provided for @reportFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a file format'**
  String get reportFormatTitle;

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
  /// **'There are no listings from yesterday to copy. Add a new listing for today.'**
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
