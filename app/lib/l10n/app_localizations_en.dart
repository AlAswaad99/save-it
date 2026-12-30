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
  String get termsDocument =>
      '# SAVE IT App\n\n# Terms and Conditions\n\n# Part A: General Terms (All Users).\n\n# 1. Introduction and Definitions:\n\n1.1 These Terms and Conditions (the \"Terms\") govern access to and use of the SAVE IT  mobile application and related services (the \"App/SAVE IT App\"), operated by ARISE Ltd, a company registered in the UAE.\n\n1.2 The SAVE IT App connects restaurants and cafés with customers so that surplus food and beverage items can be listed at a reduced price and reserved for collection.\n\n1.3 In these Terms:\n\n• \"Business\" means a restaurant, café or other food establishment that holds a business account on the SAVE IT App.\n\n• \"Customer\" means an individual who holds a customer account on the SAVE IT App.\n\n• \"Listing\" means an item or bundle offered by a business through the SAVE IT App.\n\n• \"Order\" or \"Reservation\" means a customer\'s reservation of a listing for collection.\n\n• \"Pickup Window\" means the time period set by a business during which an order may be collected.\n\n• \"No-Show\" means a Customer\'s failure to collect an order within its pickup window without cancelling in accordance with the SAVE IT App\'s cancellation process.\n\n• \"Commission\" means the share of each collected order payable to ARISE Ltd under Part B.\n\n# 2. Acceptance of these terms:\n\n2.1 By creating an account or using the SAVE IT App, you confirm that you have read, understood and agree to be bound by these terms. Part A applies to everyone. Part B applies additionally to businesses. Part C applies additionally to customers.\n\n2.2 If you do not agree to these terms, you must not use the SAVE IT App.\n\n2.3 ARISE Ltd provides the final version of the business and customer terms and the Privacy Policy. We may update these documents from time to time. Where changes are material, we will notify you through the SAVE IT App or by email. Continued use after the effective date of an update constitutes acceptance.\n\n# 3. Role of ARISE Ltd:\n\n3.1 ARISE Ltd provides a platform only. The sale of food and beverages is made between the business and the customer. Businesses are solely responsible for the food they prepare, label, handle and hand over.\n\n3.2 ARISE Ltd does not prepare, inspect or guarantee any food or beverage item listed on the SAVE IT App.\n\n# 4. Support and Contact:\n\n4.1 Support is available to customers and businesses by email at contact@arisehub.org. The support contact is also displayed within the SAVE IT App.\n\n# 5. Privacy and Data Protection:\n\n5.1 ARISE Ltd processes personal data in accordance with the SAVE IT App Privacy Policy and applicable data protection law, including UAE Federal Decree-Law No. 45 of 2021 on the Protection of Personal Data. Please read the Privacy Policy alongside these Terms.\n\n# Part B - Business Terms (Restaurants and Cafés).\n\n# 6. Onboarding and Verification:\n\n6.1 Before a business account is created, the following documents must be checked and uploaded:\n\n• Business contact details\n\n• Signatory\'s Emirates ID and proof of authority to sign\n\n• Valid trade licence\n\n• ADAFSA Food Establishment Permit\n\n• Food Hygiene Certificate\n\n• Business bank account verification\n\n• Insurance certificate\n\n• Trademark or brand authorization (where applicable)\n\n• Tax Registration Certificate\n\n6.2 The following details must be provided during onboarding, before full access to the SAVE IT App is granted: business name, logo, address, map pin, opening and closing hours and the email address and phone number of the company manager or supervisor.\n\n6.3 The business acknowledges that its name, logo, address, map pin and opening hours will be displayed publicly on the SAVE IT App so that customers can identify and select it.\n\n6.4 The business warrants that all documents and information supplied are accurate, current and not misleading, and must keep them up to date. The business must promptly upload renewed permits, licenses and certificates before they expire. ARISE Ltd may suspend or restrict an account where documents are missing, expired or inaccurate.\n\n# 7. Listings, Pickup Times and Orders:\n\n7.1 Pickup Window. Businesses may set pickup times only within the window of 15:00pm (earliest) to 23:30pm (latest).\n\n7.2 Order limits. A maximum of TWO (2) items per customer may be reserved per listing. Each customer may hold a maximum of TWO (2) active orders at any one time. Businesses must not circumvent these limits.\n\n7.3 Food categories. Businesses must use food categories that are as accurate as possible for the item or beverage being listed.\n\n7.4 Dietary labelling. Businesses must provide dietary labelling on each listing where applicable, for example: Vegetarian, Vegan, Gluten-free, Contains nuts, Lactose-free. Labels must be accurate. Customers are responsible for choosing items suited to their own dietary needs but the business remains responsible for the accuracy of the information it provides.\n\n7.5 Food safety. The business must ensure that all items comply with applicable UAE and Abu Dhabi food safety laws and ADAFSA requirements at the time of preparation, storage, listing and handover. Items that are unsafe, expired or otherwise unfit for consumption must not be listed or handed over.\n\n7.6 Fulfillment. A business must honour confirmed orders. Where a business cannot fulfil an order, it must notify the customer and ARISE Ltd through the SAVE IT App as soon as possible.\n\n# 8. Pricing and Commission:\n\n8.1 Currency. All prices in the App are shown and charged in UAE Dirhams (AED) only.\n\n8.2 VAT. All prices must be VAT-inclusive and shown as such in the App. The business is responsible for its own VAT compliance.\n\n8.3 Minimum discount. A business must offer a discount of at least 50% against the original price of the item.\n\n8.4 Commission. ARISE Ltd is entitled to a commission of 40% of the value of total orders accrued via the SAVE IT app each month.\n\n8.5 Basis of calculation. Commission is calculated on the discounted price actually paid by the customer, not the original price.\n\n8.6 Commission is payable only on orders that have been collected. Orders that are cancelled or not collected do not attract commission, unless otherwise stated in the SAVE IT App.\n\n# 9. Reporting, Invoicing and Settlement:\n\n9.1 ARISE Ltd operates the SAVE IT App and all commission arrangements are between ARISE Ltd and the business.\n\n9.2 Commission is settled on a monthly basis by invoice.\n\n9.3 Each active Business must generate the full sales and commission report through the business mode of the App, download it and send it directly to ARISE Ltd at contact@arisehub.org on the agreed date each month.\n\n9.4 ARISE Ltd will issue an invoice for the commission shown in the report. Payment terms and the agreed monthly submission date are as set out in the business\'s onboarding confirmation / payment terms within invoice date.\n\n9.5 If a report is late, incomplete or inaccurate, ARISE Ltd may calculate commission from its own platform records which will be final in the absence of manifest error. ARISE Ltd may also suspend the business\'s account until the report is received and any overdue amounts are paid.\n\n# 10. Customer Data and Confidentiality:\n\n10.1 A business that holds or has previously held a SAVE IT app account must not use or share customer details under any circumstances, including for marketing, direct contact or any purpose beyond fulfilling the relevant order through the SAVE IT App.\n\n10.2 The only exception is in exceptional circumstances, such as legal or emergency issues and then only with prior permission from authorized parties from ARISE Ltd.\n\n10.3 This obligation continues after the business\'s account is closed or terminated.\n\n10.4 Breach of this clause may result in immediate termination, claims for damages and referral to the relevant authorities.\n\n# 11. Business Warranties, Responsibility and Indemnity:\n\n11.1 The business warrants that it holds all licenses, permits and insurance needed to operate and to sell the items listed and that it has the right to use the trademarks, logos and brand materials it uploads.\n\n11.2 The business is solely responsible for the quality, safety, preparation, labelling and allergen information of the food it supplies and for any claim arising from it.\n\n11.3 The business and staff members have no legal rights to use ARISE Ltd assets or anything pertaining to ARISE Ltd including the SAVE IT app for it’s own purposes without evident permission or consent from authorized parties from ARISE Ltd.\n\n11.4 The business shall indemnify ARISE Ltd against losses, claims, fines and expenses arising from the business\'s breach of these terms, its breach of law or any claim relating to the food it supplies.\n\n# 12. Suspension and Termination (Businesses):\n\n12.1 ARISE Ltd may suspend or terminate a business account with immediate effect where the business breaches these terms, provides false information, fails food safety standards, receives repeated justified complaints or where required by law.\n\n12.2 A business may close its account by written notice THIRTY (30) days prior to end date and send notice to contact@arisehub.org. Commission due on collected orders remains payable and clause 10 continues to apply.\n\n# Part C - Customer Terms.\n\n# 13. Account Registration:\n\n13.1 Customers must provide their own true full name, mobile number and email address. Providing false details is strictly prohibited.\n\n13.2 You must be at least 16 years old to create an account.\n\n13.3 You are responsible for keeping your login details secure and for all activity on your account.\n\n# 14. Deleting Your Account:\n\n14.1 Customers may delete their account at any time through the App. Any active orders should be collected or cancelled first. Deleting an account does not exempt or remove responsibility for amounts already owed and will remain open on customers account until paid in full.\n\n14.2 ARISE Ltd may cancel or delete a customer account following any breach of these terms or where required for legal reasons.\n\n# 15. Orders and Collection:\n\n15.1 Limits. You may reserve a maximum of TWO (2) items per listing, and hold a maximum of TWO (2) active orders (open reservations) at any one time.\n\n15.2 Pickup reminder. The App will send you a reminder notification THIRTY (30) minutes before the pickup window closes. Failure to receive a reminder (for example, because notifications are switched off) does not excuse a no-show.\n\n15.3 You must collect your order from the business during the pickup window shown in the SAVE IT App and show your order confirmation if requested.\n\n15.4 Items are surplus items offered at a reduced price. Contents and presentation may vary from images shown in the App.\n\n15.5 Prices and payment. All prices are in AED and include VAT. All payments are to be made at the business venue before collection of order.\n\n15.6 Items are non-refundable.\n\n15.7 Cancellations. Any cancellations must be made at least THIRTY (30) minutes prior to collection to avoid a no-show status being applied to customers account.\n\n# 16. Dietary Needs and Allergens:\n\n16.1 Businesses are required to provide dietary labelling on listings (for example Vegetarian, Vegan, Gluten-free, Contains nuts, Lactose-free).\n\n16.2 It is the customers responsibility to choose items suitable for their dietary needs and allergies. In any cases of a severe allergy, customers must check directly with the business before reserving, collecting or consuming an item. ARISE Ltd cannot guarantee that labelling is complete or free of cross-contamination.\n\n# 17. No-Shows and Suspension:\n\n17.1 Warning. If you have TWO (2) no-shows within ONE (1) week, you will receive a warning.\n\n17.2 Cancellation. Any cancellations made after THIRTY (30) minutes prior to collection will result in a no-show status being applied to customers account.\n\n17.3 Suspension. If you have THREE (3) no-shows within THIRTY (30) days, your account will be suspended.\n\n17.4 Duration. A suspension lasts for ONE (1) week and continues until it is reviewed and lifted by an ARISE Ltd administrator.\n\n17.5 During a suspension you will not be able to make new reservations in the SAVE IT App.\n\n# Part D - General Provisions (All Users).\n\n# 18. Acceptable Use:\n\nYou must not:\n\n• Use the SAVE IT App unlawfully or fraudulently.\n\n• Impersonate another person.\n\n• Interfere with the SAVE IT App\'s operation or security.\n\n• Scrape, copy or reverse engineer any part of the SAVE IT App.\n\n• Use the App in a way that harms other users, businesses or ARISE Ltd.\n\n# 19. Intellectual Property:\n\n19.1 The SAVE IT App, its design, software, name and branding belong to ARISE Ltd.\n\n19.2 Businesses grant ARISE Ltd a non-exclusive license to display their names, logos, images and listing content within the SAVE IT App and in related promotion of the service.\n\n# 20. Disclaimers and Limitation of Liability:\n\n20.1 The SAVE IT App is provided \"as is\" and \"as available\". ARISE Ltd does not guarantee uninterrupted or error-free operation.\n\n20.2 To the fullest extent permitted by law, ARISE Ltd is not liable for the quality, safety, legality or labelling of food supplied by businesses, nor for any illness, injury or loss arising from it.\n\n20.3 To the fullest extent permitted by law, ARISE Ltd\'s total liability to you arising from or in connection with the SAVE IT App is limited to what has been agreed to in written agreement. Nothing in these terms excludes liability that cannot be excluded under applicable law, including for fraud or wilful misconduct.\n\n# 21. Force Majeure:\n\nARISE Ltd is not liable for delay or failure caused by events beyond its reasonable control, including outages, network failures, government action or natural events.\n\n# 22. General:\n\n22.1 Entire agreement. These terms, together with the Privacy Policy, form the entire agreement between ALL USERS and ARISE Ltd regarding the SAVE IT App.\n\n22.2 Severability. If any provision is held invalid, the remainder continues in effect.\n\n22.3 No waiver. Failure to enforce a right is not a waiver of it.\n\n22.4 Assignment. ARISE Ltd may assign these terms to a group company or successor. You may not assign your rights without written consent.\n\n22.5 Notices. Notices to ARISE Ltd must be sent to contact@arisehub.org. We may notify you through the App or by the email address on your account.\n\n22.6 Language. In case of conflict between language versions, the English version prevails.\n\n# 23. Governing Law and Disputes:\n\n23.1 These terms are governed by the laws of the Emirate of Abu Dhabi and the federal laws of the United Arab Emirates applicable therein.\n\n23.2 The parties will first try to resolve any dispute in good faith by contacting contact@arisehub.org. If unresolved, the courts of United Arab Emirates- Abu Dhabi shall have exclusive jurisdiction.\n\nEnd.\n\nContact: ARISE Ltd, contact@arisehub.org\n\nARISE Ltd | November 2026 | Version 1.0';

  @override
  String get privacyDocument =>
      '# SAVE IT App\n\n# Privacy Policy\n\n# 1. Introduction:\n\n1.1 This Privacy Policy explains how ARISE Ltd (\"ARISE\", \"we\", \"us\", \"our\"), a company registered in the UAE collects, uses, stores and protects personal data through the SAVE IT mobile application (the \"App/SAVE IT App\").\n\n1.2 ARISE Ltd is the data controller of the personal data described in this Policy.\n\n1.3 This Policy applies to customers and to businesses (restaurants, cafés and their authorized representatives) who use the App. It should be read together with the SAVE IT App Terms and Conditions.\n\n1.4 We process personal data in accordance with UAE Federal Decree-Law No. 45 of 2021 on the Protection of Personal Data (the \"PDPL\") and its implementing regulations and any other applicable data protection law.\n\n# 2. Personal Data We Collect:\n\n# 2.1 Customers:\n\n• Account details: Full name, mobile number and email address, which must be customers own true details.\n\n• Order information: Reservations, orders, pickup windows, collection status and order history.\n\n• No-show and account status records: No-Shows, warnings and suspensions applied to customers account.\n\n• Communications: Messages customer send to our support team and vice versa.\n\n• Technical data: Device type, operating system, app version and push-notification token, so notifications such as pickup reminders can be delivered.\n\n• Location data:Customers location to show nearby businesses.\n\n• Payment information: Total amount, description of what is collected, how it is processed payment details once completed.\n\n# 2.2 Businesses:\n\n• Verification documents: Business contact details, the signatory\'s Emirates ID and proof of authority to sign, trade licence, ADAFSA Food Establishment Permit, Food Hygiene Certificate, bank account verification, insurance certificate, trademark or brand authorization and Tax Registration Certificate.\n\n• Business profile details: Name, logo, address, map pin, opening and closing hours and the email address and phone number of the company manager or supervisor.\n\n• Trading data: Listings, orders, sales and commission reports.\n\n# 2.3 Data we do not collect:\n\nWe do not knowingly collect special categories of personal data (such as health, biometric or religious data). Dietary labels on Listings describe food items, not customers.\n\n# 3. How and Why We Use Your Data:\n\nWe use personal data solely for the purpose of operating the SAVE IT App and ARISE Ltd\'s business operations. This includes:\n\n• Creating, verifying and managing accounts.\n\n• Processing reservations and orders and sending related notifications, including pickup reminders.\n\n• Applying the no-show warning and suspension rules in the terms and conditions.\n\n• Verifying businesses, calculating commission and issuing invoices.\n\n• Providing customer support and responding to enquiries.\n\n• Keeping the SAVE IT App secure and preventing fraud or misuse.\n\n• Complying with legal and regulatory obligations.\n\n• Sending news and updates (see section 4).\n\nWe do not use your data for any purpose that is incompatible with the above and we do not sell your personal data.\n\n# 4. News and Updates:\n\n4.1 ARISE Ltd may send news and updates about SAVE IT and ARISE Ltd to customers using the email address provided at registration.\n\n4.2 You can opt out at any time by using the unsubscribe link in any such email or by contacting contact@arisehub.org. Opting out will not affect service messages needed to run your account, such as order confirmations and pickup reminders.\n\n# 5. Legal Basis for Processing:\n\nWe process personal data on one or more of the following grounds recognised under the PDPL:\n\n• Consent for example when you register and agree to receive news and updates.\n\n• Performance of a contract to provide the SAVE IT App and fulfil orders under the terms and conditions.\n\n• Compliance with legal obligations such as tax, accounting and regulatory requirements.\n\n• Legitimate interests permitted by law, such as securing the SAVE IT App and preventing misuse where these are not overridden by your rights.\n\nWhere we rely on consent, you may withdraw it at any time without affecting processing already carried out.\n\n# 6. Sharing of Data:\n\n6.1 We do not share your personal data with any third party. Data is used within ARISE Ltd solely for running the SAVE IT App and ARISE Ltd\'s operations.\n\n6.2 The following limited disclosures are part of how the service works and are not sharing for any third party\'s own purposes:\n\n• Businesses: The business fulfilling customer order may see the information needed to hand over  order, such as customer’s name and order details. Under the business terms, businesses are strictly prohibited from using or sharing Customer details for any other purpose, during or after their use of the SAVE IT App.\n\n• Public Business information: A business\'s name, logo, address, map pin and opening hours are displayed publicly in the SAVE IT App so that customers can find it and order accordingly.\n\n• Legal and emergency situations: We may disclose personal data where required by law, court order or a competent authority or to protect life, safety or rights in an emergency.\n\n6.3 If ARISE Ltd uses service providers to host the SAVE IT App, send emails or deliver push notifications, they act only on our instructions and under confidentiality and data protection obligations.\n\n# 7. Storage and International Transfers:\n\n7.1 Your data is stored securely in the UAE / on servers located in the UAE.\n\n7.2 If personal data is ever transferred outside the UAE, we will do so only in accordance with the PDPL, ensuring that appropriate safeguards are in place.\n\n# 8. Data Retention:\n\n8.1 We keep personal data only for as long as necessary for the purposes in this policy or as required by law.\n\n8.2 Customer account data is retained while their account is active and deleted or anonymized if requested by customer. Essential business records, invoices and commission reports are retained to meet accounting and tax requirements.\n\n8.3 When account is deleted we will delete or anonymize personal data, except data we are required or permitted by law to keep, such as records needed for legal claims, fraud prevention or financial reporting.\n\n# 9. Customer Rights:\n\nSubject to the PDPL and applicable law, customers have the right to:\n\n• Be informed about how own data is processed.\n\n• Access own personal data and obtain a copy.\n\n• Request correction of inaccurate or incomplete data.\n\n• Request deletion of own data.\n\n• Request restriction of processing in certain circumstances.\n\n• Object to processing, including direct marketing.\n\n• Request data portability where applicable.\n\n• Withdraw consent at any time.\n\nTo exercise any right, email contact@arisehub.org. We may need to verify identity first and will respond within the time required by law. Users may delete their account at any time within the SAVE IT App.\n\n# 10. Security:\n\nWe use appropriate technical and organisational measures to protect personal data against unauthorized access, loss, alteration or disclosure, such as encryption, access controls and secure storage. No system is completely secure. If a data breach is likely to affect user rights, all users be will notified and the relevant authority as required by law.\n\n# 11. Children:\n\nThe SAVE IT App is not intended for anyone under 16 years old. We do not knowingly collect personal data from children. If we learn that we have done so, we will delete it. If there is knowledge of a child providing us with data, please contact us.\n\n# 12. Changes to This Policy:\n\nWe may update this Policy from time to time. We will post the updated version in the SAVE IT App and where changes are material, share a notification through the SAVE IT App or by email. The effective date at the top shows when it was last updated.\n\n# 13. Contact Us:\n\nIf you have any questions or concerns about how your data is used or wish to exercise your rights, please contact ARISE Ltd directly:\n\nEmail: contact@arisehub.org\n\nWhere there is a dissatisfaction with our response, users may also raise a complaint with the relevant UAE data protection authority.\n\nEnd.\n\nARISE Ltd, operator of the SAVE IT App.\n\nARISE Ltd | November 2026 | Version 1.0';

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
  String get actionDownloadReport => 'Download report';

  @override
  String get reportFormatTitle => 'Choose a file format';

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
  String get repeatYesterdayEmptyBody =>
      'There are no listings from yesterday to copy. Add a new listing for today.';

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
