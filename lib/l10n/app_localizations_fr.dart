// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Comme le système';

  @override
  String get seriesShelfNone => 'Aucun statut';

  @override
  String get seriesShelfPlanned => 'À lire';

  @override
  String get seriesShelfReading => 'En cours de lecture';

  @override
  String get seriesShelfPaused => 'En pause';

  @override
  String get seriesShelfCompleted => 'Terminée';

  @override
  String get seriesShelfDropped => 'Abandonnée';

  @override
  String get seriesReleaseOngoing => 'En cours';

  @override
  String get seriesReleaseCompleted => 'Terminée';

  @override
  String get seriesReleaseHiatus => 'En pause';

  @override
  String get seriesReleaseCancelled => 'Interrompue';

  @override
  String get seriesReleaseUnknown => 'Statut inconnu';

  @override
  String get seriesNotFound => 'Série introuvable.';

  @override
  String get seriesOfflineTitle => 'Chapitres sur Drive';

  @override
  String get seriesOfflineMessage =>
      'Sans connexion, la liste des chapitres de cette série est indisponible. Elle apparaîtra d\'elle-même dès que le réseau reviendra.';

  @override
  String get seriesNoIndexTitle => 'Aucun index';

  @override
  String get seriesNoIndexMessage =>
      'Cette série n\'a pas d\'index.json : il faut régénérer les index avec l\'archiveur qui l\'a écrite.';

  @override
  String get seriesNoChaptersTitle => 'Aucun chapitre';

  @override
  String get seriesNoChaptersMessage =>
      'Aucun chapitre ne correspond à la recherche et aux filtres choisis.';

  @override
  String seriesDownloadAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Télécharger $count chapitres ?',
      one: 'Télécharger un chapitre ?',
    );
    return '$_temp0';
  }

  @override
  String get seriesDownloadAllMessage =>
      'Tous les chapitres que tu lis actuellement depuis Drive seront copiés sur le téléphone, et tu pourras les lire aussi sans réseau.';

  @override
  String get seriesDownload => 'Télécharger';

  @override
  String seriesCleanupRemote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres lus sont encore sur Drive',
      one: 'Un chapitre lu est encore sur Drive',
    );
    return '$_temp0';
  }

  @override
  String seriesCleanupLocal(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres lus occupent $size',
      one: 'Un chapitre lu occupe $size',
    );
    return '$_temp0';
  }

  @override
  String seriesDownloadFailed(String error) {
    return 'Échec du téléchargement : $error. Réessaie';
  }

  @override
  String get seriesDownloadWaiting =>
      'En attente du réseau : reprise automatique. Annuler';

  @override
  String get seriesDownloadQueued => 'En file d\'attente. Annuler';

  @override
  String get seriesDownloadCancel => 'Annuler le téléchargement';

  @override
  String get seriesPlaceLocal => 'Sur le téléphone';

  @override
  String get seriesPlaceDrive => 'Sur Drive';

  @override
  String get seriesPlaceMixed => 'Téléphone et Drive';

  @override
  String get seriesMuteTooltipOn =>
      'Notifications des nouveaux chapitres désactivées';

  @override
  String get seriesMuteTooltipOff =>
      'Notifications des nouveaux chapitres activées';

  @override
  String get seriesMuteUnmuted =>
      'Notifications des nouveaux chapitres réactivées.';

  @override
  String get seriesMuteMuted =>
      'Notifications des nouveaux chapitres désactivées.';

  @override
  String seriesWaitingChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous avez lu tout ce qui est téléchargé : $count chapitres non lus ne sont pas encore arrivés.',
      one: 'Vous avez lu tout ce qui est téléchargé : un chapitre non lu n\'est pas encore arrivé.',
    );
    return '$_temp0';
  }

  @override
  String seriesWaitingQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vous avez lu tout ce qui est téléchargé : $count chapitres à lire, les prochains sont en file d\'attente.',
      one: 'Vous avez lu tout ce qui est téléchargé : le prochain chapitre est en file d\'attente.',
    );
    return '$_temp0';
  }

  @override
  String get seriesFetchNext => 'Télécharger les suivants';

  @override
  String get seriesCaughtUpAll => 'Tout est lu.';

  @override
  String get seriesResumeToContinue => 'À CONTINUER';

  @override
  String get seriesResumeToStart => 'À COMMENCER';

  @override
  String get seriesResumeHalfway => 'LAISSÉ EN ROUTE';

  @override
  String seriesResumePage(int page, int total) {
    return 'page $page sur $total';
  }

  @override
  String get seriesContinue => 'Continuer';

  @override
  String get seriesStart => 'Commencer';

  @override
  String get seriesResume => 'Reprendre';

  @override
  String get seriesNextChapter => 'Chapitre suivant';

  @override
  String get seriesFigureChapters => 'Chapitres';

  @override
  String get seriesFigureRead => 'Lus';

  @override
  String get seriesFigureProgress => 'Progression';

  @override
  String get seriesFigureRating => 'Note';

  @override
  String get seriesMyShelf => 'Mon étagère';

  @override
  String get seriesFavoriteOn => 'Favorite';

  @override
  String get seriesFavoriteOff => 'Favoris';

  @override
  String get seriesRatingButton => 'Note';

  @override
  String seriesRatingOutOfTen(int rating) {
    return '$rating/10';
  }

  @override
  String get seriesCollections => 'Collections';

  @override
  String get seriesNotes => 'Notes';

  @override
  String get seriesRatingSheetTitle => 'Quelle note lui donnes-tu ?';

  @override
  String get seriesNotesHint => 'Où tu en étais, ce que tu en penses…';

  @override
  String get seriesSave => 'Enregistrer';

  @override
  String get seriesRatingWord1 => 'Nul';

  @override
  String get seriesRatingWord2 => 'Mauvais';

  @override
  String get seriesRatingWord3 => 'Faible';

  @override
  String get seriesRatingWord4 => 'Médiocre';

  @override
  String get seriesRatingWord5 => 'Passable';

  @override
  String get seriesRatingWord6 => 'Correct';

  @override
  String get seriesRatingWord7 => 'Bien';

  @override
  String get seriesRatingWord8 => 'Très bien';

  @override
  String get seriesRatingWord9 => 'Excellent';

  @override
  String get seriesRatingWord10 => 'Chef-d\'œuvre';

  @override
  String get seriesRatingNone => 'Sans note';

  @override
  String get seriesRatingHint => 'Touche ou fais glisser';

  @override
  String seriesRatingBefore(int rating) {
    return 'Avant : $rating';
  }

  @override
  String get seriesRatingRemove => 'Retirer';

  @override
  String get seriesRatingSave => 'Enregistrer la note';

  @override
  String get seriesSynopsis => 'Synopsis';

  @override
  String get seriesGenres => 'Genres';

  @override
  String get seriesTags => 'Tags';

  @override
  String get seriesCreators => 'Qui l\'a faite';

  @override
  String seriesMoreTags(int count) {
    return '$count de plus';
  }

  @override
  String get seriesPaceToRead => 'À lire';

  @override
  String seriesPaceCaption(int chapters, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters chapitres',
      one: 'un chapitre',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages planches',
      one: 'une planche',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get seriesPaceNext => 'Prochain chapitre';

  @override
  String get seriesPaceNextCaption => 'd\'après le rythme des derniers';

  @override
  String seriesDurationMinutes(int count) {
    return '$count min';
  }

  @override
  String seriesDurationHours(int count) {
    return '$count h';
  }

  @override
  String seriesDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get seriesWhenLate => 'en retard';

  @override
  String get seriesWhenExpected => 'attendu';

  @override
  String get seriesWhenToday => 'aujourd\'hui';

  @override
  String get seriesWhenTomorrow => 'demain';

  @override
  String seriesWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String seriesWhenInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count semaines',
      one: 'dans 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String get seriesShowLess => 'Réduire';

  @override
  String get seriesShowMore => 'Tout lire';

  @override
  String get seriesChaptersTitle => 'Chapitres';

  @override
  String seriesChaptersOf(int total) {
    return 'sur $total';
  }

  @override
  String get seriesSearchChapter => 'Chercher un chapitre…';

  @override
  String get seriesSortNewest => 'Du plus récent';

  @override
  String get seriesSortOldest => 'Du premier';

  @override
  String get seriesMarkAll => 'Tout marquer';

  @override
  String get seriesDownloadFromDrive => 'Télécharger depuis Drive';

  @override
  String get seriesFreeSpace => 'Libérer de l\'espace';

  @override
  String get seriesFilterUnread => 'À lire';

  @override
  String get seriesFilterDownloaded => 'Téléchargés';

  @override
  String get seriesFilterAll => 'Tous';

  @override
  String seriesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get seriesMarkReadMany => 'Marquer comme lus';

  @override
  String get seriesMarkUnread => 'Marquer comme à lire';

  @override
  String get seriesMarkRead => 'Marquer comme lu';

  @override
  String get seriesMarkReadThrough => 'Marquer comme lu jusqu\'ici';

  @override
  String get seriesSimilar => 'Dans le même genre';

  @override
  String get seriesChapterNotDownloaded => 'Non téléchargé';

  @override
  String get seriesChapterUnlisted => 'Plus sur le site';

  @override
  String seriesChapterPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planches',
      one: '1 planche',
    );
    return '$_temp0';
  }

  @override
  String get seriesDownloadToPhone => 'Télécharger sur le téléphone';

  @override
  String get readerSeriesUnavailable => 'Série indisponible.';

  @override
  String get readerNoPagesIndex =>
      'Cette série n\'a pas de pages.json : il faut régénérer les index avec l\'archiveur qui l\'a écrite.';

  @override
  String get readerSeriesOffline =>
      'Sans connexion, impossible d\'ouvrir cette série : la liste de ses planches est sur Drive. Elle s\'ouvrira dès que le réseau reviendra.';

  @override
  String get readerChapterNotOnPhone =>
      'Ce chapitre n\'est pas encore sur le téléphone. La synchronisation est peut-être à moitié faite : réessaie plus tard.';

  @override
  String get readerChapterNoPages => 'Le chapitre n\'a aucune page lisible.';

  @override
  String get readerPagesNotOnPhone =>
      'Les planches de ce chapitre ne sont pas encore sur le téléphone. L\'index les annonce, mais pas les fichiers : c\'est au dossier synchronisé de les apporter.';

  @override
  String get readerMarkEarlierTitle => 'Marquer les précédents comme lus ?';

  @override
  String readerMarkEarlierBody(int count, String chapter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tu as terminé $chapter. Les $count chapitres précédents sont encore à lire : si tu les as déjà lus ailleurs, marque-les tous comme lus.',
      one:
          'Tu as terminé $chapter. Le chapitre précédent est encore à lire : si tu l\'as déjà lu ailleurs, marque-le comme lu.',
    );
    return '$_temp0';
  }

  @override
  String readerMarkEarlierConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marquer les $count comme lus',
      one: 'Marquer le précédent comme lu',
    );
    return '$_temp0';
  }

  @override
  String get readerMarkEarlierDecline => 'Les laisser à lire';

  @override
  String readerBookmarkAdded(int page) {
    return 'Page $page mise de côté';
  }

  @override
  String get readerChapters => 'Chapitres';

  @override
  String get readerBookmarks => 'Pages mises de côté';

  @override
  String get readerNoBookmarks => 'Aucune page de côté';

  @override
  String get readerNoBookmarksHint =>
      'Le marque-page retient l\'endroit d\'une planche ; celui du chapitre, c\'est déjà la reprise qui le retient.';

  @override
  String readerBookmarkPage(int page) {
    return 'page $page';
  }

  @override
  String get readerBookmarkRemove => 'Retirer';

  @override
  String get readerToTop => 'Remonter en haut';

  @override
  String get readerPageNotFromDrive => 'Planche non reçue de Drive';

  @override
  String get readerPageUnreadable => 'Planche illisible';

  @override
  String get readerPageNotSynced => 'Planche non synchronisée';

  @override
  String get readerPageNotDownloaded => 'Planche pas encore téléchargée';

  @override
  String get readerPageOfflineHint =>
      'Pas de connexion. Elle arrivera d\'elle-même dès que le réseau reviendra.';

  @override
  String get readerRetryNow => 'Réessayer';

  @override
  String get readerLastChapterOnPhone =>
      'C\'est le dernier chapitre présent sur le téléphone.';

  @override
  String get readerNextChapter => 'Chapitre suivant';

  @override
  String get readerContinue => 'Continuer';

  @override
  String get readerBookmarkThisPage => 'Mettre cette page de côté';

  @override
  String get readerHowToRead => 'Comment lire';

  @override
  String get readerPreviousChapter => 'Chapitre précédent';

  @override
  String get readerNextChapterTooltip => 'Chapitre suivant';

  @override
  String get readerSearchChapter => 'Chercher un chapitre…';

  @override
  String get readerNewestFirst => 'Du plus récent';

  @override
  String get readerOldestFirst => 'Du premier';

  @override
  String readerReadingNow(String current, int total) {
    return 'En lecture : $current / $total chapitres';
  }

  @override
  String get readerMode => 'Mode de lecture';

  @override
  String get readerModeStrip => 'Bande';

  @override
  String get readerModePage => 'Page';

  @override
  String get readerDirection => 'Sens de lecture';

  @override
  String get readerDirectionLtr => 'Gauche → droite';

  @override
  String get readerDirectionRtl => 'Droite → gauche';

  @override
  String get readerFit => 'Ajustement';

  @override
  String get readerBackground => 'Arrière-plan';

  @override
  String get readerBrightness => 'Luminosité';

  @override
  String get readerAutoScroll => 'Défilement automatique';

  @override
  String get readerAutoScrollOff => 'désactivé';

  @override
  String readerAutoScrollRate(int rate) {
    return '$rate planches/min';
  }

  @override
  String get readerShowPageNumber => 'Numéro de page';

  @override
  String get readerShowProgress => 'Barre de progression';

  @override
  String get readerShowScrollTop => 'Bouton pour remonter en haut';

  @override
  String get readerKeepAwake => 'Garder l\'écran allumé';

  @override
  String get readerDoublePage => 'Deux planches côte à côte';

  @override
  String get readerLockRotation => 'Verrouiller la rotation';

  @override
  String get archiveTitle => 'Télécharger un manga';

  @override
  String get archiveIntro =>
      'Cherche un titre sur les sites pris en charge, ou colle le lien d\'une série ou d\'un de ses chapitres : Kagami la télécharge depuis le site, avec ses métadonnées, sa couverture et la liste complète des chapitres, dans la bibliothèque. Ou il n\'en enregistre que la fiche, sans chapitres.';

  @override
  String get archiveSearchHint => 'Chercher un manga par titre';

  @override
  String get archiveFilterOngoing => 'En cours';

  @override
  String get archiveFilterCompleted => 'Terminées';

  @override
  String get archiveFilterNotInLibrary => 'Pas dans la bibliothèque';

  @override
  String get archiveInLibrary => 'Dans la bibliothèque';

  @override
  String archiveResultsFiltered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats, masqués par les filtres',
      one: '1 résultat, masqué par les filtres',
    );
    return '$_temp0';
  }

  @override
  String get archiveClear => 'Effacer';

  @override
  String get archivePaste => 'Coller';

  @override
  String get archiveReading => 'Lecture de la série…';

  @override
  String get archiveVerify => 'Vérifier la série';

  @override
  String archiveSeriesSummary(String site, int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$site · $_temp0 · $status';
  }

  @override
  String get archiveWhatSection => 'Quoi télécharger';

  @override
  String get archiveModeAll => 'Toute';

  @override
  String get archiveModeFrom => 'Dès le chapitre';

  @override
  String get archiveModePick => 'Sélection';

  @override
  String get archiveModeAllHint =>
      'Tous les chapitres. Si tu recommences plus tard, seuls les nouveaux ou les abîmés arrivent.';

  @override
  String get archiveModeFromHint =>
      'À partir du chapitre choisi : les précédents restent dans la liste de la série, marqués comme non téléchargés.';

  @override
  String get archiveModePickHint =>
      'Seulement les chapitres que tu touches. Les autres restent dans la liste, non téléchargés.';

  @override
  String get archiveChooseTitle => 'Quoi télécharger';

  @override
  String get archiveModeAhead => 'Au fil de la lecture';

  @override
  String get archiveModeAllLine => 'Chaque chapitre, une seule fois';

  @override
  String archiveModeAheadLine(int count) {
    return '$count prêts, puis un par chapitre lu';
  }

  @override
  String get archiveModeFromLine => 'D\'un chapitre jusqu\'au dernier';

  @override
  String get archiveModePickLine => 'Seulement ceux que vous touchez';

  @override
  String archiveModeAheadHint(int count) {
    return 'Télécharge $count chapitres à partir de celui choisi. Chaque chapitre lu en apporte un nouveau, pour en avoir toujours $count à lire, jusqu\'à la fin de la série ; quand le site en publie d\'autres, ils arrivent de la même façon.';
  }

  @override
  String get archiveModeAheadUnavailable =>
      'Impossible avec ce site : il demande la vérification du navigateur à chaque visite, et le téléphone ne peut pas la passer seul.';

  @override
  String get archiveModeAheadServer =>
      'Le serveur lié ne sait pas encore télécharger au fil de la lecture : il se met à jour seul dans l\'heure qui suit une nouvelle version.';

  @override
  String get archiveChapterSearch => 'Rechercher par numéro ou titre';

  @override
  String get archiveNewestFirst => 'Plus récents d\'abord';

  @override
  String get archiveOldestFirst => 'Depuis le premier';

  @override
  String get archiveChooseStart => 'Touchez le chapitre de départ.';

  @override
  String get archiveSelectMissing => 'Ceux qui manquent';

  @override
  String get archiveRangeHint =>
      'Appuyez longuement sur un chapitre pour prendre aussi tous ceux entre lui et le dernier touché.';

  @override
  String get archivePickNone => 'Aucun chapitre choisi';

  @override
  String archiveSummaryChapters(int count, String where) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0 · $where';
  }

  @override
  String archiveSummaryAhead(int count, String where) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres tout de suite',
      one: '1 chapitre tout de suite',
    );
    return '$_temp0, puis un par chapitre lu · $where';
  }

  @override
  String archiveDownloadAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Télécharger $count chapitres, puis au fil de la lecture',
      one: 'Télécharger 1 chapitre, puis au fil de la lecture',
    );
    return '$_temp0';
  }

  @override
  String archiveInLibraryCount(int archived, int total) {
    return 'Dans la bibliothèque : $archived sur $total';
  }

  @override
  String get archiveChapterInLibrary => 'dans la bibliothèque';

  @override
  String get archiveChapterStart => 'on commence ici';

  @override
  String get archiveChapterLater => 'arrivera en lisant';

  @override
  String get archiveAdvanced => 'Avancé';

  @override
  String archiveAdvancedLine(String pause) {
    return 'Pause entre les requêtes : $pause';
  }

  @override
  String get archiveReopen => 'Choisir quoi télécharger';

  @override
  String get archiveSelectAll => 'Tous';

  @override
  String get archiveSelectNone => 'Aucun';

  @override
  String get archiveWhereSection => 'Où';

  @override
  String get archiveWhereServer => 'Serveur';

  @override
  String get archiveWhereDrive => 'Drive';

  @override
  String get archiveWhereDriveAndPhone => 'Drive et téléphone';

  @override
  String get archiveWherePhone => 'Téléphone';

  @override
  String get archiveWhereDriveHint =>
      'Dans le dossier Drive de la bibliothèque. Les planches passent par le téléphone et repartent dès que Drive les a : tu les lis en streaming, ou tu les télécharges ensuite.';

  @override
  String get archiveWhereDriveAndPhoneHint =>
      'Dans le dossier Drive de la bibliothèque, et les chapitres restent aussi sur le téléphone pour les lire sans réseau.';

  @override
  String get archiveWherePhoneHint =>
      'Sur le téléphone, dans le dossier des mangas ou dans l\'espace de l\'appli. En connectant Drive, tu peux télécharger directement là-bas.';

  @override
  String archiveServerHint(String name, String folder, String other) {
    String _temp0 = intl.Intl.selectLogic(other, {
      'other': ' Attention : ce n\'est pas le dossier que lit l\'appli.',
      'same': '',
    });
    return '« $name » la télécharge et la charge dans « $folder » sur Drive, même téléphone éteint. Le serveur suit les séries en cours.$_temp0';
  }

  @override
  String get archiveDelaySection => 'Pause entre les requêtes';

  @override
  String get archiveDelayNone => 'Aucune';

  @override
  String archiveDelaySeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get archiveDelayHint =>
      'Les sites n\'aiment pas les téléchargements en rafale : une courte pause évite de se faire bloquer.';

  @override
  String get archiveDownloadAll => 'Télécharger toute la série';

  @override
  String archiveDownloadPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Télécharger $count chapitres',
      one: 'Télécharger 1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String get archiveResults => 'Résultats';

  @override
  String archiveNoResults(String site) {
    return 'Aucun résultat sur $site.';
  }

  @override
  String archiveChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String archiveLatestChapter(String number) {
    return 'dernier : ch. $number';
  }

  @override
  String archiveVerifySite(String site) {
    return 'Vérifier $site';
  }

  @override
  String get archiveVerifySiteHint =>
      'Le site veut s\'assurer que tu es une personne : touche pour ouvrir la vérification, puis cherche là aussi';

  @override
  String get archiveStatusOngoing => 'en cours';

  @override
  String get archiveStatusCompleted => 'terminée';

  @override
  String get archiveStatusHiatus => 'en pause';

  @override
  String get archiveStatusCancelled => 'interrompue';

  @override
  String get archiveStatusUnknown => 'statut inconnu';

  @override
  String get archiveErrChallenge =>
      'Le site demande une vérification impossible à faire d\'ici.';

  @override
  String get archiveErrOffline => 'Pas de connexion : le site ne répond pas.';

  @override
  String get archiveErrVerifyIncomplete =>
      'La vérification du site n\'a pas été terminée.';

  @override
  String archiveQueuedSnack(String title) {
    return '« $title » est en file d\'attente. Le téléchargement continue même écran éteint.';
  }

  @override
  String archiveQueuedServerSnack(String title, String server) {
    return '« $title » est en file d\'attente sur « $server ». Le téléphone peut même s\'éteindre.';
  }

  @override
  String get archiveServerFallbackName => 'serveur';

  @override
  String get archiveDownloads => 'Téléchargements';

  @override
  String get archiveClearHistory => 'Nettoyer';

  @override
  String get archiveQueueStopped => 'File à l\'arrêt';

  @override
  String get archiveQueueResumeHint =>
      'Elle repart d\'elle-même ; touche pour la lancer maintenant';

  @override
  String archiveJobAutomatic(String destination) {
    return 'Nouveaux chapitres · $destination';
  }

  @override
  String archiveJobQueued(String destination) {
    return 'En file d\'attente · $destination';
  }

  @override
  String get archiveRemoveFromQueue => 'Retirer de la file';

  @override
  String archiveHistoryLine(String when, String message) {
    return '$when · $message';
  }

  @override
  String get archiveRecent => 'Téléchargées récemment';

  @override
  String archiveRecentAll(int count) {
    return 'Toutes ($count)';
  }

  @override
  String get archiveRecentFailed => 'Échec';

  @override
  String get archiveFollowedTitle => 'Séries suivies';

  @override
  String archiveFollowedProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à corriger',
      one: '1 à corriger',
    );
    return '$_temp0';
  }

  @override
  String archiveRecentLineRuns(String when, int runs, String message) {
    return '$when · $runs téléchargements · $message';
  }

  @override
  String get archiveRetry => 'Réessayer';

  @override
  String archiveJobAhead(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return 'Au fil de la lecture : $_temp0 · $destination';
  }

  @override
  String get archiveSites => 'Sites pris en charge';

  @override
  String get archiveMoreSites =>
      'D\'autres sites arrivent : la prise en charge de nouveaux fournisseurs viendra avec les prochaines mises à jour.';

  @override
  String archiveLinkCopied(String url) {
    return '$url copié dans le presse-papiers.';
  }

  @override
  String get archiveTracked => 'Séries en cours';

  @override
  String get archiveTrackedIntro =>
      'Chaque jour, toutes les séries en cours de la bibliothèque sont revérifiées, téléchargées d\'ici ou par d\'autres, sauf celles que vous ne suivez plus : seuls les nouveaux chapitres arrivent. Retélécharger une série depuis le site la fait suivre à nouveau.';

  @override
  String get archiveTrackedByServer =>
      'Les séries suivies sont vérifiées par le serveur, comme choisi dans les Paramètres (« Qui télécharge et vérifie »). Celles que suivait le téléphone restent en pause jusqu\'à ce que vous reveniez au téléphone.';

  @override
  String get archiveCheckDaily => 'Vérification quotidienne';

  @override
  String archiveCheckAt(String time) {
    return 'À $time, même appli fermée';
  }

  @override
  String get archiveCheckTime => 'Heure';

  @override
  String get archiveCheckTimeHelp => 'Heure de la vérification';

  @override
  String get archiveWifiOnly => 'Wi-Fi uniquement';

  @override
  String get archiveWifiOnlyOn =>
      'Attend un réseau qui n\'est pas facturé à la consommation';

  @override
  String get archiveWifiOnlyOff => 'Aussi avec les données mobiles';

  @override
  String get archiveCheckNow => 'Vérifier maintenant';

  @override
  String get archiveRepair => 'Réparer les séries archivées';

  @override
  String get archiveRepairHint =>
      'Relit chaque série depuis son site et corrige titre, couverture et chapitres';

  @override
  String get archiveRepairAll => 'Toute la bibliothèque';

  @override
  String archiveRepairSite(String site) {
    return 'Seulement les séries de $site';
  }

  @override
  String get archiveRepairSeries => 'Réparer la série';

  @override
  String archiveRepairRunning(int done, int total, String title) {
    return 'Réparation $done sur $total : $title';
  }

  @override
  String get archiveRepairQueued =>
      'Réparation lancée sur le serveur : les résultats apparaissent dans l\'historique.';

  @override
  String archiveRepairFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries réparées.',
      one: '1 série réparée.',
      zero: 'Aucune série à réparer.',
    );
    return '$_temp0';
  }

  @override
  String get archiveRepairNoLibrary =>
      'Il n\'y a pas de bibliothèque à réparer : choisis le dossier Drive ou celui du téléphone.';

  @override
  String get archiveRepairNoServer =>
      'Le serveur ne sait pas encore réparer les séries : il doit être mis à jour.';

  @override
  String archiveRepairFailed(String error) {
    return 'Échec de la réparation : $error';
  }

  @override
  String get archiveRepairPagesDone => 'Série réparée.';

  @override
  String get archiveRepairPagesNone =>
      'Le serveur n\'a pas trouvé la série dans la bibliothèque.';

  @override
  String get archiveRepairNoVerification =>
      'Vérification non réussie : la série n\'a pas été réparée.';

  @override
  String get archiveRepairBusy =>
      'Le téléphone répare ou télécharge déjà : réessayez dans un instant.';

  @override
  String archiveRepairRecovered(String site) {
    return '$site fonctionne de nouveau : répare ses séries';
  }

  @override
  String get archiveRepairRecoveredAction => 'Réparer';

  @override
  String get archiveRepairDismiss => 'Ignorer';

  @override
  String get archiveRepairNothing => 'Rien à réparer';

  @override
  String get archiveRepairAdopted => 'nouvelle clé adoptée';

  @override
  String get archiveRepairRetitled => 'titre mis à jour';

  @override
  String get archiveRepairCover => 'couverture mise à jour';

  @override
  String archiveRepairAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux chapitres',
      one: '1 nouveau chapitre',
    );
    return '$_temp0';
  }

  @override
  String archiveRepairUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres ne sont plus listés',
      one: '1 chapitre n\'est plus listé',
    );
    return '$_temp0';
  }

  @override
  String archiveRepairError(String error) {
    return 'Non réparée : $error';
  }

  @override
  String get archiveNoTracked => 'Aucune série à suivre pour l\'instant';

  @override
  String archiveTrackedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries à suivre',
      one: '1 série à suivre',
    );
    return '$_temp0';
  }

  @override
  String archiveTrackedLine(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres connus',
      one: '1 chapitre connu',
    );
    return '$_temp0 · $destination';
  }

  @override
  String archiveTrackedLineChecked(int count, String destination, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres connus',
      one: '1 chapitre connu',
    );
    return '$_temp0 · $destination · vérifiée $when';
  }

  @override
  String archiveTrackedAhead(int count, String destination) {
    return 'Au fil de la lecture, $count prêts à lire · $destination';
  }

  @override
  String get archiveStopFollowing => 'Ne plus la suivre';

  @override
  String archiveCheckQueued(String names) {
    return 'nouveaux chapitres pour $names';
  }

  @override
  String archiveCheckRemoved(String names) {
    return '$names maintenant terminée';
  }

  @override
  String archiveCheckFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inaccessibles',
      one: '1 inaccessible',
    );
    return '$_temp0';
  }

  @override
  String get archiveCheckSeparator => ' ; ';

  @override
  String archiveCheckReport(String parts) {
    return '$parts.';
  }

  @override
  String get archiveNoNewChapters => 'Aucun nouveau chapitre.';

  @override
  String get archiveNoConnection => 'Pas de connexion.';

  @override
  String get archiveForgetTitle => 'Ne plus la suivre ?';

  @override
  String archiveForgetBody(String title) {
    return 'Les nouveaux chapitres de « $title » n\'arriveront plus d\'eux-mêmes. Ceux déjà téléchargés restent.';
  }

  @override
  String get archiveCancel => 'Annuler';

  @override
  String get archiveForgetConfirm => 'Arrêter';

  @override
  String get archiveStartNoMatch => 'Aucun chapitre avec ce numéro.';

  @override
  String get browserTitle => 'Vérification du site';

  @override
  String get browserPhoneOnly =>
      'La vérification se fait uniquement depuis le téléphone.';

  @override
  String get browserInstructionsChapters =>
      'Le site veut s\'assurer que tu es une personne. Termine la vérification : quand la liste des chapitres apparaît, Kagami s\'en aperçoit et revient en arrière automatiquement.';

  @override
  String get browserInstructionsSearch =>
      'Le site veut s\'assurer que tu es une personne. Termine la vérification : quand la recherche du site apparaît, Kagami s\'en aperçoit et revient en arrière automatiquement.';

  @override
  String get browserSearchPhoneOnly =>
      'Sur ce site, on ne peut chercher que depuis le téléphone.';

  @override
  String get browserSearchSuperseded =>
      'Remplacée par une recherche plus récente.';

  @override
  String get browserResponseTooLarge => 'Réponse trop volumineuse.';

  @override
  String get serverTitle => 'Serveur';

  @override
  String get serverRecent => 'Téléchargées par le serveur';

  @override
  String get serverUnavailableNoSecret =>
      'Cette version de l\'appli ne peut pas connecter de serveur : la personne qui l\'a compilée n\'a pas indiqué le secret du client Web (GOOGLE_SERVER_CLIENT_SECRET).';

  @override
  String get serverUnavailableAndroidOnly =>
      'On ne peut connecter un serveur que depuis Android.';

  @override
  String get serverSignInRequired =>
      'Connecte-toi avec Google pour utiliser le serveur.';

  @override
  String get serverNoConnection => 'Pas de connexion.';

  @override
  String get serverMissingGoogleServices =>
      'google-services.json est absent : cette version n\'a pas le client Google.';

  @override
  String get serverDriveAccessDenied =>
      'Google n\'a pas accordé l\'accès à Drive.';

  @override
  String get serverGoogleNotResponding =>
      'Google ne répond pas : réessaie dans un instant.';

  @override
  String serverWhenToday(String clock) {
    return 'aujourd\'hui à $clock';
  }

  @override
  String serverWhenDate(String date, String clock) {
    return '$date à $clock';
  }

  @override
  String serverProgressStats(int pages, String size, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped déjà en place',
      zero: '',
    );
    return '$pages nouvelles planches · $size$_temp0';
  }

  @override
  String get serverRemoveFromQueue => 'Retirer de la file';

  @override
  String get serverNoFirebase =>
      'Le serveur reconnaît ses utilisateurs grâce au compte Google, qui n\'existe pas dans cette version de l\'appli.';

  @override
  String get serverSignedOutIntro =>
      'Un ordinateur toujours allumé peut télécharger et charger sur ton Drive à la place du téléphone, qui peut pendant ce temps s\'éteindre. Le serveur te reconnaît grâce à ton compte Google.';

  @override
  String get serverSignIn => 'Se connecter avec Google';

  @override
  String get serverSignInSubtitle =>
      'Pour créer ton serveur ou utiliser celui de quelqu\'un d\'autre';

  @override
  String serverInviteTitle(String sender, String serverName) {
    return '$sender t\'a donné accès à « $serverName »';
  }

  @override
  String get serverInviteSubtitle =>
      'Télécharge sur ton Drive, même téléphone éteint. Touche pour le connecter';

  @override
  String get serverIgnore => 'Ignorer';

  @override
  String get serverLinkIntro =>
      'Un ordinateur toujours allumé — le tien ou celui de la personne qui t\'a donné accès — peut télécharger et charger sur ton Drive à la place du téléphone, qui peut pendant ce temps s\'éteindre.';

  @override
  String get serverCreate => 'Crée ton serveur';

  @override
  String get serverCreateSubtitle =>
      'Une commande à coller sur un ordinateur avec Docker : rien à configurer';

  @override
  String get serverLinkTitle => 'Connecter un serveur';

  @override
  String get serverLinkSubtitle =>
      'Le tien, déjà allumé, ou celui de la personne qui t\'a ajouté';

  @override
  String get serverStateConnecting => 'Connexion…';

  @override
  String get serverStateNoGrant =>
      'N\'a pas encore l\'autorisation d\'accéder à ton Drive';

  @override
  String get serverStateNoFolder =>
      'Ne sait pas encore dans quel dossier de ton Drive écrire';

  @override
  String serverStateReady(String folder) {
    return 'Prêt · écrit dans « $folder » sur ton Drive';
  }

  @override
  String serverTileSubtitle(String address, String state) {
    return '$address · $state';
  }

  @override
  String serverTileSubtitleOwner(String address, String owner, String state) {
    return '$address · de $owner · $state';
  }

  @override
  String get serverPlainTitle => 'La connexion n\'est pas chiffrée';

  @override
  String get serverPlainSubtitle =>
      'Le jeton de ton compte circule en clair : il faut du HTTPS (Tailscale Funnel, un reverse proxy)';

  @override
  String get serverGrantTitle => 'Donne ton Drive au serveur';

  @override
  String get serverGrantSubtitle =>
      'Il téléchargera dans le dossier que lit l\'appli, même téléphone éteint';

  @override
  String get serverUseAppFolder => 'Utiliser le dossier de l\'appli';

  @override
  String serverUseAppFolderSubtitle(String serverFolder, String appFolder) {
    return 'Le serveur écrit dans « $serverFolder », l\'appli lit « $appFolder »';
  }

  @override
  String get serverUsersTitle => 'Qui peut l\'utiliser';

  @override
  String get serverUsersOnlyYou =>
      'Toi seul. Ajoute le compte Google de qui tu veux';

  @override
  String serverUsersCount(int count) {
    return '$count comptes, toi compris';
  }

  @override
  String get serverQueueWaiting => 'File en attente';

  @override
  String get serverQueueRestarts => 'Le serveur repart tout seul';

  @override
  String get serverJobAutomatic => 'Nouveaux chapitres · sur le serveur';

  @override
  String get serverJobQueued => 'En file d\'attente · sur le serveur';

  @override
  String serverJobAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return 'Au fil de la lecture : $_temp0';
  }

  @override
  String serverSeriesAhead(int count) {
    return 'Au fil de la lecture, $count prêts à lire : l\'app demande les chapitres pendant que vous lisez';
  }

  @override
  String serverSeriesKnown(int count) {
    return '$count chapitres connus';
  }

  @override
  String serverSeriesKnownChecked(int count, String when) {
    return '$count chapitres connus · vérifiée $when';
  }

  @override
  String get serverStopFollowing => 'Ne plus la suivre';

  @override
  String get serverInviteRemoveFailed =>
      'Impossible de retirer l\'invitation : réessaie.';

  @override
  String get serverCheckingNow =>
      'Le serveur vérifie : les nouveaux chapitres apparaissent dans sa file.';

  @override
  String get serverPaste => 'Coller';

  @override
  String get serverAddressExposed =>
      'Attention : en clair sur une adresse publique, le jeton de ton compte circule à la vue de tous. Utilise HTTPS (Tailscale Funnel, un reverse proxy) ou Tailscale.';

  @override
  String get serverDriveForeignTitle => 'Donner ton Drive à ce serveur ?';

  @override
  String get serverDriveForeignBody =>
      'Ce serveur n\'est pas le tien : la personne qui le gère pourra lire, écrire et supprimer dans tout ton Drive, pas seulement dans le dossier de la bibliothèque. Continue seulement si tu lui fais confiance.';

  @override
  String get serverDriveForeignConfirm => 'Donner l\'accès';

  @override
  String get serverDriveNeedsHttps =>
      'L\'accès à Drive n\'est pas envoyé à un serveur en clair (http://) sur une adresse publique : il pourrait être lu en chemin. Utilise une adresse https:// ou un réseau privé comme Tailscale.';

  @override
  String get serverAddressSavedNote =>
      'L\'adresse voyage avec la sauvegarde et avec le compte, comme le dossier de Drive.';

  @override
  String get serverAddressMissing =>
      'Saisis l\'adresse du serveur, par exemple http://192.168.1.20:8080.';

  @override
  String serverLinked(String name, String folder) {
    return 'Connecté à « $name » : il télécharge dans « $folder » sur ton Drive.';
  }

  @override
  String serverLinkFromInvite(String sender, String serverName) {
    return '$sender t\'a ajouté à « $serverName ». Une fois connecté, le serveur téléchargera les mangas que tu choisis dans le dossier de ta bibliothèque sur ton Drive : Google te demandera de l\'autoriser à y écrire. La personne qui gère le serveur pourra utiliser cette autorisation.';
  }

  @override
  String serverLinkLinked(String account) {
    return 'Le serveur te reconnaît en tant que $account. Si tu le déconnectes et qu\'il n\'est pas à toi, il oublie aussi l\'autorisation sur ton Drive et ta file.';
  }

  @override
  String get serverSignedInAccount => 'le compte avec lequel tu t\'es connecté';

  @override
  String get serverLinkNew =>
      'Saisis l\'adresse du serveur : le tien, ou celui que t\'a donné la personne qui t\'a ajouté. Le serveur te reconnaît grâce au compte Google, et la première fois tu lui donnes l\'autorisation d\'écrire dans le dossier de ta bibliothèque sur Drive.';

  @override
  String get serverVerifying => 'Vérification…';

  @override
  String get serverVerifyAgain => 'Vérifier à nouveau';

  @override
  String get serverVerifyAndLink => 'Vérifier et connecter';

  @override
  String get serverUnlink => 'Déconnecter';

  @override
  String get serverDefaultNameOwn => 'Mon Kagami Server';

  @override
  String serverDefaultNameOf(String name) {
    return 'Le serveur de $name';
  }

  @override
  String get serverCommandCopied => 'Commande copiée.';

  @override
  String get serverComputerAddressMissing =>
      'Saisis l\'adresse de l\'ordinateur, par exemple http://192.168.1.20:8080.';

  @override
  String serverNotOwner(String owner) {
    return 'Ce serveur est celui de $owner : il est connecté, mais tu ne l\'as pas créé.';
  }

  @override
  String serverReady(String name) {
    return '« $name » est prêt. Ajoute qui tu veux depuis « Qui peut l\'utiliser ».';
  }

  @override
  String get serverLibraryFolderFallback => 'le dossier de la bibliothèque';

  @override
  String serverSetupIntro(String folder) {
    return 'Il te faut un ordinateur qui reste allumé — un mini PC, un NAS, un Raspberry Pi, un serveur en ligne — avec Docker. Le serveur télécharge les mangas et les charge sur ton Drive, dans « $folder », même téléphone éteint.';
  }

  @override
  String serverPrepareIntro(String signIn, String folder) {
    String _temp0 = intl.Intl.selectLogic(signIn, {
      'yes': 'd\'abord tu te connectes avec Google, puis ',
      'other': '',
    });
    String _temp1 = intl.Intl.selectLogic(folder, {
      'yes': 'tu choisis le dossier des mangas sur Drive, puis ',
      'other': '',
    });
    return 'Je prépare une commande qui contient tout : $_temp0${_temp1}Google te demande d\'autoriser le serveur à écrire sur ton Drive.';
  }

  @override
  String get serverPreparing => 'Préparation…';

  @override
  String get serverGenerate => 'Générer la commande';

  @override
  String get serverStep1 =>
      'Installe Docker sur l\'ordinateur (docker.com), s\'il n\'y est pas déjà.';

  @override
  String get serverStep2 =>
      'Colle ces commandes dans son terminal : la première démarre le serveur, la seconde le tient à jour toute seule. Elles contiennent l\'autorisation d\'accéder à ton Drive : ne les envoie à personne.';

  @override
  String get serverCopyCommand => 'Copier la commande';

  @override
  String get serverStep3 =>
      'Saisis ici l\'adresse de l\'ordinateur : à la maison, celle du réseau local ; à l\'extérieur, son nom dans Tailscale ou l\'adresse HTTPS par laquelle tu l\'exposes.';

  @override
  String get serverPortNote => 'Le serveur répond sur le port 8080.';

  @override
  String get serverUsersIntro =>
      'Ajoute le compte Google de qui tu veux. L\'invitation apparaîtra dans son appli Kagami : une fois le serveur connecté, ses téléchargements iront sur son Drive, avec sa propre file.';

  @override
  String get serverUserEmailInvalid =>
      'Saisis l\'adresse du compte Google, par exemple nom@gmail.com.';

  @override
  String serverUserAdded(String email) {
    return '$email peut utiliser le serveur : son appli le lui indique.';
  }

  @override
  String serverRemoveTitle(String email) {
    return 'Retirer $email ?';
  }

  @override
  String get serverRemoveBody =>
      'Cette personne ne pourra plus utiliser le serveur. Sa file et l\'autorisation d\'accéder à son Drive sont supprimées ; ce qui est déjà sur son Drive reste.';

  @override
  String get serverCancel => 'Annuler';

  @override
  String get serverRemove => 'Retirer';

  @override
  String get serverAdd => 'Ajouter';

  @override
  String get serverOwnerYou => 'Toi, le propriétaire';

  @override
  String get serverConnected => 'A connecté le serveur';

  @override
  String get serverInvitedPending =>
      'Invité, n\'a pas encore connecté le serveur';

  @override
  String get setupIntro =>
      'Lit le dossier des mangas que la synchronisation dépose sur le téléphone, ou la même bibliothèque directement depuis Google Drive, sans tout rapatrier ici.';

  @override
  String get setupAccessTitle => 'Accès aux fichiers';

  @override
  String get setupAccessBody =>
      'Le dossier se trouve hors de l\'espace privé de l\'appli et contient des dizaines de milliers d\'images : Kagami a besoin de les lire directement. Il n\'écrit que les copies des données dans le sous-dossier reading/ de la bibliothèque et, si tu le demandes, les chapitres que tu télécharges depuis Drive.';

  @override
  String get setupGrantAccess => 'Accorder l\'accès';

  @override
  String get setupFolderTitle => 'Le dossier';

  @override
  String get setupFolderBody =>
      'Indique le dossier synchronisé par FolderSync : celui qui contient library.json et un sous-dossier par série.';

  @override
  String get setupChooseFolder => 'Choisir le dossier';

  @override
  String get setupOr => 'ou';

  @override
  String get setupDriveTitle => 'Google Drive';

  @override
  String get setupDriveBody =>
      'Tu te connectes avec Google et tu choisis le dossier de la bibliothèque sur Drive : les planches arrivent pendant la lecture, et les chapitres que tu veux toujours avoir sous la main se téléchargent d\'une touche. L\'accès aux fichiers du téléphone n\'est pas nécessaire.';

  @override
  String get setupReadFromDrive => 'Lire depuis Google Drive';

  @override
  String get setupLibraryProblemTitle => 'Bibliothèque illisible';

  @override
  String get setupChangeFolder => 'Changer de dossier';

  @override
  String get driveFolderSheetTitle => 'Dossier sur Drive';

  @override
  String get driveDestinationTitle => 'Où enregistrer les mangas ?';

  @override
  String get driveDestinationBody =>
      'Il n\'y a pas de dossier pour les mangas sur le téléphone. Dans un dossier, les chapitres téléchargés restent même si l\'appli est désinstallée, et Kagami les lit avec ceux qui s\'y trouvent déjà. Dans l\'espace de l\'appli, aucune autorisation n\'est nécessaire, mais ils disparaissent avec elle.';

  @override
  String get driveChooseFolder => 'Choisir un dossier';

  @override
  String get driveInAppSpace => 'Dans l\'espace de l\'appli';

  @override
  String get driveMyDrive => 'Mon Drive';

  @override
  String get driveSharedWithMe => 'Partagés avec moi';

  @override
  String get driveBack => 'Retour';

  @override
  String get driveNoResponse => 'Drive ne répond pas';

  @override
  String get driveRetry => 'Réessayer';

  @override
  String get driveIsLibrary =>
      'Contient library.json : c\'est une bibliothèque';

  @override
  String get driveNotLibrary =>
      'Ne contient pas library.json : la bibliothèque est le dossier qui le contient';

  @override
  String get driveUseFolder => 'Utiliser ce dossier';

  @override
  String get driveNoFolders => 'Aucun dossier ici';

  @override
  String get driveNoticeAuthRequired =>
      'Kagami n\'a pas encore l\'autorisation de lire Google Drive';

  @override
  String get driveAuthorize => 'Autoriser';

  @override
  String get driveSignIn => 'Se connecter';

  @override
  String get driveNoticeOffline =>
      'Tu es hors ligne : tu peux lire les chapitres sur le téléphone et les planches de Drive déjà téléchargées. Le reste reviendra tout seul avec le réseau';

  @override
  String driveNoticeError(String message) {
    return 'Drive : $message. Tu vois ce qui est sur le téléphone';
  }

  @override
  String get syncSummaryOff => 'Désactivée';

  @override
  String get syncSummaryDownload => 'De Drive vers le téléphone';

  @override
  String get syncSummaryUpload => 'Du téléphone vers Drive';

  @override
  String get syncSummaryBoth => 'Dans les deux sens';

  @override
  String syncSummaryManual(String direction) {
    return '$direction, à la main';
  }

  @override
  String syncSummaryDaily(String direction, String time) {
    return '$direction, tous les jours à $time';
  }

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String get syncIntro =>
      'Garde identiques le dossier des mangas sur le téléphone et celui sur Drive, sans FolderSync. Si tu l\'utilises encore sur ce dossier, désactive-le : deux synchronisations sur les mêmes fichiers se marchent sur les pieds.';

  @override
  String get syncFolders => 'Dossiers';

  @override
  String get syncOnPhone => 'Sur le téléphone';

  @override
  String get syncNoFolderChosen => 'Aucun dossier choisi';

  @override
  String get syncOnDrive => 'Sur Drive';

  @override
  String get syncDriveNotConnected => 'Drive n\'est pas connecté';

  @override
  String get syncDirection => 'Sens';

  @override
  String get syncDirectionOff => 'Désactivée';

  @override
  String get syncDirectionFromDrive => 'Depuis Drive';

  @override
  String get syncDirectionToDrive => 'Vers Drive';

  @override
  String get syncDirectionBoth => 'Les deux';

  @override
  String get syncDescOff =>
      'Rien ne bouge tout seul. La bibliothèque de Drive se lit quand même, et « Télécharger » fonctionne comme d\'habitude.';

  @override
  String get syncDescDownload =>
      'Ce qui arrive sur Drive descend sur le téléphone. Rien ne monte depuis le téléphone.';

  @override
  String get syncDescUpload =>
      'Ce qui est sur le téléphone monte sur Drive. Les index de la bibliothèque restent ceux du serveur.';

  @override
  String get syncDescBoth =>
      'Ce qui change d\'un côté arrive de l\'autre ; si ça a changé des deux côtés, le plus récent l\'emporte. Les index de la bibliothèque ne font que descendre : ils sont ceux du serveur.';

  @override
  String get syncDeletions => 'Propager les suppressions';

  @override
  String get syncDeletionsDownload =>
      'Retire du téléphone ce qui disparaît de Drive';

  @override
  String get syncDeletionsUpload =>
      'Met dans la corbeille de Drive ce que tu retires du téléphone';

  @override
  String get syncDeletionsBoth =>
      'D\'un côté à l\'autre ; depuis Drive, seulement dans la corbeille';

  @override
  String get syncDeletionsOnNote =>
      '« Libérer de l\'espace » retire aussi les chapitres lus de Drive, au prochain passage.';

  @override
  String get syncDeletionsOffNote =>
      'Un fichier retiré d\'un côté reste de l\'autre et ne revient pas : « Libérer de l\'espace » libère le téléphone et laisse les chapitres sur Drive.';

  @override
  String get syncDaily => 'Tous les jours';

  @override
  String get syncScheduled => 'Synchronisation programmée';

  @override
  String get syncManualOnly => 'À la main seulement';

  @override
  String syncAtTime(String time) {
    return 'À $time, même appli fermée';
  }

  @override
  String get syncTime => 'Heure';

  @override
  String get syncWifiOnly => 'Wi-Fi uniquement';

  @override
  String get syncWifiOnlyOn =>
      'Attend un réseau qui n\'est pas facturé à la consommation';

  @override
  String get syncWifiOnlyOff => 'Aussi avec les données mobiles';

  @override
  String get syncScheduleNote =>
      'Android choisit le moment exact : si le réseau manque à l\'heure choisie, le passage démarre dès son retour.';

  @override
  String get syncNow => 'Maintenant';

  @override
  String get syncTimePickerHelp => 'Heure de la synchronisation';

  @override
  String get syncRunNow => 'Synchroniser maintenant';

  @override
  String get syncRunNowReady =>
      'Tu peux continuer à lire : les copies avancent toutes seules';

  @override
  String get syncRunNowNotReady =>
      'Il faut le dossier du téléphone et celui de Drive';

  @override
  String get syncPhaseListing => 'Je regarde ce qu\'il y a sur Drive…';

  @override
  String get syncPhaseComparing => 'Comparaison avec le téléphone…';

  @override
  String get syncPhaseNothing => 'Rien à copier';

  @override
  String syncPhaseFiles(int done, int total) {
    return 'Fichier $done sur $total';
  }

  @override
  String get syncStop => 'Interrompre';

  @override
  String get syncNever => 'Jamais synchronisée';

  @override
  String get syncNeverNote =>
      'Le premier passage sur un dossier déjà plein est rapide : les fichiers identiques se reconnaissent à leur taille';

  @override
  String syncLastScheduled(String date, String time) {
    return 'Dernière, programmée : $date à $time';
  }

  @override
  String syncLastManual(String date, String time) {
    return 'Dernière, à la main : $date à $time';
  }

  @override
  String syncOutcomeDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count téléchargés',
      one: '$count téléchargé',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chargés',
      one: '$count chargé',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeDeletedLocal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count retirés du téléphone',
      one: '$count retiré du téléphone',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dans la corbeille de Drive',
      one: '$count dans la corbeille de Drive',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count en échec, nouvel essai prévu',
      one: '$count en échec, nouvel essai prévu',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeErrorSoFar(String error, String done) {
    return '$error. Jusque-là : $done';
  }

  @override
  String get syncOutcomeAligned => 'Tout était déjà aligné';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeSystem => 'Comme le système';

  @override
  String get settingsLibrary => 'Bibliothèque';

  @override
  String get settingsFolder => 'Dossier';

  @override
  String get settingsNoFolder => 'Aucun dossier choisi';

  @override
  String get settingsReloadIndexes => 'Relire les index';

  @override
  String get settingsReloadIndexesNote =>
      'À faire quand la synchronisation vient d\'apporter du nouveau';

  @override
  String get settingsIndexesReloaded => 'Index relus';

  @override
  String get settingsGoogleDrive => 'Google Drive';

  @override
  String get settingsReading => 'Lecture';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsData => 'Données';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsLibraryNote => 'Dossier, index et Google Drive';

  @override
  String get settingsLibraryNoteLocal => 'Dossier et index';

  @override
  String get settingsReadingNote => 'Mode par défaut et mesures du lecteur';

  @override
  String get settingsAccountNote => 'Connexion Google et synchronisation';

  @override
  String get settingsDataNote => 'Sauvegardes, restauration et effacement';

  @override
  String get settingsAutoBackup => 'Copie automatique sur le téléphone';

  @override
  String get settingsAutoBackupNote =>
      'Une fois par jour dans l\'espace de l\'app, sur ce téléphone. Pour les garder ailleurs, il y a le compte ou « Exporter »';

  @override
  String get settingsExport => 'Exporter les données';

  @override
  String get settingsExportNote =>
      'Statuts, notes, historique, collections et marque-pages dans un fichier';

  @override
  String get settingsExportDialog => 'Où enregistrer la sauvegarde';

  @override
  String get settingsExportCancelled => 'Exportation annulée';

  @override
  String get settingsExportSaved => 'Sauvegarde enregistrée';

  @override
  String get settingsImport => 'Importer depuis une sauvegarde';

  @override
  String get settingsImportNote =>
      'Indique ce qu\'elle contient avant de toucher à quoi que ce soit';

  @override
  String get settingsImportDialog => 'Choisis une sauvegarde de Kagami';

  @override
  String get settingsImportInvalid => 'Ce n\'est pas une sauvegarde de Kagami';

  @override
  String get settingsImportSheetTitle => 'Importer cette sauvegarde ?';

  @override
  String get settingsImportSeries => 'Séries';

  @override
  String get settingsImportRead => 'Lus';

  @override
  String get settingsImportCollections => 'Collections';

  @override
  String settingsImportExplain(String date) {
    return 'Faite le $date. Fusionner garde ce que tu as déjà et ajoute : les chapitres lus s\'additionnent et, pour le reste, l\'enregistrement le plus récent l\'emporte. Remplacer efface les données de cet appareil.';
  }

  @override
  String get settingsImportExplainUnknownDate =>
      'Faite à une date inconnue. Fusionner garde ce que tu as déjà et ajoute : les chapitres lus s\'additionnent et, pour le reste, l\'enregistrement le plus récent l\'emporte. Remplacer efface les données de cet appareil.';

  @override
  String get settingsImportMerge => 'Fusionner';

  @override
  String get settingsImportReplace => 'Remplacer';

  @override
  String get settingsImportDone => 'Données importées';

  @override
  String get settingsImportFailed => 'Échec de l\'importation';

  @override
  String get settingsWipe => 'Supprimer les données personnelles';

  @override
  String get settingsWipeNote =>
      'Statuts, notes, historique et collections. Les mangas ne sont pas touchés';

  @override
  String get settingsWipeSheetTitle =>
      'Supprimer toutes les données personnelles ?';

  @override
  String get settingsWipeExplain =>
      'Les statuts, notes, favoris, chapitres lus, historique, sessions, collections et marque-pages de cet appareil disparaissent. Les mangas et les index de la bibliothèque ne sont pas touchés.\n\nSi tu n\'as pas de sauvegarde, c\'est la dernière occasion d\'en faire une.';

  @override
  String get settingsWipeConfirm => 'Tout supprimer';

  @override
  String get settingsWipeDone => 'Données personnelles supprimées';

  @override
  String get settingsDriveConnect => 'Connecter Google Drive';

  @override
  String get settingsDriveConnectNote =>
      'Lit la bibliothèque depuis Drive sans tout rapatrier sur le téléphone, et ne télécharge que ce que tu choisis';

  @override
  String get settingsDriveFolder => 'Dossier sur Drive';

  @override
  String get settingsDriveSync => 'Synchronisation du dossier';

  @override
  String get settingsDriveDownloadsGo => 'Les chapitres téléchargés vont';

  @override
  String settingsDriveDownloadsFolder(String path) {
    return 'Dans le dossier de la bibliothèque : $path';
  }

  @override
  String get settingsDriveDownloadsApp =>
      'Dans l\'espace de l\'appli : ils disparaissent si tu la désinstalles';

  @override
  String get settingsDriveDownloadsAsk =>
      'La question sera posée au premier téléchargement';

  @override
  String get settingsDriveCache => 'Planches lues depuis Drive';

  @override
  String settingsDriveCacheNote(String used, String limit) {
    return '$used en cache, $limit au maximum. Elles se relisent sans réseau';
  }

  @override
  String get settingsDriveCacheLimitTitle => 'Espace pour les planches';

  @override
  String get settingsDriveClearCache => 'Vider le cache';

  @override
  String get settingsDriveClearCacheNote =>
      'Les chapitres téléchargés ne sont pas touchés';

  @override
  String get settingsDriveDisconnect => 'Déconnecter Drive';

  @override
  String get settingsDriveDisconnectNote =>
      'La bibliothèque redevient le dossier du téléphone. Les chapitres téléchargés restent';

  @override
  String get settingsAccountUnavailable => 'Compte indisponible ici';

  @override
  String get settingsAccountUnavailableNote =>
      'Cette version n\'a pas de backend : les données restent où elles sont, sur l\'appareil';

  @override
  String get settingsAccountSignIn => 'Se connecter avec Google';

  @override
  String get settingsAccountSignInNote =>
      'Notes, statuts, chapitres lus, historique et collections suivent le compte plutôt que le téléphone';

  @override
  String get settingsAccountSyncNow => 'Synchroniser maintenant';

  @override
  String get settingsAccountNeverSynced =>
      'Jamais synchronisé sur ce téléphone';

  @override
  String settingsAccountLastSync(String date, String time) {
    return 'Dernière fois le $date à $time';
  }

  @override
  String get settingsAccountSignOut => 'Se déconnecter';

  @override
  String get settingsAccountSignOutNote =>
      'Envoie la dernière lecture et ferme la session : le téléphone revient aux données de l\'utilisation sans compte';

  @override
  String get settingsAccountSessionLostNote =>
      'La session a expiré : reconnecte-toi pour synchroniser, ou déconnecte-toi pour revenir aux données de l\'utilisation sans compte';

  @override
  String get settingsAccountForget => 'Ne plus en garder de copie';

  @override
  String get settingsAccountForgetNote =>
      'Supprime les données du compte et tu reviens à l\'usage sans compte. Celles du compte restent dans leur fichier sur ce téléphone, cachées jusqu\'à ce que tu te reconnectes';

  @override
  String get settingsAccountErrorNote =>
      'Les données de ce téléphone n\'ont pas été touchées';

  @override
  String get settingsAccountForgetSheetTitle =>
      'Supprimer les données du compte ?';

  @override
  String get settingsAccountForgetExplain =>
      'La copie conservée pour toi disparaît, et la session se ferme. Le téléphone revient aux données de l\'usage sans compte ; les statuts, notes, historique et collections du compte restent dans leur fichier sur ce téléphone, mais on ne les voit pas tant que tu ne te reconnectes pas avec le même compte (et tu ne les verras plus depuis un autre téléphone).';

  @override
  String get settingsAccountForgetConfirm => 'Supprimer du compte';

  @override
  String get settingsReaderDirection => 'Sens en mode paginé';

  @override
  String get settingsReaderBackground => 'Arrière-plan';

  @override
  String get settingsReaderKeepAwake => 'Garder l\'écran allumé';

  @override
  String get settingsReaderProgressBar => 'Barre de progression';

  @override
  String get settingsProbe => 'Mesurer la fluidité';

  @override
  String get settingsProbeNote =>
      'Dans le lecteur, en haut : images lentes et sautées, origine des bandes, GC. Une touche sur les chiffres les remet à zéro';

  @override
  String get settingsProbeInfo1 =>
      'Affiche dans le lecteur, en haut à gauche, un encadré de chiffres sur la fluidité de la lecture. Il sert à comprendre pourquoi le défilement saccade : il ne change rien à la façon de lire, et coûte très peu.';

  @override
  String get settingsProbeInfo2 =>
      'Le chiffre qui compte le plus est « sautées » : les images qui manquent pendant que la page défile. Chacune est une petite saccade visible. « Démarrées en retard » et « Lentes » indiquent si l\'appli était occupée, « GC Android » si le système était en train de libérer de la mémoire.';

  @override
  String get settingsProbeInfo3 =>
      '« Tuiles », « entières », « du téléphone » et « natives » indiquent d\'où est venu chaque morceau de planche : les trois premières sont les voies légères, la dernière est le découpage fait à la volée, qui est celui qui pèse.';

  @override
  String get settingsProbeInfo4 =>
      'Une touche sur l\'encadré remet les chiffres à zéro, pour mesurer à partir d\'un point précis du chapitre. En rouvrant l\'appli, la mesure s\'éteint d\'elle-même.';

  @override
  String get settingsTexture => 'Bandes natives en texture';

  @override
  String get settingsTextureNote =>
      'Essai : les planches encore à découper arrivent au GPU sans passer par l\'interface. S\'éteint en rouvrant l\'appli';

  @override
  String get settingsTextureInfo1 =>
      'Les planches très hautes d\'un webtoon se lisent par morceaux. Presque toujours, les morceaux sont déjà prêts : découpés par l\'archive sur le serveur, ou par le téléphone la première fois qu\'on ouvre le chapitre. Quand ils ne le sont pas, c\'est le décodeur d\'Android qui les découpe à la volée.';

  @override
  String get settingsTextureInfo2 =>
      'Normalement, les pixels de ces morceaux passent par l\'appli avant d\'arriver à l\'écran. Avec cette option, ils vont directement à la carte graphique : l\'appli a moins de travail pendant le défilement, et le défilement peut saccader moins. La qualité de l\'image ne change pas.';

  @override
  String get settingsTextureInfo3 =>
      'C\'est un essai : c\'est une nouvelle façon de dessiner, pas encore vérifiée sur ce téléphone. Si tu vois des planches noires, des lignes ou des scintillements, désactive-la. Si le téléphone ne la prend pas en charge, l\'appli revient toute seule au mode normal.';

  @override
  String get settingsTextureInfo4 =>
      'Sur les chapitres déjà découpés en tuiles, rien ne change, car cette voie n\'y est pas utilisée. En rouvrant l\'appli, elle s\'éteint d\'elle-même.';

  @override
  String get settingsWhatItDoes => 'À quoi ça sert';

  @override
  String get settingsBackupsTitle => 'Copies sur le téléphone';

  @override
  String get settingsBackupsNone =>
      'Aucune copie pour l\'instant : la première se fera à la prochaine ouverture';

  @override
  String settingsBackupsLatest(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies, la dernière $name',
      one: '1 copie, la dernière $name',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupNow => 'Faire une copie maintenant';

  @override
  String settingsBackupWritten(String path) {
    return 'Copie écrite dans $path';
  }

  @override
  String settingsVersion(String version, String build) {
    return 'version $version ($build)';
  }

  @override
  String get settingsTagline => 'lecteur d\'archives MALF locales';

  @override
  String get librarySortUpdated => 'Mises à jour récemment';

  @override
  String get librarySortTitle => 'Titre';

  @override
  String get librarySortProgress => 'Progression';

  @override
  String get librarySortAdded => 'Ajoutées récemment';

  @override
  String get librarySortLastRead => 'Lues récemment';

  @override
  String get librarySortUnread => 'À lire';

  @override
  String get librarySortRating => 'Note';

  @override
  String get librarySortChapters => 'Nombre de chapitres';

  @override
  String get librarySortShuffle => 'Au hasard';

  @override
  String get libraryDisplayComfortable => 'Grille aérée';

  @override
  String get libraryDisplayCompact => 'Grille serrée';

  @override
  String get libraryDisplayList => 'Liste';

  @override
  String get libraryDisplayDetailed => 'Liste détaillée';

  @override
  String get libraryAutoReading => 'En cours de lecture';

  @override
  String get libraryAutoFresh => 'Nouveautés';

  @override
  String get libraryAutoFavorites => 'Favoris';

  @override
  String get libraryAutoPlanned => 'À commencer';

  @override
  String get libraryAutoFinished => 'Terminées';

  @override
  String libraryRowChapters(int count) {
    return '$count chap.';
  }

  @override
  String libraryRowUnread(int count) {
    return '$count à lire';
  }

  @override
  String get libraryNoMatchTitle => 'Aucun résultat';

  @override
  String get libraryNoMatchMessage =>
      'Aucune série ne correspond à la recherche et aux filtres choisis.';

  @override
  String get libraryEmptyTitle => 'Bibliothèque vide';

  @override
  String get libraryEmptyMessage =>
      'La bibliothèque ne contient aucune série. Si elle devrait en contenir, vérifie la synchronisation du dossier.';

  @override
  String get libraryClearFilters => 'Réinitialiser les filtres';

  @override
  String get libraryTitle => 'Bibliothèque';

  @override
  String get libraryCancelSelection => 'Annuler la sélection';

  @override
  String librarySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnées',
      one: '1 sélectionnée',
    );
    return '$_temp0';
  }

  @override
  String libraryAllWithCount(int count) {
    return 'Toutes ($count)';
  }

  @override
  String get libraryAll => 'Toutes';

  @override
  String get libraryMarkAllRead => 'Tout marquer comme lu';

  @override
  String get libraryMarkAllUnread => 'Tout marquer comme à lire';

  @override
  String get libraryStatus => 'Statut';

  @override
  String get libraryFavorites => 'Favoris';

  @override
  String get libraryAddToCollection => 'Ajouter à une collection';

  @override
  String libraryStatusOfSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Statut de $count séries',
      one: 'Statut de 1 série',
    );
    return '$_temp0';
  }

  @override
  String libraryMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries marquées comme lues',
      one: '1 série marquée comme lue',
    );
    return '$_temp0';
  }

  @override
  String libraryMarkedUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries remises à lire',
      one: '1 série remise à lire',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'Titre, auteur, tag:…';

  @override
  String get libraryLayout => 'Affichage';

  @override
  String get libraryFiltersAndSort => 'Filtres et tri';

  @override
  String get libraryReset => 'Réinitialiser';

  @override
  String get librarySortSection => 'Trier';

  @override
  String get libraryShowOnly => 'Afficher seulement';

  @override
  String get libraryOnlyUnread => 'Avec des chapitres à lire';

  @override
  String get libraryOnlyStarted => 'Commencées';

  @override
  String get libraryOnlyNew => 'Avec de nouveaux chapitres';

  @override
  String get libraryOnlyFavorite => 'Favorites';

  @override
  String get libraryMinRating => 'Note minimale';

  @override
  String get libraryRelease => 'Publication';

  @override
  String get libraryGenres => 'Genres';

  @override
  String get libraryTriHint => 'Une touche l\'exige, deux l\'excluent';

  @override
  String get libraryTags => 'Tags';

  @override
  String get libraryAuthors => 'Auteurs';

  @override
  String get homeEmptyTitle => 'Bibliothèque vide';

  @override
  String get homeEmptyMessage =>
      'Rien à parcourir : le dossier ne contient encore aucune série.';

  @override
  String get homeToStart => 'À commencer';

  @override
  String get homeSimilarTitle => 'Pourquoi tu lis ce que tu lis';

  @override
  String get homeSimilarSubtitle =>
      'Pas encore ouvertes, avec les genres qui te parlent';

  @override
  String get homeRecentlyArrived => 'Arrivées récemment';

  @override
  String get homeLeftHalfway => 'Laissées en route';

  @override
  String get homeLeftHalfwaySubtitle => 'En pause et abandonnées';

  @override
  String get homeCaughtUpTitle => 'Tu es à jour';

  @override
  String get homeCaughtUpMessage =>
      'Avec tout ce qui est synchronisé. Le prochain chapitre arrivera avec le dossier.';

  @override
  String get homeRandomSeries => 'Une au hasard';

  @override
  String get homeReloadLibrary => 'Relire la bibliothèque';

  @override
  String get homeGreetingNight => 'En pleine nuit';

  @override
  String get homeGreetingMorning => 'Bonjour';

  @override
  String get homeGreetingAfternoon => 'Bon après-midi';

  @override
  String get homeGreetingEvening => 'Bonsoir';

  @override
  String get homeStatRead => 'Lus';

  @override
  String get homeStatReadCaption => 'chapitres au total';

  @override
  String get homeStatUnread => 'À lire';

  @override
  String get homeStatUnreadCaption => 'sur le téléphone';

  @override
  String get homeStatStreak => 'D\'affilée';

  @override
  String homeStatStreakCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get homeResume => 'Reprendre';

  @override
  String get homeNextChapter => 'Chapitre suivant';

  @override
  String get homeRead => 'Lire';

  @override
  String get homeUpdates => 'Mises à jour';

  @override
  String get homeUpdatesSubtitle => 'Nouveaux chapitres après le dernier lu';

  @override
  String homeLatestChapter(String number) {
    return 'chap. $number';
  }

  @override
  String homeSiteChapters(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux sur $site',
      one: '1 nouveau sur $site',
    );
    return '$_temp0';
  }

  @override
  String get homeAgoToday => 'aujourd\'hui';

  @override
  String get homeAgoYesterday => 'hier';

  @override
  String homeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count jours',
      one: 'il y a 1 jour',
    );
    return '$_temp0';
  }

  @override
  String homeAgoWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count semaines',
      one: 'il y a 1 semaine',
    );
    return '$_temp0';
  }

  @override
  String homeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count mois',
      one: 'il y a 1 mois',
    );
    return '$_temp0';
  }

  @override
  String homeAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'il y a $count ans',
      one: 'il y a 1 an',
    );
    return '$_temp0';
  }

  @override
  String get collectionsTitle => 'Collections';

  @override
  String get collectionsNew => 'Nouvelle';

  @override
  String get collectionsAutomatic => 'Automatiques';

  @override
  String get collectionsYours => 'Tes collections';

  @override
  String get collectionsNoneTitle => 'Aucune collection';

  @override
  String get collectionsNoneMessage =>
      'Elles servent à structurer une bibliothèque qui grandit toute seule : une série peut figurer dans plusieurs collections et tu choisis l\'ordre.';

  @override
  String collectionsSeriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'Modifier';

  @override
  String get collectionsRenameRecolor => 'Renommer et changer la couleur';

  @override
  String get collectionsDelete => 'Supprimer la collection';

  @override
  String get collectionsNotFound => 'Collection introuvable.';

  @override
  String get collectionsDone => 'Terminé';

  @override
  String get collectionsReorder => 'Réorganiser';

  @override
  String get collectionsEmptyTitle => 'Collection vide';

  @override
  String get collectionsEmptyMessage =>
      'Tu ajoutes une série depuis sa fiche, ou en appuyant longuement sur une couverture dans la bibliothèque.';

  @override
  String get collectionsRemoveFrom => 'Retirer de la collection';

  @override
  String get shellDataUnreadableTitle => 'Données de l\'appli illisibles';

  @override
  String get shellRetry => 'Réessayer';

  @override
  String get shellTabHome => 'Accueil';

  @override
  String get shellTabLibrary => 'Bibliothèque';

  @override
  String get moreDownload => 'Télécharger un manga';

  @override
  String get moreDownloadSubtitle => 'Cherche un titre ou colle un lien';

  @override
  String get settingsEngine => 'Qui télécharge et vérifie';

  @override
  String get settingsEngineServer => 'Le serveur';

  @override
  String get settingsEnginePhone => 'Le téléphone';

  @override
  String get settingsEngineServerNote =>
      'Nouvelles séries, au fil de la lecture et vérification des séries suivies : tout sur le serveur, qui surveille aussi les séries téléchargées par le téléphone sur Drive';

  @override
  String get settingsEnginePhoneNote =>
      'Nouvelles séries, au fil de la lecture et vérification des séries suivies : tout sur le téléphone. Le serveur reste lié mais ne vérifie rien';

  @override
  String get settingsEngineNoServer =>
      'Tout sur le téléphone. Pour le confier à un serveur, liez-en un depuis « Télécharger un manga »';

  @override
  String get moreHistory => 'Historique';

  @override
  String get moreHistorySubtitle => 'Ce que tu as lu et quand';

  @override
  String get moreStatistics => 'Statistiques';

  @override
  String get moreStatisticsSubtitle => 'Combien tu lis, ce que tu lis, quand';

  @override
  String get moreIncognito => 'Lecture en incognito';

  @override
  String get moreIncognitoSubtitle =>
      'N\'enregistre ni la position, ni les chapitres terminés, ni le temps de lecture';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyIncognitoOn => 'Incognito activé';

  @override
  String get historyIncognitoOff => 'Lire en incognito';

  @override
  String get historyClear => 'Vider';

  @override
  String get historyUnreadable => 'Historique illisible';

  @override
  String get historyEmptyTitle => 'Rien de lu pour l\'instant';

  @override
  String get historyEmptyMessage =>
      'Chaque chapitre terminé apparaîtra ici avec sa date.';

  @override
  String get historyClearTitle => 'Vider l\'historique ?';

  @override
  String get historyClearMessage =>
      'Les dates de lecture et le temps passé à lire disparaissent, et avec eux les statistiques qui en découlent. Les chapitres redeviennent à lire.';

  @override
  String get historyIncognitoBanner =>
      'En incognito : la position, les chapitres terminés et le temps de lecture ne sont pas enregistrés.';

  @override
  String get historyToday => 'Aujourd\'hui';

  @override
  String get historyYesterday => 'Hier';

  @override
  String get historyReread => 'Relire';

  @override
  String get historyRemove => 'Retirer de l\'historique';

  @override
  String get originLocal => 'Sur le téléphone';

  @override
  String get originDrive => 'Sur Drive';

  @override
  String get originMixed =>
      'Sur le téléphone, et d\'autres chapitres sur Drive';

  @override
  String get coverNoChapters => 'Aucun chapitre téléchargé';

  @override
  String coverChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chap.',
    );
    return '$_temp0';
  }

  @override
  String coverChaptersUnread(int count, int unread) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chap.',
    );
    return '$_temp0 · $unread à lire';
  }

  @override
  String coverNewChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux chapitres',
      one: '1 nouveau chapitre',
    );
    return '$_temp0';
  }

  @override
  String coverUnread(int unread) {
    String _temp0 = intl.Intl.pluralLogic(
      unread,
      locale: localeName,
      other: '$unread chapitres à lire',
      one: '1 chapitre à lire',
    );
    return '$_temp0';
  }

  @override
  String coverUnreadFresh(int unread, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      unread,
      locale: localeName,
      other: '$unread chapitres à lire',
      one: '1 chapitre à lire',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fresh,
      locale: localeName,
      other: '$fresh nouveaux',
      one: '1 nouveau',
    );
    return '$_temp0, dont $_temp1';
  }

  @override
  String chartsDayNothing(String date) {
    return '$date : rien';
  }

  @override
  String chartsDayChapters(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$date : $_temp0';
  }

  @override
  String get kitClose => 'Fermer';

  @override
  String get collectionSheetTitle => 'Collections';

  @override
  String collectionSheetTitleMany(int count) {
    return 'Collections de $count séries';
  }

  @override
  String get collectionSheetNew => 'Nouvelle';

  @override
  String get collectionSheetEmptyTitle => 'Aucune collection';

  @override
  String get collectionSheetEmptyMessage =>
      'Elles servent à structurer une bibliothèque qui grandit toute seule.';

  @override
  String collectionSheetSeriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String get collectionSheetCreateTitle => 'Nouvelle collection';

  @override
  String get collectionSheetEditTitle => 'Modifier la collection';

  @override
  String get collectionSheetNameHint => 'Nom';

  @override
  String get collectionSheetColor => 'Couleur';

  @override
  String get collectionSheetCreate => 'Créer';

  @override
  String get collectionSheetSave => 'Enregistrer';

  @override
  String get cleanupTitle => 'Libérer de l\'espace ?';

  @override
  String get cleanupSyncBusy =>
      'Une synchronisation est en cours : réessaie quand elle sera terminée';

  @override
  String cleanupNotAllDeleted(String error) {
    return 'Tout n\'a pas été supprimé : $error';
  }

  @override
  String cleanupDriveError(String error) {
    return 'Drive : $error. Ce qui a déjà été retiré reste retiré';
  }

  @override
  String cleanupFreed(String size) {
    return '$size libérés';
  }

  @override
  String get cleanupNeedsNetwork =>
      'Il faut du réseau pour retirer des chapitres de Drive';

  @override
  String removeSeriesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimer $count séries ?',
      one: 'Supprimer la série ?',
    );
    return '$_temp0';
  }

  @override
  String removeSeriesBody(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elles quittent la bibliothèque : leurs chapitres sur le téléphone sont effacés et aucun nouveau n\'arrivera. La progression de lecture reste.',
      one:
          '« $title » quitte la bibliothèque : ses chapitres sur le téléphone sont effacés et aucun nouveau n\'arrivera. La progression de lecture reste.',
    );
    return '$_temp0';
  }

  @override
  String get removeSeriesDrive =>
      'Sur Drive, le dossier va dans la corbeille : vous pouvez l\'y récupérer pendant trente jours.';

  @override
  String get removeSeriesDriveNotOwned =>
      'Sur Drive, la série reste : le dossier de la bibliothèque n\'appartient pas à votre compte, ou Drive ne l\'a pas encore confirmé, et Kagami ne supprime que là où vous êtes propriétaire.';

  @override
  String get removeSeriesConfirm => 'Supprimer';

  @override
  String removeSeriesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries supprimées.',
      one: 'Série supprimée.',
    );
    return '$_temp0';
  }

  @override
  String removeSeriesFailed(String error) {
    return 'Impossible de tout supprimer : $error';
  }

  @override
  String get removeSeriesAction => 'Supprimer de la bibliothèque';

  @override
  String cleanupIntroDrive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres déjà lus sont encore sur Drive.',
      one: 'Un chapitre déjà lu est encore sur Drive.',
    );
    return '$_temp0';
  }

  @override
  String cleanupIntroPhone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count chapitres déjà lus occupent encore de l\'espace sur le téléphone.',
      one: 'Un chapitre déjà lu occupe encore de l\'espace sur le téléphone.',
    );
    return '$_temp0';
  }

  @override
  String get cleanupPhoneChapters => 'Chapitres sur le téléphone';

  @override
  String get cleanupDriveCache => 'Cache de Drive';

  @override
  String get cleanupDriveChapters => 'Chapitres sur Drive';

  @override
  String cleanupApproxSize(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0 · environ $size';
  }

  @override
  String cleanupExactSize(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0 · $size';
  }

  @override
  String cleanupApproxSizeTrash(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0 · environ $size · dans la corbeille';
  }

  @override
  String get cleanupQuiet => 'Ne plus demander pour cette série';

  @override
  String get cleanupWarnNotOnDrive =>
      'Cette série n\'est pas sur Drive : les chapitres supprimés ne pourront plus être relus tant que la synchronisation ne les aura pas rapportés.';

  @override
  String get cleanupWarnGoneEverywhere =>
      'Ils ne resteront ni sur le téléphone ni sur Drive.';

  @override
  String get cleanupWarnStaysOnDrive =>
      'Les chapitres restent sur Drive et se relisent depuis là.';

  @override
  String get cleanupWarnTrash =>
      'Tu peux les récupérer depuis la corbeille de Drive pendant trente jours. L\'index du serveur les liste encore : si le serveur les recharge, ils redeviennent lisibles depuis Drive.';

  @override
  String get cleanupDelete => 'Supprimer';

  @override
  String get cleanupNotNow => 'Pas maintenant';

  @override
  String get cleanupSyncWarnExternal =>
      'Si FolderSync synchronise le dossier dans les deux sens, la suppression peut aussi arriver sur Drive ; s\'il ne fait que télécharger, les chapitres peuvent revenir au passage suivant.';

  @override
  String get cleanupSyncWarnOwn =>
      'La synchronisation respecte ce choix : ce que tu retires d\'un côté ne revient pas et ne disparaît pas de l\'autre, même avec les suppressions propagées.';

  @override
  String get statsRangeMonth => '30 jours';

  @override
  String get statsRangeQuarter => '3 mois';

  @override
  String get statsRangeYear => 'Un an';

  @override
  String get statsTitle => 'Statistiques';

  @override
  String get statsUnavailable => 'Statistiques impossibles à calculer';

  @override
  String get statsChaptersRead => 'chapitres lus';

  @override
  String get statsSeriesInLibrary => 'séries dans la bibliothèque';

  @override
  String statsMinutes(int count) {
    return '$count min';
  }

  @override
  String statsHours(int count) {
    return '$count h';
  }

  @override
  String get statsReadingTime => 'temps de lecture';

  @override
  String get statsReadingTimeHint => 'mesuré pendant que tu lis';

  @override
  String get statsPagesSeen => 'planches vues';

  @override
  String get statsStreak => 'jours d\'affilée';

  @override
  String statsStreakRecord(int count) {
    return 'record : $count';
  }

  @override
  String get statsAverageRating => 'note moyenne';

  @override
  String statsRatedSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries notées',
      one: '1 série notée',
    );
    return '$_temp0';
  }

  @override
  String get statsChaptersOverTime => 'Chapitres lus';

  @override
  String get statsPerWeek => 'par semaine';

  @override
  String get statsPerDay => 'par jour';

  @override
  String get statsActivityTitle => 'Quand tu lis';

  @override
  String get statsActivitySubtitle =>
      'un carré par jour, sur les six derniers mois';

  @override
  String get statsShelfTitle => 'La bibliothèque par statut';

  @override
  String statsGenreOthers(int count) {
    return '$count autres';
  }

  @override
  String get statsGenresTitle => 'Genres que tu lis';

  @override
  String get statsGenresSubtitle => 'sur les séries que tu as commencées';

  @override
  String get statsRatingsTitle => 'Comment tu notes';

  @override
  String get statsRatingsSubtitle => 'combien de séries pour chaque note';

  @override
  String get statsTopSeries => 'Séries les plus lues';

  @override
  String get statsShapeTitle => 'Comment est faite la bibliothèque';

  @override
  String get statsSyncedChapters => 'chapitres synchronisés';

  @override
  String get statsStillUnread => 'encore à lire';

  @override
  String get statsOngoingSeries => 'séries en cours';

  @override
  String statsAnnouncedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres annoncés et non téléchargés',
      one: '1 chapitre annoncé et non téléchargé',
    );
    return '$_temp0';
  }

  @override
  String get statsBytesOnPhone => 'occupés sur le téléphone';

  @override
  String get statsNoHistory =>
      'Rien de lu sur cette période. L\'historique part du moment où l\'appli a commencé à l\'enregistrer.';

  @override
  String get dataDriveNotLinked => 'Drive n\'est pas connecté';

  @override
  String get dataChapterNotOnDrive => 'Chapitre introuvable sur Drive';

  @override
  String get dataChapterNoPagesOnDrive =>
      'Le chapitre n\'a aucune planche sur Drive';

  @override
  String get dataPageNotOnDrive => 'Planche introuvable sur Drive';

  @override
  String get dataPrefetchCancelled => 'Préchargement annulé';

  @override
  String get dataDriveAccessDenied =>
      'Google n\'a pas accordé l\'accès à Drive';

  @override
  String get dataDriveOfflineNeverOpened =>
      'Pas de connexion, et la bibliothèque sur Drive n\'a jamais été ouverte sur ce téléphone';

  @override
  String get dataDriveSignedOut =>
      'Connecte-toi avec Google pour lire la bibliothèque sur Drive';

  @override
  String get dataSyncMissingFolderOrDirection =>
      'Il manque le dossier ou le sens';

  @override
  String get dataSyncFailed => 'Échec de la synchronisation';

  @override
  String get dataSyncFolderUnreadable =>
      'Le dossier du téléphone est illisible';

  @override
  String get dataSyncBusy => 'Une synchronisation est déjà en cours';

  @override
  String get dataSyncCancelled => 'Synchronisation interrompue';

  @override
  String get dataSyncDirectionDownload => 'Depuis Drive';

  @override
  String get dataSyncDirectionUpload => 'Vers Drive';

  @override
  String get dataSyncDirectionBoth => 'Les deux';

  @override
  String dataServerInviteTitle(String sender) {
    return '$sender t\'a donné accès à son serveur';
  }

  @override
  String dataServerInviteText(String serverName) {
    return 'Connecte « $serverName » et il téléchargera les mangas sur ton Drive, même téléphone éteint.';
  }

  @override
  String get dataServerSignInRequired =>
      'Connecte-toi avec Google pour utiliser le serveur.';

  @override
  String get dataServerNotLinked => 'Aucun serveur connecté.';

  @override
  String dataServerUserNotNotified(String email, String url) {
    return '$email peut utiliser le serveur, mais je n\'ai pas pu le prévenir : envoie-lui toi-même l\'adresse $url.';
  }

  @override
  String get dataPickLibraryFolderTitle =>
      'Choisis le dossier de la bibliothèque de mangas';

  @override
  String get dataCloudSignInNotEnabled =>
      'La connexion avec Google n\'est pas encore activée sur ce projet';

  @override
  String get dataCloudNoConnection => 'Pas de connexion';

  @override
  String get dataCloudNoSignIn => 'Aucune connexion';

  @override
  String get dataCloudNoIdentityToken =>
      'Google n\'a pas fourni de jeton d\'identité';

  @override
  String get dataCloudSignInFailed => 'Échec de la connexion';

  @override
  String get dataCloudSignInInterrupted => 'Connexion interrompue';

  @override
  String get dataCloudGoogleNotConfigured =>
      'Google n\'est pas configuré pour cette appli';

  @override
  String get dataCloudGoogleSignInFailed => 'Échec de la connexion avec Google';

  @override
  String get dataCloudBackendUnavailable =>
      'Fonction non disponible sur le backend de cette version';

  @override
  String get dataCloudTooLarge =>
      'Tes données personnelles dépassent les 16 Mio acceptés par le backend : elles restent sur ce téléphone, mais ne se synchronisent pas';

  @override
  String dataNewChaptersNotification(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux chapitres sont arrivés',
      one: 'Un nouveau chapitre est arrivé',
    );
    return '$_temp0';
  }

  @override
  String dataNewSiteChaptersNotification(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux chapitres sont sortis sur $site',
      one: 'Un nouveau chapitre est sorti sur $site',
    );
    return '$_temp0';
  }

  @override
  String get dataArchivePhoneFolderMissing =>
      'Il manque le dossier du téléphone.';

  @override
  String get dataArchiveDriveFolderMissing => 'Il manque le dossier de Drive.';

  @override
  String dataChapterLabel(String number) {
    return 'Chapitre $number';
  }

  @override
  String get dataLibraryMissing => 'Le dossier n\'existe pas ou est illisible.';

  @override
  String get dataLibraryNotIndexed =>
      'Le dossier ne contient pas library.json : il faut régénérer les index avec l\'archiveur qui a écrit la bibliothèque.';

  @override
  String get dataLibraryUnreadable =>
      'library.json est illisible ou n\'est pas un index MALF valide.';

  @override
  String get dataLibraryUnsupported =>
      'library.json utilise une version du format plus récente que cette appli.';

  @override
  String get dataReaderModeContinuous => 'Continue';

  @override
  String get dataReaderModePaged => 'Paginée';

  @override
  String get dataReaderDirectionLtr => 'Gauche → droite';

  @override
  String get dataReaderDirectionRtl => 'Droite → gauche';

  @override
  String get dataReaderFitWidth => 'Largeur';

  @override
  String get dataReaderFitHeight => 'Hauteur';

  @override
  String get dataReaderFitOriginal => 'Original';

  @override
  String get dataReaderBackgroundBlack => 'Noir';

  @override
  String get dataReaderBackgroundGrey => 'Gris';

  @override
  String get dataReaderBackgroundWhite => 'Blanc';

  @override
  String readerProbeFrames(String frames, String budget) {
    return 'Images $frames · limite $budget ms';
  }

  @override
  String readerProbeSlow(
    String build,
    String buildMax,
    String raster,
    String rasterMax,
  ) {
    return 'Lentes UI $build (max $buildMax ms) · GPU $raster (max $rasterMax ms)';
  }

  @override
  String readerProbeLate(String late, String lateMax) {
    return 'Démarrées en retard $late (max $lateMax ms)';
  }

  @override
  String readerProbeScroll(String scroll, String missed, String gap) {
    return 'Défilement $scroll · sautées $missed (trou max $gap ms)';
  }

  @override
  String readerProbeSources(
    String tiles,
    String whole,
    String phone,
    String phoneMade,
  ) {
    return 'Tuiles $tiles · entières $whole · du téléphone $phone (faites $phoneMade)';
  }

  @override
  String readerProbeNative(String bands, String textures, String decodes) {
    return 'Natives $bands (texture $textures) · planches décodées $decodes';
  }

  @override
  String readerProbeDecode(
    String decode,
    String decodeMax,
    String arrival,
    String arrivalMax,
  ) {
    return 'Décodage $decode ms (max $decodeMax) · arrivée $arrival ms (max $arrivalMax)';
  }

  @override
  String readerProbeMemory(
    String copy,
    String gc,
    String gcMs,
    String blocking,
    String blockingMs,
  ) {
    return 'Copie max $copy ms · GC Android $gc ($gcMs ms) · bloquants $blocking ($blockingMs ms)';
  }

  @override
  String readerProbeWaits(String drive, String fallbacks) {
    return 'Attentes de Drive $drive · repli Dart $fallbacks';
  }

  @override
  String readerProbeJumps(String corrections, String jumps, String jumped) {
    return 'Corrections $corrections · sauts $jumps ($jumped px)';
  }

  @override
  String get serverCheckDaily =>
      'Vérification quotidienne des nouveaux chapitres';

  @override
  String serverCheckDailyAt(String clock) {
    return 'Chaque jour à $clock, heure du serveur';
  }

  @override
  String get serverCheckDailyOff =>
      'Désactivé : les nouveaux chapitres ne se téléchargent qu\'à la main';

  @override
  String get serverCheckByPhone =>
      'Désactivée : les séries suivies sont vérifiées par le téléphone, comme choisi dans les Paramètres';

  @override
  String serverCheckLast(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries avec de nouveaux chapitres',
      one: '1 série avec de nouveaux chapitres',
      zero: 'aucun nouveau chapitre',
    );
    return 'Dernière vérification $when : $_temp0';
  }

  @override
  String get serverCheckTimeHelp => 'Heure de la vérification';

  @override
  String get seriesRatingInviteTitle => 'Quelle note lui donnez-vous ?';

  @override
  String get seriesRatingInviteBody =>
      'La note sert à filtrer et trier la bibliothèque et compte dans les statistiques.';

  @override
  String get seriesRatingInviteRate => 'Noter';

  @override
  String get seriesRatingInviteIgnore => 'Ignorer';

  @override
  String get seriesRatingInviteNever => 'Ne plus demander';

  @override
  String get settingsRatingInvite =>
      'Demander une note à l\'ouverture d\'une série';

  @override
  String get settingsRatingInviteNote =>
      'Les séries sans note affichent une invitation à les noter';

  @override
  String get archiveModeCard => 'Fiche seule';

  @override
  String get archiveModeCardLine =>
      'Aucun chapitre : statut, note et où tu en es';

  @override
  String get archiveModeCardHint =>
      'Enregistre la série dans la bibliothèque sans télécharger de chapitres : couverture, métadonnées, liste des chapitres et lien vers le site. Indique jusqu\'où tu es arrivé : ce chapitre et les précédents sont marqués comme lus. Les chapitres pourront être téléchargés plus tard.';

  @override
  String get archiveReachedSection => 'Arrivé jusqu\'au…';

  @override
  String get archiveReachedHint => 'Touche le dernier chapitre que tu as lu.';

  @override
  String get archiveReachedNone => 'Pas commencé';

  @override
  String get archiveChapterReached => 'arrivé ici';

  @override
  String get archiveCardServer =>
      'Les fiches sont enregistrées par le téléphone : le serveur associé ne télécharge que des chapitres.';

  @override
  String get archiveCardNotesHint => 'Une note pour toi (facultative)';

  @override
  String archiveSummaryCard(String where) {
    return 'Enregistre la fiche, aucun chapitre téléchargé · $where';
  }

  @override
  String archiveSummaryCardReached(String number, String where) {
    return 'Enregistre la fiche lue jusqu\'au $number, aucun chapitre téléchargé · $where';
  }

  @override
  String get archiveSaveCard => 'Enregistrer la fiche';

  @override
  String archiveCardQueuedSnack(String title) {
    return 'Fiche de « $title » enregistrée : la couverture et la liste des chapitres arrivent bientôt.';
  }

  @override
  String archiveCardProgress(String message) {
    return 'Fiche · $message';
  }

  @override
  String archiveJobCard(String destination) {
    return 'Fiche · $destination';
  }

  @override
  String archiveJobCardUpdate(String destination) {
    return 'Mise à jour de la fiche · $destination';
  }

  @override
  String archiveRecentCard(String when) {
    return 'Fiche · $when';
  }

  @override
  String archiveCheckCards(String names) {
    return 'nouveaux chapitres listés, non téléchargés, pour les fiches de $names';
  }

  @override
  String get seriesOpenSite => 'Ouvrir sur le site';

  @override
  String get seriesRefreshCard => 'Actualiser la fiche';

  @override
  String get seriesDownloadMore => 'Télécharger d\'autres chapitres';

  @override
  String get seriesStartDownload => 'Commencer le téléchargement';

  @override
  String get seriesStartDownloadMessage =>
      'Cette série n\'est qu\'une fiche : les chapitres sont sur le site. Téléchargez-les pour les lire ici, à partir de celui qui suit le dernier lu.';

  @override
  String get seriesReadFromSite => 'Lire depuis le site';

  @override
  String get seriesStartReadMessage =>
      'Cette série n\'est qu\'une fiche : les chapitres sont sur le site. Lisez-les depuis là-bas à mesure que les pages arrivent, ou téléchargez-les pour les avoir ici, à partir de celui qui suit le dernier lu.';

  @override
  String get seriesDownloadFromSite => 'Télécharger depuis le site';

  @override
  String get seriesDownloadFromSiteQueued => 'En file depuis le site';

  @override
  String get coverCardBadge => 'Fiche';

  @override
  String coverReached(String number) {
    return 'Arrivé au chap. $number';
  }

  @override
  String get libraryOnlyCards => 'Fiches seulement';

  @override
  String get seriesReachedTitle => 'Arrivé à';

  @override
  String get seriesReachedNone => 'Pas commencé';

  @override
  String seriesReachedChapter(String number) {
    return 'Chap. $number';
  }

  @override
  String get seriesReachedSearch => 'Chercher un chapitre';

  @override
  String get seriesReachedNumberHint => 'Numéro du chapitre';

  @override
  String get seriesReachedNumberHelp =>
      'Comme le site l\'écrit, par exemple 52. Vide pour l\'enlever.';

  @override
  String get seriesReachedBackTitle => 'Revenir en arrière ?';

  @override
  String seriesReachedBackMessage(String chapter) {
    return 'Les chapitres après « $chapter » restent marqués comme lus : pour les remettre à lire, décochez-les dans la liste des chapitres.';
  }

  @override
  String get seriesReachedBackConfirm => 'Déplacer';

  @override
  String get seriesCardEmptyTitle => 'Fiche sans chapitres';

  @override
  String get seriesCardEmptyMessage =>
      'Kagami ne télécharge pas depuis ce site, mais la fiche garde statut, note, commentaire et point de lecture.';

  @override
  String get seriesLinkSite => 'Lier à un site';

  @override
  String get seriesLinkTitle => 'Lier à un site';

  @override
  String get seriesLinkMessage =>
      'Colle le lien de la série sur un site dont Kagami sait télécharger. Statut, note, collections et point de lecture passent à la vraie série, et cette fiche est supprimée.';

  @override
  String get seriesLinkHint => 'Lien de la série';

  @override
  String get seriesLinkContinue => 'Continuer';

  @override
  String seriesLinkDone(String title) {
    return '« $title » liée : la série apparaîtra dans la bibliothèque à la fin de la tâche.';
  }

  @override
  String get seriesSwitchProvider => 'Changer de fournisseur';

  @override
  String get seriesSwitchMessage =>
      'Choisissez le fournisseur depuis lequel retélécharger la série. Chapitres, pages et métadonnées sont retéléchargés depuis celui-ci et la copie actuelle est supprimée, dans la corbeille sur Drive. Statut, note, commentaire, collections, chapitres lus et point de lecture passent à la nouvelle série, chapitre par chapitre.';

  @override
  String get seriesSwitchOther => 'Touchez pour en choisir un autre';

  @override
  String seriesSwitchSearching(String title, String site) {
    return 'Recherche de « $title » sur $site…';
  }

  @override
  String seriesSwitchNotFound(String title, String site) {
    return '« $title » est introuvable sur $site. Elle y a peut-être un autre titre : cherchez-la ci-dessous et choisissez la bonne.';
  }

  @override
  String seriesSwitchSearchHint(String site) {
    return 'Rechercher sur $site';
  }

  @override
  String seriesSwitchDone(String title, String site) {
    return '« $title » vient maintenant de $site : elle apparaîtra dans la bibliothèque à la fin de la tâche.';
  }

  @override
  String seriesSwitchMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count chapitres lus n\'existent pas sur le nouveau site et restent seulement dans l\'historique.',
      one: 'Un chapitre lu n\'existe pas sur le nouveau site et reste seulement dans l\'historique.',
    );
    return '$_temp0';
  }

  @override
  String get archiveManualAction => 'Ajouter sans lien';

  @override
  String get archiveManualUnsupported =>
      'Kagami ne sait pas télécharger depuis ce site : vous pouvez l\'enregistrer comme fiche avec un titre et un lien, mais ses chapitres ne pourront pas être téléchargés.';

  @override
  String get archiveManualUnsupportedAction => 'Enregistrer comme fiche';

  @override
  String get archiveManualTitle => 'Fiche manuelle';

  @override
  String get archiveManualTitleHint => 'Titre';

  @override
  String get archiveManualTitleRequired => 'Saisissez un titre.';

  @override
  String get archiveManualLinkHint =>
      'Lien vers la page de la série (facultatif)';

  @override
  String get archiveManualSupported =>
      'Kagami sait lire ce site : par le chemin normal, vous avez la liste des chapitres et pouvez les télécharger.';

  @override
  String get archiveManualSupportedAction => 'Utiliser le chemin normal';

  @override
  String get archiveManualNoDownload =>
      'Les chapitres de ce site ne pourront pas être téléchargés : seul le lien est conservé, avec le titre et la couverture si la page les déclare.';

  @override
  String get archiveManualReachedHint => 'Arrivé au chapitre (ex. 52)';

  @override
  String get archiveManualWhereDrive =>
      'La fiche est enregistrée sur Drive, dans le dossier de la bibliothèque.';

  @override
  String get archiveManualWherePhone =>
      'La fiche est enregistrée sur le téléphone.';

  @override
  String get archiveManualSave => 'Enregistrer la fiche';

  @override
  String archiveManualSaved(String title) {
    return 'Fiche de « $title » enregistrée.';
  }

  @override
  String archiveManualExists(String title) {
    return 'Ce lien est déjà dans la bibliothèque : « $title ».';
  }

  @override
  String get archiveManualNeedsDrive =>
      'Enregistrer la fiche sur Drive demande l\'autorisation d\'écriture.';

  @override
  String archiveManualFailed(String error) {
    return 'Impossible d\'enregistrer la fiche : $error';
  }

  @override
  String get archiveImportAction => 'Importer plusieurs liens';

  @override
  String get archiveImportTitle => 'Importer plusieurs liens';

  @override
  String get archiveImportIntro =>
      'Collez des liens : les onglets du navigateur, une liste, un JSON. Chaque manga devient une fiche dans la bibliothèque, sans télécharger de chapitres ; depuis le lien d\'un chapitre, lu jusqu\'à ce chapitre.';

  @override
  String get archiveImportHint => 'Collez ici le texte avec les liens…';

  @override
  String archiveImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liens trouvés',
      one: 'Un lien trouvé',
      zero: 'Aucun lien trouvé',
    );
    return '$_temp0';
  }

  @override
  String get archiveImportWhereDrive =>
      'Les fiches sont enregistrées sur Drive, dans le dossier de la bibliothèque.';

  @override
  String get archiveImportWherePhone =>
      'Les fiches sont enregistrées sur le téléphone.';

  @override
  String get archiveImportCollection => 'Ajouter à une collection';

  @override
  String get archiveImportCollectionNone => 'Aucune collection';

  @override
  String get archiveImportPause => 'Pause entre les liens';

  @override
  String get archiveImportPauseHint =>
      'Les séries sont lues sur le site une à la fois : une pause plus longue ménage les sites.';

  @override
  String archiveImportSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String archiveImportStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count liens',
      one: 'Importer un lien',
    );
    return '$_temp0';
  }

  @override
  String get archiveImportStop => 'Arrêter';

  @override
  String get archiveImportResume => 'Continuer';

  @override
  String get archiveImportWaiting => 'En attente';

  @override
  String get archiveImportRunning => 'En cours…';

  @override
  String get archiveImportSaved => 'Enregistrée comme fiche';

  @override
  String archiveImportSavedReached(String chapter) {
    return 'Enregistrée comme fiche · lu jusqu\'au $chapter';
  }

  @override
  String get archiveImportManual =>
      'Fiche manuelle : Kagami ne pourra pas en télécharger les chapitres';

  @override
  String archiveImportKnown(String title) {
    return 'Déjà dans la bibliothèque : « $title »';
  }

  @override
  String get archiveImportQueued => 'Déjà dans la file';

  @override
  String get archiveImportNeedsCheck => 'Le site demande une vérification';

  @override
  String get archiveImportVerify => 'Vérifier';

  @override
  String get archiveImportRetry => 'Réessayer';

  @override
  String get archiveImportCheckHint =>
      'Certains sites demandent une vérification du navigateur : touchez-en un et passez-la, les autres liens du même site repartent seuls.';

  @override
  String archiveImportProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String archiveImportCountSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fiches',
      one: '1 fiche',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountManual(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manuelles',
      one: '1 manuelle',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count déjà présents',
      one: '1 déjà présent',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à vérifier',
      one: '1 à vérifier',
    );
    return '$_temp0';
  }

  @override
  String get archiveImportLeaveTitle => 'Arrêter l\'import ?';

  @override
  String get archiveImportLeaveBody =>
      'Les fiches déjà enregistrées restent ; les liens restants ne seront pas importés.';

  @override
  String get archiveImportLeaveConfirm => 'Arrêter et quitter';

  @override
  String get shareNoLinks => 'Le texte partagé ne contient aucun lien.';

  @override
  String dataVerifyTitle(String sites) {
    return '$sites demande la vérification';
  }

  @override
  String dataVerifyText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La vérification automatique n\'a pas pu lire $count séries. Touchez pour passer la vérification.',
      one: 'La vérification automatique n\'a pas pu lire une série. Touchez pour passer la vérification.',
    );
    return '$_temp0';
  }

  @override
  String archiveGatedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries attendent la vérification',
      one: 'Une série attend la vérification',
    );
    return '$_temp0';
  }

  @override
  String archiveGatedBody(String sites) {
    return '$sites demande de cocher « Verify you are human », et le contrôle automatique ne le fait pas. Passez-la vous-même : le contrôle reprend à partir de ces séries.';
  }

  @override
  String get archiveGatedAction => 'Vérifier';

  @override
  String get archiveGatedNothing =>
      'La vérification n\'a pas été passée : les séries restent en attente.';

  @override
  String get archiveGatedChecking =>
      'Vérification passée, contrôle des séries…';

  @override
  String archiveCheckQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nouveaux chapitres pour $count séries',
      one: 'nouveaux chapitres pour une série',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoCleanup => 'Nettoyage automatique';

  @override
  String get settingsAutoCleanupRead => 'Supprimer les chapitres lus';

  @override
  String get settingsAutoCleanupReadNote =>
      'Du téléphone et de Drive, dans la corbeille, automatiquement. La progression et les chapitres lus sont conservés';

  @override
  String get settingsAutoCleanupSharedRead =>
      'Un chapitre lu depuis un partage compte comme lu : la copie dans votre Drive est aussi retirée.';

  @override
  String get settingsAutoCleanupIdle =>
      'Supprimer les chapitres des séries délaissées';

  @override
  String settingsAutoCleanupIdleNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return 'Même ceux à lire, si une série n\'a pas été lue depuis $_temp0';
  }

  @override
  String get settingsAutoCleanupPause =>
      'Mettre en pause les séries délaissées';

  @override
  String settingsAutoCleanupPauseNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return 'Les séries « en cours » passent en pause si elles n\'ont pas été lues depuis $_temp0';
  }

  @override
  String get settingsAutoCleanupIdleAfter => 'Sans lecture depuis';

  @override
  String settingsAutoCleanupDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoCleanupPhoneOnly =>
      'Sans l\'autorisation d\'écrire sur Drive, les chapitres ne sont supprimés que du téléphone';

  @override
  String homeUpdatesMore(int count) {
    return 'Plus ($count)';
  }

  @override
  String get homeUpdatesLess => 'Afficher moins';

  @override
  String get settingsHomeUpdates => 'Mises à jour sur l\'accueil';

  @override
  String get settingsHomeUpdatesShown => 'Séries affichées';

  @override
  String get settingsHomeUpdatesShownNote =>
      'Les autres apparaissent en touchant « Plus »';

  @override
  String settingsHomeUpdatesSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries',
      one: '1 série',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeUpdatesMaxPending => 'Nouveaux chapitres au maximum';

  @override
  String get settingsHomeUpdatesMaxPendingNote =>
      'Une série avec plus de chapitres à lire après le dernier lu n\'est pas une mise à jour';

  @override
  String settingsHomeUpdatesChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String get collectionPropsTitle => 'Propriétés de la collection';

  @override
  String get collectionPropsEntry => 'Propriétés';

  @override
  String get collectionsHasProps => 'A des propriétés actives';

  @override
  String get collectionPropsAutoTitle => 'Ajout automatique';

  @override
  String get collectionPropsAutoNote =>
      'Les séries qui respectent toutes les règles entrent d\'elles-mêmes. Si vous en retirez une à la main, elle ne revient pas.';

  @override
  String get collectionPropsTypes => 'Type';

  @override
  String get collectionPropsTags => 'Genres et tags (tous requis)';

  @override
  String get collectionPropsTagSearch => 'Rechercher un tag';

  @override
  String get collectionPropsShelf => 'État de lecture';

  @override
  String get collectionPropsRelease => 'Publication';

  @override
  String get collectionPropsProviders => 'Site';

  @override
  String get collectionPropsMinRating => 'Note minimale';

  @override
  String get collectionPropsFavorite => 'Favoris uniquement';

  @override
  String get collectionPropsTraitsTitle =>
      'Pour toutes les séries de la collection';

  @override
  String get collectionPropsMuted => 'Couper les nouveautés';

  @override
  String get collectionTraitHidden => 'Masquer';

  @override
  String get collectionTraitHiddenHint =>
      'Aucune notification ; les séries n\'apparaissent qu\'en ouvrant la collection';

  @override
  String get collectionPropsKeepChapters => 'Exclure du nettoyage automatique';

  @override
  String get collectionPropsNoAutoPause => 'Exclure de la pause automatique';

  @override
  String get collectionPropsNoRatingInvite => 'Ne pas demander la note';

  @override
  String get collectionPropsApply => 'Appliquer';

  @override
  String get settingsReadAhead => 'Télécharger au fil de la lecture';

  @override
  String get settingsReadAheadWindow => 'Chapitres à garder prêts';

  @override
  String get settingsReadAheadWindowNote =>
      'Combien de chapitres téléchargés restent devant celui que vous lisez, dans toutes les séries téléchargées au fil de la lecture';

  @override
  String archiveSiteBroken(String site) {
    return 'Le site $site ne fonctionne plus : il a changé et Kagami doit être mis à jour.';
  }

  @override
  String get elsewhereTitle => 'Sur d\'autres sites';

  @override
  String get elsewhereChecking => 'Recherche de la série sur d\'autres sites…';

  @override
  String elsewhereChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String elsewhereLatest(String chapter) {
    return 'Dernier : chapitre $chapter';
  }

  @override
  String elsewhereLatestAt(String chapter, String date) {
    return 'Dernier : chapitre $chapter, $date';
  }

  @override
  String elsewhereAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres d\'avance',
      one: '1 chapitre d\'avance',
    );
    return '$_temp0';
  }

  @override
  String elsewhereBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres de retard',
      one: '1 chapitre de retard',
    );
    return '$_temp0';
  }

  @override
  String get elsewhereSame => 'Même chapitre';

  @override
  String get elsewhereMissing => 'Pas ici';

  @override
  String get elsewhereBroken => 'Site hors service';

  @override
  String get elsewhereGated => 'Demande la vérification du navigateur';

  @override
  String get elsewhereError => 'N\'a pas répondu';

  @override
  String get elsewhereSwitch => 'Passer à ce site';

  @override
  String get elsewhereSiteAction => 'Où les lire ailleurs';

  @override
  String elsewhereSiteTitle(String site) {
    return 'Séries de $site';
  }

  @override
  String get elsewhereSiteEmpty =>
      'Aucune série de la bibliothèque ne vient de ce site.';

  @override
  String get elsewhereSiteUnknown => 'Pas encore cherchée ailleurs';

  @override
  String get elsewhereSiteNowhere => 'Introuvable sur d\'autres sites';

  @override
  String get elsewhereSiteOffline =>
      'On voit ce qui avait déjà été trouvé. Avec un Kagami Server relié, toutes les séries sont cherchées.';

  @override
  String get sitesTitle => 'Sites';

  @override
  String get sitesEntrySubtitle => 'Ceux inclus et ceux que tu ajoutes';

  @override
  String get sitesBuiltInSection => 'Inclus dans l\'app';

  @override
  String get sitesAddedSection => 'Ajoutés';

  @override
  String get sitesNoneAdded => 'Aucun site ajouté.';

  @override
  String get sitesNoLibrary =>
      'Il faut un dossier Drive ou du téléphone comme bibliothèque : les sites y sont enregistrés.';

  @override
  String sitesVersion(int version) {
    return 'version $version';
  }

  @override
  String sitesReplaces(String name) {
    return 'Remplace $name';
  }

  @override
  String get sitesBroken => 'Fichier abîmé';

  @override
  String get sitesUpdateNow => 'Mettre à jour maintenant';

  @override
  String get sitesUpdated => 'Site mis à jour.';

  @override
  String get sitesUpToDate => 'Rien de nouveau : le site est à jour.';

  @override
  String get sitesRemove => 'Retirer';

  @override
  String sitesRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get sitesRemoveBody =>
      'Les séries de ce site restent dans la bibliothèque, mais ne se mettent plus à jour tant que le site n\'est pas de retour.';

  @override
  String get sitesAdd => 'Ajouter un site';

  @override
  String get sitesAddHint => 'Lien du fichier ou texte collé';

  @override
  String get sitesAddCheck => 'Vérifier';

  @override
  String get sitesInvalid => 'Le fichier n\'est pas valide';

  @override
  String get sitesFetchFailed => 'Impossible de télécharger le fichier';

  @override
  String get sitesPreviewHosts => 'Demandera les pages à';

  @override
  String get sitesTryTitle => 'Essayer avant d\'installer (facultatif)';

  @override
  String get sitesTryHint => 'Une recherche ou le lien d\'une série';

  @override
  String get sitesTry => 'Essayer';

  @override
  String sitesTrySeries(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: 'un chapitre',
    );
    return '$title : $_temp0';
  }

  @override
  String sitesTryResults(int count, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats, le premier : $first',
      one: 'Un résultat : $first',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String get sitesTryFailed => 'L\'essai a échoué';

  @override
  String sitesFault(String phase, String field) {
    return 'Étape : $phase · champ : $field';
  }

  @override
  String sitesFaultPhase(String phase) {
    return 'Étape : $phase';
  }

  @override
  String get sitesInstall => 'Installer';

  @override
  String sitesInstalled(String name) {
    return '$name installé.';
  }

  @override
  String get seriesKindManga => 'Manga';

  @override
  String get seriesKindManhwa => 'Manhwa';

  @override
  String get seriesKindManhua => 'Manhua';

  @override
  String get seriesKindOther => 'Autres';

  @override
  String get collectionPropsBinding => 'Contraignante';

  @override
  String get collectionPropsBindingNote =>
      'Seules les séries qui répondent aux critères peuvent figurer dans la collection, même ajoutées à la main.';

  @override
  String collectionBindingWillRemove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count séries qui ne répondent pas aux critères quitteront la collection',
      one: 'Une série qui ne répond pas aux critères quittera la collection',
    );
    return '$_temp0';
  }

  @override
  String collectionBindingRefused(String title, String collection) {
    return '« $title » ne répond pas aux critères de « $collection »';
  }

  @override
  String collectionBindingRefusedMany(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count séries ne répondent pas',
      one: 'Une série ne répond pas',
    );
    return '$_temp0 aux critères de « $collection »';
  }

  @override
  String get collectionBindingLockTip => 'Collection contraignante';

  @override
  String get accessDurationWeek => 'Une semaine';

  @override
  String get accessDurationMonth => 'Un mois';

  @override
  String get accessDurationQuarter => 'Trois mois';

  @override
  String get accessDurationYear => 'Un an';

  @override
  String get accessDurationNever => 'Sans expiration';

  @override
  String serverUserExpires(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Expire le $dateString';
  }

  @override
  String get serverUserExpired => 'Expiré';

  @override
  String get serverUserRenew => 'Renouveler';

  @override
  String serverUserRenewTitle(String email) {
    return 'Renouveler l\'accès de $email';
  }

  @override
  String serverMyAccessExpires(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Votre accès expire le $dateString';
  }

  @override
  String get serverAccessExpired =>
      'Accès expiré : demandez à la personne qui gère le serveur de le renouveler';

  @override
  String dataServerExpiryTitle(String serverName) {
    return 'Votre accès à « $serverName » va bientôt expirer';
  }

  @override
  String dataServerExpiryText(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Expire le $dateString : demandez à la personne qui gère le serveur de le renouveler.';
  }

  @override
  String get driveShareTitle => 'Qui peut lire ma bibliothèque';

  @override
  String get driveShareEntryNote =>
      'Qui voit le dossier sur Drive, et jusqu\'à quand';

  @override
  String driveShareIntro(String folder) {
    return 'Ajoutez le compte Google de qui vous voulez : il pourra lire le dossier « $folder » sur Drive, en lecture seule, pendant la durée choisie.';
  }

  @override
  String get driveShareConsentTitle =>
      'Une autorisation de plus est nécessaire sur Drive';

  @override
  String driveShareConsentBody(String folder) {
    return 'La personne ajoutée verra tous les fichiers du dossier « $folder », pas seulement la bibliothèque. Pour gérer les partages, Google demande une autorisation de plus. Les copies de tes données de lecture présentes dans le dossier vont dans la corbeille de Drive.';
  }

  @override
  String get driveShareConsentContinue => 'Continuer';

  @override
  String get driveShareAdd => 'Partager';

  @override
  String driveShareInFolder(String name) {
    return 'Dossier « $name »';
  }

  @override
  String get driveShareFromDrive => 'Partagé depuis Drive';

  @override
  String get driveShareRemoveBody =>
      'Cette personne ne pourra plus lire le dossier.';

  @override
  String get driveShareLinkAccess =>
      'Le dossier est aussi lisible par toute personne ayant le lien ou par un domaine : cela se gère depuis Drive.';

  @override
  String get driveShareDriveSilent =>
      'Drive n\'a pas répondu : la liste peut être incomplète.';

  @override
  String get driveSharePersonalFound =>
      'Le dossier contient des copies de tes données de lecture (reading/backup, state.json, collections.json) : qui le lit peut les voir.';

  @override
  String get driveSharePersonalRemove => 'Retirer';

  @override
  String get driveSharePersonalUnchecked =>
      'Impossible de vérifier s\'il reste des copies de tes données de lecture dans le dossier.';

  @override
  String get driveShareUnavailable =>
      'Ce backend ne propose pas le partage de la bibliothèque.';

  @override
  String driveShareLoadFailed(String message) {
    return 'Impossible de lire qui a accès : $message';
  }

  @override
  String get driveShareNobody => 'Personne, pour l\'instant.';

  @override
  String driveShareAdded(String email) {
    return '$email peut lire la bibliothèque.';
  }

  @override
  String get driveShareOffline => 'Pas de connexion : rien n\'a changé.';

  @override
  String driveShareFailed(String message) {
    return 'Échec : $message';
  }

  @override
  String get driveShareSelf => 'C\'est votre propre adresse.';

  @override
  String get driveReceivedTitle => 'Bibliothèques partagées avec moi';

  @override
  String get driveReceivedEntryNote =>
      'Invitations et accès aux bibliothèques des autres';

  @override
  String driveReceivedInvite(String owner, String folder) {
    return '$owner vous a donné un accès en lecture seule à la bibliothèque « $folder ».';
  }

  @override
  String get driveReceivedAccept => 'Accepter';

  @override
  String get driveReceivedDecline => 'Refuser';

  @override
  String get driveReceivedRemove => 'Retirer';

  @override
  String driveReceivedUntil(String owner, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$owner · jusqu’au $dateString';
  }

  @override
  String driveReceivedNoLimit(String owner) {
    return '$owner · sans expiration';
  }

  @override
  String driveReceivedExpiredRow(String owner) {
    return '$owner · accès expiré';
  }

  @override
  String get driveReceivedEmpty =>
      'Aucune bibliothèque partagée avec vous pour l’instant.';

  @override
  String driveReceivedNotificationTitle(String owner) {
    return '$owner a partagé une bibliothèque avec vous';
  }

  @override
  String driveReceivedNotificationText(String folder) {
    return 'Ouvrez Kagami pour accepter « $folder ».';
  }

  @override
  String driveNoticeSharedExpired(String name) {
    return 'L’accès à la bibliothèque de $name a expiré.';
  }

  @override
  String driveNoticeSharedUnavailable(String name) {
    return 'La bibliothèque de $name ne répond pas : elle n’est peut-être plus partagée avec vous.';
  }

  @override
  String get driveNoticeSourcesUnreadable =>
      'Impossible de lire les bibliothèques partagées.';

  @override
  String get driveReceivedManage => 'Gérer';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String get sourcesEntryNote => 'Ordre de lecture et bibliothèques en plus';

  @override
  String get sourcesHelp =>
      'Les séries de toutes les sources forment une seule bibliothèque. Si une série est dans plusieurs, la première l\'emporte.';

  @override
  String get sourcesBuiltInFolder => 'Dossier du téléphone';

  @override
  String get sourcesBuiltInApp => 'Espace de l\'appli';

  @override
  String get sourcesBuiltInDrive => 'Google Drive';

  @override
  String get sourcesKindWebdav => 'WebDAV / NAS';

  @override
  String get sourcesKindSmb => 'SMB';

  @override
  String get sourcesComingSoon => 'Bientôt';

  @override
  String get sourcesStateReady => 'Prête';

  @override
  String get sourcesStateOffline => 'Hors ligne';

  @override
  String get sourcesStateNeedsAuth => 'À reconnecter';

  @override
  String sourcesStateExpired(String date) {
    return 'Expirée le $date';
  }

  @override
  String get sourcesStateMissing => 'Dossier introuvable';

  @override
  String get sourcesStateOtherAccount => 'D’un autre compte';

  @override
  String get sourcesReadOnlyBadge => 'Lecture seule';

  @override
  String sourcesOwner(String owner) {
    return 'Partagée par $owner';
  }

  @override
  String get sourcesAdd => 'Ajouter une source';

  @override
  String get sourcesWebdavFolderHint =>
      'Dossier de la bibliothèque (ex. /manga)';

  @override
  String get sourcesWebdavUserHint => 'Utilisateur';

  @override
  String get sourcesWebdavPasswordHint => 'Mot de passe';

  @override
  String get sourcesWebdavNameHint => 'Nom (facultatif, ex. NAS maison)';

  @override
  String get sourcesSmbHostHint => 'Adresse de l’ordinateur (ex. 192.168.1.10)';

  @override
  String get sourcesSmbShareHint => 'Partage (ex. manga)';

  @override
  String get sourcesSmbUserHint => 'Utilisateur (vide = invité)';

  @override
  String get sourcesSmbDomainHint => 'Domaine (facultatif)';

  @override
  String get sourcesSmbSealLabel => 'Chiffrement (SMB 3)';

  @override
  String get sourcesSmbSealNote =>
      'Hors du réseau domestique, le chiffrement est obligatoire : l’ordinateur doit parler SMB 3.';

  @override
  String get sourcesSmbPlainWarning =>
      'Sans chiffrement, le mot de passe et les fichiers circulent en clair : à réserver au réseau domestique.';

  @override
  String get sourcesHttpPrivateWarning =>
      'Adresse HTTP non chiffrée sur le réseau privé : identifiant et mot de passe circulent en clair. À réserver au Wi-Fi de la maison.';

  @override
  String get sourcesHttpPublicWarning =>
      'Adresse HTTP publique non sécurisée : le mot de passe circulerait en clair sur Internet. Hors du réseau local, utilise https://.';

  @override
  String get sourcesProbeButton => 'Tester la connexion';

  @override
  String get sourcesProbing => 'Test en cours…';

  @override
  String sourcesProbeSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Connexion réussie : $count séries trouvées.',
      one: 'Connexion réussie : 1 série trouvée.',
    );
    return '$_temp0';
  }

  @override
  String get sourcesProbeAuthFailed =>
      'Identifiants refusés : vérifie l\'utilisateur et le mot de passe.';

  @override
  String get sourcesProbeUnreachable =>
      'Injoignable : vérifie l\'adresse et la connexion.';

  @override
  String get sourcesProbeNoLibrary =>
      'Pas de bibliothèque ici : library.json manque dans le dossier.';

  @override
  String get sourcesSave => 'Enregistrer';

  @override
  String get sourcesPasswordRewriteHint =>
      'Réécris le mot de passe (vide : inchangé)';

  @override
  String get sourcesSecretNote =>
      'Le mot de passe reste sur ce téléphone : il ne va ni dans la sauvegarde ni dans le compte.';

  @override
  String get sourcesRemove => 'Retirer la source';

  @override
  String get sourcesRemoveSubtitle =>
      'Supprime la configuration, le mot de passe et le cache ; la progression de lecture reste.';

  @override
  String sourcesRemoveConfirmTitle(String name) {
    return 'Retirer « $name » ?';
  }

  @override
  String get sourcesRemoveConfirmBody =>
      'Supprime la configuration, le mot de passe et le cache de ce téléphone. La progression, les notes et l\'historique restent.';

  @override
  String get sourcesDismiss => 'Retirer';

  @override
  String get socialTitle => 'Communauté';

  @override
  String get socialSubtitleOff =>
      'Désactivée : rien de toi ne sort du téléphone';

  @override
  String get socialSubtitleOn => 'Profil, classements et notes de lecture';

  @override
  String get socialOffIntro =>
      'La Communauté est désactivée : rien ne sort de ton téléphone et l\'app ne demande rien au réseau. Ci-dessous, la fiche exacte que les autres lecteurs verraient si tu l\'activais.';

  @override
  String get socialNameLabel => 'Pseudo';

  @override
  String get socialNameHint =>
      'De 2 à 24 caractères (jamais ton adresse e-mail)';

  @override
  String get socialBioLabel => 'Présentation (facultative)';

  @override
  String get socialAudienceSection => 'Qui voit ton profil et tes posts';

  @override
  String get socialAudienceEveryone => 'Tout le monde';

  @override
  String get socialAudienceFollowing => 'Mes abonnements';

  @override
  String get socialAudienceMutual => 'Amis mutuels';

  @override
  String get socialAudienceEveryoneNote =>
      'Toute personne ayant activé la Communauté sur ce backend voit ton profil, tes posts et ton rang.';

  @override
  String get socialAudienceFollowingNote =>
      'Seules les personnes que tu suis en premier voient ton profil, tes posts et ta ligne de classement.';

  @override
  String get socialAudienceMutualNote =>
      'Seules les personnes que tu suis et qui te suivent voient ton profil et tes posts. Elles reçoivent ton pseudo pour pouvoir te suivre en retour.';

  @override
  String get socialSwitchesSection =>
      'Quoi montrer en plus des chiffres et genres';

  @override
  String get socialShowPhoto => 'Afficher la photo du compte';

  @override
  String get socialShowSeries => 'Afficher les titres les plus lus';

  @override
  String get socialShowActivity => 'Afficher l\'activité des 14 derniers jours';

  @override
  String get socialPreviewSection => 'Aperçu exact de ce qui sort';

  @override
  String get socialPreviewHiddenExcluded => 'Séries masquées exclues';

  @override
  String socialPreviewLocked(String what) {
    return '$what : non publié';
  }

  @override
  String get socialPreviewPhoto => 'Photo';

  @override
  String get socialPreviewSeries => 'Titres';

  @override
  String get socialPreviewActivity => 'Activité';

  @override
  String get socialWipeWarning =>
      'Désactiver la Communauté supprime tout ce que tu as publié : profil, posts, commentaires, mentions J\'aime, liens et messages (y compris dans les conversations des autres). Les blocages restent.';

  @override
  String get socialTurnOn => 'Activer la Communauté';

  @override
  String get socialTurnOff => 'Désactiver la Communauté et tout supprimer';

  @override
  String get socialTabBoards => 'Classements';

  @override
  String get socialTabFeed => 'Fil';

  @override
  String get socialTabPeople => 'Personnes';

  @override
  String get socialBoardWeek => 'Semaine';

  @override
  String get socialBoardMonth => 'Mois';

  @override
  String get socialBoardAllTime => 'Toujours';

  @override
  String get socialBoardStreak => 'Série';

  @override
  String get socialYouBadge => 'TOI';

  @override
  String socialChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String socialStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get socialBoardEmpty => 'Personne dans ce classement pour l\'instant';

  @override
  String get socialFeedEmptyTitle => 'Aucun post pour l\'instant';

  @override
  String get socialFeedEmptyMessage =>
      'Les notes, avis et recommandations des lecteurs apparaîtront ici.';

  @override
  String get socialPostKindNote => 'Note';

  @override
  String get socialPostKindReview => 'Avis';

  @override
  String get socialPostKindRecommendation => 'Recommandation';

  @override
  String socialSpoilerUpTo(String chapter) {
    return 'Contient des spoilers jusqu\'au chap. $chapter';
  }

  @override
  String get socialSpoilerGeneric => 'Contient des spoilers';

  @override
  String get socialSpoilerReveal => 'Touche pour afficher quand même';

  @override
  String get socialFlaggedTitle => 'Contenu signalé par plusieurs lecteurs';

  @override
  String socialFlaggedReveal(String author) {
    return 'De $author · Touche pour voir';
  }

  @override
  String get socialSearchPeopleHint => 'Rechercher par pseudo…';

  @override
  String get socialSearchNoEmailNotice =>
      'Il n\'y a pas d\'adresses e-mail ici : cherche le pseudo choisi par le lecteur.';

  @override
  String get socialPeopleFollowingSection => 'Abonnements';

  @override
  String get socialPeopleEmpty =>
      'Tu ne suis personne pour l\'instant. Cherche un pseudo ou ouvre quelqu\'un depuis les classements.';

  @override
  String get socialSearchNone => 'Personne avec ce pseudo';

  @override
  String socialAffinityLabel(int percent) {
    return '$percent % d\'affinité';
  }

  @override
  String get socialInCommonSection => 'En commun';

  @override
  String socialInCommonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titres en commun',
      one: '1 titre en commun',
    );
    return '$_temp0';
  }

  @override
  String get socialFollow => 'Suivre';

  @override
  String get socialFollowBack => 'Suivre en retour';

  @override
  String get socialFollowing => 'Abonné';

  @override
  String get socialMutual => 'Amis';

  @override
  String get socialUnavailableTitle => 'Ce backend n\'a pas la Communauté';

  @override
  String get socialUnavailableBody =>
      'Le serveur auquel le compte est lié n\'a pas les tables de la Communauté. Le reste de l\'app fonctionne normalement.';

  @override
  String get socialNeedsAccount =>
      'La Communauté nécessite un compte : connecte-toi depuis les Réglages.';

  @override
  String get socialRefusedSnack => 'L\'action n\'a pas pu être effectuée.';

  @override
  String get socialLoadError =>
      'Impossible de lire la Communauté pour l\'instant.';

  @override
  String get socialRetry => 'Réessayer';

  @override
  String get socialProfileUnavailable => 'Profil indisponible';

  @override
  String get socialProfilePrivate => 'Profil privé';

  @override
  String get socialProfileGenres => 'Genres';

  @override
  String get socialProfileActivity => '14 derniers jours';

  @override
  String get socialProfileSeriesTitles => 'Les plus lues';

  @override
  String get socialStatChapters => 'Chapitres';

  @override
  String get socialStatSeries => 'Séries';

  @override
  String get socialStatStreak => 'Série';

  @override
  String get socialWrite => 'Écrire';

  @override
  String get socialComposeTitle => 'Nouveau post';

  @override
  String get socialComposeBodyHint => 'Qu\'en penses-tu ?';

  @override
  String get socialComposeSeries => 'Série';

  @override
  String get socialComposeNoSeries => 'Aucune série';

  @override
  String get socialComposeRating => 'Note';

  @override
  String get socialComposeSpoiler => 'Contient des spoilers';

  @override
  String get socialComposeSpoilerChapter => 'Jusqu\'au chapitre (facultatif)';

  @override
  String get socialComposePublish => 'Publier';

  @override
  String get socialRefusalEmpty => 'Écris quelque chose avant de publier.';

  @override
  String get socialRefusalTooLong => 'Le texte est trop long.';

  @override
  String get socialRefusalHiddenSeries =>
      'Cette série est masquée : elle n\'est jamais citée dans la Communauté.';

  @override
  String get socialRefusalNeedsSeries =>
      'Un avis ou une recommandation parle d\'une série : choisis-la.';

  @override
  String get socialRefusalNeedsRating => 'Choisis une note de 1 à 10.';

  @override
  String socialCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Commenter',
    );
    return '$_temp0';
  }

  @override
  String get socialCommentsTitle => 'Commentaires';

  @override
  String get socialCommentsEmpty => 'Pas encore de commentaires';

  @override
  String get socialCommentHint => 'Écris un commentaire…';

  @override
  String socialReplyHint(String author) {
    return 'Répondre à $author…';
  }

  @override
  String get socialReply => 'Répondre';

  @override
  String get socialCancelReply => 'Annuler la réponse';

  @override
  String get socialSend => 'Envoyer';

  @override
  String get socialLike => 'J\'aime';

  @override
  String get socialMoreActions => 'Plus d\'actions';

  @override
  String get socialMute => 'Mettre en sourdine';

  @override
  String get socialUnmute => 'Réactiver';

  @override
  String get socialFollowersSection => 'Vous suivent';

  @override
  String get socialMutedNote =>
      'En sourdine : ses posts et commentaires sont masqués ici.';

  @override
  String get socialRemovePost => 'Retirer le post';

  @override
  String get socialRemovePostConfirm =>
      'Le post part avec ses commentaires et ses j\'aime. Un post ne se modifie pas : tu peux le réécrire.';

  @override
  String get socialRemoveComment => 'Retirer';

  @override
  String get socialUnknownReader => 'Un lecteur';

  @override
  String get socialSeriesPostsTitle => 'Dans la Communauté';

  @override
  String get socialSeriesPostsEmpty => 'Personne n\'en a encore parlé';

  @override
  String get socialSeriesTalk => 'En parler dans la Communauté';

  @override
  String socialBlockPerson(String name) {
    return 'Bloquer $name';
  }

  @override
  String get socialBlockAction => 'Bloquer';

  @override
  String get socialBlockConfirm =>
      'Aucun de vous ne verra plus le profil, les publications ni les commentaires de l\'autre, ni ne pourra lui écrire. Les liens entre vous sont supprimés. L\'autre personne ne sera pas prévenue.';

  @override
  String get socialBlockedSnack => 'Personne bloquée.';

  @override
  String get socialReport => 'Signaler';

  @override
  String get socialReportIntro =>
      'Pourquoi la signalez-vous ? La personne signalée ne le saura pas, et le signalement conserve une copie du texte.';

  @override
  String get socialReportReasonSpam => 'Spam ou publicité';

  @override
  String get socialReportReasonHarassment => 'Harcèlement ou insistance';

  @override
  String get socialReportReasonSpoiler => 'Spoiler sans avertissement';

  @override
  String get socialReportReasonInappropriate => 'Contenu inapproprié';

  @override
  String get socialReportReasonOther => 'Autre';

  @override
  String get socialReportNoteHint => 'Une note, si vous voulez (facultative)';

  @override
  String get socialReportSend => 'Envoyer';

  @override
  String get socialReportSent => 'Signalement envoyé.';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesWrite => 'Écrire';

  @override
  String get messagesEmpty =>
      'Aucune conversation. Écrivez à quelqu’un depuis son profil.';

  @override
  String get messagesThreadEmpty => 'Pas encore de message.';

  @override
  String get messagesHint => 'Écrivez un message';

  @override
  String get messagesSend => 'Envoyer';

  @override
  String get messagesUnknownPerson => 'Un lecteur';

  @override
  String get messagesDeleteTitle => 'Supprimer le message ?';

  @override
  String get messagesDeleteBody => 'Il disparaît pour vous deux.';

  @override
  String get messagesDeleteAction => 'Supprimer';

  @override
  String messagesExtensionMine(String folder) {
    return 'Vous avez demandé plus de temps pour « $folder ».';
  }

  @override
  String messagesExtensionTheirs(String name, String folder) {
    return '$name demande plus de temps pour « $folder ».';
  }

  @override
  String get messagesRenew => 'Renouveler';

  @override
  String messagesRenewed(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Partage renouvelé jusqu’au $dateString.';
  }

  @override
  String get messagesAskMore => 'Demander plus de temps';

  @override
  String get messagesAskSent => 'Demande envoyée.';

  @override
  String get privacyTitle => 'Confidentialité et Communauté';

  @override
  String get privacyEntryNote =>
      'Communauté, qui voit votre profil, messages et personnes bloquées';

  @override
  String get privacyOffNote =>
      'Tant que la Communauté est désactivée, rien ne quitte le téléphone. Les choix ci-dessous s\'appliquent dès son activation.';

  @override
  String get privacyNeedsName =>
      'Activer la Communauté demande un pseudo et un compte : choisissez le pseudo sur l\'écran qui s\'ouvre.';

  @override
  String get privacyMessagesSection => 'Qui peut m\'écrire';

  @override
  String get privacyMessagesNobody => 'Personne';

  @override
  String get privacyBlockedSection => 'Personnes bloquées';

  @override
  String get privacyBlockedEmpty => 'Vous n\'avez bloqué personne.';

  @override
  String get privacyBlockedPerson => 'Personne bloquée';

  @override
  String get privacyUnblock => 'Débloquer';

  @override
  String messageNotificationTitle(String sender) {
    return 'Nouveau message de $sender';
  }

  @override
  String driveExpiryNoticeTitle(String owner) {
    return 'La bibliothèque de $owner va bientôt expirer';
  }

  @override
  String driveExpiryNoticeText(String folder, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '« $folder » expire le $dateString. Ouvrez Kagami pour demander plus de temps.';
  }

  @override
  String get settingsBackupFolder => 'Dossier des sauvegardes';

  @override
  String settingsBackupFolderChosen(String path) {
    return 'En plus de l\'espace de l\'appli, la sauvegarde automatique va aussi dans $path';
  }

  @override
  String get settingsBackupFolderNone =>
      'Aucun : les sauvegardes restent dans l\'espace de l\'appli';

  @override
  String get settingsBackupFolderRefused =>
      'Ce dossier se trouve dans une source de la bibliothèque : la bibliothèque se partage et les sauvegardes contiennent vos données personnelles. Choisissez-en un autre.';

  @override
  String get driveShareDownloadOption => 'Peut aussi télécharger';

  @override
  String get driveShareDownloadNote =>
      'C\'est un accord entre applis, pas une protection : toute personne ayant accès au dossier peut télécharger les fichiers depuis Drive, sur le site ou avec une autre appli. Le Kagami du destinataire ne télécharge que si vous l\'autorisez ici.';

  @override
  String get driveShareRowDownload => 'télécharger aussi';

  @override
  String get driveShareRowStreaming => 'streaming seulement';

  @override
  String get driveShareDownloadAllow => 'Autoriser le téléchargement';

  @override
  String get driveShareDownloadDeny => 'Streaming seulement';

  @override
  String get driveShareDownloadUnavailable =>
      'Ce backend ne connaît pas encore l\'autorisation de téléchargement : le partage reste en streaming seulement.';

  @override
  String get driveReceivedCanDownload => 'vous pouvez lire et télécharger';

  @override
  String get driveReceivedStreamOnly =>
      'vous pouvez seulement lire en streaming';

  @override
  String get seriesArchiveOwn => 'Archiver dans mon Drive';

  @override
  String get seriesArchiveOwnSiteMissing =>
      'Le site de cette série est nécessaire : installe-le dans Réglages → Sites ; les sites de la bibliothèque d\'un autre ne s\'installent pas tout seuls.';

  @override
  String get seriesBringData => 'Apporter mes données ici';

  @override
  String get seriesBringDataPick => 'Depuis quelle série ?';

  @override
  String get seriesBringDataEmpty =>
      'Aucune autre série de la bibliothèque n\'a de données à toi à apporter.';

  @override
  String seriesBringDataBody(String from, String to, int matched) {
    String _temp0 = intl.Intl.pluralLogic(
      matched,
      locale: localeName,
      other: '# chapitres lus de même numéro',
      one: '# chapitre lu de même numéro',
    );
    return '« $from » → « $to ». Statut, note, commentaires et collections passent à la série de destination, avec $_temp0. Ils fusionnent avec ce qui existe déjà : les lectures s\'additionnent, pour le reste le plus récent l\'emporte. « $from » reste dans la bibliothèque, sans tes données.';
  }

  @override
  String seriesBringDataLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '# chapitres lus n\'ont pas de chapitre de même numéro : ils ne sont pas apportés, et leurs positions, historique et signets sont perdus.',
      one: '# chapitre lu n\'a pas de chapitre de même numéro : il n\'est pas apporté, et sa position, son historique et ses signets sont perdus.',
    );
    return '$_temp0';
  }

  @override
  String get seriesBringDataConfirm => 'Apporter les données';

  @override
  String seriesBringDataDone(String title) {
    return 'Données apportées à « $title ».';
  }

  @override
  String get seriesBringDataNoChapters =>
      'Impossible de lire les chapitres d\'une des deux séries pour le moment : réessaie dans un instant.';

  @override
  String sitesUnconfirmed(String name) {
    return '$name reste en place tant que tu ne confirmes pas';
  }

  @override
  String sitesConfirmReplace(String name) {
    return 'Remplacer $name';
  }

  @override
  String get serverLinkTrust =>
      'Celui qui gère ce serveur peut écrire dans ton Drive : l\'autorisation que Google te demande reste entre ses mains. Ne connecte qu\'un serveur de confiance.';

  @override
  String get serverErrorUpdateServer =>
      'Ce serveur doit être mis à jour : tant qu\'il n\'accepte pas les billets, ta connexion ne lui est pas envoyée.';

  @override
  String get serverErrorTicketsUnavailable =>
      'Le backend ne délivre pas de billets pour les serveurs : ta connexion n\'est pas envoyée au serveur d\'un autre.';

  @override
  String get serverErrorImpostor =>
      'Ce serveur prétend être un serveur déjà connecté à une autre adresse : rien ne lui est envoyé.';

  @override
  String get serverErrorOtherServer =>
      'Un autre serveur répond maintenant à cette adresse : reconnecte-le.';

  @override
  String get serverErrorNotOwner =>
      'Ce dossier Drive n\'est pas à toi : le serveur ne déplace rien dans la corbeille.';

  @override
  String get sitesOriginBuiltIn => 'Inclus';

  @override
  String get sitesOriginCatalog => 'Catalogue';

  @override
  String get sitesOriginUser => 'À toi';

  @override
  String get sitesCatalogBroken => 'Hors service';

  @override
  String sitesCatalogBrokenWith(String message) {
    return 'Hors service : $message';
  }

  @override
  String get sitesNeedsNewer => 'Nécessite une version plus récente de Kagami';

  @override
  String get sitesCatalogSection => 'Catalogue de sites';

  @override
  String get sitesCatalogUse => 'Utiliser le catalogue';

  @override
  String get sitesCatalogOff =>
      'Désactivé : seuls les sites inclus et les tiens comptent, et l\'appli ne fait aucune requête réseau pour cela.';

  @override
  String sitesCatalogIssue(int serial, String date) {
    return 'Édition $serial du $date';
  }

  @override
  String sitesCatalogChecked(String when) {
    return 'Dernière vérification : $when';
  }

  @override
  String get networkStillOffline =>
      'Toujours pas de connexion. Nouvel essai automatique dès le retour du réseau.';

  @override
  String get seriesChapterCachedOffline => 'En cache : s\'ouvre sans connexion';

  @override
  String get settingsStreamCacheTitle => 'Cache de la lecture depuis les sites';

  @override
  String settingsStreamCacheNote(String limit) {
    return 'Les planches lues depuis le site sont gardées jusqu\'à $limit ; ensuite le chapitre ouvert le plus anciennement est supprimé';
  }

  @override
  String get settingsStreamPrefetchTitle =>
      'Précharger aussi avec les données mobiles';

  @override
  String get settingsStreamPrefetchNote =>
      'Pour l\'instant l\'application ne distingue pas le Wi-Fi des données mobiles et précharge toujours le chapitre suivant : ce réglage agira quand elle le pourra';

  @override
  String get previewOpenSeries => 'Ouvrir la fiche';

  @override
  String previewProgress(int read, int total) {
    return '$read chapitres lus sur $total';
  }

  @override
  String previewNewChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux chapitres',
      one: '1 nouveau chapitre',
    );
    return '$_temp0';
  }

  @override
  String get previewDownloadNext => 'Télécharger le suivant';

  @override
  String previewLatestChapter(String number) {
    return 'Dernier : ch. $number';
  }

  @override
  String previewResume(String chapter) {
    return 'Reprendre · $chapter';
  }
}
