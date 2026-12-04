// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'boséjour';

  @override
  String get slogan => 'Votre séjour commence ici…';

  @override
  String get navHome => 'Accueil';

  @override
  String get navExplore => 'Explorer';

  @override
  String get navBookings => 'Réservations';

  @override
  String get navAccount => 'Compte';

  @override
  String get homeGreeting => 'Où allez-vous ?';

  @override
  String get homeSearchHint => 'Rechercher un hébergement, une ville…';

  @override
  String get homeDestinations => 'Destinations populaires';

  @override
  String get homeDiscover => 'Hébergements à découvrir';

  @override
  String homeFromPrice(String price) {
    return 'dès $price FCFA';
  }

  @override
  String homeAccommodationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hébergements',
      one: '1 hébergement',
      zero: 'Aucun hébergement',
    );
    return '$_temp0';
  }

  @override
  String get exploreTitle => 'Explorer';

  @override
  String get exploreEmpty =>
      'Aucun hébergement ne correspond à votre recherche.';

  @override
  String explorePerNight(String price) {
    return '$price FCFA / nuit';
  }

  @override
  String exploreReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avis',
      one: '1 avis',
    );
    return '$_temp0';
  }

  @override
  String get bookingsTitle => 'Mes réservations';

  @override
  String get bookingsLoginPrompt =>
      'Connectez-vous pour retrouver vos réservations.';

  @override
  String get bookingsComingSoon =>
      'Le suivi de vos réservations arrive bientôt dans l\'application. En attendant, retrouvez-les sur le site.';

  @override
  String get bookingsOpenSite => 'Ouvrir sur le site';

  @override
  String get accountTitle => 'Mon compte';

  @override
  String get accountLogout => 'Se déconnecter';

  @override
  String get accountHelp => 'Centre d\'aide';

  @override
  String get accountTerms => 'Conditions générales';

  @override
  String get accountPrivacy => 'Politique de confidentialité';

  @override
  String accountVersion(String version) {
    return 'Version $version';
  }

  @override
  String get roleTraveler => 'Voyageur';

  @override
  String get roleHost => 'Partenaire';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get loginTitle => 'Accéder à mon espace';

  @override
  String get loginSubtitle =>
      'Connectez-vous pour réserver et suivre vos séjours.';

  @override
  String get loginEmail => 'E-mail';

  @override
  String get loginEmailHint => 'votre@email.com';

  @override
  String get loginPassword => 'Mot de passe';

  @override
  String get loginShowPassword => 'Afficher le mot de passe';

  @override
  String get loginHidePassword => 'Masquer le mot de passe';

  @override
  String get loginSubmit => 'Accéder à mon espace';

  @override
  String get loginForgot => 'Mot de passe oublié ?';

  @override
  String get loginNoAccount => 'Pas encore de compte ?';

  @override
  String get loginCreate => 'Créer mon espace';

  @override
  String get loginEmailRequired => 'Saisissez votre e-mail.';

  @override
  String get loginEmailInvalid => 'Cette adresse e-mail n\'est pas valide.';

  @override
  String get loginPasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String get retry => 'Réessayer';

  @override
  String get errorGeneric =>
      'Un problème est survenu. Réessayez dans un instant.';

  @override
  String get errorNetwork =>
      'Impossible de joindre boséjour. Vérifiez votre connexion internet.';

  @override
  String get errorSession => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorServer =>
      'Un problème est survenu de notre côté. Ce n\'est pas de votre faute : réessayez dans un instant.';

  @override
  String get errorTooMany =>
      'Trop de tentatives. Patientez un instant avant de réessayer.';

  @override
  String get typeHotel => 'Hôtel';

  @override
  String get typeLodge => 'Écolodge';

  @override
  String get typeGuesthouse => 'Maison d\'hôtes';

  @override
  String get typeApartment => 'Résidence';

  @override
  String get typeOther => 'Hébergement';

  @override
  String get newBadge => 'Nouveau';

  @override
  String get detailBack => 'Retour';

  @override
  String detailPhotoCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String detailGuests(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voyageurs',
      one: '1 voyageur',
    );
    return '$_temp0';
  }

  @override
  String detailBedrooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chambres',
      one: '1 chambre',
    );
    return '$_temp0';
  }

  @override
  String detailBathrooms(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salles de bain',
      one: '1 salle de bain',
    );
    return '$_temp0';
  }

  @override
  String detailCheckIn(String time) {
    return 'Arrivée dès $time';
  }

  @override
  String detailCheckOut(String time) {
    return 'Départ avant $time';
  }

  @override
  String get detailAbout => 'À propos';

  @override
  String get detailReadMore => 'Lire la suite';

  @override
  String get detailReadLess => 'Réduire';

  @override
  String get detailAmenities => 'Équipements et services';

  @override
  String get detailRooms => 'Chambres';

  @override
  String detailFromPerNight(String price) {
    return 'dès $price FCFA / nuit';
  }

  @override
  String get detailPolicies => 'Réservation et paiement';

  @override
  String get detailCancelStrict =>
      'Annulation stricte : réservation non remboursable, aucune annulation gratuite.';

  @override
  String detailCancelModerate(int hours) {
    return 'Annulation modérée : gratuite jusqu\'à $hours h avant l\'arrivée. Passé ce délai, 50 % sont conservés et 50 % vous sont rendus en avoir.';
  }

  @override
  String detailCancelFlexible(int hours) {
    return 'Annulation flexible : gratuite jusqu\'à $hours h avant l\'arrivée. Ensuite, la garantie est transformée en avoir.';
  }

  @override
  String get detailSpecialConditions => 'Conditions particulières';

  @override
  String get detailReviews => 'Avis des voyageurs';

  @override
  String get detailNoReviews =>
      'Pas encore d\'avis : cet établissement vient d\'arriver sur boséjour.';

  @override
  String get detailHostReply => 'Réponse de l\'établissement';

  @override
  String get detailViewMap => 'Voir sur la carte';

  @override
  String get detailBook => 'Réserver';

  @override
  String get detailServiceReception24h => 'Réception 24 h/24';

  @override
  String get detailServiceShuttle => 'Navette';

  @override
  String get detailServiceLaundry => 'Blanchisserie';

  @override
  String get detailServicePets => 'Animaux acceptés';

  @override
  String get detailServiceSmoking => 'Espace fumeur';

  @override
  String get detailServiceBreakfast => 'Petit-déjeuner inclus';

  @override
  String get detailNotFound => 'Cet établissement n\'est plus disponible.';

  @override
  String detailStars(int count) {
    return '$count étoiles';
  }

  @override
  String get registerTitle => 'Créer mon espace';

  @override
  String get registerSubtitle =>
      'Réservez, suivez vos paiements et cumulez des points au même endroit.';

  @override
  String get registerTypeIndividual => 'Individuel';

  @override
  String get registerTypeIndividualSub => 'Pour mes voyages personnels';

  @override
  String get registerTypeCorporate => 'Entreprise';

  @override
  String get registerTypeCorporateSub =>
      'Déplacements professionnels, facture au nom de la société';

  @override
  String get registerCompany => 'Société';

  @override
  String get registerCompanyRequired => 'Saisissez le nom de la société.';

  @override
  String get registerFirstName => 'Prénom';

  @override
  String get registerLastName => 'Nom';

  @override
  String get registerNameRequired => 'Champ obligatoire.';

  @override
  String get registerPhone => 'Téléphone';

  @override
  String get registerPhoneHint => '07 07 00 00 00';

  @override
  String get registerPhoneInvalid => 'Ce numéro n\'est pas valide.';

  @override
  String get registerPasswordHint => '8 caractères minimum';

  @override
  String get registerPasswordTooShort => '8 caractères minimum.';

  @override
  String get registerReferral => 'Code d\'invitation (facultatif)';

  @override
  String registerReferralPartner(String name, String percent) {
    return 'Invitation de $name : −$percent % sur votre première réservation';
  }

  @override
  String get registerReferralKnown =>
      'Code reconnu : il sera appliqué à votre inscription.';

  @override
  String get registerReferralUnknown => 'Ce code n\'existe pas.';

  @override
  String get registerAcceptPrefix => 'J\'accepte les ';

  @override
  String get registerAcceptAnd => ' et la ';

  @override
  String get registerTermsLink => 'conditions générales';

  @override
  String get registerPrivacyLink => 'politique de confidentialité';

  @override
  String get registerTermsRequired => 'Acceptez les conditions pour continuer.';

  @override
  String get registerSubmit => 'Recevoir mon code';

  @override
  String get registerHaveAccount => 'Déjà un compte ?';

  @override
  String get registerLogin => 'Me connecter';

  @override
  String get otpTitle => 'Entrez le code reçu';

  @override
  String otpSubtitle(String email) {
    return 'Envoyé à $email, et par SMS si un numéro est enregistré. Il est valable 10 minutes.';
  }

  @override
  String get otpResend => 'Renvoyer le code';

  @override
  String otpResendIn(String seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get otpResent => 'Un nouveau code vient d\'être envoyé.';

  @override
  String get twoFaTitle => 'Double authentification';

  @override
  String get twoFaSubtitle =>
      'Saisissez le code à 6 chiffres de votre application d\'authentification.';

  @override
  String get twoFaUseRecovery => 'Utiliser un code de secours';

  @override
  String get twoFaUseCode => 'Utiliser le code de l\'application';

  @override
  String get twoFaRecoveryHint => 'Code de secours (8 caractères)';

  @override
  String get twoFaSubmit => 'Valider';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotSubtitle =>
      'Indiquez votre e-mail : nous vous envoyons un lien pour en choisir un nouveau.';

  @override
  String get forgotSubmit => 'Envoyer le lien';

  @override
  String get forgotSent =>
      'Lien envoyé. Vérifiez votre boîte de réception et vos courriers indésirables.';

  @override
  String get forgotBack => 'Retour à la connexion';

  @override
  String welcomeTitle(String name) {
    return 'Bienvenue, $name !';
  }

  @override
  String get welcomeSubtitle => 'Votre espace est prêt.';

  @override
  String welcomeDiscount(String percent) {
    return '−$percent % sur votre première réservation';
  }

  @override
  String get welcomeDiscountSub => 'Invitation appliquée automatiquement';

  @override
  String get welcomeCta => 'Découvrir les séjours';

  @override
  String get authBack => 'Retour';

  @override
  String get boLauncher => 'Demandez à Bo';

  @override
  String get boLauncherHint => 'Une question ?';

  @override
  String get boName => 'Bo';

  @override
  String get boSubtitle => 'Assistant boséjour';

  @override
  String get boHello => 'Bonjour !';

  @override
  String get boIntroTitle => 'Je suis Bo, votre assistant de séjour';

  @override
  String get boIntroText =>
      'Dites-moi où, quand et pour combien de personnes : je trouve, je compare et je prépare votre réservation, partout en Côte d\'Ivoire.';

  @override
  String get boTileHotel => 'Un hôtel à Abidjan';

  @override
  String get boTileHotelQuestion => 'Je cherche un hôtel à Abidjan';

  @override
  String get boTileWeekend => 'Un week-end à Assinie';

  @override
  String get boTileWeekendQuestion =>
      'Je cherche un hébergement pour un week-end à Assinie';

  @override
  String get boTileResidence => 'Une résidence meublée';

  @override
  String get boTileResidenceQuestion => 'Je cherche une résidence meublée';

  @override
  String get boTileBookings => 'Suivre ma réservation';

  @override
  String get boTileBookingsQuestion => 'Où en sont mes réservations ?';

  @override
  String get boInputHint => 'Demandez à Bo';

  @override
  String get boSend => 'Envoyer';

  @override
  String get boNewChat => 'Nouvelle conversation';

  @override
  String boToday(String time) {
    return 'Aujourd\'hui · $time';
  }

  @override
  String get boChoice => 'Choix de Bo';

  @override
  String get boPriceOnPage => 'Tarif sur la fiche';

  @override
  String get boView => 'Voir';

  @override
  String get boLoginRequired =>
      'Connectez-vous à votre espace voyageur pour discuter avec Bo.';

  @override
  String get boLogin => 'Me connecter';

  @override
  String get boErrorTooFast =>
      'Vous posez des questions un peu vite. Patientez une minute, puis réessayez.';

  @override
  String get boErrorGeneric =>
      'Bo n\'a pas pu répondre. Vérifiez votre connexion, puis réessayez.';

  @override
  String get boClose => 'Fermer la conversation avec Bo';

  @override
  String get bookTitle => 'Réserver';

  @override
  String bookStepOf(String step, String total) {
    return 'Étape $step sur $total';
  }

  @override
  String get bookStayTitle => 'Votre séjour';

  @override
  String get bookStaySubtitle =>
      'Vérifiez les dates et le nombre de voyageurs.';

  @override
  String get bookDates => 'Dates';

  @override
  String get bookDatesPick => 'Choisir les dates';

  @override
  String bookDatesValue(String from, String to, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights nuits',
      one: '1 nuit',
    );
    return '$from → $to · $_temp0';
  }

  @override
  String get bookGuests => 'Voyageurs';

  @override
  String get bookAdults => 'Adultes';

  @override
  String get bookChildren => 'Enfants';

  @override
  String get bookRoom => 'Chambre';

  @override
  String bookRoomCapacity(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personnes',
      one: '1 personne',
    );
    return '$_temp0';
  }

  @override
  String bookTooManyGuests(String max) {
    return 'Maximum pour cette chambre : $max personne(s).';
  }

  @override
  String get bookWhoTitle => 'Qui voyage ?';

  @override
  String get bookWhoSubtitle =>
      'Le nom doit correspondre à une pièce d\'identité présentée à l\'arrivée.';

  @override
  String get bookWhoMe => 'Moi-même';

  @override
  String get bookWhoOther => 'Une autre personne';

  @override
  String get bookWhoOtherSub => 'Je réserve pour quelqu\'un d\'autre';

  @override
  String get bookTravelerName => 'Nom du voyageur principal';

  @override
  String get bookTravelerPhone => 'Téléphone du voyageur';

  @override
  String get bookPhone => 'Votre téléphone (messages de la réservation)';

  @override
  String get bookCountry => 'Pays de résidence';

  @override
  String get bookCountryDefault => 'Côte d\'Ivoire';

  @override
  String get bookArrival => 'Heure d\'arrivée prévue (facultatif)';

  @override
  String get bookArrivalNone => 'Je ne sais pas encore';

  @override
  String get bookRequests => 'Demande particulière (facultatif)';

  @override
  String get bookFieldRequired => 'Champ obligatoire.';

  @override
  String get bookSummaryTitle => 'Récapitulatif';

  @override
  String get bookSummarySubtitle =>
      'Vous ne payez rien maintenant : l\'hôte confirme d\'abord.';

  @override
  String bookStayLine(String price, int nights) {
    String _temp0 = intl.Intl.pluralLogic(
      nights,
      locale: localeName,
      other: '$nights nuits',
      one: '1 nuit',
    );
    return '$price × $_temp0';
  }

  @override
  String get bookTotal => 'Total';

  @override
  String get bookReferralCode => 'Code d\'invitation';

  @override
  String get bookReferralApply => 'Appliquer';

  @override
  String bookReferralApplied(String name, String amount) {
    return 'Invitation de $name : −$amount FCFA';
  }

  @override
  String bookPayNowFull(String amount, String percent) {
    return 'Payer tout de suite : $amount FCFA (−$percent %)';
  }

  @override
  String bookPayGuarantee(String amount) {
    return 'Ou garantir la chambre : $amount FCFA, le solde à l\'arrivée';
  }

  @override
  String bookPayFullOnly(String amount) {
    return 'Paiement intégral : $amount FCFA';
  }

  @override
  String get bookPayLater =>
      'Après la confirmation de l\'hôte, vous choisissez comment payer :';

  @override
  String get bookSubmit => 'Envoyer ma demande';

  @override
  String get bookNext => 'Continuer';

  @override
  String get bookQuoteError => 'Impossible de calculer le prix pour ces dates.';

  @override
  String get bookSentTitle => 'Demande envoyée !';

  @override
  String bookSentText(String host) {
    return '$host a 24 h pour répondre. Vous êtes prévenu par notification et WhatsApp, avec votre lien de paiement.';
  }

  @override
  String get bookSentHostFallback => 'L\'hôte';

  @override
  String get bookSentStep1 => 'Demande envoyée';

  @override
  String get bookSentStep2 => 'Réponse de l\'hôte';

  @override
  String get bookSentStep2Sub => 'Jusqu\'à 24 h pour répondre';

  @override
  String get bookSentStep3 => 'Paiement';

  @override
  String get bookSentStep3Sub => 'Après confirmation, depuis l\'appli';

  @override
  String get bookSentStep4 => 'Code d\'arrivée';

  @override
  String get bookSentStep4Sub => 'Reçu dès le paiement confirmé';

  @override
  String get bookSentBookings => 'Mes réservations';

  @override
  String get bookSentHome => 'Retour à l\'accueil';

  @override
  String get welcomeContinue => 'Continuer ma réservation';

  @override
  String get authLoginTitle => 'Connexion';

  @override
  String get bookingsTabUpcoming => 'À venir';

  @override
  String get bookingsTabPast => 'Passées';

  @override
  String get bookingsTabCancelled => 'Annulées';

  @override
  String get statusAwaitingHost => 'À confirmer par l\'hôte';

  @override
  String get statusPending => 'À payer';

  @override
  String get statusConfirmed => 'Confirmée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get statusCompleted => 'Terminée';

  @override
  String get statusModified => 'Modifiée';

  @override
  String get bookingsEmptyUpcoming => 'Aucun séjour à venir';

  @override
  String get bookingsEmptyUpcomingSub =>
      'Vos prochaines réservations apparaîtront ici, avec leur statut.';

  @override
  String get bookingsEmptyPast => 'Aucun séjour passé';

  @override
  String get bookingsEmptyCancelled => 'Aucune réservation annulée';

  @override
  String get bookingsExplore => 'Explorer les séjours';

  @override
  String bookingGuestsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voyageurs',
      one: '1 voyageur',
    );
    return '$_temp0';
  }

  @override
  String bookingNumber(String number) {
    return 'N° $number';
  }

  @override
  String get bookingArrivalCode => 'Code d\'arrivée';

  @override
  String get bookingArrivalCodeHint => 'Présentez ce code à la réception.';

  @override
  String get bookingCheckIn => 'Arrivée';

  @override
  String get bookingCheckOut => 'Départ';

  @override
  String get bookingTotal => 'Total du séjour';

  @override
  String get bookingPaid => 'Déjà payé';

  @override
  String get bookingBalance => 'Solde à régler à l\'établissement';

  @override
  String get bookingPayGuarantee => 'Garantie de réservation';

  @override
  String get bookingPayFull => 'Paiement intégral';

  @override
  String get bookingAwaitingNote => 'L\'hôte doit confirmer votre demande.';

  @override
  String bookingAwaitingBefore(String date) {
    return 'Réponse attendue avant le $date.';
  }

  @override
  String get bookingPendingNote =>
      'L\'hôte a confirmé votre demande. Réglez pour valider votre séjour.';

  @override
  String get bookingPay => 'Payer';

  @override
  String get bookingCancelCta => 'Annuler la réservation';

  @override
  String get bookingModifiedNote => 'Les dates ont été modifiées.';

  @override
  String get bookingRequests => 'Votre demande particulière';

  @override
  String get cancelTitle => 'Annuler la réservation';

  @override
  String get cancelNonRefundable => 'Réservation non remboursable';

  @override
  String cancelNonRefundablePaid(String amount) {
    return 'Les $amount FCFA déjà payés ne seront pas remboursés.';
  }

  @override
  String get cancelFree => 'Annulation gratuite';

  @override
  String cancelCreditNote(String amount) {
    return 'Un avoir de $amount FCFA sera crédité sur votre compte pour une prochaine réservation.';
  }

  @override
  String get cancelLate => 'Délai d\'annulation dépassé';

  @override
  String get cancelLateText =>
      'L\'annulation gratuite n\'est plus possible dans ce délai.';

  @override
  String cancelLateCredit(String amount) {
    return 'Un avoir de $amount FCFA sera crédité si applicable.';
  }

  @override
  String get cancelReason => 'Motif d\'annulation';

  @override
  String get cancelReason1 => 'Changement de plans';

  @override
  String get cancelReason2 => 'Erreur de dates';

  @override
  String get cancelReason3 => 'Problème personnel';

  @override
  String get cancelReason4 => 'Trouvé une meilleure offre';

  @override
  String get cancelReason5 => 'Autre';

  @override
  String get cancelReasonOther => 'Décrivez votre motif…';

  @override
  String get cancelConfirmCheck =>
      'Je confirme vouloir annuler cette réservation et j\'ai compris la politique d\'annulation.';

  @override
  String get cancelSubmit => 'Annuler la réservation';

  @override
  String get cancelKeep => 'Garder ma réservation';

  @override
  String get cancelDoneTitle => 'Réservation annulée';

  @override
  String get cancelDoneText => 'Votre réservation est annulée.';

  @override
  String cancelDoneCredit(String amount) {
    return 'Un avoir de $amount FCFA a été crédité sur votre compte.';
  }

  @override
  String get cancelImpossible => 'Cette réservation ne peut plus être annulée.';

  @override
  String get payTitle => 'Paiement';

  @override
  String get payChoosePlan => 'Comment souhaitez-vous payer ?';

  @override
  String get payRecommended => 'Recommandé';

  @override
  String get payFullTitle => 'Payer tout de suite';

  @override
  String payFullDiscount(String percent) {
    return '−$percent %';
  }

  @override
  String get payFullSub =>
      'Séjour entièrement réglé, rien à payer à l\'arrivée.';

  @override
  String get payGuaranteeTitle => 'Garantir la chambre';

  @override
  String payGuaranteeSub(String balance) {
    return 'Le solde de $balance FCFA se règle à l\'établissement à votre arrivée.';
  }

  @override
  String get payMethod => 'Moyen de paiement';

  @override
  String get payNoMethods =>
      'Aucun moyen de paiement n\'est disponible pour le moment.';

  @override
  String paySubmit(String amount) {
    return 'Payer $amount FCFA';
  }

  @override
  String get payWaitingLinkTitle => 'Terminez le paiement';

  @override
  String payWaitingLinkText(String method) {
    return 'La page de paiement $method s\'est ouverte. Une fois le paiement effectué, revenez ici : cette page se met à jour toute seule.';
  }

  @override
  String get payWaitingPushTitle => 'Validez sur votre téléphone';

  @override
  String payWaitingPushText(String method, String amount) {
    return 'Ouvrez $method et confirmez le paiement de $amount FCFA. Cette page se met à jour toute seule.';
  }

  @override
  String get payWaitingStatus =>
      'En attente de la confirmation de l\'opérateur…';

  @override
  String get payReopen => 'Rouvrir la page de paiement';

  @override
  String get payCheck => 'J\'ai terminé le paiement';

  @override
  String get payTimeout =>
      'Le délai de validation est dépassé. Si vous avez bien validé le paiement, votre réservation sera confirmée automatiquement dans quelques minutes ; sinon, vous pouvez réessayer.';

  @override
  String get payFailedTitle => 'Paiement non abouti';

  @override
  String get payFailedText =>
      'Le paiement n\'a pas abouti : il a été refusé, annulé ou a expiré. Vous pouvez réessayer ou changer de moyen de paiement.';

  @override
  String get payRetry => 'Réessayer';

  @override
  String get payDoneTitle => 'Paiement reçu';

  @override
  String get payDoneText => 'Votre réservation est confirmée.';

  @override
  String get payDoneView => 'Voir ma réservation';

  @override
  String get payLinkMissing =>
      'Le lien de paiement est indisponible. Veuillez réessayer.';

  @override
  String get payUnsupported =>
      'Ce moyen de paiement n\'est pas encore disponible dans l\'appli. Choisissez-en un autre.';

  @override
  String get payAlreadyPaid => 'Cette réservation est déjà payée.';

  @override
  String get payNotYet =>
      'L\'hôte n\'a pas encore confirmé votre demande : vous pourrez payer dès qu\'il l\'aura acceptée.';

  @override
  String get boViewListing => 'voir la fiche';

  @override
  String get save => 'Enregistrer';

  @override
  String get saving => 'Envoi en cours…';

  @override
  String get profileTitle => 'Mes informations';

  @override
  String get profileSaved => 'Profil mis à jour.';

  @override
  String get profileChangePhoto => 'Changer la photo';

  @override
  String get profilePhotoSaved => 'Photo de profil mise à jour.';

  @override
  String get profileFirstName => 'Prénom';

  @override
  String get profileLastName => 'Nom';

  @override
  String get profilePhone => 'Téléphone';

  @override
  String get profileCity => 'Ville de résidence';

  @override
  String get profileCountry => 'Pays de résidence';

  @override
  String get profileContactBy => 'Me contacter par';

  @override
  String get photoCamera => 'Prendre une photo';

  @override
  String get photoGallery => 'Choisir dans mes photos';

  @override
  String get photoDenied =>
      'Impossible d\'accéder à la photo. Autorisez l\'accès dans les réglages du téléphone.';

  @override
  String get passwordTitle => 'Mot de passe';

  @override
  String get passwordCurrent => 'Mot de passe actuel';

  @override
  String get passwordNew => 'Nouveau mot de passe (8 caractères minimum)';

  @override
  String get passwordTooShort =>
      'Le nouveau mot de passe doit faire au moins 8 caractères.';

  @override
  String get passwordChanged => 'Mot de passe modifié.';

  @override
  String get deleteTitle => 'Supprimer mon compte';

  @override
  String get deleteExplain =>
      'La suppression est définitive : votre profil, vos favoris, vos pièces d\'identité et vos accès sont effacés. Elle est impossible tant qu\'un séjour est en cours ou à venir.';

  @override
  String get deleteKept =>
      'Les factures et paiements passés sont conservés sans vos informations personnelles de compte, comme la loi l\'exige.';

  @override
  String get deleteTypeWord => 'Tapez SUPPRIMER pour confirmer';

  @override
  String get deleteNeedPassword =>
      'Saisissez votre mot de passe pour confirmer.';

  @override
  String get deleteConfirmTitle => 'Supprimer définitivement ?';

  @override
  String get deleteConfirmText => 'Cette action ne peut pas être annulée.';

  @override
  String get deleteAction => 'Supprimer mon compte';

  @override
  String get deleteDone => 'Votre compte a été supprimé.';

  @override
  String get keepAccount => 'Garder mon compte';

  @override
  String get identityTitle => 'Pièce d\'identité';

  @override
  String get identityIntro =>
      'Votre pièce est conservée dans un espace privé et vérifiée par notre équipe.';

  @override
  String get identityPassport => 'Passeport';

  @override
  String get identityLicence => 'Permis';

  @override
  String get identityNumber => 'Numéro de la pièce';

  @override
  String get identityFront => 'Recto';

  @override
  String get identityBack => 'Verso';

  @override
  String get identityPage => 'Page avec la photo';

  @override
  String get identityAddPhoto => 'Ajouter la photo';

  @override
  String get identityIncomplete =>
      'Indiquez le numéro et ajoutez les photos demandées.';

  @override
  String get identitySend => 'Envoyer pour vérification';

  @override
  String get identitySent =>
      'Pièce envoyée. Elle sera vérifiée par notre équipe.';

  @override
  String get identityPending => 'Pièce reçue, en cours de vérification.';

  @override
  String get identityVerified => 'Pièce vérifiée.';

  @override
  String get identityReplace => 'Remplacer la pièce';

  @override
  String get loyaltyTitle => 'Programme Membre';

  @override
  String get loyaltyMember => 'Membre boséjour';

  @override
  String loyaltyPoints(int nPoints) {
    return '$nPoints points';
  }

  @override
  String get loyaltyTopTier => 'Vous avez atteint le niveau le plus élevé.';

  @override
  String loyaltyNext(int nPoints, String level) {
    return 'Encore $nPoints points pour le niveau $level';
  }

  @override
  String loyaltyWelcome(int nPercent, String name) {
    return 'Remise de $nPercent % sur votre première réservation, offerte par $name';
  }

  @override
  String get loyaltyRewards => 'Échanger mes points';

  @override
  String get loyaltyVouchers => 'Mes bons';

  @override
  String loyaltyDiscount(int nPercent) {
    return 'Bon de −$nPercent %';
  }

  @override
  String get loyaltyClaim => 'Obtenir';

  @override
  String get loyaltyClaimed => 'Bon ajouté à « Mes bons ».';

  @override
  String get voucherAvailable => 'Disponible';

  @override
  String get voucherUsed => 'Utilisé';

  @override
  String get voucherExpired => 'Expiré';

  @override
  String voucherUntil(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String get codeCopied => 'Code copié.';

  @override
  String get copyLink => 'Copier';

  @override
  String get linkCopied => 'Lien copié.';

  @override
  String get referralTitle => 'Parrainez vos proches';

  @override
  String referralText(int nSponsor, int nGodchild) {
    return 'Vous gagnez $nSponsor points et votre filleul $nGodchild points.';
  }

  @override
  String get referralQr => 'QR code d\'invitation';

  @override
  String referralShare(String code) {
    return 'Rejoignez boséjour avec mon code $code :';
  }

  @override
  String get ambassadorTitle => 'Espace ambassadeur';

  @override
  String ambassadorInvite(String name) {
    return 'Invitation de $name';
  }

  @override
  String get ambassadorClicks => 'visiteurs';

  @override
  String get ambassadorSignups => 'inscrits';

  @override
  String get ambassadorBookings => 'réservations';

  @override
  String get ambassadorPoints => 'points';

  @override
  String get walletTitle => 'Paiements et avoirs';

  @override
  String get walletCredit => 'Avoir disponible';

  @override
  String get walletCreditHelp => 'Utilisable sur une prochaine réservation.';

  @override
  String get walletEmpty => 'Aucun paiement pour le moment.';

  @override
  String get walletPayment => 'Paiement';

  @override
  String get paymentDone => 'Payé';

  @override
  String get paymentFailed => 'Échoué';

  @override
  String get paymentRefunded => 'Remboursé';

  @override
  String get paymentPending => 'En attente';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsReadAll => 'Tout lire';

  @override
  String get notificationsEmpty => 'Aucune notification pour le moment.';

  @override
  String get favoritesTitle => 'Mes favoris';

  @override
  String get favoritesEmpty =>
      'Touchez le cœur d\'un hébergement pour le retrouver ici.';

  @override
  String get favoritesExplore => 'Explorer les hébergements';

  @override
  String get favoriteAdd => 'Ajouter aux favoris';

  @override
  String get favoriteRemove => 'Retirer des favoris';

  @override
  String get favoriteLogin => 'Connectez-vous pour enregistrer des favoris.';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty =>
      'Vos échanges avec les établissements apparaîtront ici.';

  @override
  String messagesBooking(int nBooking) {
    return 'Réservation n° $nBooking';
  }

  @override
  String get messagesStart => 'Écrivez votre premier message.';

  @override
  String get messagesHint => 'Votre message';

  @override
  String get messagesSend => 'Envoyer';

  @override
  String get bookingMessage => 'Messages de la réservation';

  @override
  String get reviewsTitle => 'Mes avis';

  @override
  String get reviewsEmpty => 'Vous pourrez donner votre avis après un séjour.';

  @override
  String get reviewsPending => 'Séjours à noter';

  @override
  String get reviewsMine => 'Avis publiés';

  @override
  String get reviewsWrite => 'Noter';

  @override
  String get reviewsHostReply => 'Réponse de l\'établissement :';

  @override
  String get reviewsIncomplete => 'Donnez une note et écrivez un commentaire.';

  @override
  String get reviewsHint => 'Racontez votre séjour';

  @override
  String get reviewsSend => 'Publier mon avis';

  @override
  String get reviewsThanks => 'Merci pour votre avis.';

  @override
  String get navDashboard => 'Tableau';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String partnerHello(String firstName) {
    return 'Bonjour $firstName';
  }

  @override
  String partnerRequests(int nCount) {
    return 'Demandes à traiter ($nCount)';
  }

  @override
  String get partnerNoRequest => 'Aucune demande en attente.';

  @override
  String get partnerArrivals => 'Arrivées du jour';

  @override
  String get partnerThisMonth => 'Ce mois-ci';

  @override
  String get partnerRevenue => 'Revenus';

  @override
  String get partnerBookingsCount => 'Réservations';

  @override
  String get partnerOccupancy => 'Taux d\'occupation';

  @override
  String get partnerRating => 'Note moyenne';

  @override
  String get partnerToAnswer => 'À confirmer';

  @override
  String get partnerAwaitingPayment => 'Paiement attendu';

  @override
  String get partnerConfirmed => 'Confirmée';

  @override
  String get partnerArrived => 'Arrivé';

  @override
  String get partnerCancelled => 'Annulée';

  @override
  String get partnerDone => 'Terminée';

  @override
  String get partnerGuest => 'Client';

  @override
  String partnerNights(int nNights) {
    return '$nNights nuit(s)';
  }

  @override
  String partnerAnswerBefore(String date) {
    return 'Répondez avant le $date';
  }

  @override
  String get partnerAccept => 'Accepter';

  @override
  String get partnerRefuse => 'Refuser';

  @override
  String get partnerApproveTitle => 'La chambre est disponible ?';

  @override
  String get partnerApproveText =>
      'Le client sera invité à payer pour confirmer sa réservation.';

  @override
  String get partnerApproved =>
      'Demande acceptée : le client est invité à payer.';

  @override
  String get partnerRefuseTitle => 'Refuser cette demande';

  @override
  String get partnerRefuseHint => 'Motif (facultatif), visible par le client';

  @override
  String get partnerRefused => 'Demande refusée.';

  @override
  String get partnerTabRequests => 'Demandes';

  @override
  String get partnerNoBooking => 'Aucune réservation ici.';

  @override
  String get partnerBookingTitle => 'Réservation';

  @override
  String get partnerNumber => 'Numéro';

  @override
  String get partnerPlace => 'Hébergement';

  @override
  String get partnerGuests => 'Voyageurs';

  @override
  String partnerPeopleRooms(int nGuests, int nRooms) {
    return '$nGuests personne(s), $nRooms chambre(s)';
  }

  @override
  String get partnerPayment => 'Paiement';

  @override
  String get partnerPaidPartly => 'Garantie payée';

  @override
  String get partnerCall => 'Appeler le client';

  @override
  String get checkInTitle => 'Enregistrer une arrivée';

  @override
  String get checkInHelp =>
      'Saisissez le code de réservation à 8 caractères que le client vous présente.';

  @override
  String get checkInLength => 'Le code compte 8 caractères.';

  @override
  String get checkInSubmit => 'Valider l\'arrivée';

  @override
  String get checkInDone => 'Arrivée enregistrée';

  @override
  String get checkInFinish => 'Terminer';

  @override
  String get partnerNoPlace => 'Aucun établissement pour le moment.';

  @override
  String get partnerNoRoom => 'Cet établissement n\'a pas encore de chambre.';

  @override
  String get calendarHelp =>
      'Touchez un jour, ou un premier puis un dernier jour, pour ouvrir, fermer ou changer le prix.';

  @override
  String get calendarPrice => 'Prix par nuit en FCFA (facultatif)';

  @override
  String get calendarClose => 'Fermer';

  @override
  String get calendarOpen => 'Ouvrir';

  @override
  String get calendarSaved => 'Calendrier mis à jour.';

  @override
  String get calendarPrevious => 'Mois précédent';

  @override
  String get calendarNext => 'Mois suivant';

  @override
  String get partnerPlaces => 'Mes établissements';

  @override
  String get placePublished => 'En ligne';

  @override
  String get placeReview => 'En vérification';

  @override
  String get placeRejected => 'À corriger';

  @override
  String get placeDraft => 'Brouillon';

  @override
  String placeRooms(int nActive, int nTotal) {
    return '$nActive chambre(s) active(s) sur $nTotal';
  }

  @override
  String get placeEdit => 'Modifier sur le site';

  @override
  String get placeAdd => 'Ajouter un établissement';

  @override
  String get placeSiteHint =>
      'La création et la modification détaillée (photos, chambres) se font sur le site.';

  @override
  String get partnerReviews => 'Avis reçus';

  @override
  String get partnerNoReview => 'Aucun avis pour le moment.';

  @override
  String get partnerReply => 'Répondre';

  @override
  String get partnerReplyHint => 'Votre réponse, visible par tous';

  @override
  String get earningsTitle => 'Revenus et reversements';

  @override
  String get earningsAvailable => 'Disponible pour reversement';

  @override
  String get earningsAmount => 'Montant à recevoir en FCFA';

  @override
  String get earningsAmountError =>
      'Montant à saisir : au moins 1 000 FCFA, sans dépasser le disponible.';

  @override
  String get earningsRequest => 'Demander le reversement';

  @override
  String earningsConfirm(String amount) {
    return 'Demander $amount ?';
  }

  @override
  String get earningsConfirmText =>
      'La demande est transmise à boséjour, qui effectue le virement sur le compte enregistré dans votre profil.';

  @override
  String get earningsRequested => 'Demande envoyée.';

  @override
  String get earningsNothing =>
      'Le reversement est possible à partir de 1 000 FCFA disponibles. Les montants le deviennent à l\'arrivée des clients.';

  @override
  String get withdrawalPaid => 'Validé';

  @override
  String get withdrawalRejected => 'Refusé';

  @override
  String get withdrawalPending => 'En attente';

  @override
  String get exploreAll => 'Tout';

  @override
  String get exploreSort => 'Trier';

  @override
  String get sortRecommended => 'Recommandés';

  @override
  String get sortPriceUp => 'Prix croissant';

  @override
  String get sortPriceDown => 'Prix décroissant';

  @override
  String get sortRating => 'Mieux notés';

  @override
  String get helpCall => 'Appeler l\'assistance';

  @override
  String get helpFaq => 'Questions fréquentes';

  @override
  String get helpWrite => 'Écrivez-nous';

  @override
  String get helpName => 'Votre nom';

  @override
  String get helpIncomplete =>
      'Indiquez votre nom, un e-mail valide et un message d\'au moins 10 caractères.';

  @override
  String get helpSent => 'Message envoyé. Nous vous répondrons rapidement.';

  @override
  String get findTitle => 'Retrouver ma réservation';

  @override
  String get findHelp =>
      'Saisissez le numéro de réservation et l\'adresse e-mail utilisée pour réserver.';

  @override
  String get findReference => 'Numéro de réservation';

  @override
  String get findIncomplete => 'Indiquez le numéro et un e-mail valide.';

  @override
  String get findSubmit => 'Voir ma réservation';

  @override
  String get updateTitle => 'Mise à jour nécessaire';

  @override
  String get updateText =>
      'Cette version n\'est plus prise en charge. Mettez l\'application à jour pour continuer.';

  @override
  String get updateButton => 'Mettre à jour';

  @override
  String get bookGuestAccount =>
      'Vous réservez sans compte. Si vous en avez déjà un, connectez-vous.';

  @override
  String get bookGuestName => 'Votre nom et prénom';

  @override
  String get bookGuestEmail => 'Votre e-mail';

  @override
  String get bookGuestNameError => 'Indiquez votre nom (lettres uniquement).';

  @override
  String get bookGuestEmailError => 'Indiquez une adresse e-mail valide.';

  @override
  String bookSentTextGuest(String host) {
    return '$host a 24 h pour répondre. Vous recevrez la réponse par e-mail et WhatsApp, avec votre lien de paiement.';
  }

  @override
  String get bookSentStep3SubGuest =>
      'Après confirmation, depuis l\'appli ou le lien reçu';

  @override
  String get bookingsGuestNote =>
      'Ces réservations sont enregistrées sur ce téléphone.';

  @override
  String get bookingsGuestSignIn => 'Se connecter';

  @override
  String get bookingGuestCancelNote =>
      'Cette réservation est déjà réglée : pour l\'annuler, contactez l\'assistance.';

  @override
  String get boConsentTitle => 'Avant de discuter avec Bo';

  @override
  String get boConsentText =>
      'Bo répond grâce à l\'intelligence artificielle d\'un prestataire extérieur, Anthropic (États-Unis).';

  @override
  String get boConsentShared =>
      'Pour vous répondre, boséjour lui transmet vos messages et la conversation en cours. Si vous êtes connecté, il peut aussi recevoir vos réservations (références, établissements, dates, montants), votre programme Membre et vos préférences de séjour.';

  @override
  String get boConsentAdvice =>
      'N\'écrivez ni mot de passe, ni numéro de carte, ni numéro de pièce d\'identité. Bo peut se tromper : vérifiez les informations importantes.';

  @override
  String get boConsentPrivacy => 'Lire la politique de confidentialité';

  @override
  String get boConsentAccept => 'J\'accepte et je discute avec Bo';

  @override
  String get boConsentDecline => 'Non merci';

  @override
  String get boPrivacy => 'Bo et vos données';

  @override
  String get boConsentRevoke => 'Retirer mon accord';

  @override
  String get msgOptions => 'Signaler ou bloquer';

  @override
  String get msgReportLast => 'Signaler le dernier message reçu';

  @override
  String get msgBlock => 'Bloquer cette personne';

  @override
  String msgBlockTitle(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String get msgBlockText =>
      'Vous ne pourrez plus échanger de messages et ses messages seront masqués. Vos réservations ne changent pas.';

  @override
  String get msgBlockConfirm => 'Bloquer';

  @override
  String get msgBlocked => 'Personne bloquée.';

  @override
  String get msgReportTitle => 'Pourquoi signalez-vous ce message ?';

  @override
  String get msgReasonHarassment => 'Harcèlement ou insultes';

  @override
  String get msgReasonScam => 'Tentative d\'arnaque';

  @override
  String get msgReasonSpam => 'Publicité ou spam';

  @override
  String get msgReasonInappropriate => 'Contenu inapproprié';

  @override
  String get msgReasonOther => 'Autre';

  @override
  String get msgReportAlsoBlock => 'Bloquer aussi cette personne';

  @override
  String get msgReportSend => 'Envoyer le signalement';

  @override
  String get msgReported =>
      'Signalement envoyé. L\'équipe boséjour l\'examine.';

  @override
  String get msgDialogCancel => 'Annuler';

  @override
  String get blockedTitle => 'Personnes bloquées';

  @override
  String get blockedEmpty => 'Vous n\'avez bloqué personne.';

  @override
  String get blockedUnblock => 'Débloquer';

  @override
  String get reviewReport => 'Signaler cet avis';

  @override
  String get reviewReportConfirm => 'Signaler cet avis à l\'équipe boséjour ?';

  @override
  String get reviewReportSend => 'Signaler';

  @override
  String get reviewReported => 'Avis signalé. L\'équipe boséjour l\'examine.';
}
