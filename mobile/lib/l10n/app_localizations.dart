import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'boséjour'**
  String get appName;

  /// No description provided for @slogan.
  ///
  /// In fr, this message translates to:
  /// **'Votre séjour commence ici…'**
  String get slogan;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get navExplore;

  /// No description provided for @navBookings.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get navBookings;

  /// No description provided for @navAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get navAccount;

  /// No description provided for @homeGreeting.
  ///
  /// In fr, this message translates to:
  /// **'Où allez-vous ?'**
  String get homeGreeting;

  /// No description provided for @homeSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un hébergement, une ville…'**
  String get homeSearchHint;

  /// No description provided for @homeDestinations.
  ///
  /// In fr, this message translates to:
  /// **'Destinations populaires'**
  String get homeDestinations;

  /// No description provided for @homeDiscover.
  ///
  /// In fr, this message translates to:
  /// **'Hébergements à découvrir'**
  String get homeDiscover;

  /// No description provided for @homeFromPrice.
  ///
  /// In fr, this message translates to:
  /// **'dès {price} FCFA'**
  String homeFromPrice(String price);

  /// No description provided for @homeAccommodationsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun hébergement} =1{1 hébergement} other{{count} hébergements}}'**
  String homeAccommodationsCount(int count);

  /// No description provided for @exploreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get exploreTitle;

  /// No description provided for @exploreEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun hébergement ne correspond à votre recherche.'**
  String get exploreEmpty;

  /// No description provided for @explorePerNight.
  ///
  /// In fr, this message translates to:
  /// **'{price} FCFA / nuit'**
  String explorePerNight(String price);

  /// No description provided for @exploreReviews.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 avis} other{{count} avis}}'**
  String exploreReviews(int count);

  /// No description provided for @bookingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes réservations'**
  String get bookingsTitle;

  /// No description provided for @bookingsLoginPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour retrouver vos réservations.'**
  String get bookingsLoginPrompt;

  /// No description provided for @bookingsComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Le suivi de vos réservations arrive bientôt dans l\'application. En attendant, retrouvez-les sur le site.'**
  String get bookingsComingSoon;

  /// No description provided for @bookingsOpenSite.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir sur le site'**
  String get bookingsOpenSite;

  /// No description provided for @accountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon compte'**
  String get accountTitle;

  /// No description provided for @accountLogout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get accountLogout;

  /// No description provided for @accountHelp.
  ///
  /// In fr, this message translates to:
  /// **'Centre d\'aide'**
  String get accountHelp;

  /// No description provided for @accountTerms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions générales'**
  String get accountTerms;

  /// No description provided for @accountPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get accountPrivacy;

  /// No description provided for @accountVersion.
  ///
  /// In fr, this message translates to:
  /// **'Version {version}'**
  String accountVersion(String version);

  /// No description provided for @roleTraveler.
  ///
  /// In fr, this message translates to:
  /// **'Voyageur'**
  String get roleTraveler;

  /// No description provided for @roleHost.
  ///
  /// In fr, this message translates to:
  /// **'Partenaire'**
  String get roleHost;

  /// No description provided for @roleAdmin.
  ///
  /// In fr, this message translates to:
  /// **'Administrateur'**
  String get roleAdmin;

  /// No description provided for @loginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Accéder à mon espace'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour réserver et suivre vos séjours.'**
  String get loginSubtitle;

  /// No description provided for @loginEmail.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get loginEmail;

  /// No description provided for @loginEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'votre@email.com'**
  String get loginEmailHint;

  /// No description provided for @loginPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get loginPassword;

  /// No description provided for @loginShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get loginHidePassword;

  /// No description provided for @loginSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Accéder à mon espace'**
  String get loginSubmit;

  /// No description provided for @loginForgot.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get loginForgot;

  /// No description provided for @loginNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get loginNoAccount;

  /// No description provided for @loginCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon espace'**
  String get loginCreate;

  /// No description provided for @loginEmailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre e-mail.'**
  String get loginEmailRequired;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Cette adresse e-mail n\'est pas valide.'**
  String get loginEmailInvalid;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre mot de passe.'**
  String get loginPasswordRequired;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Un problème est survenu. Réessayez dans un instant.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de joindre boséjour. Vérifiez votre connexion internet.'**
  String get errorNetwork;

  /// No description provided for @errorSession.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get errorSession;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Un problème est survenu de notre côté. Ce n\'est pas de votre faute : réessayez dans un instant.'**
  String get errorServer;

  /// No description provided for @errorTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Patientez un instant avant de réessayer.'**
  String get errorTooMany;

  /// No description provided for @typeHotel.
  ///
  /// In fr, this message translates to:
  /// **'Hôtel'**
  String get typeHotel;

  /// No description provided for @typeLodge.
  ///
  /// In fr, this message translates to:
  /// **'Écolodge'**
  String get typeLodge;

  /// No description provided for @typeGuesthouse.
  ///
  /// In fr, this message translates to:
  /// **'Maison d\'hôtes'**
  String get typeGuesthouse;

  /// No description provided for @typeApartment.
  ///
  /// In fr, this message translates to:
  /// **'Résidence'**
  String get typeApartment;

  /// No description provided for @typeOther.
  ///
  /// In fr, this message translates to:
  /// **'Hébergement'**
  String get typeOther;

  /// No description provided for @newBadge.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get newBadge;

  /// No description provided for @detailBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get detailBack;

  /// No description provided for @detailPhotoCounter.
  ///
  /// In fr, this message translates to:
  /// **'{current} / {total}'**
  String detailPhotoCounter(int current, int total);

  /// No description provided for @detailGuests.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 voyageur} other{{count} voyageurs}}'**
  String detailGuests(int count);

  /// No description provided for @detailBedrooms.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 chambre} other{{count} chambres}}'**
  String detailBedrooms(int count);

  /// No description provided for @detailBathrooms.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 salle de bain} other{{count} salles de bain}}'**
  String detailBathrooms(int count);

  /// No description provided for @detailCheckIn.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée dès {time}'**
  String detailCheckIn(String time);

  /// No description provided for @detailCheckOut.
  ///
  /// In fr, this message translates to:
  /// **'Départ avant {time}'**
  String detailCheckOut(String time);

  /// No description provided for @detailAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get detailAbout;

  /// No description provided for @detailReadMore.
  ///
  /// In fr, this message translates to:
  /// **'Lire la suite'**
  String get detailReadMore;

  /// No description provided for @detailReadLess.
  ///
  /// In fr, this message translates to:
  /// **'Réduire'**
  String get detailReadLess;

  /// No description provided for @detailAmenities.
  ///
  /// In fr, this message translates to:
  /// **'Équipements et services'**
  String get detailAmenities;

  /// No description provided for @detailRooms.
  ///
  /// In fr, this message translates to:
  /// **'Chambres'**
  String get detailRooms;

  /// No description provided for @detailFromPerNight.
  ///
  /// In fr, this message translates to:
  /// **'dès {price} FCFA / nuit'**
  String detailFromPerNight(String price);

  /// No description provided for @detailPolicies.
  ///
  /// In fr, this message translates to:
  /// **'Réservation et paiement'**
  String get detailPolicies;

  /// No description provided for @detailCancelStrict.
  ///
  /// In fr, this message translates to:
  /// **'Annulation stricte : réservation non remboursable, aucune annulation gratuite.'**
  String get detailCancelStrict;

  /// No description provided for @detailCancelModerate.
  ///
  /// In fr, this message translates to:
  /// **'Annulation modérée : gratuite jusqu\'à {hours} h avant l\'arrivée. Passé ce délai, 50 % sont conservés et 50 % vous sont rendus en avoir.'**
  String detailCancelModerate(int hours);

  /// No description provided for @detailCancelFlexible.
  ///
  /// In fr, this message translates to:
  /// **'Annulation flexible : gratuite jusqu\'à {hours} h avant l\'arrivée. Ensuite, la garantie est transformée en avoir.'**
  String detailCancelFlexible(int hours);

  /// No description provided for @detailSpecialConditions.
  ///
  /// In fr, this message translates to:
  /// **'Conditions particulières'**
  String get detailSpecialConditions;

  /// No description provided for @detailReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis des voyageurs'**
  String get detailReviews;

  /// No description provided for @detailNoReviews.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis : cet établissement vient d\'arriver sur boséjour.'**
  String get detailNoReviews;

  /// No description provided for @detailHostReply.
  ///
  /// In fr, this message translates to:
  /// **'Réponse de l\'établissement'**
  String get detailHostReply;

  /// No description provided for @detailViewMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir sur la carte'**
  String get detailViewMap;

  /// No description provided for @detailBook.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get detailBook;

  /// No description provided for @detailServiceReception24h.
  ///
  /// In fr, this message translates to:
  /// **'Réception 24 h/24'**
  String get detailServiceReception24h;

  /// No description provided for @detailServiceShuttle.
  ///
  /// In fr, this message translates to:
  /// **'Navette'**
  String get detailServiceShuttle;

  /// No description provided for @detailServiceLaundry.
  ///
  /// In fr, this message translates to:
  /// **'Blanchisserie'**
  String get detailServiceLaundry;

  /// No description provided for @detailServicePets.
  ///
  /// In fr, this message translates to:
  /// **'Animaux acceptés'**
  String get detailServicePets;

  /// No description provided for @detailServiceSmoking.
  ///
  /// In fr, this message translates to:
  /// **'Espace fumeur'**
  String get detailServiceSmoking;

  /// No description provided for @detailServiceBreakfast.
  ///
  /// In fr, this message translates to:
  /// **'Petit-déjeuner inclus'**
  String get detailServiceBreakfast;

  /// No description provided for @detailNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cet établissement n\'est plus disponible.'**
  String get detailNotFound;

  /// No description provided for @detailStars.
  ///
  /// In fr, this message translates to:
  /// **'{count} étoiles'**
  String detailStars(int count);

  /// No description provided for @registerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon espace'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservez, suivez vos paiements et cumulez des points au même endroit.'**
  String get registerSubtitle;

  /// No description provided for @registerTypeIndividual.
  ///
  /// In fr, this message translates to:
  /// **'Individuel'**
  String get registerTypeIndividual;

  /// No description provided for @registerTypeIndividualSub.
  ///
  /// In fr, this message translates to:
  /// **'Pour mes voyages personnels'**
  String get registerTypeIndividualSub;

  /// No description provided for @registerTypeCorporate.
  ///
  /// In fr, this message translates to:
  /// **'Entreprise'**
  String get registerTypeCorporate;

  /// No description provided for @registerTypeCorporateSub.
  ///
  /// In fr, this message translates to:
  /// **'Déplacements professionnels, facture au nom de la société'**
  String get registerTypeCorporateSub;

  /// No description provided for @registerCompany.
  ///
  /// In fr, this message translates to:
  /// **'Société'**
  String get registerCompany;

  /// No description provided for @registerCompanyRequired.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le nom de la société.'**
  String get registerCompanyRequired;

  /// No description provided for @registerFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get registerFirstName;

  /// No description provided for @registerLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get registerLastName;

  /// No description provided for @registerNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire.'**
  String get registerNameRequired;

  /// No description provided for @registerPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get registerPhone;

  /// No description provided for @registerPhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'07 07 00 00 00'**
  String get registerPhoneHint;

  /// No description provided for @registerPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Ce numéro n\'est pas valide.'**
  String get registerPhoneInvalid;

  /// No description provided for @registerPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum'**
  String get registerPasswordHint;

  /// No description provided for @registerPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum.'**
  String get registerPasswordTooShort;

  /// No description provided for @registerReferral.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation (facultatif)'**
  String get registerReferral;

  /// No description provided for @registerReferralPartner.
  ///
  /// In fr, this message translates to:
  /// **'Invitation de {name} : −{percent} % sur votre première réservation'**
  String registerReferralPartner(String name, String percent);

  /// No description provided for @registerReferralKnown.
  ///
  /// In fr, this message translates to:
  /// **'Code reconnu : il sera appliqué à votre inscription.'**
  String get registerReferralKnown;

  /// No description provided for @registerReferralUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Ce code n\'existe pas.'**
  String get registerReferralUnknown;

  /// No description provided for @registerAcceptPrefix.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les '**
  String get registerAcceptPrefix;

  /// No description provided for @registerAcceptAnd.
  ///
  /// In fr, this message translates to:
  /// **' et la '**
  String get registerAcceptAnd;

  /// No description provided for @registerTermsLink.
  ///
  /// In fr, this message translates to:
  /// **'conditions générales'**
  String get registerTermsLink;

  /// No description provided for @registerPrivacyLink.
  ///
  /// In fr, this message translates to:
  /// **'politique de confidentialité'**
  String get registerPrivacyLink;

  /// No description provided for @registerTermsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Acceptez les conditions pour continuer.'**
  String get registerTermsRequired;

  /// No description provided for @registerSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir mon code'**
  String get registerSubmit;

  /// No description provided for @registerHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get registerHaveAccount;

  /// No description provided for @registerLogin.
  ///
  /// In fr, this message translates to:
  /// **'Me connecter'**
  String get registerLogin;

  /// No description provided for @otpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code reçu'**
  String get otpTitle;

  /// No description provided for @otpSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé à {email}, et par SMS si un numéro est enregistré. Il est valable 10 minutes.'**
  String otpSubtitle(String email);

  /// No description provided for @otpResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get otpResend;

  /// No description provided for @otpResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer dans {seconds} s'**
  String otpResendIn(String seconds);

  /// No description provided for @otpResent.
  ///
  /// In fr, this message translates to:
  /// **'Un nouveau code vient d\'être envoyé.'**
  String get otpResent;

  /// No description provided for @twoFaTitle.
  ///
  /// In fr, this message translates to:
  /// **'Double authentification'**
  String get twoFaTitle;

  /// No description provided for @twoFaSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le code à 6 chiffres de votre application d\'authentification.'**
  String get twoFaSubtitle;

  /// No description provided for @twoFaUseRecovery.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser un code de secours'**
  String get twoFaUseRecovery;

  /// No description provided for @twoFaUseCode.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser le code de l\'application'**
  String get twoFaUseCode;

  /// No description provided for @twoFaRecoveryHint.
  ///
  /// In fr, this message translates to:
  /// **'Code de secours (8 caractères)'**
  String get twoFaRecoveryHint;

  /// No description provided for @twoFaSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get twoFaSubmit;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre e-mail : nous vous envoyons un lien pour en choisir un nouveau.'**
  String get forgotSubtitle;

  /// No description provided for @forgotSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get forgotSubmit;

  /// No description provided for @forgotSent.
  ///
  /// In fr, this message translates to:
  /// **'Lien envoyé. Vérifiez votre boîte de réception et vos courriers indésirables.'**
  String get forgotSent;

  /// No description provided for @forgotBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get forgotBack;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue, {name} !'**
  String welcomeTitle(String name);

  /// No description provided for @welcomeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre espace est prêt.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeDiscount.
  ///
  /// In fr, this message translates to:
  /// **'−{percent} % sur votre première réservation'**
  String welcomeDiscount(String percent);

  /// No description provided for @welcomeDiscountSub.
  ///
  /// In fr, this message translates to:
  /// **'Invitation appliquée automatiquement'**
  String get welcomeDiscountSub;

  /// No description provided for @welcomeCta.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir les séjours'**
  String get welcomeCta;

  /// No description provided for @authBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get authBack;

  /// No description provided for @boLauncher.
  ///
  /// In fr, this message translates to:
  /// **'Demandez à Bo'**
  String get boLauncher;

  /// No description provided for @boLauncherHint.
  ///
  /// In fr, this message translates to:
  /// **'Une question ?'**
  String get boLauncherHint;

  /// No description provided for @boName.
  ///
  /// In fr, this message translates to:
  /// **'Bo'**
  String get boName;

  /// No description provided for @boSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Assistant boséjour'**
  String get boSubtitle;

  /// No description provided for @boHello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour !'**
  String get boHello;

  /// No description provided for @boIntroTitle.
  ///
  /// In fr, this message translates to:
  /// **'Je suis Bo, votre assistant de séjour'**
  String get boIntroTitle;

  /// No description provided for @boIntroText.
  ///
  /// In fr, this message translates to:
  /// **'Dites-moi où, quand et pour combien de personnes : je trouve, je compare et je prépare votre réservation, partout en Côte d\'Ivoire.'**
  String get boIntroText;

  /// No description provided for @boTileHotel.
  ///
  /// In fr, this message translates to:
  /// **'Un hôtel à Abidjan'**
  String get boTileHotel;

  /// No description provided for @boTileHotelQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Je cherche un hôtel à Abidjan'**
  String get boTileHotelQuestion;

  /// No description provided for @boTileWeekend.
  ///
  /// In fr, this message translates to:
  /// **'Un week-end à Assinie'**
  String get boTileWeekend;

  /// No description provided for @boTileWeekendQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Je cherche un hébergement pour un week-end à Assinie'**
  String get boTileWeekendQuestion;

  /// No description provided for @boTileResidence.
  ///
  /// In fr, this message translates to:
  /// **'Une résidence meublée'**
  String get boTileResidence;

  /// No description provided for @boTileResidenceQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Je cherche une résidence meublée'**
  String get boTileResidenceQuestion;

  /// No description provided for @boTileBookings.
  ///
  /// In fr, this message translates to:
  /// **'Suivre ma réservation'**
  String get boTileBookings;

  /// No description provided for @boTileBookingsQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Où en sont mes réservations ?'**
  String get boTileBookingsQuestion;

  /// No description provided for @boInputHint.
  ///
  /// In fr, this message translates to:
  /// **'Demandez à Bo'**
  String get boInputHint;

  /// No description provided for @boSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get boSend;

  /// No description provided for @boNewChat.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle conversation'**
  String get boNewChat;

  /// No description provided for @boToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui · {time}'**
  String boToday(String time);

  /// No description provided for @boChoice.
  ///
  /// In fr, this message translates to:
  /// **'Choix de Bo'**
  String get boChoice;

  /// No description provided for @boPriceOnPage.
  ///
  /// In fr, this message translates to:
  /// **'Tarif sur la fiche'**
  String get boPriceOnPage;

  /// No description provided for @boView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get boView;

  /// No description provided for @boLoginRequired.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous à votre espace voyageur pour discuter avec Bo.'**
  String get boLoginRequired;

  /// No description provided for @boLogin.
  ///
  /// In fr, this message translates to:
  /// **'Me connecter'**
  String get boLogin;

  /// No description provided for @boErrorTooFast.
  ///
  /// In fr, this message translates to:
  /// **'Vous posez des questions un peu vite. Patientez une minute, puis réessayez.'**
  String get boErrorTooFast;

  /// No description provided for @boErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Bo n\'a pas pu répondre. Vérifiez votre connexion, puis réessayez.'**
  String get boErrorGeneric;

  /// No description provided for @boClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la conversation avec Bo'**
  String get boClose;

  /// No description provided for @bookTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get bookTitle;

  /// No description provided for @bookStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step} sur {total}'**
  String bookStepOf(String step, String total);

  /// No description provided for @bookStayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre séjour'**
  String get bookStayTitle;

  /// No description provided for @bookStaySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez les dates et le nombre de voyageurs.'**
  String get bookStaySubtitle;

  /// No description provided for @bookDates.
  ///
  /// In fr, this message translates to:
  /// **'Dates'**
  String get bookDates;

  /// No description provided for @bookDatesPick.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les dates'**
  String get bookDatesPick;

  /// No description provided for @bookDatesValue.
  ///
  /// In fr, this message translates to:
  /// **'{from} → {to} · {nights, plural, =1{1 nuit} other{{nights} nuits}}'**
  String bookDatesValue(String from, String to, int nights);

  /// No description provided for @bookGuests.
  ///
  /// In fr, this message translates to:
  /// **'Voyageurs'**
  String get bookGuests;

  /// No description provided for @bookAdults.
  ///
  /// In fr, this message translates to:
  /// **'Adultes'**
  String get bookAdults;

  /// No description provided for @bookChildren.
  ///
  /// In fr, this message translates to:
  /// **'Enfants'**
  String get bookChildren;

  /// No description provided for @bookRoom.
  ///
  /// In fr, this message translates to:
  /// **'Chambre'**
  String get bookRoom;

  /// No description provided for @bookRoomCapacity.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 personne} other{{count} personnes}}'**
  String bookRoomCapacity(int count);

  /// No description provided for @bookTooManyGuests.
  ///
  /// In fr, this message translates to:
  /// **'Maximum pour cette chambre : {max} personne(s).'**
  String bookTooManyGuests(String max);

  /// No description provided for @bookWhoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qui voyage ?'**
  String get bookWhoTitle;

  /// No description provided for @bookWhoSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le nom doit correspondre à une pièce d\'identité présentée à l\'arrivée.'**
  String get bookWhoSubtitle;

  /// No description provided for @bookWhoMe.
  ///
  /// In fr, this message translates to:
  /// **'Moi-même'**
  String get bookWhoMe;

  /// No description provided for @bookWhoOther.
  ///
  /// In fr, this message translates to:
  /// **'Une autre personne'**
  String get bookWhoOther;

  /// No description provided for @bookWhoOtherSub.
  ///
  /// In fr, this message translates to:
  /// **'Je réserve pour quelqu\'un d\'autre'**
  String get bookWhoOtherSub;

  /// No description provided for @bookTravelerName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du voyageur principal'**
  String get bookTravelerName;

  /// No description provided for @bookTravelerPhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du voyageur'**
  String get bookTravelerPhone;

  /// No description provided for @bookPhone.
  ///
  /// In fr, this message translates to:
  /// **'Votre téléphone (messages de la réservation)'**
  String get bookPhone;

  /// No description provided for @bookCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays de résidence'**
  String get bookCountry;

  /// No description provided for @bookCountryDefault.
  ///
  /// In fr, this message translates to:
  /// **'Côte d\'Ivoire'**
  String get bookCountryDefault;

  /// No description provided for @bookArrival.
  ///
  /// In fr, this message translates to:
  /// **'Heure d\'arrivée prévue (facultatif)'**
  String get bookArrival;

  /// No description provided for @bookArrivalNone.
  ///
  /// In fr, this message translates to:
  /// **'Je ne sais pas encore'**
  String get bookArrivalNone;

  /// No description provided for @bookRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demande particulière (facultatif)'**
  String get bookRequests;

  /// No description provided for @bookFieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire.'**
  String get bookFieldRequired;

  /// No description provided for @bookSummaryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get bookSummaryTitle;

  /// No description provided for @bookSummarySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne payez rien maintenant : l\'hôte confirme d\'abord.'**
  String get bookSummarySubtitle;

  /// No description provided for @bookStayLine.
  ///
  /// In fr, this message translates to:
  /// **'{price} × {nights, plural, =1{1 nuit} other{{nights} nuits}}'**
  String bookStayLine(String price, int nights);

  /// No description provided for @bookTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get bookTotal;

  /// No description provided for @bookReferralCode.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'invitation'**
  String get bookReferralCode;

  /// No description provided for @bookReferralApply.
  ///
  /// In fr, this message translates to:
  /// **'Appliquer'**
  String get bookReferralApply;

  /// No description provided for @bookReferralApplied.
  ///
  /// In fr, this message translates to:
  /// **'Invitation de {name} : −{amount} FCFA'**
  String bookReferralApplied(String name, String amount);

  /// No description provided for @bookPayNowFull.
  ///
  /// In fr, this message translates to:
  /// **'Payer tout de suite : {amount} FCFA (−{percent} %)'**
  String bookPayNowFull(String amount, String percent);

  /// No description provided for @bookPayGuarantee.
  ///
  /// In fr, this message translates to:
  /// **'Ou garantir la chambre : {amount} FCFA, le solde à l\'arrivée'**
  String bookPayGuarantee(String amount);

  /// No description provided for @bookPayFullOnly.
  ///
  /// In fr, this message translates to:
  /// **'Paiement intégral : {amount} FCFA'**
  String bookPayFullOnly(String amount);

  /// No description provided for @bookPayLater.
  ///
  /// In fr, this message translates to:
  /// **'Après la confirmation de l\'hôte, vous choisissez comment payer :'**
  String get bookPayLater;

  /// No description provided for @bookSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma demande'**
  String get bookSubmit;

  /// No description provided for @bookNext.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get bookNext;

  /// No description provided for @bookQuoteError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de calculer le prix pour ces dates.'**
  String get bookQuoteError;

  /// No description provided for @bookSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée !'**
  String get bookSentTitle;

  /// No description provided for @bookSentText.
  ///
  /// In fr, this message translates to:
  /// **'{host} a 24 h pour répondre. Vous êtes prévenu par notification et WhatsApp, avec votre lien de paiement.'**
  String bookSentText(String host);

  /// No description provided for @bookSentHostFallback.
  ///
  /// In fr, this message translates to:
  /// **'L\'hôte'**
  String get bookSentHostFallback;

  /// No description provided for @bookSentStep1.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get bookSentStep1;

  /// No description provided for @bookSentStep2.
  ///
  /// In fr, this message translates to:
  /// **'Réponse de l\'hôte'**
  String get bookSentStep2;

  /// No description provided for @bookSentStep2Sub.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'à 24 h pour répondre'**
  String get bookSentStep2Sub;

  /// No description provided for @bookSentStep3.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get bookSentStep3;

  /// No description provided for @bookSentStep3Sub.
  ///
  /// In fr, this message translates to:
  /// **'Après confirmation, depuis l\'appli'**
  String get bookSentStep3Sub;

  /// No description provided for @bookSentStep4.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'arrivée'**
  String get bookSentStep4;

  /// No description provided for @bookSentStep4Sub.
  ///
  /// In fr, this message translates to:
  /// **'Reçu dès le paiement confirmé'**
  String get bookSentStep4Sub;

  /// No description provided for @bookSentBookings.
  ///
  /// In fr, this message translates to:
  /// **'Mes réservations'**
  String get bookSentBookings;

  /// No description provided for @bookSentHome.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get bookSentHome;

  /// No description provided for @welcomeContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer ma réservation'**
  String get welcomeContinue;

  /// No description provided for @authLoginTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get authLoginTitle;

  /// No description provided for @bookingsTabUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get bookingsTabUpcoming;

  /// No description provided for @bookingsTabPast.
  ///
  /// In fr, this message translates to:
  /// **'Passées'**
  String get bookingsTabPast;

  /// No description provided for @bookingsTabCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulées'**
  String get bookingsTabCancelled;

  /// No description provided for @statusAwaitingHost.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer par l\'hôte'**
  String get statusAwaitingHost;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get statusConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get statusCompleted;

  /// No description provided for @statusModified.
  ///
  /// In fr, this message translates to:
  /// **'Modifiée'**
  String get statusModified;

  /// No description provided for @bookingsEmptyUpcoming.
  ///
  /// In fr, this message translates to:
  /// **'Aucun séjour à venir'**
  String get bookingsEmptyUpcoming;

  /// No description provided for @bookingsEmptyUpcomingSub.
  ///
  /// In fr, this message translates to:
  /// **'Vos prochaines réservations apparaîtront ici, avec leur statut.'**
  String get bookingsEmptyUpcomingSub;

  /// No description provided for @bookingsEmptyPast.
  ///
  /// In fr, this message translates to:
  /// **'Aucun séjour passé'**
  String get bookingsEmptyPast;

  /// No description provided for @bookingsEmptyCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation annulée'**
  String get bookingsEmptyCancelled;

  /// No description provided for @bookingsExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer les séjours'**
  String get bookingsExplore;

  /// No description provided for @bookingGuestsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 voyageur} other{{count} voyageurs}}'**
  String bookingGuestsCount(int count);

  /// No description provided for @bookingNumber.
  ///
  /// In fr, this message translates to:
  /// **'N° {number}'**
  String bookingNumber(String number);

  /// No description provided for @bookingArrivalCode.
  ///
  /// In fr, this message translates to:
  /// **'Code d\'arrivée'**
  String get bookingArrivalCode;

  /// No description provided for @bookingArrivalCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Présentez ce code à la réception.'**
  String get bookingArrivalCodeHint;

  /// No description provided for @bookingCheckIn.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée'**
  String get bookingCheckIn;

  /// No description provided for @bookingCheckOut.
  ///
  /// In fr, this message translates to:
  /// **'Départ'**
  String get bookingCheckOut;

  /// No description provided for @bookingTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total du séjour'**
  String get bookingTotal;

  /// No description provided for @bookingPaid.
  ///
  /// In fr, this message translates to:
  /// **'Déjà payé'**
  String get bookingPaid;

  /// No description provided for @bookingBalance.
  ///
  /// In fr, this message translates to:
  /// **'Solde à régler à l\'établissement'**
  String get bookingBalance;

  /// No description provided for @bookingPayGuarantee.
  ///
  /// In fr, this message translates to:
  /// **'Garantie de réservation'**
  String get bookingPayGuarantee;

  /// No description provided for @bookingPayFull.
  ///
  /// In fr, this message translates to:
  /// **'Paiement intégral'**
  String get bookingPayFull;

  /// No description provided for @bookingAwaitingNote.
  ///
  /// In fr, this message translates to:
  /// **'L\'hôte doit confirmer votre demande.'**
  String get bookingAwaitingNote;

  /// No description provided for @bookingAwaitingBefore.
  ///
  /// In fr, this message translates to:
  /// **'Réponse attendue avant le {date}.'**
  String bookingAwaitingBefore(String date);

  /// No description provided for @bookingPendingNote.
  ///
  /// In fr, this message translates to:
  /// **'L\'hôte a confirmé votre demande. Réglez pour valider votre séjour.'**
  String get bookingPendingNote;

  /// No description provided for @bookingPay.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get bookingPay;

  /// No description provided for @bookingCancelCta.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get bookingCancelCta;

  /// No description provided for @bookingModifiedNote.
  ///
  /// In fr, this message translates to:
  /// **'Les dates ont été modifiées.'**
  String get bookingModifiedNote;

  /// No description provided for @bookingRequests.
  ///
  /// In fr, this message translates to:
  /// **'Votre demande particulière'**
  String get bookingRequests;

  /// No description provided for @cancelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get cancelTitle;

  /// No description provided for @cancelNonRefundable.
  ///
  /// In fr, this message translates to:
  /// **'Réservation non remboursable'**
  String get cancelNonRefundable;

  /// No description provided for @cancelNonRefundablePaid.
  ///
  /// In fr, this message translates to:
  /// **'Les {amount} FCFA déjà payés ne seront pas remboursés.'**
  String cancelNonRefundablePaid(String amount);

  /// No description provided for @cancelFree.
  ///
  /// In fr, this message translates to:
  /// **'Annulation gratuite'**
  String get cancelFree;

  /// No description provided for @cancelCreditNote.
  ///
  /// In fr, this message translates to:
  /// **'Un avoir de {amount} FCFA sera crédité sur votre compte pour une prochaine réservation.'**
  String cancelCreditNote(String amount);

  /// No description provided for @cancelLate.
  ///
  /// In fr, this message translates to:
  /// **'Délai d\'annulation dépassé'**
  String get cancelLate;

  /// No description provided for @cancelLateText.
  ///
  /// In fr, this message translates to:
  /// **'L\'annulation gratuite n\'est plus possible dans ce délai.'**
  String get cancelLateText;

  /// No description provided for @cancelLateCredit.
  ///
  /// In fr, this message translates to:
  /// **'Un avoir de {amount} FCFA sera crédité si applicable.'**
  String cancelLateCredit(String amount);

  /// No description provided for @cancelReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif d\'annulation'**
  String get cancelReason;

  /// No description provided for @cancelReason1.
  ///
  /// In fr, this message translates to:
  /// **'Changement de plans'**
  String get cancelReason1;

  /// No description provided for @cancelReason2.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de dates'**
  String get cancelReason2;

  /// No description provided for @cancelReason3.
  ///
  /// In fr, this message translates to:
  /// **'Problème personnel'**
  String get cancelReason3;

  /// No description provided for @cancelReason4.
  ///
  /// In fr, this message translates to:
  /// **'Trouvé une meilleure offre'**
  String get cancelReason4;

  /// No description provided for @cancelReason5.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get cancelReason5;

  /// No description provided for @cancelReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre motif…'**
  String get cancelReasonOther;

  /// No description provided for @cancelConfirmCheck.
  ///
  /// In fr, this message translates to:
  /// **'Je confirme vouloir annuler cette réservation et j\'ai compris la politique d\'annulation.'**
  String get cancelConfirmCheck;

  /// No description provided for @cancelSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get cancelSubmit;

  /// No description provided for @cancelKeep.
  ///
  /// In fr, this message translates to:
  /// **'Garder ma réservation'**
  String get cancelKeep;

  /// No description provided for @cancelDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée'**
  String get cancelDoneTitle;

  /// No description provided for @cancelDoneText.
  ///
  /// In fr, this message translates to:
  /// **'Votre réservation est annulée.'**
  String get cancelDoneText;

  /// No description provided for @cancelDoneCredit.
  ///
  /// In fr, this message translates to:
  /// **'Un avoir de {amount} FCFA a été crédité sur votre compte.'**
  String cancelDoneCredit(String amount);

  /// No description provided for @cancelImpossible.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation ne peut plus être annulée.'**
  String get cancelImpossible;

  /// No description provided for @payTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get payTitle;

  /// No description provided for @payChoosePlan.
  ///
  /// In fr, this message translates to:
  /// **'Comment souhaitez-vous payer ?'**
  String get payChoosePlan;

  /// No description provided for @payRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandé'**
  String get payRecommended;

  /// No description provided for @payFullTitle.
  ///
  /// In fr, this message translates to:
  /// **'Payer tout de suite'**
  String get payFullTitle;

  /// No description provided for @payFullDiscount.
  ///
  /// In fr, this message translates to:
  /// **'−{percent} %'**
  String payFullDiscount(String percent);

  /// No description provided for @payFullSub.
  ///
  /// In fr, this message translates to:
  /// **'Séjour entièrement réglé, rien à payer à l\'arrivée.'**
  String get payFullSub;

  /// No description provided for @payGuaranteeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Garantir la chambre'**
  String get payGuaranteeTitle;

  /// No description provided for @payGuaranteeSub.
  ///
  /// In fr, this message translates to:
  /// **'Le solde de {balance} FCFA se règle à l\'établissement à votre arrivée.'**
  String payGuaranteeSub(String balance);

  /// No description provided for @payMethod.
  ///
  /// In fr, this message translates to:
  /// **'Moyen de paiement'**
  String get payMethod;

  /// No description provided for @payNoMethods.
  ///
  /// In fr, this message translates to:
  /// **'Aucun moyen de paiement n\'est disponible pour le moment.'**
  String get payNoMethods;

  /// No description provided for @paySubmit.
  ///
  /// In fr, this message translates to:
  /// **'Payer {amount} FCFA'**
  String paySubmit(String amount);

  /// No description provided for @payWaitingLinkTitle.
  ///
  /// In fr, this message translates to:
  /// **'Terminez le paiement'**
  String get payWaitingLinkTitle;

  /// No description provided for @payWaitingLinkText.
  ///
  /// In fr, this message translates to:
  /// **'La page de paiement {method} s\'est ouverte. Une fois le paiement effectué, revenez ici : cette page se met à jour toute seule.'**
  String payWaitingLinkText(String method);

  /// No description provided for @payWaitingPushTitle.
  ///
  /// In fr, this message translates to:
  /// **'Validez sur votre téléphone'**
  String get payWaitingPushTitle;

  /// No description provided for @payWaitingPushText.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez {method} et confirmez le paiement de {amount} FCFA. Cette page se met à jour toute seule.'**
  String payWaitingPushText(String method, String amount);

  /// No description provided for @payWaitingStatus.
  ///
  /// In fr, this message translates to:
  /// **'En attente de la confirmation de l\'opérateur…'**
  String get payWaitingStatus;

  /// No description provided for @payReopen.
  ///
  /// In fr, this message translates to:
  /// **'Rouvrir la page de paiement'**
  String get payReopen;

  /// No description provided for @payCheck.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai terminé le paiement'**
  String get payCheck;

  /// No description provided for @payTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le délai de validation est dépassé. Si vous avez bien validé le paiement, votre réservation sera confirmée automatiquement dans quelques minutes ; sinon, vous pouvez réessayer.'**
  String get payTimeout;

  /// No description provided for @payFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement non abouti'**
  String get payFailedTitle;

  /// No description provided for @payFailedText.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement n\'a pas abouti : il a été refusé, annulé ou a expiré. Vous pouvez réessayer ou changer de moyen de paiement.'**
  String get payFailedText;

  /// No description provided for @payRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get payRetry;

  /// No description provided for @payDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement reçu'**
  String get payDoneTitle;

  /// No description provided for @payDoneText.
  ///
  /// In fr, this message translates to:
  /// **'Votre réservation est confirmée.'**
  String get payDoneText;

  /// No description provided for @payDoneView.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma réservation'**
  String get payDoneView;

  /// No description provided for @payLinkMissing.
  ///
  /// In fr, this message translates to:
  /// **'Le lien de paiement est indisponible. Veuillez réessayer.'**
  String get payLinkMissing;

  /// No description provided for @payUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Ce moyen de paiement n\'est pas encore disponible dans l\'appli. Choisissez-en un autre.'**
  String get payUnsupported;

  /// No description provided for @payAlreadyPaid.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation est déjà payée.'**
  String get payAlreadyPaid;

  /// No description provided for @payNotYet.
  ///
  /// In fr, this message translates to:
  /// **'L\'hôte n\'a pas encore confirmé votre demande : vous pourrez payer dès qu\'il l\'aura acceptée.'**
  String get payNotYet;

  /// No description provided for @boViewListing.
  ///
  /// In fr, this message translates to:
  /// **'voir la fiche'**
  String get boViewListing;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours…'**
  String get saving;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes informations'**
  String get profileTitle;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour.'**
  String get profileSaved;

  /// No description provided for @profileChangePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get profileChangePhoto;

  /// No description provided for @profilePhotoSaved.
  ///
  /// In fr, this message translates to:
  /// **'Photo de profil mise à jour.'**
  String get profilePhotoSaved;

  /// No description provided for @profileFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get profileFirstName;

  /// No description provided for @profileLastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get profileLastName;

  /// No description provided for @profilePhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get profilePhone;

  /// No description provided for @profileCity.
  ///
  /// In fr, this message translates to:
  /// **'Ville de résidence'**
  String get profileCity;

  /// No description provided for @profileCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays de résidence'**
  String get profileCountry;

  /// No description provided for @profileContactBy.
  ///
  /// In fr, this message translates to:
  /// **'Me contacter par'**
  String get profileContactBy;

  /// No description provided for @photoCamera.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans mes photos'**
  String get photoGallery;

  /// No description provided for @photoDenied.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'accéder à la photo. Autorisez l\'accès dans les réglages du téléphone.'**
  String get photoDenied;

  /// No description provided for @passwordTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordTitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe (8 caractères minimum)'**
  String get passwordNew;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le nouveau mot de passe doit faire au moins 8 caractères.'**
  String get passwordTooShort;

  /// No description provided for @passwordChanged.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe modifié.'**
  String get passwordChanged;

  /// No description provided for @deleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteTitle;

  /// No description provided for @deleteExplain.
  ///
  /// In fr, this message translates to:
  /// **'La suppression est définitive : votre profil, vos favoris, vos pièces d\'identité et vos accès sont effacés. Elle est impossible tant qu\'un séjour est en cours ou à venir.'**
  String get deleteExplain;

  /// No description provided for @deleteKept.
  ///
  /// In fr, this message translates to:
  /// **'Les factures et paiements passés sont conservés sans vos informations personnelles de compte, comme la loi l\'exige.'**
  String get deleteKept;

  /// No description provided for @deleteTypeWord.
  ///
  /// In fr, this message translates to:
  /// **'Tapez SUPPRIMER pour confirmer'**
  String get deleteTypeWord;

  /// No description provided for @deleteNeedPassword.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre mot de passe pour confirmer.'**
  String get deleteNeedPassword;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement ?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmText.
  ///
  /// In fr, this message translates to:
  /// **'Cette action ne peut pas être annulée.'**
  String get deleteConfirmText;

  /// No description provided for @deleteAction.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAction;

  /// No description provided for @deleteDone.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été supprimé.'**
  String get deleteDone;

  /// No description provided for @keepAccount.
  ///
  /// In fr, this message translates to:
  /// **'Garder mon compte'**
  String get keepAccount;

  /// No description provided for @identityTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité'**
  String get identityTitle;

  /// No description provided for @identityIntro.
  ///
  /// In fr, this message translates to:
  /// **'Votre pièce est conservée dans un espace privé et vérifiée par notre équipe.'**
  String get identityIntro;

  /// No description provided for @identityPassport.
  ///
  /// In fr, this message translates to:
  /// **'Passeport'**
  String get identityPassport;

  /// No description provided for @identityLicence.
  ///
  /// In fr, this message translates to:
  /// **'Permis'**
  String get identityLicence;

  /// No description provided for @identityNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de la pièce'**
  String get identityNumber;

  /// No description provided for @identityFront.
  ///
  /// In fr, this message translates to:
  /// **'Recto'**
  String get identityFront;

  /// No description provided for @identityBack.
  ///
  /// In fr, this message translates to:
  /// **'Verso'**
  String get identityBack;

  /// No description provided for @identityPage.
  ///
  /// In fr, this message translates to:
  /// **'Page avec la photo'**
  String get identityPage;

  /// No description provided for @identityAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter la photo'**
  String get identityAddPhoto;

  /// No description provided for @identityIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le numéro et ajoutez les photos demandées.'**
  String get identityIncomplete;

  /// No description provided for @identitySend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer pour vérification'**
  String get identitySend;

  /// No description provided for @identitySent.
  ///
  /// In fr, this message translates to:
  /// **'Pièce envoyée. Elle sera vérifiée par notre équipe.'**
  String get identitySent;

  /// No description provided for @identityPending.
  ///
  /// In fr, this message translates to:
  /// **'Pièce reçue, en cours de vérification.'**
  String get identityPending;

  /// No description provided for @identityVerified.
  ///
  /// In fr, this message translates to:
  /// **'Pièce vérifiée.'**
  String get identityVerified;

  /// No description provided for @identityReplace.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer la pièce'**
  String get identityReplace;

  /// No description provided for @loyaltyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Programme Membre'**
  String get loyaltyTitle;

  /// No description provided for @loyaltyMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre boséjour'**
  String get loyaltyMember;

  /// No description provided for @loyaltyPoints.
  ///
  /// In fr, this message translates to:
  /// **'{nPoints} points'**
  String loyaltyPoints(int nPoints);

  /// No description provided for @loyaltyTopTier.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez atteint le niveau le plus élevé.'**
  String get loyaltyTopTier;

  /// No description provided for @loyaltyNext.
  ///
  /// In fr, this message translates to:
  /// **'Encore {nPoints} points pour le niveau {level}'**
  String loyaltyNext(int nPoints, String level);

  /// No description provided for @loyaltyWelcome.
  ///
  /// In fr, this message translates to:
  /// **'Remise de {nPercent} % sur votre première réservation, offerte par {name}'**
  String loyaltyWelcome(int nPercent, String name);

  /// No description provided for @loyaltyRewards.
  ///
  /// In fr, this message translates to:
  /// **'Échanger mes points'**
  String get loyaltyRewards;

  /// No description provided for @loyaltyVouchers.
  ///
  /// In fr, this message translates to:
  /// **'Mes bons'**
  String get loyaltyVouchers;

  /// No description provided for @loyaltyDiscount.
  ///
  /// In fr, this message translates to:
  /// **'Bon de −{nPercent} %'**
  String loyaltyDiscount(int nPercent);

  /// No description provided for @loyaltyClaim.
  ///
  /// In fr, this message translates to:
  /// **'Obtenir'**
  String get loyaltyClaim;

  /// No description provided for @loyaltyClaimed.
  ///
  /// In fr, this message translates to:
  /// **'Bon ajouté à « Mes bons ».'**
  String get loyaltyClaimed;

  /// No description provided for @voucherAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get voucherAvailable;

  /// No description provided for @voucherUsed.
  ///
  /// In fr, this message translates to:
  /// **'Utilisé'**
  String get voucherUsed;

  /// No description provided for @voucherExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expiré'**
  String get voucherExpired;

  /// No description provided for @voucherUntil.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu\'au {date}'**
  String voucherUntil(String date);

  /// No description provided for @codeCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié.'**
  String get codeCopied;

  /// No description provided for @copyLink.
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié.'**
  String get linkCopied;

  /// No description provided for @referralTitle.
  ///
  /// In fr, this message translates to:
  /// **'Parrainez vos proches'**
  String get referralTitle;

  /// No description provided for @referralText.
  ///
  /// In fr, this message translates to:
  /// **'Vous gagnez {nSponsor} points et votre filleul {nGodchild} points.'**
  String referralText(int nSponsor, int nGodchild);

  /// No description provided for @referralQr.
  ///
  /// In fr, this message translates to:
  /// **'QR code d\'invitation'**
  String get referralQr;

  /// No description provided for @referralShare.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez boséjour avec mon code {code} :'**
  String referralShare(String code);

  /// No description provided for @ambassadorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace ambassadeur'**
  String get ambassadorTitle;

  /// No description provided for @ambassadorInvite.
  ///
  /// In fr, this message translates to:
  /// **'Invitation de {name}'**
  String ambassadorInvite(String name);

  /// No description provided for @ambassadorClicks.
  ///
  /// In fr, this message translates to:
  /// **'visiteurs'**
  String get ambassadorClicks;

  /// No description provided for @ambassadorSignups.
  ///
  /// In fr, this message translates to:
  /// **'inscrits'**
  String get ambassadorSignups;

  /// No description provided for @ambassadorBookings.
  ///
  /// In fr, this message translates to:
  /// **'réservations'**
  String get ambassadorBookings;

  /// No description provided for @ambassadorPoints.
  ///
  /// In fr, this message translates to:
  /// **'points'**
  String get ambassadorPoints;

  /// No description provided for @walletTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiements et avoirs'**
  String get walletTitle;

  /// No description provided for @walletCredit.
  ///
  /// In fr, this message translates to:
  /// **'Avoir disponible'**
  String get walletCredit;

  /// No description provided for @walletCreditHelp.
  ///
  /// In fr, this message translates to:
  /// **'Utilisable sur une prochaine réservation.'**
  String get walletCreditHelp;

  /// No description provided for @walletEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun paiement pour le moment.'**
  String get walletEmpty;

  /// No description provided for @walletPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get walletPayment;

  /// No description provided for @paymentDone.
  ///
  /// In fr, this message translates to:
  /// **'Payé'**
  String get paymentDone;

  /// No description provided for @paymentFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échoué'**
  String get paymentFailed;

  /// No description provided for @paymentRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé'**
  String get paymentRefunded;

  /// No description provided for @paymentPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get paymentPending;

  /// No description provided for @notificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsReadAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout lire'**
  String get notificationsReadAll;

  /// No description provided for @notificationsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification pour le moment.'**
  String get notificationsEmpty;

  /// No description provided for @favoritesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le cœur d\'un hébergement pour le retrouver ici.'**
  String get favoritesEmpty;

  /// No description provided for @favoritesExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer les hébergements'**
  String get favoritesExplore;

  /// No description provided for @favoriteAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get favoriteRemove;

  /// No description provided for @favoriteLogin.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour enregistrer des favoris.'**
  String get favoriteLogin;

  /// No description provided for @messagesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vos échanges avec les établissements apparaîtront ici.'**
  String get messagesEmpty;

  /// No description provided for @messagesBooking.
  ///
  /// In fr, this message translates to:
  /// **'Réservation n° {nBooking}'**
  String messagesBooking(int nBooking);

  /// No description provided for @messagesStart.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez votre premier message.'**
  String get messagesStart;

  /// No description provided for @messagesHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre message'**
  String get messagesHint;

  /// No description provided for @messagesSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get messagesSend;

  /// No description provided for @bookingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Messages de la réservation'**
  String get bookingMessage;

  /// No description provided for @reviewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes avis'**
  String get reviewsTitle;

  /// No description provided for @reviewsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez donner votre avis après un séjour.'**
  String get reviewsEmpty;

  /// No description provided for @reviewsPending.
  ///
  /// In fr, this message translates to:
  /// **'Séjours à noter'**
  String get reviewsPending;

  /// No description provided for @reviewsMine.
  ///
  /// In fr, this message translates to:
  /// **'Avis publiés'**
  String get reviewsMine;

  /// No description provided for @reviewsWrite.
  ///
  /// In fr, this message translates to:
  /// **'Noter'**
  String get reviewsWrite;

  /// No description provided for @reviewsHostReply.
  ///
  /// In fr, this message translates to:
  /// **'Réponse de l\'établissement :'**
  String get reviewsHostReply;

  /// No description provided for @reviewsIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Donnez une note et écrivez un commentaire.'**
  String get reviewsIncomplete;

  /// No description provided for @reviewsHint.
  ///
  /// In fr, this message translates to:
  /// **'Racontez votre séjour'**
  String get reviewsHint;

  /// No description provided for @reviewsSend.
  ///
  /// In fr, this message translates to:
  /// **'Publier mon avis'**
  String get reviewsSend;

  /// No description provided for @reviewsThanks.
  ///
  /// In fr, this message translates to:
  /// **'Merci pour votre avis.'**
  String get reviewsThanks;

  /// No description provided for @navDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau'**
  String get navDashboard;

  /// No description provided for @navCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier'**
  String get navCalendar;

  /// No description provided for @partnerHello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {firstName}'**
  String partnerHello(String firstName);

  /// No description provided for @partnerRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes à traiter ({nCount})'**
  String partnerRequests(int nCount);

  /// No description provided for @partnerNoRequest.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande en attente.'**
  String get partnerNoRequest;

  /// No description provided for @partnerArrivals.
  ///
  /// In fr, this message translates to:
  /// **'Arrivées du jour'**
  String get partnerArrivals;

  /// No description provided for @partnerThisMonth.
  ///
  /// In fr, this message translates to:
  /// **'Ce mois-ci'**
  String get partnerThisMonth;

  /// No description provided for @partnerRevenue.
  ///
  /// In fr, this message translates to:
  /// **'Revenus'**
  String get partnerRevenue;

  /// No description provided for @partnerBookingsCount.
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get partnerBookingsCount;

  /// No description provided for @partnerOccupancy.
  ///
  /// In fr, this message translates to:
  /// **'Taux d\'occupation'**
  String get partnerOccupancy;

  /// No description provided for @partnerRating.
  ///
  /// In fr, this message translates to:
  /// **'Note moyenne'**
  String get partnerRating;

  /// No description provided for @partnerToAnswer.
  ///
  /// In fr, this message translates to:
  /// **'À confirmer'**
  String get partnerToAnswer;

  /// No description provided for @partnerAwaitingPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement attendu'**
  String get partnerAwaitingPayment;

  /// No description provided for @partnerConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get partnerConfirmed;

  /// No description provided for @partnerArrived.
  ///
  /// In fr, this message translates to:
  /// **'Arrivé'**
  String get partnerArrived;

  /// No description provided for @partnerCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get partnerCancelled;

  /// No description provided for @partnerDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get partnerDone;

  /// No description provided for @partnerGuest.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get partnerGuest;

  /// No description provided for @partnerNights.
  ///
  /// In fr, this message translates to:
  /// **'{nNights} nuit(s)'**
  String partnerNights(int nNights);

  /// No description provided for @partnerAnswerBefore.
  ///
  /// In fr, this message translates to:
  /// **'Répondez avant le {date}'**
  String partnerAnswerBefore(String date);

  /// No description provided for @partnerAccept.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get partnerAccept;

  /// No description provided for @partnerRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get partnerRefuse;

  /// No description provided for @partnerApproveTitle.
  ///
  /// In fr, this message translates to:
  /// **'La chambre est disponible ?'**
  String get partnerApproveTitle;

  /// No description provided for @partnerApproveText.
  ///
  /// In fr, this message translates to:
  /// **'Le client sera invité à payer pour confirmer sa réservation.'**
  String get partnerApproveText;

  /// No description provided for @partnerApproved.
  ///
  /// In fr, this message translates to:
  /// **'Demande acceptée : le client est invité à payer.'**
  String get partnerApproved;

  /// No description provided for @partnerRefuseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser cette demande'**
  String get partnerRefuseTitle;

  /// No description provided for @partnerRefuseHint.
  ///
  /// In fr, this message translates to:
  /// **'Motif (facultatif), visible par le client'**
  String get partnerRefuseHint;

  /// No description provided for @partnerRefused.
  ///
  /// In fr, this message translates to:
  /// **'Demande refusée.'**
  String get partnerRefused;

  /// No description provided for @partnerTabRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get partnerTabRequests;

  /// No description provided for @partnerNoBooking.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation ici.'**
  String get partnerNoBooking;

  /// No description provided for @partnerBookingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réservation'**
  String get partnerBookingTitle;

  /// No description provided for @partnerNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro'**
  String get partnerNumber;

  /// No description provided for @partnerPlace.
  ///
  /// In fr, this message translates to:
  /// **'Hébergement'**
  String get partnerPlace;

  /// No description provided for @partnerGuests.
  ///
  /// In fr, this message translates to:
  /// **'Voyageurs'**
  String get partnerGuests;

  /// No description provided for @partnerPeopleRooms.
  ///
  /// In fr, this message translates to:
  /// **'{nGuests} personne(s), {nRooms} chambre(s)'**
  String partnerPeopleRooms(int nGuests, int nRooms);

  /// No description provided for @partnerPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get partnerPayment;

  /// No description provided for @partnerPaidPartly.
  ///
  /// In fr, this message translates to:
  /// **'Garantie payée'**
  String get partnerPaidPartly;

  /// No description provided for @partnerCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler le client'**
  String get partnerCall;

  /// No description provided for @checkInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer une arrivée'**
  String get checkInTitle;

  /// No description provided for @checkInHelp.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le code de réservation à 8 caractères que le client vous présente.'**
  String get checkInHelp;

  /// No description provided for @checkInLength.
  ///
  /// In fr, this message translates to:
  /// **'Le code compte 8 caractères.'**
  String get checkInLength;

  /// No description provided for @checkInSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Valider l\'arrivée'**
  String get checkInSubmit;

  /// No description provided for @checkInDone.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée enregistrée'**
  String get checkInDone;

  /// No description provided for @checkInFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get checkInFinish;

  /// No description provided for @partnerNoPlace.
  ///
  /// In fr, this message translates to:
  /// **'Aucun établissement pour le moment.'**
  String get partnerNoPlace;

  /// No description provided for @partnerNoRoom.
  ///
  /// In fr, this message translates to:
  /// **'Cet établissement n\'a pas encore de chambre.'**
  String get partnerNoRoom;

  /// No description provided for @calendarHelp.
  ///
  /// In fr, this message translates to:
  /// **'Touchez un jour, ou un premier puis un dernier jour, pour ouvrir, fermer ou changer le prix.'**
  String get calendarHelp;

  /// No description provided for @calendarPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix par nuit en FCFA (facultatif)'**
  String get calendarPrice;

  /// No description provided for @calendarClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get calendarClose;

  /// No description provided for @calendarOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir'**
  String get calendarOpen;

  /// No description provided for @calendarSaved.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier mis à jour.'**
  String get calendarSaved;

  /// No description provided for @calendarPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get calendarPrevious;

  /// No description provided for @calendarNext.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get calendarNext;

  /// No description provided for @partnerPlaces.
  ///
  /// In fr, this message translates to:
  /// **'Mes établissements'**
  String get partnerPlaces;

  /// No description provided for @placePublished.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get placePublished;

  /// No description provided for @placeReview.
  ///
  /// In fr, this message translates to:
  /// **'En vérification'**
  String get placeReview;

  /// No description provided for @placeRejected.
  ///
  /// In fr, this message translates to:
  /// **'À corriger'**
  String get placeRejected;

  /// No description provided for @placeDraft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get placeDraft;

  /// No description provided for @placeRooms.
  ///
  /// In fr, this message translates to:
  /// **'{nActive} chambre(s) active(s) sur {nTotal}'**
  String placeRooms(int nActive, int nTotal);

  /// No description provided for @placeEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier sur le site'**
  String get placeEdit;

  /// No description provided for @placeAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un établissement'**
  String get placeAdd;

  /// No description provided for @placeSiteHint.
  ///
  /// In fr, this message translates to:
  /// **'La création et la modification détaillée (photos, chambres) se font sur le site.'**
  String get placeSiteHint;

  /// No description provided for @partnerReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis reçus'**
  String get partnerReviews;

  /// No description provided for @partnerNoReview.
  ///
  /// In fr, this message translates to:
  /// **'Aucun avis pour le moment.'**
  String get partnerNoReview;

  /// No description provided for @partnerReply.
  ///
  /// In fr, this message translates to:
  /// **'Répondre'**
  String get partnerReply;

  /// No description provided for @partnerReplyHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre réponse, visible par tous'**
  String get partnerReplyHint;

  /// No description provided for @earningsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Revenus et reversements'**
  String get earningsTitle;

  /// No description provided for @earningsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible pour reversement'**
  String get earningsAvailable;

  /// No description provided for @earningsAmount.
  ///
  /// In fr, this message translates to:
  /// **'Montant à recevoir en FCFA'**
  String get earningsAmount;

  /// No description provided for @earningsAmountError.
  ///
  /// In fr, this message translates to:
  /// **'Montant à saisir : au moins 1 000 FCFA, sans dépasser le disponible.'**
  String get earningsAmountError;

  /// No description provided for @earningsRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demander le reversement'**
  String get earningsRequest;

  /// No description provided for @earningsConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Demander {amount} ?'**
  String earningsConfirm(String amount);

  /// No description provided for @earningsConfirmText.
  ///
  /// In fr, this message translates to:
  /// **'La demande est transmise à boséjour, qui effectue le virement sur le compte enregistré dans votre profil.'**
  String get earningsConfirmText;

  /// No description provided for @earningsRequested.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée.'**
  String get earningsRequested;

  /// No description provided for @earningsNothing.
  ///
  /// In fr, this message translates to:
  /// **'Le reversement est possible à partir de 1 000 FCFA disponibles. Les montants le deviennent à l\'arrivée des clients.'**
  String get earningsNothing;

  /// No description provided for @withdrawalPaid.
  ///
  /// In fr, this message translates to:
  /// **'Validé'**
  String get withdrawalPaid;

  /// No description provided for @withdrawalRejected.
  ///
  /// In fr, this message translates to:
  /// **'Refusé'**
  String get withdrawalRejected;

  /// No description provided for @withdrawalPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get withdrawalPending;

  /// No description provided for @exploreAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get exploreAll;

  /// No description provided for @exploreSort.
  ///
  /// In fr, this message translates to:
  /// **'Trier'**
  String get exploreSort;

  /// No description provided for @sortRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandés'**
  String get sortRecommended;

  /// No description provided for @sortPriceUp.
  ///
  /// In fr, this message translates to:
  /// **'Prix croissant'**
  String get sortPriceUp;

  /// No description provided for @sortPriceDown.
  ///
  /// In fr, this message translates to:
  /// **'Prix décroissant'**
  String get sortPriceDown;

  /// No description provided for @sortRating.
  ///
  /// In fr, this message translates to:
  /// **'Mieux notés'**
  String get sortRating;

  /// No description provided for @helpCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler l\'assistance'**
  String get helpCall;

  /// No description provided for @helpFaq.
  ///
  /// In fr, this message translates to:
  /// **'Questions fréquentes'**
  String get helpFaq;

  /// No description provided for @helpWrite.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez-nous'**
  String get helpWrite;

  /// No description provided for @helpName.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get helpName;

  /// No description provided for @helpIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre nom, un e-mail valide et un message d\'au moins 10 caractères.'**
  String get helpIncomplete;

  /// No description provided for @helpSent.
  ///
  /// In fr, this message translates to:
  /// **'Message envoyé. Nous vous répondrons rapidement.'**
  String get helpSent;

  /// No description provided for @findTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retrouver ma réservation'**
  String get findTitle;

  /// No description provided for @findHelp.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le numéro de réservation et l\'adresse e-mail utilisée pour réserver.'**
  String get findHelp;

  /// No description provided for @findReference.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de réservation'**
  String get findReference;

  /// No description provided for @findIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez le numéro et un e-mail valide.'**
  String get findIncomplete;

  /// No description provided for @findSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Voir ma réservation'**
  String get findSubmit;

  /// No description provided for @updateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mise à jour nécessaire'**
  String get updateTitle;

  /// No description provided for @updateText.
  ///
  /// In fr, this message translates to:
  /// **'Cette version n\'est plus prise en charge. Mettez l\'application à jour pour continuer.'**
  String get updateText;

  /// No description provided for @updateButton.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get updateButton;

  /// No description provided for @bookGuestAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous réservez sans compte. Si vous en avez déjà un, connectez-vous.'**
  String get bookGuestAccount;

  /// No description provided for @bookGuestName.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom et prénom'**
  String get bookGuestName;

  /// No description provided for @bookGuestEmail.
  ///
  /// In fr, this message translates to:
  /// **'Votre e-mail'**
  String get bookGuestEmail;

  /// No description provided for @bookGuestNameError.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre nom (lettres uniquement).'**
  String get bookGuestNameError;

  /// No description provided for @bookGuestEmailError.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez une adresse e-mail valide.'**
  String get bookGuestEmailError;

  /// No description provided for @bookSentTextGuest.
  ///
  /// In fr, this message translates to:
  /// **'{host} a 24 h pour répondre. Vous recevrez la réponse par e-mail et WhatsApp, avec votre lien de paiement.'**
  String bookSentTextGuest(String host);

  /// No description provided for @bookSentStep3SubGuest.
  ///
  /// In fr, this message translates to:
  /// **'Après confirmation, depuis l\'appli ou le lien reçu'**
  String get bookSentStep3SubGuest;

  /// No description provided for @bookingsGuestNote.
  ///
  /// In fr, this message translates to:
  /// **'Ces réservations sont enregistrées sur ce téléphone.'**
  String get bookingsGuestNote;

  /// No description provided for @bookingsGuestSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get bookingsGuestSignIn;

  /// No description provided for @bookingGuestCancelNote.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation est déjà réglée : pour l\'annuler, contactez l\'assistance.'**
  String get bookingGuestCancelNote;

  /// No description provided for @boConsentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Avant de discuter avec Bo'**
  String get boConsentTitle;

  /// No description provided for @boConsentText.
  ///
  /// In fr, this message translates to:
  /// **'Bo répond grâce à l\'intelligence artificielle d\'un prestataire extérieur, Anthropic (États-Unis).'**
  String get boConsentText;

  /// No description provided for @boConsentShared.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous répondre, boséjour lui transmet vos messages et la conversation en cours. Si vous êtes connecté, il peut aussi recevoir vos réservations (références, établissements, dates, montants), votre programme Membre et vos préférences de séjour.'**
  String get boConsentShared;

  /// No description provided for @boConsentAdvice.
  ///
  /// In fr, this message translates to:
  /// **'N\'écrivez ni mot de passe, ni numéro de carte, ni numéro de pièce d\'identité. Bo peut se tromper : vérifiez les informations importantes.'**
  String get boConsentAdvice;

  /// No description provided for @boConsentPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Lire la politique de confidentialité'**
  String get boConsentPrivacy;

  /// No description provided for @boConsentAccept.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte et je discute avec Bo'**
  String get boConsentAccept;

  /// No description provided for @boConsentDecline.
  ///
  /// In fr, this message translates to:
  /// **'Non merci'**
  String get boConsentDecline;

  /// No description provided for @boPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Bo et vos données'**
  String get boPrivacy;

  /// No description provided for @boConsentRevoke.
  ///
  /// In fr, this message translates to:
  /// **'Retirer mon accord'**
  String get boConsentRevoke;

  /// No description provided for @msgOptions.
  ///
  /// In fr, this message translates to:
  /// **'Signaler ou bloquer'**
  String get msgOptions;

  /// No description provided for @msgReportLast.
  ///
  /// In fr, this message translates to:
  /// **'Signaler le dernier message reçu'**
  String get msgReportLast;

  /// No description provided for @msgBlock.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer cette personne'**
  String get msgBlock;

  /// No description provided for @msgBlockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer {name} ?'**
  String msgBlockTitle(String name);

  /// No description provided for @msgBlockText.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pourrez plus échanger de messages et ses messages seront masqués. Vos réservations ne changent pas.'**
  String get msgBlockText;

  /// No description provided for @msgBlockConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer'**
  String get msgBlockConfirm;

  /// No description provided for @msgBlocked.
  ///
  /// In fr, this message translates to:
  /// **'Personne bloquée.'**
  String get msgBlocked;

  /// No description provided for @msgReportTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi signalez-vous ce message ?'**
  String get msgReportTitle;

  /// No description provided for @msgReasonHarassment.
  ///
  /// In fr, this message translates to:
  /// **'Harcèlement ou insultes'**
  String get msgReasonHarassment;

  /// No description provided for @msgReasonScam.
  ///
  /// In fr, this message translates to:
  /// **'Tentative d\'arnaque'**
  String get msgReasonScam;

  /// No description provided for @msgReasonSpam.
  ///
  /// In fr, this message translates to:
  /// **'Publicité ou spam'**
  String get msgReasonSpam;

  /// No description provided for @msgReasonInappropriate.
  ///
  /// In fr, this message translates to:
  /// **'Contenu inapproprié'**
  String get msgReasonInappropriate;

  /// No description provided for @msgReasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get msgReasonOther;

  /// No description provided for @msgReportAlsoBlock.
  ///
  /// In fr, this message translates to:
  /// **'Bloquer aussi cette personne'**
  String get msgReportAlsoBlock;

  /// No description provided for @msgReportSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le signalement'**
  String get msgReportSend;

  /// No description provided for @msgReported.
  ///
  /// In fr, this message translates to:
  /// **'Signalement envoyé. L\'équipe boséjour l\'examine.'**
  String get msgReported;

  /// No description provided for @msgDialogCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get msgDialogCancel;

  /// No description provided for @blockedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Personnes bloquées'**
  String get blockedTitle;

  /// No description provided for @blockedEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez bloqué personne.'**
  String get blockedEmpty;

  /// No description provided for @blockedUnblock.
  ///
  /// In fr, this message translates to:
  /// **'Débloquer'**
  String get blockedUnblock;

  /// No description provided for @reviewReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler cet avis'**
  String get reviewReport;

  /// No description provided for @reviewReportConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Signaler cet avis à l\'équipe boséjour ?'**
  String get reviewReportConfirm;

  /// No description provided for @reviewReportSend.
  ///
  /// In fr, this message translates to:
  /// **'Signaler'**
  String get reviewReportSend;

  /// No description provided for @reviewReported.
  ///
  /// In fr, this message translates to:
  /// **'Avis signalé. L\'équipe boséjour l\'examine.'**
  String get reviewReported;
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
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
