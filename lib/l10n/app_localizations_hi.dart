// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLanguageSystem => 'सिस्टम की तरह';

  @override
  String get seriesShelfNone => 'कोई स्थिति नहीं';

  @override
  String get seriesShelfPlanned => 'पढ़नी है';

  @override
  String get seriesShelfReading => 'पढ़ रहे हैं';

  @override
  String get seriesShelfPaused => 'रुकी हुई';

  @override
  String get seriesShelfCompleted => 'पूरी पढ़ी';

  @override
  String get seriesShelfDropped => 'छोड़ दी';

  @override
  String get seriesReleaseOngoing => 'जारी है';

  @override
  String get seriesReleaseCompleted => 'पूर्ण';

  @override
  String get seriesReleaseHiatus => 'अंतराल पर';

  @override
  String get seriesReleaseCancelled => 'बंद';

  @override
  String get seriesReleaseUnknown => 'स्थिति अज्ञात';

  @override
  String get seriesNotFound => 'सीरीज़ नहीं मिली।';

  @override
  String get seriesOfflineTitle => 'Drive पर अध्याय';

  @override
  String get seriesOfflineMessage =>
      'इंटरनेट के बिना इस सीरीज़ के अध्यायों की सूची नहीं दिखती। नेटवर्क आते ही यह अपने आप दिख जाएगी।';

  @override
  String get seriesNoIndexTitle => 'कोई इंडेक्स नहीं';

  @override
  String get seriesNoIndexMessage =>
      'इस सीरीज़ में index.json नहीं है: इसे लिखने वाले आर्काइवर से इंडेक्स फिर से बनवाने होंगे।';

  @override
  String get seriesNoChaptersTitle => 'कोई अध्याय नहीं';

  @override
  String get seriesNoChaptersMessage =>
      'चुनी गई खोज और फ़िल्टर से कोई अध्याय मेल नहीं खाता।';

  @override
  String seriesDownloadAllTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय डाउनलोड करें?',
      one: 'एक अध्याय डाउनलोड करें?',
    );
    return '$_temp0';
  }

  @override
  String get seriesDownloadAllMessage =>
      'जो सभी अध्याय अभी Drive से पढ़े जाते हैं, वे फ़ोन में आ जाएँगे और इंटरनेट के बिना भी पढ़े जा सकेंगे।';

  @override
  String get seriesDownload => 'डाउनलोड';

  @override
  String seriesCleanupRemote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पढ़े हुए अध्याय अब भी Drive पर हैं',
      one: 'एक पढ़ा हुआ अध्याय अब भी Drive पर है',
    );
    return '$_temp0';
  }

  @override
  String seriesCleanupLocal(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पढ़े हुए अध्याय $size लेते हैं',
      one: 'एक पढ़ा हुआ अध्याय $size लेता है',
    );
    return '$_temp0';
  }

  @override
  String seriesDownloadFailed(String error) {
    return 'डाउनलोड नहीं हो सका: $error। दोबारा कोशिश करें';
  }

  @override
  String get seriesDownloadWaiting =>
      'नेटवर्क का इंतज़ार: अपने आप फिर शुरू होगा। रद्द करें';

  @override
  String get seriesDownloadQueued => 'कतार में है। रद्द करें';

  @override
  String get seriesDownloadCancel => 'डाउनलोड रद्द करें';

  @override
  String get seriesPlaceLocal => 'फ़ोन पर';

  @override
  String get seriesPlaceDrive => 'Drive पर';

  @override
  String get seriesPlaceMixed => 'फ़ोन और Drive';

  @override
  String get seriesMuteTooltipOn => 'नए अध्यायों की सूचनाएँ म्यूट हैं';

  @override
  String get seriesMuteTooltipOff => 'नए अध्यायों की सूचनाएँ चालू हैं';

  @override
  String get seriesMuteUnmuted => 'नए अध्यायों की सूचनाएँ फिर चालू कर दी गईं।';

  @override
  String get seriesMuteMuted => 'नए अध्यायों की सूचनाएँ म्यूट कर दी गईं।';

  @override
  String seriesWaitingChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'डाउनलोड किया गया सब पढ़ लिया: $count बिना पढ़े अध्याय अभी नहीं आए हैं।',
      one: 'डाउनलोड किया गया सब पढ़ लिया: एक बिना पढ़ा अध्याय अभी नहीं आया है।',
    );
    return '$_temp0';
  }

  @override
  String seriesWaitingQueued(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'डाउनलोड किया गया सब पढ़ लिया: $count अध्याय पढ़ने बाकी हैं, अगले कतार में हैं।',
      one: 'डाउनलोड किया गया सब पढ़ लिया: अगला अध्याय कतार में है।',
    );
    return '$_temp0';
  }

  @override
  String get seriesFetchNext => 'अगले डाउनलोड करें';

  @override
  String get seriesCaughtUpAll => 'पूरी पढ़ ली।';

  @override
  String get seriesResumeToContinue => 'आगे पढ़ें';

  @override
  String get seriesResumeToStart => 'शुरू करें';

  @override
  String get seriesResumeHalfway => 'बीच में छोड़ा';

  @override
  String seriesResumePage(int page, int total) {
    return 'पेज $page / $total';
  }

  @override
  String get seriesContinue => 'आगे पढ़ें';

  @override
  String get seriesStart => 'शुरू करें';

  @override
  String get seriesResume => 'फिर शुरू करें';

  @override
  String get seriesNextChapter => 'अगला अध्याय';

  @override
  String get seriesFigureChapters => 'अध्याय';

  @override
  String get seriesFigureRead => 'पढ़े';

  @override
  String get seriesFigureProgress => 'प्रगति';

  @override
  String get seriesFigureRating => 'रेटिंग';

  @override
  String get seriesMyShelf => 'मेरी शेल्फ़';

  @override
  String get seriesFavoriteOn => 'पसंदीदा';

  @override
  String get seriesFavoriteOff => 'पसंदीदा';

  @override
  String get seriesRatingButton => 'रेटिंग';

  @override
  String seriesRatingOutOfTen(int rating) {
    return '$rating/10';
  }

  @override
  String get seriesCollections => 'कलेक्शन';

  @override
  String get seriesNotes => 'नोट्स';

  @override
  String get seriesRatingSheetTitle => 'आप इसे क्या रेटिंग देंगे?';

  @override
  String get seriesNotesHint => 'कहाँ रुके थे, आपको कैसी लगी…';

  @override
  String get seriesSave => 'सहेजें';

  @override
  String get seriesRatingWord1 => 'बेकार';

  @override
  String get seriesRatingWord2 => 'खराब';

  @override
  String get seriesRatingWord3 => 'कमज़ोर';

  @override
  String get seriesRatingWord4 => 'साधारण';

  @override
  String get seriesRatingWord5 => 'ठीक-ठाक';

  @override
  String get seriesRatingWord6 => 'अच्छी-सी';

  @override
  String get seriesRatingWord7 => 'अच्छी';

  @override
  String get seriesRatingWord8 => 'बहुत अच्छी';

  @override
  String get seriesRatingWord9 => 'शानदार';

  @override
  String get seriesRatingWord10 => 'उत्कृष्ट कृति';

  @override
  String get seriesRatingNone => 'रेटिंग नहीं';

  @override
  String get seriesRatingHint => 'टैप करें या स्वाइप करें';

  @override
  String seriesRatingBefore(int rating) {
    return 'पहले: $rating';
  }

  @override
  String get seriesRatingRemove => 'हटाएँ';

  @override
  String get seriesRatingSave => 'रेटिंग सहेजें';

  @override
  String get seriesSynopsis => 'सारांश';

  @override
  String get seriesGenres => 'शैलियाँ';

  @override
  String get seriesTags => 'टैग';

  @override
  String get seriesCreators => 'रचनाकार';

  @override
  String seriesMoreTags(int count) {
    return '$count और';
  }

  @override
  String get seriesPaceToRead => 'पढ़नी बाकी';

  @override
  String seriesPaceCaption(int chapters, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      chapters,
      locale: localeName,
      other: '$chapters अध्याय',
      one: 'एक अध्याय',
    );
    String _temp1 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages पेज',
      one: 'एक पेज',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get seriesPaceNext => 'अगला अध्याय';

  @override
  String get seriesPaceNextCaption => 'पिछले अध्यायों की गति के अनुसार';

  @override
  String seriesDurationMinutes(int count) {
    return '$count मिनट';
  }

  @override
  String seriesDurationHours(int count) {
    return '$count घंटे';
  }

  @override
  String seriesDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get seriesWhenLate => 'देरी से';

  @override
  String get seriesWhenExpected => 'अपेक्षित';

  @override
  String get seriesWhenToday => 'आज';

  @override
  String get seriesWhenTomorrow => 'कल';

  @override
  String seriesWhenInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन में',
      one: '1 दिन में',
    );
    return '$_temp0';
  }

  @override
  String seriesWhenInWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सप्ताह में',
      one: '1 सप्ताह में',
    );
    return '$_temp0';
  }

  @override
  String get seriesShowLess => 'कम दिखाएँ';

  @override
  String get seriesShowMore => 'पूरा पढ़ें';

  @override
  String get seriesChaptersTitle => 'अध्याय';

  @override
  String seriesChaptersOf(int total) {
    return 'कुल $total';
  }

  @override
  String get seriesSearchChapter => 'अध्याय खोजें…';

  @override
  String get seriesSortNewest => 'सबसे नया पहले';

  @override
  String get seriesSortOldest => 'सबसे पुराना पहले';

  @override
  String get seriesMarkAll => 'सभी चिह्नित करें';

  @override
  String get seriesDownloadFromDrive => 'Drive से डाउनलोड करें';

  @override
  String get seriesFreeSpace => 'जगह खाली करें';

  @override
  String get seriesFilterUnread => 'पढ़ने बाकी';

  @override
  String get seriesFilterDownloaded => 'डाउनलोड किए';

  @override
  String get seriesFilterAll => 'सभी';

  @override
  String seriesSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चुने गए',
      one: '1 चुना गया',
    );
    return '$_temp0';
  }

  @override
  String get seriesMarkReadMany => 'पढ़ा हुआ चिह्नित करें';

  @override
  String get seriesMarkUnread => 'अनपढ़ा चिह्नित करें';

  @override
  String get seriesMarkRead => 'पढ़ा हुआ चिह्नित करें';

  @override
  String get seriesMarkReadThrough => 'यहाँ तक पढ़ा हुआ चिह्नित करें';

  @override
  String get seriesSimilar => 'मिलती-जुलती सीरीज़';

  @override
  String get seriesChapterNotDownloaded => 'डाउनलोड नहीं हुआ';

  @override
  String get seriesChapterUnlisted => 'अब साइट पर नहीं';

  @override
  String seriesChapterPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पेज',
      one: '1 पेज',
    );
    return '$_temp0';
  }

  @override
  String get seriesDownloadToPhone => 'फ़ोन में डाउनलोड करें';

  @override
  String get readerSeriesUnavailable => 'सीरीज़ उपलब्ध नहीं है।';

  @override
  String get readerNoPagesIndex =>
      'इस सीरीज़ में pages.json नहीं है: इसे लिखने वाले आर्काइवर से इंडेक्स फिर से बनवाने होंगे।';

  @override
  String get readerSeriesOffline =>
      'इंटरनेट के बिना यह सीरीज़ नहीं खुल सकती: इसके पेजों की सूची Drive पर है। नेटवर्क आते ही यह खुल जाएगी।';

  @override
  String get readerChapterNotOnPhone =>
      'यह अध्याय अभी फ़ोन में नहीं है। सिंक अधूरा हो सकता है: बाद में दोबारा कोशिश करें।';

  @override
  String get readerChapterNoPages => 'इस अध्याय में पढ़ने लायक पेज नहीं हैं।';

  @override
  String get readerPagesNotOnPhone =>
      'इस अध्याय के पेज अभी फ़ोन में नहीं हैं। इंडेक्स उनकी सूची देता है, पर फ़ाइलें नहीं आईं: उन्हें सिंक किया गया फ़ोल्डर लाएगा।';

  @override
  String get readerMarkEarlierTitle => 'पिछले अध्याय पढ़े हुए चिह्नित करें?';

  @override
  String readerMarkEarlierBody(int count, String chapter) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'आपने $chapter पूरा पढ़ लिया। पिछले $count अध्याय अब भी अनपढ़े दिख रहे हैं: अगर आप उन्हें कहीं और पढ़ चुके हैं, तो उन्हें एक साथ पढ़ा हुआ चिह्नित कर दें।',
      one:
          'आपने $chapter पूरा पढ़ लिया। पिछला अध्याय अब भी अनपढ़ा दिख रहा है: अगर आप उसे कहीं और पढ़ चुके हैं, तो उसे पढ़ा हुआ चिह्नित कर दें।',
    );
    return '$_temp0';
  }

  @override
  String readerMarkEarlierConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सभी $count पढ़े हुए चिह्नित करें',
      one: 'पिछला पढ़ा हुआ चिह्नित करें',
    );
    return '$_temp0';
  }

  @override
  String get readerMarkEarlierDecline => 'अनपढ़े रहने दें';

  @override
  String readerBookmarkAdded(int page) {
    return 'पेज $page सहेजा गया';
  }

  @override
  String get readerChapters => 'अध्याय';

  @override
  String get readerBookmarks => 'सहेजे हुए पेज';

  @override
  String get readerNoBookmarks => 'कोई पेज सहेजा नहीं गया';

  @override
  String get readerNoBookmarksHint =>
      'बुकमार्क किसी एक पेज की जगह याद रखता है; अध्याय में आपकी जगह तो पढ़ाई दोबारा शुरू करने की सुविधा पहले से याद रखती है।';

  @override
  String readerBookmarkPage(int page) {
    return 'पेज $page';
  }

  @override
  String get readerBookmarkRemove => 'हटाएँ';

  @override
  String get readerToTop => 'ऊपर जाएँ';

  @override
  String get readerPageNotFromDrive => 'पेज Drive से नहीं आया';

  @override
  String get readerPageUnreadable => 'पेज पढ़ा नहीं जा सकता';

  @override
  String get readerPageNotSynced => 'पेज सिंक नहीं हुआ';

  @override
  String get readerPageNotDownloaded => 'पेज अभी डाउनलोड नहीं हुआ';

  @override
  String get readerPageOfflineHint =>
      'इंटरनेट नहीं है। नेटवर्क आते ही यह अपने आप आ जाएगा।';

  @override
  String get readerRetryNow => 'अभी दोबारा कोशिश करें';

  @override
  String get readerLastChapterOnPhone => 'फ़ोन में यही आख़िरी अध्याय है।';

  @override
  String get readerNextChapter => 'अगला अध्याय';

  @override
  String get readerContinue => 'आगे पढ़ें';

  @override
  String get readerBookmarkThisPage => 'यह पेज सहेजें';

  @override
  String get readerHowToRead => 'पढ़ने का तरीका';

  @override
  String get readerPreviousChapter => 'पिछला अध्याय';

  @override
  String get readerNextChapterTooltip => 'अगला अध्याय';

  @override
  String get readerSearchChapter => 'अध्याय खोजें…';

  @override
  String get readerNewestFirst => 'सबसे नया पहले';

  @override
  String get readerOldestFirst => 'सबसे पुराना पहले';

  @override
  String readerReadingNow(String current, int total) {
    return 'अभी पढ़ रहे हैं: $current / $total अध्याय';
  }

  @override
  String get readerMode => 'पढ़ने का मोड';

  @override
  String get readerModeStrip => 'पट्टी';

  @override
  String get readerModePage => 'पेज';

  @override
  String get readerDirection => 'पढ़ने की दिशा';

  @override
  String get readerDirectionLtr => 'बाएँ → दाएँ';

  @override
  String get readerDirectionRtl => 'दाएँ → बाएँ';

  @override
  String get readerFit => 'फ़िट';

  @override
  String get readerBackground => 'पृष्ठभूमि';

  @override
  String get readerBrightness => 'चमक';

  @override
  String get readerAutoScroll => 'ऑटो स्क्रोल';

  @override
  String get readerAutoScrollOff => 'बंद';

  @override
  String readerAutoScrollRate(int rate) {
    return '$rate पेज/मिनट';
  }

  @override
  String get readerShowPageNumber => 'पेज नंबर';

  @override
  String get readerShowProgress => 'प्रगति पट्टी';

  @override
  String get readerShowScrollTop => 'ऊपर जाने का बटन';

  @override
  String get readerKeepAwake => 'स्क्रीन चालू रखें';

  @override
  String get readerDoublePage => 'दो पेज साथ-साथ';

  @override
  String get readerLockRotation => 'रोटेशन लॉक करें';

  @override
  String get archiveTitle => 'मांगा डाउनलोड करें';

  @override
  String get archiveIntro =>
      'समर्थित साइटों पर शीर्षक खोजें, या किसी सीरीज़ या उसके किसी अध्याय का लिंक पेस्ट करें: Kagami उसे साइट से मेटाडेटा, कवर और अध्यायों की पूरी सूची के साथ लाइब्रेरी में डाउनलोड कर देता है। या बिना अध्यायों के सिर्फ़ उसका कार्ड सहेज लेता है।';

  @override
  String get archiveSearchHint => 'शीर्षक से मांगा खोजें';

  @override
  String get archiveFilterOngoing => 'जारी';

  @override
  String get archiveFilterCompleted => 'पूर्ण';

  @override
  String get archiveFilterNotInLibrary => 'लाइब्रेरी में नहीं';

  @override
  String get archiveInLibrary => 'लाइब्रेरी में';

  @override
  String archiveResultsFiltered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परिणाम, फ़िल्टर से छिपे',
      one: '1 परिणाम, फ़िल्टर से छिपा',
    );
    return '$_temp0';
  }

  @override
  String get archiveClear => 'मिटाएँ';

  @override
  String get archivePaste => 'पेस्ट करें';

  @override
  String get archiveReading => 'सीरीज़ पढ़ी जा रही है…';

  @override
  String get archiveVerify => 'सीरीज़ जाँचें';

  @override
  String archiveSeriesSummary(String site, int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$site · $_temp0 · $status';
  }

  @override
  String get archiveWhatSection => 'क्या डाउनलोड करना है';

  @override
  String get archiveModeAll => 'पूरी';

  @override
  String get archiveModeFrom => 'अध्याय से';

  @override
  String get archiveModePick => 'चुने हुए';

  @override
  String get archiveModeAllHint =>
      'सभी अध्याय। बाद में दोबारा करने पर सिर्फ़ नए या खराब अध्याय आते हैं।';

  @override
  String get archiveModeFromHint =>
      'चुने हुए अध्याय से आगे के सभी: पिछले अध्याय सीरीज़ की सूची में डाउनलोड न हुए के रूप में रहते हैं।';

  @override
  String get archiveModePickHint =>
      'सिर्फ़ वे अध्याय जिन्हें आपने छुआ। बाकी सूची में रहते हैं, डाउनलोड नहीं होते।';

  @override
  String get archiveChooseTitle => 'क्या डाउनलोड करें';

  @override
  String get archiveModeAhead => 'पढ़ते-पढ़ते';

  @override
  String get archiveModeAllLine => 'हर चैप्टर, एक बार';

  @override
  String archiveModeAheadLine(int count) {
    return '$count तैयार, फिर हर पढ़े चैप्टर पर एक';
  }

  @override
  String get archiveModeFromLine => 'एक चैप्टर से आख़िरी तक';

  @override
  String get archiveModePickLine => 'सिर्फ़ जिन्हें आप छूएँ';

  @override
  String archiveModeAheadHint(int count) {
    return 'चुने गए चैप्टर से $count डाउनलोड करता है। हर पढ़ा गया चैप्टर एक नया लाता है, ताकि सीरीज़ के अंत तक आपके पास हमेशा $count पढ़ने को रहें; साइट नए चैप्टर डाले तो वे भी ऐसे ही आते हैं।';
  }

  @override
  String get archiveModeAheadUnavailable =>
      'इस साइट के साथ संभव नहीं: यह हर बार ब्राउज़र जाँच माँगती है, और फ़ोन अकेले उसे पार नहीं कर सकता।';

  @override
  String get archiveModeAheadServer =>
      'जुड़ा सर्वर अभी “पढ़ते-पढ़ते” डाउनलोड नहीं कर सकता: नया संस्करण आने के एक घंटे के भीतर वह ख़ुद अपडेट हो जाता है।';

  @override
  String get archiveChapterSearch => 'नंबर या शीर्षक से खोजें';

  @override
  String get archiveNewestFirst => 'नए पहले';

  @override
  String get archiveOldestFirst => 'पहले चैप्टर से';

  @override
  String get archiveChooseStart => 'जिस चैप्टर से शुरू करना है उसे छुएँ।';

  @override
  String get archiveSelectMissing => 'जो नहीं हैं';

  @override
  String get archiveRangeHint =>
      'किसी चैप्टर को देर तक दबाएँ ताकि उसके और आख़िरी छुए चैप्टर के बीच के सभी चुने जाएँ।';

  @override
  String get archivePickNone => 'कोई चैप्टर नहीं चुना';

  @override
  String archiveSummaryChapters(int count, String where) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैप्टर',
      one: '1 चैप्टर',
    );
    return '$_temp0 · $where';
  }

  @override
  String archiveSummaryAhead(int count, String where) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अभी $count चैप्टर',
      one: 'अभी 1 चैप्टर',
    );
    return '$_temp0, फिर हर पढ़े चैप्टर पर एक · $where';
  }

  @override
  String archiveDownloadAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैप्टर डाउनलोड करें, फिर पढ़ते-पढ़ते',
      one: '1 चैप्टर डाउनलोड करें, फिर पढ़ते-पढ़ते',
    );
    return '$_temp0';
  }

  @override
  String archiveInLibraryCount(int archived, int total) {
    return 'लाइब्रेरी में: $total में से $archived';
  }

  @override
  String get archiveChapterInLibrary => 'लाइब्रेरी में';

  @override
  String get archiveChapterStart => 'यहाँ से शुरू';

  @override
  String get archiveChapterLater => 'पढ़ने पर आएगा';

  @override
  String get archiveAdvanced => 'उन्नत';

  @override
  String archiveAdvancedLine(String pause) {
    return 'अनुरोधों के बीच विराम: $pause';
  }

  @override
  String get archiveReopen => 'चुनें क्या डाउनलोड करना है';

  @override
  String get archiveSelectAll => 'सभी';

  @override
  String get archiveSelectNone => 'कोई नहीं';

  @override
  String get archiveWhereSection => 'कहाँ';

  @override
  String get archiveWhereServer => 'सर्वर';

  @override
  String get archiveWhereDrive => 'Drive';

  @override
  String get archiveWhereDriveAndPhone => 'Drive और फ़ोन';

  @override
  String get archiveWherePhone => 'फ़ोन';

  @override
  String get archiveWhereDriveHint =>
      'लाइब्रेरी के Drive फ़ोल्डर में। पेज फ़ोन से होकर गुज़रते हैं और Drive पर पहुँचते ही फ़ोन से हट जाते हैं: उन्हें स्ट्रीमिंग से पढ़ें, या बाद में डाउनलोड करें।';

  @override
  String get archiveWhereDriveAndPhoneHint =>
      'लाइब्रेरी के Drive फ़ोल्डर में, और अध्याय फ़ोन पर भी रहते हैं ताकि इंटरनेट के बिना पढ़े जा सकें।';

  @override
  String get archiveWherePhoneHint =>
      'फ़ोन में, मांगा फ़ोल्डर या ऐप की जगह में। Drive जोड़ने पर सीधे वहीं डाउनलोड किया जा सकता है।';

  @override
  String archiveServerHint(String name, String folder, String other) {
    String _temp0 = intl.Intl.selectLogic(other, {
      'other': ' ध्यान दें: यह वह फ़ोल्डर नहीं है जिसे ऐप पढ़ता है।',
      'same': '',
    });
    return 'इसे «$name» डाउनलोड करता है और Drive पर «$folder» में अपलोड करता है, फ़ोन बंद होने पर भी। जारी सीरीज़ को सर्वर ट्रैक करता है।$_temp0';
  }

  @override
  String get archiveDelaySection => 'अनुरोधों के बीच विराम';

  @override
  String get archiveDelayNone => 'कोई नहीं';

  @override
  String archiveDelaySeconds(String seconds) {
    return '$seconds सेकंड';
  }

  @override
  String get archiveDelayHint =>
      'साइटों को लगातार डाउनलोड करने वाले पसंद नहीं आते: छोटा विराम ब्लॉक होने से बचाता है।';

  @override
  String get archiveDownloadAll => 'पूरी सीरीज़ डाउनलोड करें';

  @override
  String archiveDownloadPicked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय डाउनलोड करें',
      one: '1 अध्याय डाउनलोड करें',
    );
    return '$_temp0';
  }

  @override
  String get archiveResults => 'परिणाम';

  @override
  String archiveNoResults(String site) {
    return '$site पर कोई नतीजा नहीं।';
  }

  @override
  String archiveChaptersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0';
  }

  @override
  String archiveLatestChapter(String number) {
    return 'नवीनतम: अध्याय $number';
  }

  @override
  String archiveVerifySite(String site) {
    return '$site की जाँच करें';
  }

  @override
  String get archiveVerifySiteHint =>
      'साइट जानना चाहती है कि आप इंसान हैं: टैप करने पर जाँच खुलती है, फिर वहीं खोज भी की जाती है';

  @override
  String get archiveStatusOngoing => 'जारी है';

  @override
  String get archiveStatusCompleted => 'पूर्ण';

  @override
  String get archiveStatusHiatus => 'अंतराल पर';

  @override
  String get archiveStatusCancelled => 'बंद';

  @override
  String get archiveStatusUnknown => 'स्थिति अज्ञात';

  @override
  String get archiveErrChallenge =>
      'साइट एक जाँच माँग रही है जो यहाँ से नहीं हो सकती।';

  @override
  String get archiveErrOffline => 'इंटरनेट नहीं है: साइट जवाब नहीं दे रही।';

  @override
  String get archiveErrVerifyIncomplete => 'साइट की जाँच पूरी नहीं हुई।';

  @override
  String archiveQueuedSnack(String title) {
    return '«$title» कतार में है। स्क्रीन बंद होने पर भी जारी रहेगा।';
  }

  @override
  String archiveQueuedServerSnack(String title, String server) {
    return '«$title» «$server» पर कतार में है। फ़ोन बंद भी हो सकता है।';
  }

  @override
  String get archiveServerFallbackName => 'सर्वर';

  @override
  String get archiveDownloads => 'डाउनलोड';

  @override
  String get archiveClearHistory => 'साफ़ करें';

  @override
  String get archiveQueueStopped => 'कतार रुकी है';

  @override
  String get archiveQueueResumeHint =>
      'अपने आप फिर शुरू होगी; टैप करने पर अभी शुरू हो जाएगी';

  @override
  String archiveJobAutomatic(String destination) {
    return 'नए अध्याय · $destination';
  }

  @override
  String archiveJobQueued(String destination) {
    return 'कतार में · $destination';
  }

  @override
  String get archiveRemoveFromQueue => 'कतार से हटाएँ';

  @override
  String archiveHistoryLine(String when, String message) {
    return '$when · $message';
  }

  @override
  String get archiveRecent => 'हाल में डाउनलोड की गईं';

  @override
  String archiveRecentAll(int count) {
    return 'सभी ($count)';
  }

  @override
  String get archiveRecentFailed => 'विफल';

  @override
  String get archiveFollowedTitle => 'फ़ॉलो की गई सीरीज़';

  @override
  String archiveFollowedProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पर ध्यान दें',
      one: '1 पर ध्यान दें',
    );
    return '$_temp0';
  }

  @override
  String archiveRecentLineRuns(String when, int runs, String message) {
    return '$when · $runs डाउनलोड · $message';
  }

  @override
  String get archiveRetry => 'फिर कोशिश करें';

  @override
  String archiveJobAhead(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैप्टर',
      one: '1 चैप्टर',
    );
    return 'पढ़ते-पढ़ते: $_temp0 · $destination';
  }

  @override
  String get archiveSites => 'समर्थित साइटें';

  @override
  String get archiveMoreSites =>
      'और साइटें आने वाली हैं: नए प्रोवाइडर का समर्थन आगामी अपडेट के साथ आएगा।';

  @override
  String archiveLinkCopied(String url) {
    return '$url क्लिपबोर्ड पर कॉपी हो गया।';
  }

  @override
  String get archiveTracked => 'जारी सीरीज़';

  @override
  String get archiveTrackedIntro =>
      'लाइब्रेरी की सभी चालू सीरीज़ रोज़ फिर से जाँची जाती हैं, चाहे यहाँ से डाउनलोड हुई हों या किसी और तरीके से, सिवाय उनके जिन्हें आपने फ़ॉलो करना बंद किया है: सिर्फ़ नए अध्याय आते हैं। साइट से किसी सीरीज़ को फिर डाउनलोड करने पर वह फिर फ़ॉलो होने लगती है।';

  @override
  String get archiveTrackedByServer =>
      'फ़ॉलो की गई सीरीज़ सर्वर जाँचता है, जैसा सेटिंग (“कौन डाउनलोड और जाँच करता है”) में चुना गया है। फ़ोन जिन्हें फ़ॉलो कर रहा था, वे फ़ोन पर लौटने तक रुकी रहती हैं।';

  @override
  String get archiveCheckDaily => 'रोज़ जाँच';

  @override
  String archiveCheckAt(String time) {
    return '$time बजे, ऐप बंद होने पर भी';
  }

  @override
  String get archiveCheckTime => 'समय';

  @override
  String get archiveCheckTimeHelp => 'जाँच का समय';

  @override
  String get archiveWifiOnly => 'सिर्फ़ Wi-Fi पर';

  @override
  String get archiveWifiOnlyOn =>
      'ऐसे नेटवर्क का इंतज़ार करता है जिसका डेटा के हिसाब से पैसा न लगे';

  @override
  String get archiveWifiOnlyOff => 'मोबाइल डेटा पर भी';

  @override
  String get archiveCheckNow => 'अभी जाँचें';

  @override
  String get archiveRepair => 'संग्रहीत सीरीज़ ठीक करें';

  @override
  String get archiveRepairHint =>
      'हर सीरीज़ को उसकी साइट से दोबारा पढ़ता है और शीर्षक, कवर और चैप्टर ठीक करता है';

  @override
  String get archiveRepairAll => 'पूरी लाइब्रेरी';

  @override
  String archiveRepairSite(String site) {
    return 'केवल $site की सीरीज़';
  }

  @override
  String get archiveRepairSeries => 'सीरीज़ ठीक करें';

  @override
  String archiveRepairRunning(int done, int total, String title) {
    return '$total में से $done ठीक हो रही है: $title';
  }

  @override
  String get archiveRepairQueued =>
      'सर्वर पर मरम्मत शुरू हुई: नतीजे इतिहास में दिखेंगे।';

  @override
  String archiveRepairFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ ठीक हुईं।',
      one: '1 सीरीज़ ठीक हुई।',
      zero: 'ठीक करने के लिए कोई सीरीज़ नहीं।',
    );
    return '$_temp0';
  }

  @override
  String get archiveRepairNoLibrary =>
      'ठीक करने के लिए कोई लाइब्रेरी नहीं है: Drive या फ़ोन का फ़ोल्डर चुनें।';

  @override
  String get archiveRepairNoServer =>
      'सर्वर अभी सीरीज़ ठीक करना नहीं जानता: उसे अपडेट करना होगा।';

  @override
  String archiveRepairFailed(String error) {
    return 'मरम्मत विफल रही: $error';
  }

  @override
  String get archiveRepairPagesDone => 'सीरीज़ ठीक हो गई।';

  @override
  String get archiveRepairPagesNone =>
      'सर्वर को लाइब्रेरी में यह सीरीज़ नहीं मिली।';

  @override
  String get archiveRepairNoVerification =>
      'सत्यापन पूरा नहीं हुआ, इसलिए सीरीज़ ठीक नहीं की गई।';

  @override
  String get archiveRepairBusy =>
      'फ़ोन पहले से मरम्मत या डाउनलोड कर रहा है: थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String archiveRepairRecovered(String site) {
    return '$site फिर से चल रही है: उसकी सीरीज़ ठीक करें';
  }

  @override
  String get archiveRepairRecoveredAction => 'ठीक करें';

  @override
  String get archiveRepairDismiss => 'अनदेखा करें';

  @override
  String get archiveRepairNothing => 'ठीक करने को कुछ नहीं';

  @override
  String get archiveRepairAdopted => 'नई कुंजी अपनाई गई';

  @override
  String get archiveRepairRetitled => 'शीर्षक अपडेट हुआ';

  @override
  String get archiveRepairCover => 'कवर अपडेट हुआ';

  @override
  String archiveRepairAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नए चैप्टर',
      one: '1 नया चैप्टर',
    );
    return '$_temp0';
  }

  @override
  String archiveRepairUnlisted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैप्टर अब सूची में नहीं',
      one: '1 चैप्टर अब सूची में नहीं',
    );
    return '$_temp0';
  }

  @override
  String archiveRepairError(String error) {
    return 'ठीक नहीं हुई: $error';
  }

  @override
  String get archiveNoTracked => 'अभी कोई सीरीज़ ट्रैक नहीं हो रही';

  @override
  String archiveTrackedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ ट्रैक हो रही हैं',
      one: '1 सीरीज़ ट्रैक हो रही है',
    );
    return '$_temp0';
  }

  @override
  String archiveTrackedLine(int count, String destination) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय ज्ञात',
      one: '1 अध्याय ज्ञात',
    );
    return '$_temp0 · $destination';
  }

  @override
  String archiveTrackedLineChecked(int count, String destination, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय ज्ञात',
      one: '1 अध्याय ज्ञात',
    );
    return '$_temp0 · $destination · जाँच: $when';
  }

  @override
  String archiveTrackedAhead(int count, String destination) {
    return 'पढ़ते-पढ़ते, $count पढ़ने को तैयार · $destination';
  }

  @override
  String get archiveStopFollowing => 'ट्रैक करना बंद करें';

  @override
  String archiveCheckQueued(String names) {
    return '$names के नए अध्याय';
  }

  @override
  String archiveCheckRemoved(String names) {
    return '$names अब पूर्ण';
  }

  @override
  String archiveCheckFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count तक नहीं पहुँचा जा सका',
      one: '1 तक नहीं पहुँचा जा सका',
    );
    return '$_temp0';
  }

  @override
  String get archiveCheckSeparator => '; ';

  @override
  String archiveCheckReport(String parts) {
    return '$parts।';
  }

  @override
  String get archiveNoNewChapters => 'कोई नया अध्याय नहीं।';

  @override
  String get archiveNoConnection => 'इंटरनेट नहीं है।';

  @override
  String get archiveForgetTitle => 'ट्रैक करना बंद करें?';

  @override
  String archiveForgetBody(String title) {
    return '«$title» के नए अध्याय अब अपने आप नहीं आएँगे। जो डाउनलोड हो चुके हैं, वे रहेंगे।';
  }

  @override
  String get archiveCancel => 'रद्द करें';

  @override
  String get archiveForgetConfirm => 'बंद करें';

  @override
  String get archiveStartNoMatch => 'इस नंबर का कोई अध्याय नहीं है।';

  @override
  String get browserTitle => 'साइट की जाँच';

  @override
  String get browserPhoneOnly => 'जाँच सिर्फ़ फ़ोन से हो सकती है।';

  @override
  String get browserInstructionsChapters =>
      'साइट जानना चाहती है कि आप इंसान हैं। जाँच पूरी करें: जब अध्यायों की सूची दिखेगी, Kagami खुद पहचानकर वापस लौट जाएगा।';

  @override
  String get browserInstructionsSearch =>
      'साइट जानना चाहती है कि आप इंसान हैं। जाँच पूरी करें: जब साइट की खोज दिखेगी, Kagami खुद पहचानकर वापस लौट जाएगा।';

  @override
  String get browserSearchPhoneOnly =>
      'इस साइट पर खोज सिर्फ़ फ़ोन से हो सकती है।';

  @override
  String get browserSearchSuperseded => 'नई खोज ने इसकी जगह ले ली।';

  @override
  String get browserResponseTooLarge => 'जवाब बहुत बड़ा है।';

  @override
  String get serverTitle => 'सर्वर';

  @override
  String get serverRecent => 'सर्वर द्वारा डाउनलोड की गई';

  @override
  String get serverUnavailableNoSecret =>
      'इस ऐप बिल्ड से सर्वर नहीं जोड़ा जा सकता: इसे बनाने वाले ने वेब क्लाइंट का सीक्रेट (GOOGLE_SERVER_CLIENT_SECRET) नहीं दिया।';

  @override
  String get serverUnavailableAndroidOnly =>
      'सर्वर सिर्फ़ Android से जोड़ा जा सकता है।';

  @override
  String get serverSignInRequired =>
      'सर्वर इस्तेमाल करने के लिए Google से साइन इन करें।';

  @override
  String get serverNoConnection => 'इंटरनेट नहीं है।';

  @override
  String get serverMissingGoogleServices =>
      'google-services.json नहीं मिला: इस बिल्ड में Google क्लाइंट नहीं है।';

  @override
  String get serverDriveAccessDenied => 'Google ने Drive की अनुमति नहीं दी।';

  @override
  String get serverGoogleNotResponding =>
      'Google जवाब नहीं दे रहा: थोड़ी देर में दोबारा कोशिश करें।';

  @override
  String serverWhenToday(String clock) {
    return 'आज $clock बजे';
  }

  @override
  String serverWhenDate(String date, String clock) {
    return '$date, $clock बजे';
  }

  @override
  String serverProgressStats(int pages, String size, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped पहले से ठीक',
      zero: '',
    );
    return '$pages नए पेज · $size$_temp0';
  }

  @override
  String get serverRemoveFromQueue => 'कतार से हटाएँ';

  @override
  String get serverNoFirebase =>
      'सर्वर आपके Google खाते से पहचानता है कि इसे कौन इस्तेमाल कर रहा है, जो ऐप के इस बिल्ड में नहीं है।';

  @override
  String get serverSignedOutIntro =>
      'हमेशा चालू रहने वाला कंप्यूटर फ़ोन की जगह आपके Drive पर डाउनलोड और अपलोड कर सकता है, और फ़ोन तब तक बंद भी रह सकता है। सर्वर आपको आपके Google खाते से पहचानता है।';

  @override
  String get serverSignIn => 'Google से साइन इन करें';

  @override
  String get serverSignInSubtitle =>
      'अपना सर्वर बनाने या किसी और का सर्वर इस्तेमाल करने के लिए';

  @override
  String serverInviteTitle(String sender, String serverName) {
    return '$sender ने आपको «$serverName» का एक्सेस दिया है';
  }

  @override
  String get serverInviteSubtitle =>
      'आपके Drive पर डाउनलोड करता है, फ़ोन बंद होने पर भी। जोड़ने के लिए टैप करें';

  @override
  String get serverIgnore => 'अनदेखा करें';

  @override
  String get serverLinkIntro =>
      'हमेशा चालू रहने वाला कंप्यूटर, आपका अपना या जिसने आपको एक्सेस दिया उसका, फ़ोन की जगह आपके Drive पर डाउनलोड और अपलोड कर सकता है, और फ़ोन तब तक बंद भी रह सकता है।';

  @override
  String get serverCreate => 'अपना सर्वर बनाएँ';

  @override
  String get serverCreateSubtitle =>
      'Docker वाले कंप्यूटर पर पेस्ट करने के लिए एक कमांड: कुछ सेट करना नहीं पड़ता';

  @override
  String get serverLinkTitle => 'सर्वर जोड़ें';

  @override
  String get serverLinkSubtitle =>
      'आपका अपना, जो पहले से चालू है, या जिसने आपको जोड़ा उसका';

  @override
  String get serverStateConnecting => 'जुड़ रहा है…';

  @override
  String get serverStateNoGrant => 'अभी आपके Drive की अनुमति नहीं है';

  @override
  String get serverStateNoFolder =>
      'अभी यह नहीं पता कि आपके Drive के किस फ़ोल्डर में लिखना है';

  @override
  String serverStateReady(String folder) {
    return 'तैयार · आपके Drive पर «$folder» में लिखता है';
  }

  @override
  String serverTileSubtitle(String address, String state) {
    return '$address · $state';
  }

  @override
  String serverTileSubtitleOwner(String address, String owner, String state) {
    return '$address · $owner का · $state';
  }

  @override
  String get serverPlainTitle => 'कनेक्शन एन्क्रिप्टेड नहीं है';

  @override
  String get serverPlainSubtitle =>
      'आपके खाते का टोकन रास्ते में पढ़ा जा सकता है: HTTPS चाहिए (Tailscale Funnel, एक रिवर्स प्रॉक्सी)';

  @override
  String get serverGrantTitle => 'सर्वर को अपना Drive दें';

  @override
  String get serverGrantSubtitle =>
      'यह उसी फ़ोल्डर में डाउनलोड करेगा जिसे ऐप पढ़ता है, फ़ोन बंद होने पर भी';

  @override
  String get serverUseAppFolder => 'ऐप का फ़ोल्डर इस्तेमाल करें';

  @override
  String serverUseAppFolderSubtitle(String serverFolder, String appFolder) {
    return 'सर्वर «$serverFolder» में लिखता है, ऐप «$appFolder» पढ़ता है';
  }

  @override
  String get serverUsersTitle => 'कौन इस्तेमाल कर सकता है';

  @override
  String get serverUsersOnlyYou =>
      'सिर्फ़ आप। जिसे चाहें उसका Google खाता जोड़ें';

  @override
  String serverUsersCount(int count) {
    return '$count खाते, आपको मिलाकर';
  }

  @override
  String get serverQueueWaiting => 'कतार इंतज़ार में है';

  @override
  String get serverQueueRestarts => 'सर्वर अपने आप फिर शुरू होगा';

  @override
  String get serverJobAutomatic => 'नए अध्याय · सर्वर पर';

  @override
  String get serverJobQueued => 'कतार में · सर्वर पर';

  @override
  String serverJobAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चैप्टर',
      one: '1 चैप्टर',
    );
    return 'पढ़ते-पढ़ते: $_temp0';
  }

  @override
  String serverSeriesAhead(int count) {
    return 'पढ़ते-पढ़ते, $count पढ़ने को तैयार: आप पढ़ते हैं तब ऐप चैप्टर माँगता है';
  }

  @override
  String serverSeriesKnown(int count) {
    return '$count अध्याय ज्ञात';
  }

  @override
  String serverSeriesKnownChecked(int count, String when) {
    return '$count अध्याय ज्ञात · जाँच: $when';
  }

  @override
  String get serverStopFollowing => 'ट्रैक करना बंद करें';

  @override
  String get serverInviteRemoveFailed =>
      'मैं निमंत्रण हटा नहीं सका: दोबारा कोशिश करें।';

  @override
  String get serverCheckingNow =>
      'सर्वर जाँच रहा है: नए अध्याय उसकी कतार में दिखेंगे।';

  @override
  String get serverPaste => 'पेस्ट करें';

  @override
  String get serverAddressExposed =>
      'ध्यान दें: सार्वजनिक पते पर बिना एन्क्रिप्शन के आपके खाते का टोकन रास्ते में पढ़ा जा सकता है। HTTPS (Tailscale Funnel, एक रिवर्स प्रॉक्सी) या Tailscale इस्तेमाल करें।';

  @override
  String get serverDriveForeignTitle => 'क्या इस सर्वर को अपना Drive देना है?';

  @override
  String get serverDriveForeignBody =>
      'यह सर्वर आपका नहीं है: इसे चलाने वाला आपके पूरे Drive में पढ़, लिख और मिटा सकेगा, सिर्फ़ लाइब्रेरी वाले फ़ोल्डर में नहीं। तभी आगे बढ़ें जब आप उस पर भरोसा करते हों।';

  @override
  String get serverDriveForeignConfirm => 'अनुमति दें';

  @override
  String get serverDriveNeedsHttps =>
      'Drive की अनुमति सार्वजनिक पते पर बिना एन्क्रिप्शन (http://) वाले सर्वर को नहीं भेजी जाती: रास्ते में उसे पढ़ा जा सकता है। https:// पता या Tailscale जैसा निजी नेटवर्क इस्तेमाल करें।';

  @override
  String get serverAddressSavedNote =>
      'पता बैकअप और खाते के साथ चलता है, Drive फ़ोल्डर की तरह।';

  @override
  String get serverAddressMissing =>
      'सर्वर का पता लिखें, जैसे http://192.168.1.20:8080।';

  @override
  String serverLinked(String name, String folder) {
    return '«$name» से जुड़ गया: आपके Drive पर «$folder» में डाउनलोड करता है।';
  }

  @override
  String serverLinkFromInvite(String sender, String serverName) {
    return '$sender ने आपको «$serverName» में जोड़ा है। इसे जोड़ने पर सर्वर आपके चुने मांगा आपके Drive पर आपकी लाइब्रेरी के फ़ोल्डर में डाउनलोड करेगा: Google आपसे उसे वहाँ लिखने की अनुमति देने को कहेगा। सर्वर चलाने वाला उस अनुमति का इस्तेमाल कर सकेगा।';
  }

  @override
  String serverLinkLinked(String account) {
    return 'सर्वर आपको $account के रूप में पहचानता है। अगर यह आपका नहीं है, तो इसे हटाने पर वह आपके Drive की अनुमति और आपकी कतार भी भूल जाता है।';
  }

  @override
  String get serverSignedInAccount => 'जिस खाते से आपने साइन इन किया है';

  @override
  String get serverLinkNew =>
      'सर्वर का पता लिखें: आपका अपना, या जिसने आपको जोड़ा उसने जो दिया। सर्वर आपको Google खाते से पहचानता है, और पहली बार आप उसे Drive पर अपनी लाइब्रेरी के फ़ोल्डर में लिखने की अनुमति देते हैं।';

  @override
  String get serverVerifying => 'जाँच रहा है…';

  @override
  String get serverVerifyAgain => 'फिर से जाँचें';

  @override
  String get serverVerifyAndLink => 'जाँचें और जोड़ें';

  @override
  String get serverUnlink => 'हटाएँ';

  @override
  String get serverDefaultNameOwn => 'मेरा Kagami Server';

  @override
  String serverDefaultNameOf(String name) {
    return '$name का सर्वर';
  }

  @override
  String get serverCommandCopied => 'कमांड कॉपी हो गई।';

  @override
  String get serverComputerAddressMissing =>
      'कंप्यूटर का पता लिखें, जैसे http://192.168.1.20:8080।';

  @override
  String serverNotOwner(String owner) {
    return 'वह सर्वर $owner का है: यह जुड़ा हुआ है, पर आपने इसे नहीं बनाया।';
  }

  @override
  String serverReady(String name) {
    return '«$name» तैयार है। «कौन इस्तेमाल कर सकता है» से जिसे चाहें जोड़ें।';
  }

  @override
  String get serverLibraryFolderFallback => 'लाइब्रेरी का फ़ोल्डर';

  @override
  String serverSetupIntro(String folder) {
    return 'एक ऐसा कंप्यूटर चाहिए जो चालू रहे — मिनी PC, NAS, Raspberry Pi, नेटवर्क में कोई सर्वर — जिसमें Docker हो। सर्वर मांगा डाउनलोड करके आपके Drive में «$folder» में अपलोड करता है, फ़ोन बंद होने पर भी।';
  }

  @override
  String serverPrepareIntro(String signIn, String folder) {
    String _temp0 = intl.Intl.selectLogic(signIn, {
      'yes': 'पहले Google से साइन इन करें, फिर ',
      'other': '',
    });
    String _temp1 = intl.Intl.selectLogic(folder, {
      'yes': 'Drive पर मांगा फ़ोल्डर चुनें, फिर ',
      'other': '',
    });
    return 'मैं एक कमांड तैयार करता हूँ जिसमें सब कुछ है: $_temp0${_temp1}Google आपसे सर्वर को आपके Drive पर लिखने की अनुमति देने को कहता है।';
  }

  @override
  String get serverPreparing => 'तैयार कर रहा है…';

  @override
  String get serverGenerate => 'कमांड बनाएँ';

  @override
  String get serverStep1 =>
      'कंप्यूटर पर Docker इंस्टॉल करें (docker.com), अगर पहले से नहीं है।';

  @override
  String get serverStep2 =>
      'ये कमांड उसके टर्मिनल में पेस्ट करें: पहली सर्वर चालू करती है, दूसरी उसे अपने आप अपडेट रखती है। इनमें आपके Drive की अनुमति है: इन्हें किसी को न भेजें।';

  @override
  String get serverCopyCommand => 'कमांड कॉपी करें';

  @override
  String get serverStep3 =>
      'यहाँ कंप्यूटर का पता लिखें: घर में लोकल नेटवर्क वाला; बाहर से, Tailscale में उसका नाम या वह HTTPS पता जिससे आप उसे उपलब्ध कराते हैं।';

  @override
  String get serverPortNote => 'सर्वर पोर्ट 8080 पर जवाब देता है।';

  @override
  String get serverUsersIntro =>
      'जिसे चाहें उसका Google खाता जोड़ें। उसके Kagami ऐप में निमंत्रण दिखेगा: सर्वर जोड़ने पर उसके डाउनलोड उसके Drive पर, उसकी अपनी कतार के साथ जाएँगे।';

  @override
  String get serverUserEmailInvalid =>
      'Google खाते का पता लिखें, जैसे naam@gmail.com।';

  @override
  String serverUserAdded(String email) {
    return '$email सर्वर इस्तेमाल कर सकता है: उसका ऐप उसे बता देगा।';
  }

  @override
  String serverRemoveTitle(String email) {
    return '$email को हटाएँ?';
  }

  @override
  String get serverRemoveBody =>
      'वह अब सर्वर इस्तेमाल नहीं कर सकेगा। उसकी कतार और उसके Drive की अनुमति मिट जाती है; जो पहले से उसके Drive पर है, वह रहता है।';

  @override
  String get serverCancel => 'रद्द करें';

  @override
  String get serverRemove => 'हटाएँ';

  @override
  String get serverAdd => 'जोड़ें';

  @override
  String get serverOwnerYou => 'आप, मालिक';

  @override
  String get serverConnected => 'सर्वर जोड़ लिया है';

  @override
  String get serverInvitedPending => 'आमंत्रित, अभी सर्वर नहीं जोड़ा';

  @override
  String get setupIntro =>
      'सिंक द्वारा फ़ोन में रखा गया मांगा फ़ोल्डर पढ़ता है, या वही लाइब्रेरी सीधे Google Drive से, उसे पूरा यहाँ लाए बिना।';

  @override
  String get setupAccessTitle => 'फ़ाइलों का एक्सेस';

  @override
  String get setupAccessBody =>
      'फ़ोल्डर ऐप की निजी जगह के बाहर है और उसमें हज़ारों इमेज हैं: Kagami को उन्हें सीधे पढ़ना पड़ता है। यह सिर्फ़ लाइब्रेरी के reading/ सबफ़ोल्डर में डेटा की कॉपियाँ लिखता है, और आप कहें तो Drive से डाउनलोड किए अध्याय।';

  @override
  String get setupGrantAccess => 'एक्सेस दें';

  @override
  String get setupFolderTitle => 'फ़ोल्डर';

  @override
  String get setupFolderBody =>
      'वह फ़ोल्डर चुनें जिसे FolderSync सिंक करता है: जिसमें library.json और हर सीरीज़ का एक सबफ़ोल्डर होता है।';

  @override
  String get setupChooseFolder => 'फ़ोल्डर चुनें';

  @override
  String get setupOr => 'या';

  @override
  String get setupDriveTitle => 'Google Drive';

  @override
  String get setupDriveBody =>
      'Google से साइन इन करें और Drive पर लाइब्रेरी का फ़ोल्डर चुनें: पेज पढ़ते समय आते रहते हैं, और जो अध्याय हमेशा पास रखने हैं, उन्हें एक टैप से डाउनलोड करें। फ़ोन की फ़ाइलों का एक्सेस ज़रूरी नहीं है।';

  @override
  String get setupReadFromDrive => 'Google Drive से पढ़ें';

  @override
  String get setupLibraryProblemTitle => 'लाइब्रेरी पढ़ी नहीं जा सकती';

  @override
  String get setupChangeFolder => 'फ़ोल्डर बदलें';

  @override
  String get driveFolderSheetTitle => 'Drive पर फ़ोल्डर';

  @override
  String get driveDestinationTitle => 'मांगा कहाँ सहेजूँ?';

  @override
  String get driveDestinationBody =>
      'फ़ोन में मांगा के लिए कोई फ़ोल्डर नहीं है। फ़ोल्डर में डाउनलोड किए अध्याय ऐप अनइंस्टॉल होने पर भी रहते हैं, और Kagami उन्हें पहले से मौजूद अध्यायों के साथ पढ़ता है। ऐप की जगह में किसी अनुमति की ज़रूरत नहीं, पर वे ऐप के साथ चले जाते हैं।';

  @override
  String get driveChooseFolder => 'फ़ोल्डर चुनें';

  @override
  String get driveInAppSpace => 'ऐप की जगह में';

  @override
  String get driveMyDrive => 'मेरा Drive';

  @override
  String get driveSharedWithMe => 'मेरे साथ शेयर किए गए';

  @override
  String get driveBack => 'वापस';

  @override
  String get driveNoResponse => 'Drive जवाब नहीं दे रहा';

  @override
  String get driveRetry => 'दोबारा कोशिश करें';

  @override
  String get driveIsLibrary => 'इसमें library.json है: यह एक लाइब्रेरी है';

  @override
  String get driveNotLibrary =>
      'इसमें library.json नहीं है: लाइब्रेरी वह फ़ोल्डर है जिसमें वह हो';

  @override
  String get driveUseFolder => 'यह फ़ोल्डर इस्तेमाल करें';

  @override
  String get driveNoFolders => 'यहाँ कोई फ़ोल्डर नहीं';

  @override
  String get driveNoticeAuthRequired =>
      'Kagami के पास अभी Google Drive पढ़ने की अनुमति नहीं है';

  @override
  String get driveAuthorize => 'अनुमति दें';

  @override
  String get driveSignIn => 'साइन इन करें';

  @override
  String get driveNoticeOffline =>
      'आप ऑफ़लाइन हैं: फ़ोन के अध्याय और Drive के पहले से डाउनलोड हुए पेज पढ़े जा सकते हैं। बाकी नेटवर्क आते ही अपने आप लौट आएगा';

  @override
  String driveNoticeError(String message) {
    return 'Drive: $message। फ़ोन में जो है, वह दिख रहा है';
  }

  @override
  String get syncSummaryOff => 'बंद';

  @override
  String get syncSummaryDownload => 'Drive से फ़ोन में';

  @override
  String get syncSummaryUpload => 'फ़ोन से Drive में';

  @override
  String get syncSummaryBoth => 'दोनों दिशाओं में';

  @override
  String syncSummaryManual(String direction) {
    return '$direction, हाथ से';
  }

  @override
  String syncSummaryDaily(String direction, String time) {
    return '$direction, रोज़ $time बजे';
  }

  @override
  String get syncTitle => 'सिंक';

  @override
  String get syncIntro =>
      'फ़ोन के मांगा फ़ोल्डर और Drive के फ़ोल्डर को एक जैसा रखता है, FolderSync के बिना। अगर आप इस फ़ोल्डर पर उसे अब भी चलाते हैं, तो उसे बंद कर दें: एक ही फ़ाइलों पर दो सिंक एक-दूसरे के रास्ते में आते हैं।';

  @override
  String get syncFolders => 'फ़ोल्डर';

  @override
  String get syncOnPhone => 'फ़ोन पर';

  @override
  String get syncNoFolderChosen => 'कोई फ़ोल्डर नहीं चुना';

  @override
  String get syncOnDrive => 'Drive पर';

  @override
  String get syncDriveNotConnected => 'Drive जुड़ा नहीं है';

  @override
  String get syncDirection => 'दिशा';

  @override
  String get syncDirectionOff => 'बंद';

  @override
  String get syncDirectionFromDrive => 'Drive से';

  @override
  String get syncDirectionToDrive => 'Drive पर';

  @override
  String get syncDirectionBoth => 'दोनों';

  @override
  String get syncDescOff =>
      'कुछ भी अपने आप नहीं चलता। Drive की लाइब्रेरी फिर भी पढ़ी जाती है, और «डाउनलोड» पहले की तरह काम करता है।';

  @override
  String get syncDescDownload =>
      'जो Drive पर आता है, वह फ़ोन में उतर आता है। फ़ोन से कुछ ऊपर नहीं जाता।';

  @override
  String get syncDescUpload =>
      'जो फ़ोन में है, वह Drive पर चढ़ता है। लाइब्रेरी के इंडेक्स सर्वर के ही रहते हैं।';

  @override
  String get syncDescBoth =>
      'जो एक तरफ़ बदलता है, वह दूसरी तरफ़ पहुँचता है; अगर दोनों तरफ़ बदला हो, तो जो ज़्यादा नया है वह जीतता है। लाइब्रेरी के इंडेक्स सिर्फ़ नीचे उतरते हैं: वे सर्वर के हैं।';

  @override
  String get syncDeletions => 'हटाना भी लागू करें';

  @override
  String get syncDeletionsDownload =>
      'Drive से जो गायब हो, उसे फ़ोन से हटाता है';

  @override
  String get syncDeletionsUpload =>
      'फ़ोन से जो आप हटाएँ, उसे Drive के ट्रैश में डालता है';

  @override
  String get syncDeletionsBoth =>
      'एक तरफ़ से दूसरी तरफ़; Drive से सिर्फ़ ट्रैश में';

  @override
  String get syncDeletionsOnNote =>
      '«जगह खाली करें» पढ़े हुए अध्याय अगले दौर में Drive से भी हटा देता है।';

  @override
  String get syncDeletionsOffNote =>
      'एक तरफ़ से हटाई फ़ाइल दूसरी तरफ़ रहती है और लौटती नहीं: «जगह खाली करें» फ़ोन खाली करता है और अध्याय Drive पर छोड़ देता है।';

  @override
  String get syncDaily => 'रोज़';

  @override
  String get syncScheduled => 'तय समय पर सिंक';

  @override
  String get syncManualOnly => 'सिर्फ़ हाथ से';

  @override
  String syncAtTime(String time) {
    return '$time बजे, ऐप बंद होने पर भी';
  }

  @override
  String get syncTime => 'समय';

  @override
  String get syncWifiOnly => 'सिर्फ़ Wi-Fi पर';

  @override
  String get syncWifiOnlyOn =>
      'ऐसे नेटवर्क का इंतज़ार करता है जिसका डेटा के हिसाब से पैसा न लगे';

  @override
  String get syncWifiOnlyOff => 'मोबाइल डेटा पर भी';

  @override
  String get syncScheduleNote =>
      'सही समय Android तय करता है: अगर चुने हुए समय पर इंटरनेट न हो, तो नेटवर्क आते ही दौर शुरू हो जाता है।';

  @override
  String get syncNow => 'अभी';

  @override
  String get syncTimePickerHelp => 'सिंक का समय';

  @override
  String get syncRunNow => 'अभी सिंक करें';

  @override
  String get syncRunNowReady =>
      'आप पढ़ते रह सकते हैं: कॉपियाँ अपने आप चलती रहती हैं';

  @override
  String get syncRunNowNotReady =>
      'फ़ोन का फ़ोल्डर और Drive का फ़ोल्डर, दोनों चाहिए';

  @override
  String get syncPhaseListing => 'Drive पर क्या है, देख रहा है…';

  @override
  String get syncPhaseComparing => 'फ़ोन से मिला रहा है…';

  @override
  String get syncPhaseNothing => 'कॉपी करने को कुछ नहीं';

  @override
  String syncPhaseFiles(int done, int total) {
    return 'फ़ाइल $done / $total';
  }

  @override
  String get syncStop => 'रोकें';

  @override
  String get syncNever => 'कभी सिंक नहीं हुआ';

  @override
  String get syncNeverNote =>
      'पहले से भरे फ़ोल्डर पर पहला दौर तेज़ होता है: एक जैसी फ़ाइलें आकार से पहचान ली जाती हैं';

  @override
  String syncLastScheduled(String date, String time) {
    return 'पिछला, तय समय पर: $date, $time बजे';
  }

  @override
  String syncLastManual(String date, String time) {
    return 'पिछला, हाथ से: $date, $time बजे';
  }

  @override
  String syncOutcomeDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डाउनलोड हुईं',
      one: '$count डाउनलोड हुई',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपलोड हुईं',
      one: '$count अपलोड हुई',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeDeletedLocal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'फ़ोन से $count हटाई गईं',
      one: 'फ़ोन से $count हटाई गई',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeTrashed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Drive के ट्रैश में $count',
      one: 'Drive के ट्रैश में $count',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count असफल, दोबारा कोशिश होगी',
      one: '$count असफल, दोबारा कोशिश होगी',
    );
    return '$_temp0';
  }

  @override
  String syncOutcomeErrorSoFar(String error, String done) {
    return '$error। अब तक: $done';
  }

  @override
  String get syncOutcomeAligned => 'सब पहले से एक जैसा था';

  @override
  String get settingsTitle => 'सेटिंग';

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get settingsThemeDark => 'गहरा';

  @override
  String get settingsThemeLight => 'हल्का';

  @override
  String get settingsThemeSystem => 'सिस्टम की तरह';

  @override
  String get settingsLibrary => 'लाइब्रेरी';

  @override
  String get settingsFolder => 'फ़ोल्डर';

  @override
  String get settingsNoFolder => 'कोई फ़ोल्डर नहीं चुना';

  @override
  String get settingsReloadIndexes => 'इंडेक्स फिर से पढ़ें';

  @override
  String get settingsReloadIndexesNote =>
      'तब करें जब सिंक अभी-अभी कुछ नया लाया हो';

  @override
  String get settingsIndexesReloaded => 'इंडेक्स फिर से पढ़े गए';

  @override
  String get settingsGoogleDrive => 'Google Drive';

  @override
  String get settingsReading => 'पढ़ना';

  @override
  String get settingsAccount => 'खाता';

  @override
  String get settingsData => 'डेटा';

  @override
  String get settingsAbout => 'जानकारी';

  @override
  String get settingsTheme => 'थीम';

  @override
  String get settingsLibraryNote => 'फ़ोल्डर, इंडेक्स और Google Drive';

  @override
  String get settingsLibraryNoteLocal => 'फ़ोल्डर और इंडेक्स';

  @override
  String get settingsReadingNote => 'डिफ़ॉल्ट मोड और रीडर की माप';

  @override
  String get settingsAccountNote => 'Google साइन-इन और सिंक';

  @override
  String get settingsDataNote => 'बैकअप, पुनर्स्थापना और मिटाना';

  @override
  String get settingsAutoBackup => 'फ़ोन पर अपने आप कॉपी';

  @override
  String get settingsAutoBackupNote =>
      'दिन में एक बार, इसी फ़ोन में ऐप की अपनी जगह पर। कहीं और रखने के लिए अकाउंट या «एक्सपोर्ट» है';

  @override
  String get settingsExport => 'डेटा एक्सपोर्ट करें';

  @override
  String get settingsExportNote =>
      'स्थिति, रेटिंग, इतिहास, कलेक्शन और बुकमार्क एक फ़ाइल में';

  @override
  String get settingsExportDialog => 'बैकअप कहाँ सहेजना है';

  @override
  String get settingsExportCancelled => 'एक्सपोर्ट रद्द किया गया';

  @override
  String get settingsExportSaved => 'बैकअप सहेजा गया';

  @override
  String get settingsImport => 'बैकअप से इंपोर्ट करें';

  @override
  String get settingsImportNote =>
      'कुछ बदलने से पहले बताता है कि उसमें क्या है';

  @override
  String get settingsImportDialog => 'Kagami का बैकअप चुनें';

  @override
  String get settingsImportInvalid => 'यह Kagami का बैकअप नहीं है';

  @override
  String get settingsImportSheetTitle => 'यह बैकअप इंपोर्ट करें?';

  @override
  String get settingsImportSeries => 'सीरीज़';

  @override
  String get settingsImportRead => 'पढ़े';

  @override
  String get settingsImportCollections => 'कलेक्शन';

  @override
  String settingsImportExplain(String date) {
    return 'बनाया गया: $date। मिलाएँ आपके पास जो है उसे रखता है और जोड़ता है: पढ़े हुए अध्याय जुड़ जाते हैं और बाकी में सबसे नया रिकॉर्ड जीतता है। बदलें इस डिवाइस का डेटा मिटा देता है।';
  }

  @override
  String get settingsImportExplainUnknownDate =>
      'बनाने की तारीख अज्ञात है। मिलाएँ आपके पास जो है उसे रखता है और जोड़ता है: पढ़े हुए अध्याय जुड़ जाते हैं और बाकी में सबसे नया रिकॉर्ड जीतता है। बदलें इस डिवाइस का डेटा मिटा देता है।';

  @override
  String get settingsImportMerge => 'मिलाएँ';

  @override
  String get settingsImportReplace => 'बदलें';

  @override
  String get settingsImportDone => 'डेटा इंपोर्ट हो गया';

  @override
  String get settingsImportFailed => 'इंपोर्ट नहीं हो सका';

  @override
  String get settingsWipe => 'निजी डेटा मिटाएँ';

  @override
  String get settingsWipeNote =>
      'स्थिति, रेटिंग, इतिहास और कलेक्शन। मांगा को नहीं छुआ जाता';

  @override
  String get settingsWipeSheetTitle => 'सारा निजी डेटा मिटा दें?';

  @override
  String get settingsWipeExplain =>
      'इस डिवाइस की स्थिति, रेटिंग, पसंदीदा, पढ़े हुए अध्याय, इतिहास, सेशन, कलेक्शन और बुकमार्क मिट जाएँगे। मांगा और लाइब्रेरी के इंडेक्स को नहीं छुआ जाता।\n\nअगर आपके पास बैकअप नहीं है, तो यह उसे बनाने का आख़िरी मौका है।';

  @override
  String get settingsWipeConfirm => 'सब मिटाएँ';

  @override
  String get settingsWipeDone => 'निजी डेटा मिटा दिया गया';

  @override
  String get settingsDriveConnect => 'Google Drive जोड़ें';

  @override
  String get settingsDriveConnectNote =>
      'लाइब्रेरी को पूरा फ़ोन में लाए बिना Drive से पढ़ता है, और सिर्फ़ वही डाउनलोड करता है जो आप चुनें';

  @override
  String get settingsDriveFolder => 'Drive पर फ़ोल्डर';

  @override
  String get settingsDriveSync => 'फ़ोल्डर का सिंक';

  @override
  String get settingsDriveDownloadsGo => 'डाउनलोड किए अध्याय जाते हैं';

  @override
  String settingsDriveDownloadsFolder(String path) {
    return 'लाइब्रेरी के फ़ोल्डर में: $path';
  }

  @override
  String get settingsDriveDownloadsApp =>
      'ऐप की जगह में: अनइंस्टॉल करने पर चले जाते हैं';

  @override
  String get settingsDriveDownloadsAsk => 'पहले डाउनलोड पर पूछा जाता है';

  @override
  String get settingsDriveCache => 'Drive से पढ़े पेज';

  @override
  String settingsDriveCacheNote(String used, String limit) {
    return '$used कैश में, ज़्यादा से ज़्यादा $limit। इंटरनेट के बिना दोबारा पढ़े जा सकते हैं';
  }

  @override
  String get settingsDriveCacheLimitTitle => 'पेजों के लिए जगह';

  @override
  String get settingsDriveClearCache => 'कैश खाली करें';

  @override
  String get settingsDriveClearCacheNote =>
      'डाउनलोड किए अध्यायों को नहीं छुआ जाता';

  @override
  String get settingsDriveDisconnect => 'Drive हटाएँ';

  @override
  String get settingsDriveDisconnectNote =>
      'लाइब्रेरी फिर फ़ोन का फ़ोल्डर बन जाती है। डाउनलोड किए अध्याय रहते हैं';

  @override
  String get settingsAccountUnavailable => 'यहाँ खाता उपलब्ध नहीं है';

  @override
  String get settingsAccountUnavailableNote =>
      'इस बिल्ड में बैकएंड नहीं है: डेटा वहीं रहता है जहाँ है, डिवाइस पर';

  @override
  String get settingsAccountSignIn => 'Google से साइन इन करें';

  @override
  String get settingsAccountSignInNote =>
      'रेटिंग, स्थिति, पढ़े हुए अध्याय, इतिहास और कलेक्शन फ़ोन की जगह खाते के साथ चलते हैं';

  @override
  String get settingsAccountSyncNow => 'अभी सिंक करें';

  @override
  String get settingsAccountNeverSynced => 'इस फ़ोन पर कभी सिंक नहीं हुआ';

  @override
  String settingsAccountLastSync(String date, String time) {
    return 'पिछली बार $date, $time बजे';
  }

  @override
  String get settingsAccountSignOut => 'साइन आउट';

  @override
  String get settingsAccountSignOutNote =>
      'आख़िरी पढ़ाई ऊपर भेजता है, फिर साइन आउट करता है: फ़ोन पर बिना खाते के इस्तेमाल वाला डेटा लौट आता है';

  @override
  String get settingsAccountSessionLostNote =>
      'सत्र समाप्त हो गया है: सिंक करने के लिए फिर से साइन इन करें, या बिना खाते के इस्तेमाल वाले डेटा पर लौटने के लिए साइन आउट करें';

  @override
  String get settingsAccountForget => 'कॉपी रखना बंद करें';

  @override
  String get settingsAccountForgetNote =>
      'खाते से डेटा मिटाता है और आप बिना खाते के उपयोग पर लौट जाते हैं। खाते का डेटा इस फ़ोन पर उसकी अपनी फ़ाइल में रहता है, दोबारा साइन इन करने तक छिपा';

  @override
  String get settingsAccountErrorNote => 'इस फ़ोन के डेटा को नहीं छुआ गया';

  @override
  String get settingsAccountForgetSheetTitle => 'खाते से डेटा मिटा दें?';

  @override
  String get settingsAccountForgetExplain =>
      'आपके लिए रखी गई कॉपी मिट जाती है और साइन इन बंद हो जाता है। फ़ोन बिना खाते के उपयोग के डेटा पर लौट आता है; खाते की स्थिति, रेटिंग, इतिहास और कलेक्शन इस फ़ोन पर उसकी अपनी फ़ाइल में रहते हैं, पर उसी खाते से दोबारा साइन इन करने तक नहीं दिखेंगे (और किसी दूसरे फ़ोन पर नहीं दिखेंगे)।';

  @override
  String get settingsAccountForgetConfirm => 'खाते से मिटाएँ';

  @override
  String get settingsReaderDirection => 'पेज मोड में दिशा';

  @override
  String get settingsReaderBackground => 'पृष्ठभूमि';

  @override
  String get settingsReaderKeepAwake => 'स्क्रीन चालू रखें';

  @override
  String get settingsReaderProgressBar => 'प्रगति पट्टी';

  @override
  String get settingsProbe => 'सहजता मापें';

  @override
  String get settingsProbeNote =>
      'रीडर में, ऊपर: धीमे और छूटे फ़्रेम, पट्टियाँ कहाँ से आती हैं, GC। संख्याओं पर टैप करने से वे शून्य हो जाती हैं';

  @override
  String get settingsProbeInfo1 =>
      'रीडर में ऊपर बाईं ओर संख्याओं का एक बॉक्स दिखाता है कि पढ़ना कितना सहज है। इससे समझ आता है कि स्क्रोल क्यों अटकता है: पढ़ने के तरीके में कुछ नहीं बदलता, और इसकी लागत बहुत कम है।';

  @override
  String get settingsProbeInfo2 =>
      'सबसे ज़रूरी संख्या «छूटे» है: पेज स्क्रोल होते समय जो फ़्रेम कम पड़ जाते हैं। हर एक हल्का-सा झटका है जो दिखता है। «देर से शुरू» और «धीमे» बताते हैं कि ऐप व्यस्त था या नहीं, «GC Android» बताता है कि सिस्टम मेमोरी खाली कर रहा था या नहीं।';

  @override
  String get settingsProbeInfo3 =>
      '«टाइल», «पूरे», «फ़ोन के» और «नेटिव» बताते हैं कि पेज का हर टुकड़ा कहाँ से आया: पहले तीन हल्के रास्ते हैं, आख़िरी उसी समय की गई कटाई है, जो भारी पड़ती है।';

  @override
  String get settingsProbeInfo4 =>
      'बॉक्स पर टैप करने से संख्याएँ शून्य हो जाती हैं, ताकि अध्याय के किसी ख़ास बिंदु से मापा जा सके। ऐप दोबारा खोलने पर माप अपने आप बंद हो जाता है।';

  @override
  String get settingsTexture => 'नेटिव पट्टियाँ टेक्सचर के रूप में';

  @override
  String get settingsTextureNote =>
      'प्रयोग: जो पेज अभी कटने बाकी हैं, वे इंटरफ़ेस से गुज़रे बिना GPU तक पहुँचते हैं। ऐप दोबारा खोलने पर बंद हो जाता है';

  @override
  String get settingsTextureInfo1 =>
      'वेबटून के बहुत ऊँचे पेज टुकड़ों में पढ़े जाते हैं। ज़्यादातर टुकड़े पहले से तैयार होते हैं: सर्वर पर आर्काइव द्वारा काटे हुए, या अध्याय पहली बार खोलने पर फ़ोन द्वारा। जब वे नहीं होते, तो Android का डिकोडर उसी समय उन्हें काटता है।';

  @override
  String get settingsTextureInfo2 =>
      'आम तौर पर उन टुकड़ों के पिक्सेल स्क्रीन पर पहुँचने से पहले ऐप से होकर गुज़रते हैं। इस विकल्प के साथ वे सीधे ग्राफ़िक्स चिप तक जाते हैं: स्क्रोल करते समय ऐप पर काम कम होता है, और स्क्रोल कम अटक सकता है। इमेज की क्वालिटी नहीं बदलती।';

  @override
  String get settingsTextureInfo3 =>
      'यह एक प्रयोग है: चित्र बनाने का नया तरीका, जो इस फ़ोन पर अभी जाँचा नहीं गया है। अगर आपको काले पेज, लकीरें या झिलमिलाहट दिखे, तो इसे बंद कर दें। अगर फ़ोन इसे सपोर्ट नहीं करता, तो ऐप अपने आप सामान्य तरीके पर लौट आता है।';

  @override
  String get settingsTextureInfo4 =>
      'जो अध्याय पहले से टाइल में कटे हैं, उन पर कुछ नहीं बदलता, क्योंकि वहाँ यह रास्ता इस्तेमाल नहीं होता। ऐप दोबारा खोलने पर यह अपने आप बंद हो जाता है।';

  @override
  String get settingsWhatItDoes => 'यह क्या करता है';

  @override
  String get settingsBackupsTitle => 'फ़ोन पर कॉपियाँ';

  @override
  String get settingsBackupsNone =>
      'अभी कोई कॉपी नहीं: पहली अगली बार ऐप खोलने पर बनेगी';

  @override
  String settingsBackupsLatest(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कॉपियाँ, आख़िरी $name',
      one: '1 कॉपी, आख़िरी $name',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupNow => 'अभी कॉपी बनाएँ';

  @override
  String settingsBackupWritten(String path) {
    return 'कॉपी $path में लिखी गई';
  }

  @override
  String settingsVersion(String version, String build) {
    return 'वर्शन $version ($build)';
  }

  @override
  String get settingsTagline => 'लोकल MALF आर्काइव के लिए रीडर';

  @override
  String get librarySortUpdated => 'हाल में अपडेट हुईं';

  @override
  String get librarySortTitle => 'शीर्षक';

  @override
  String get librarySortProgress => 'प्रगति';

  @override
  String get librarySortAdded => 'हाल में जोड़ी गईं';

  @override
  String get librarySortLastRead => 'हाल में पढ़ी गईं';

  @override
  String get librarySortUnread => 'पढ़ने बाकी';

  @override
  String get librarySortRating => 'रेटिंग';

  @override
  String get librarySortChapters => 'अध्यायों की संख्या';

  @override
  String get librarySortShuffle => 'बेतरतीब';

  @override
  String get libraryDisplayComfortable => 'आरामदेह ग्रिड';

  @override
  String get libraryDisplayCompact => 'सघन ग्रिड';

  @override
  String get libraryDisplayList => 'सूची';

  @override
  String get libraryDisplayDetailed => 'विस्तृत सूची';

  @override
  String get libraryAutoReading => 'पढ़ रहे हैं';

  @override
  String get libraryAutoFresh => 'नया';

  @override
  String get libraryAutoFavorites => 'पसंदीदा';

  @override
  String get libraryAutoPlanned => 'शुरू करनी हैं';

  @override
  String get libraryAutoFinished => 'पूरी हुईं';

  @override
  String libraryRowChapters(int count) {
    return '$count अध्याय';
  }

  @override
  String libraryRowUnread(int count) {
    return '$count पढ़ने बाकी';
  }

  @override
  String get libraryNoMatchTitle => 'कोई मेल नहीं';

  @override
  String get libraryNoMatchMessage =>
      'चुनी गई खोज और फ़िल्टर से कोई सीरीज़ मेल नहीं खाती।';

  @override
  String get libraryEmptyTitle => 'लाइब्रेरी खाली है';

  @override
  String get libraryEmptyMessage =>
      'लाइब्रेरी में कोई सीरीज़ नहीं है। अगर होनी चाहिए, तो फ़ोल्डर का सिंक जाँचें।';

  @override
  String get libraryClearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get libraryTitle => 'लाइब्रेरी';

  @override
  String get libraryCancelSelection => 'चयन रद्द करें';

  @override
  String librarySelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चुनी गईं',
      one: '1 चुनी गई',
    );
    return '$_temp0';
  }

  @override
  String libraryAllWithCount(int count) {
    return 'सभी ($count)';
  }

  @override
  String get libraryAll => 'सभी';

  @override
  String get libraryMarkAllRead => 'सब पढ़ा हुआ चिह्नित करें';

  @override
  String get libraryMarkAllUnread => 'सब अनपढ़ा चिह्नित करें';

  @override
  String get libraryStatus => 'स्थिति';

  @override
  String get libraryFavorites => 'पसंदीदा';

  @override
  String get libraryAddToCollection => 'कलेक्शन में जोड़ें';

  @override
  String libraryStatusOfSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ की स्थिति',
      one: '1 सीरीज़ की स्थिति',
    );
    return '$_temp0';
  }

  @override
  String libraryMarkedRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ पढ़ी हुई चिह्नित की गईं',
      one: '1 सीरीज़ पढ़ी हुई चिह्नित की गई',
    );
    return '$_temp0';
  }

  @override
  String libraryMarkedUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ फिर पढ़ने बाकी हो गईं',
      one: '1 सीरीज़ फिर पढ़ने बाकी हो गई',
    );
    return '$_temp0';
  }

  @override
  String get librarySearchHint => 'शीर्षक, लेखक, tag:…';

  @override
  String get libraryLayout => 'लेआउट';

  @override
  String get libraryFiltersAndSort => 'फ़िल्टर और क्रम';

  @override
  String get libraryReset => 'रीसेट';

  @override
  String get librarySortSection => 'क्रम';

  @override
  String get libraryShowOnly => 'सिर्फ़ दिखाएँ';

  @override
  String get libraryOnlyUnread => 'पढ़ने बाकी अध्यायों वाली';

  @override
  String get libraryOnlyStarted => 'शुरू की हुई';

  @override
  String get libraryOnlyNew => 'नए अध्यायों वाली';

  @override
  String get libraryOnlyFavorite => 'पसंदीदा';

  @override
  String get libraryMinRating => 'कम से कम रेटिंग';

  @override
  String get libraryRelease => 'प्रकाशन';

  @override
  String get libraryGenres => 'शैलियाँ';

  @override
  String get libraryTriHint => 'एक टैप से शामिल, दो टैप से बाहर';

  @override
  String get libraryTags => 'टैग';

  @override
  String get libraryAuthors => 'लेखक';

  @override
  String get homeEmptyTitle => 'लाइब्रेरी खाली है';

  @override
  String get homeEmptyMessage =>
      'देखने को कुछ नहीं: फ़ोल्डर में अभी कोई सीरीज़ नहीं है।';

  @override
  String get homeToStart => 'शुरू करनी हैं';

  @override
  String get homeSimilarTitle => 'आप जो पढ़ते हैं, उसी के आधार पर';

  @override
  String get homeSimilarSubtitle =>
      'अभी खोली नहीं गईं, आपकी पसंद की शैलियों वाली';

  @override
  String get homeRecentlyArrived => 'हाल में आईं';

  @override
  String get homeLeftHalfway => 'बीच में छोड़ी';

  @override
  String get homeLeftHalfwaySubtitle => 'रुकी हुई और छोड़ी हुई';

  @override
  String get homeCaughtUpTitle => 'आप अप-टू-डेट हैं';

  @override
  String get homeCaughtUpMessage =>
      'जो कुछ सिंक हुआ है, उस सबके साथ। अगला अध्याय फ़ोल्डर के साथ आएगा।';

  @override
  String get homeRandomSeries => 'कोई भी एक';

  @override
  String get homeReloadLibrary => 'लाइब्रेरी फिर से पढ़ें';

  @override
  String get homeGreetingNight => 'देर रात';

  @override
  String get homeGreetingMorning => 'सुप्रभात';

  @override
  String get homeGreetingAfternoon => 'नमस्कार';

  @override
  String get homeGreetingEvening => 'शुभ संध्या';

  @override
  String get homeStatRead => 'पढ़े';

  @override
  String get homeStatReadCaption => 'कुल अध्याय';

  @override
  String get homeStatUnread => 'पढ़ने बाकी';

  @override
  String get homeStatUnreadCaption => 'फ़ोन पर';

  @override
  String get homeStatStreak => 'लगातार';

  @override
  String homeStatStreakCaption(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दिन',
      one: 'दिन',
    );
    return '$_temp0';
  }

  @override
  String get homeResume => 'फिर शुरू करें';

  @override
  String get homeNextChapter => 'अगला अध्याय';

  @override
  String get homeRead => 'पढ़ें';

  @override
  String get homeUpdates => 'अपडेट';

  @override
  String get homeUpdatesSubtitle => 'आख़िरी पढ़े गए के बाद के नए अध्याय';

  @override
  String homeLatestChapter(String number) {
    return 'अध्याय $number';
  }

  @override
  String homeSiteChapters(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$site पर $count नए',
      one: '$site पर 1 नया',
    );
    return '$_temp0';
  }

  @override
  String get homeAgoToday => 'आज';

  @override
  String get homeAgoYesterday => 'कल';

  @override
  String homeAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले',
      one: '1 दिन पहले',
    );
    return '$_temp0';
  }

  @override
  String homeAgoWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सप्ताह पहले',
      one: '1 सप्ताह पहले',
    );
    return '$_temp0';
  }

  @override
  String homeAgoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने पहले',
      one: '1 महीने पहले',
    );
    return '$_temp0';
  }

  @override
  String homeAgoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count साल पहले',
      one: '1 साल पहले',
    );
    return '$_temp0';
  }

  @override
  String get collectionsTitle => 'कलेक्शन';

  @override
  String get collectionsNew => 'नया';

  @override
  String get collectionsAutomatic => 'अपने आप बने';

  @override
  String get collectionsYours => 'आपके कलेक्शन';

  @override
  String get collectionsNoneTitle => 'कोई कलेक्शन नहीं';

  @override
  String get collectionsNoneMessage =>
      'ये अपने आप बढ़ती लाइब्रेरी को व्यवस्थित करने का तरीका हैं: एक सीरीज़ कई कलेक्शन में हो सकती है और क्रम आप तय करते हैं।';

  @override
  String collectionsSeriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़',
      one: '1 सीरीज़',
    );
    return '$_temp0';
  }

  @override
  String get collectionsEdit => 'बदलें';

  @override
  String get collectionsRenameRecolor => 'नाम और रंग बदलें';

  @override
  String get collectionsDelete => 'कलेक्शन हटाएँ';

  @override
  String get collectionsNotFound => 'कलेक्शन नहीं मिला।';

  @override
  String get collectionsDone => 'हो गया';

  @override
  String get collectionsReorder => 'क्रम बदलें';

  @override
  String get collectionsEmptyTitle => 'कलेक्शन खाली है';

  @override
  String get collectionsEmptyMessage =>
      'सीरीज़ उसके विवरण पेज से जोड़ी जाती है, या लाइब्रेरी में किसी कवर को देर तक दबाकर।';

  @override
  String get collectionsRemoveFrom => 'कलेक्शन से हटाएँ';

  @override
  String get shellDataUnreadableTitle => 'ऐप का डेटा पढ़ा नहीं जा सकता';

  @override
  String get shellRetry => 'दोबारा कोशिश करें';

  @override
  String get shellTabHome => 'होम';

  @override
  String get shellTabLibrary => 'लाइब्रेरी';

  @override
  String get moreDownload => 'मांगा डाउनलोड करें';

  @override
  String get moreDownloadSubtitle => 'शीर्षक खोजें या लिंक पेस्ट करें';

  @override
  String get settingsEngine => 'कौन डाउनलोड और जाँच करता है';

  @override
  String get settingsEngineServer => 'सर्वर';

  @override
  String get settingsEnginePhone => 'फ़ोन';

  @override
  String get settingsEngineServerNote =>
      'नई सीरीज़, “पढ़ते-पढ़ते” और फ़ॉलो की गई सीरीज़ की जाँच: सब सर्वर पर, जो फ़ोन द्वारा Drive पर डाउनलोड की गई सीरीज़ भी देखता है';

  @override
  String get settingsEnginePhoneNote =>
      'नई सीरीज़, “पढ़ते-पढ़ते” और फ़ॉलो की गई सीरीज़ की जाँच: सब फ़ोन पर। सर्वर जुड़ा रहता है, पर कुछ नहीं जाँचता';

  @override
  String get settingsEngineNoServer =>
      'सब फ़ोन पर। इसे सर्वर को सौंपने के लिए “मंगा डाउनलोड करें” से एक सर्वर जोड़ें';

  @override
  String get moreHistory => 'इतिहास';

  @override
  String get moreHistorySubtitle => 'आपने क्या और कब पढ़ा';

  @override
  String get moreStatistics => 'आँकड़े';

  @override
  String get moreStatisticsSubtitle =>
      'कितना पढ़ते हैं, क्या पढ़ते हैं, कब पढ़ते हैं';

  @override
  String get moreIncognito => 'इन्कॉग्निटो में पढ़ना';

  @override
  String get moreIncognitoSubtitle =>
      'जगह, पूरे किए अध्याय और पढ़ने का समय दर्ज नहीं होता';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String get historyIncognitoOn => 'इन्कॉग्निटो चालू';

  @override
  String get historyIncognitoOff => 'इन्कॉग्निटो में पढ़ें';

  @override
  String get historyClear => 'खाली करें';

  @override
  String get historyUnreadable => 'इतिहास पढ़ा नहीं जा सकता';

  @override
  String get historyEmptyTitle => 'अभी कुछ नहीं पढ़ा';

  @override
  String get historyEmptyMessage =>
      'हर पूरा किया अध्याय अपनी तारीख के साथ यहाँ दिखेगा।';

  @override
  String get historyClearTitle => 'इतिहास खाली करें?';

  @override
  String get historyClearMessage =>
      'पढ़ने की तारीखें और पढ़ने में बिताया समय मिट जाते हैं, और उनसे बने आँकड़े भी। अध्याय फिर पढ़ने बाकी हो जाते हैं।';

  @override
  String get historyIncognitoBanner =>
      'इन्कॉग्निटो में: जगह, पूरे किए अध्याय और पढ़ने का समय दर्ज नहीं किया जाता।';

  @override
  String get historyToday => 'आज';

  @override
  String get historyYesterday => 'कल';

  @override
  String get historyReread => 'फिर पढ़ें';

  @override
  String get historyRemove => 'इतिहास से हटाएँ';

  @override
  String get originLocal => 'फ़ोन पर';

  @override
  String get originDrive => 'Drive पर';

  @override
  String get originMixed => 'फ़ोन पर, और बाकी अध्याय Drive पर';

  @override
  String get coverNoChapters => 'कोई अध्याय डाउनलोड नहीं हुआ';

  @override
  String coverChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
    );
    return '$_temp0';
  }

  @override
  String coverChaptersUnread(int count, int unread) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
    );
    return '$_temp0 · $unread पढ़ने बाकी';
  }

  @override
  String coverNewChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नए अध्याय',
      one: '1 नया अध्याय',
    );
    return '$_temp0';
  }

  @override
  String coverUnread(int unread) {
    String _temp0 = intl.Intl.pluralLogic(
      unread,
      locale: localeName,
      other: '$unread अध्याय पढ़ने बाकी',
      one: '1 अध्याय पढ़ने बाकी',
    );
    return '$_temp0';
  }

  @override
  String coverUnreadFresh(int unread, int fresh) {
    String _temp0 = intl.Intl.pluralLogic(
      unread,
      locale: localeName,
      other: '$unread अध्याय पढ़ने बाकी',
      one: '1 अध्याय पढ़ने बाकी',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fresh,
      locale: localeName,
      other: '$fresh नए',
      one: '1 नया',
    );
    return '$_temp0, जिनमें $_temp1';
  }

  @override
  String chartsDayNothing(String date) {
    return '$date: कुछ नहीं';
  }

  @override
  String chartsDayChapters(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$date: $_temp0';
  }

  @override
  String get kitClose => 'बंद करें';

  @override
  String get collectionSheetTitle => 'कलेक्शन';

  @override
  String collectionSheetTitleMany(int count) {
    return '$count सीरीज़ के कलेक्शन';
  }

  @override
  String get collectionSheetNew => 'नया';

  @override
  String get collectionSheetEmptyTitle => 'कोई कलेक्शन नहीं';

  @override
  String get collectionSheetEmptyMessage =>
      'ये अपने आप बढ़ती लाइब्रेरी को व्यवस्थित करने के लिए हैं।';

  @override
  String collectionSheetSeriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़',
      one: '1 सीरीज़',
    );
    return '$_temp0';
  }

  @override
  String get collectionSheetCreateTitle => 'नया कलेक्शन';

  @override
  String get collectionSheetEditTitle => 'कलेक्शन बदलें';

  @override
  String get collectionSheetNameHint => 'नाम';

  @override
  String get collectionSheetColor => 'रंग';

  @override
  String get collectionSheetCreate => 'बनाएँ';

  @override
  String get collectionSheetSave => 'सहेजें';

  @override
  String get cleanupTitle => 'जगह खाली करें?';

  @override
  String get cleanupSyncBusy =>
      'सिंक चल रहा है: उसके खत्म होने पर दोबारा कोशिश करें';

  @override
  String cleanupNotAllDeleted(String error) {
    return 'सब कुछ मिटाया नहीं जा सका: $error';
  }

  @override
  String cleanupDriveError(String error) {
    return 'Drive: $error। जो पहले हट चुके हैं, वे हटे ही रहते हैं';
  }

  @override
  String cleanupFreed(String size) {
    return '$size खाली हुआ';
  }

  @override
  String get cleanupNeedsNetwork => 'Drive से हटाने के लिए इंटरनेट चाहिए';

  @override
  String removeSeriesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ हटाएँ?',
      one: 'सीरीज़ हटाएँ?',
    );
    return '$_temp0';
  }

  @override
  String removeSeriesBody(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ये लाइब्रेरी से हट जाएँगी: फ़ोन पर इनके चैप्टर मिट जाएँगे और नए नहीं आएँगे। पढ़ने की प्रगति बनी रहेगी।',
      one:
          '“$title” लाइब्रेरी से हट जाएगी: फ़ोन पर उसके चैप्टर मिट जाएँगे और नए नहीं आएँगे। पढ़ने की प्रगति बनी रहेगी।',
    );
    return '$_temp0';
  }

  @override
  String get removeSeriesDrive =>
      'Drive पर फ़ोल्डर ट्रैश में जाता है: तीस दिन तक वहाँ से वापस लाया जा सकता है।';

  @override
  String get removeSeriesDriveNotOwned =>
      'Drive पर सीरीज़ बनी रहती है: लाइब्रेरी फ़ोल्डर आपके खाते का नहीं है, या Drive ने अभी पुष्टि नहीं की है, और Kagami सिर्फ़ वहीं हटाता है जहाँ आप मालिक हैं।';

  @override
  String get removeSeriesConfirm => 'हटाएँ';

  @override
  String removeSeriesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ हटा दी गईं।',
      one: 'सीरीज़ हटा दी गई।',
    );
    return '$_temp0';
  }

  @override
  String removeSeriesFailed(String error) {
    return 'सब कुछ हटाया नहीं जा सका: $error';
  }

  @override
  String get removeSeriesAction => 'लाइब्रेरी से हटाएँ';

  @override
  String cleanupIntroDrive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पढ़े हुए अध्याय अब भी Drive पर हैं।',
      one: 'एक पढ़ा हुआ अध्याय अब भी Drive पर है।',
    );
    return '$_temp0';
  }

  @override
  String cleanupIntroPhone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पढ़े हुए अध्याय अब भी फ़ोन में जगह घेर रहे हैं।',
      one: 'एक पढ़ा हुआ अध्याय अब भी फ़ोन में जगह घेर रहा है।',
    );
    return '$_temp0';
  }

  @override
  String get cleanupPhoneChapters => 'फ़ोन के अध्याय';

  @override
  String get cleanupDriveCache => 'Drive का कैश';

  @override
  String get cleanupDriveChapters => 'Drive के अध्याय';

  @override
  String cleanupApproxSize(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0 · लगभग $size';
  }

  @override
  String cleanupExactSize(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0 · $size';
  }

  @override
  String cleanupApproxSizeTrash(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0 · लगभग $size · ट्रैश में';
  }

  @override
  String get cleanupQuiet => 'इस सीरीज़ के लिए दोबारा न पूछें';

  @override
  String get cleanupWarnNotOnDrive =>
      'यह सीरीज़ Drive पर नहीं है: मिटाए गए अध्याय तब तक दोबारा नहीं पढ़े जा सकेंगे जब तक सिंक उन्हें वापस न ले आए।';

  @override
  String get cleanupWarnGoneEverywhere => 'वे न फ़ोन में रहेंगे, न Drive पर।';

  @override
  String get cleanupWarnStaysOnDrive =>
      'अध्याय Drive पर रहते हैं और वहीं से दोबारा पढ़े जा सकते हैं।';

  @override
  String get cleanupWarnTrash =>
      'Drive के ट्रैश से वे तीस दिन तक वापस मिल सकते हैं। सर्वर का इंडेक्स उन्हें अब भी गिनाता है: अगर सर्वर उन्हें दोबारा अपलोड करे, तो वे फिर Drive से पढ़े जा सकते हैं।';

  @override
  String get cleanupDelete => 'मिटाएँ';

  @override
  String get cleanupNotNow => 'अभी नहीं';

  @override
  String get cleanupSyncWarnExternal =>
      'अगर FolderSync फ़ोल्डर को दोनों दिशाओं में सिंक करता है, तो मिटाना Drive तक भी पहुँच सकता है; अगर वह सिर्फ़ डाउनलोड करता है, तो अगले दौर में अध्याय लौट सकते हैं।';

  @override
  String get cleanupSyncWarnOwn =>
      'सिंक इस चुनाव का सम्मान करता है: जो आप एक तरफ़ से हटाते हैं, वह दूसरी तरफ़ न लौटता है न मिटता है, हटाना लागू करने पर भी।';

  @override
  String get statsRangeMonth => '30 दिन';

  @override
  String get statsRangeQuarter => '3 महीने';

  @override
  String get statsRangeYear => 'एक साल';

  @override
  String get statsTitle => 'आँकड़े';

  @override
  String get statsUnavailable => 'आँकड़े निकाले नहीं जा सकते';

  @override
  String get statsChaptersRead => 'पढ़े अध्याय';

  @override
  String get statsSeriesInLibrary => 'लाइब्रेरी में सीरीज़';

  @override
  String statsMinutes(int count) {
    return '$count मिनट';
  }

  @override
  String statsHours(int count) {
    return '$count घंटे';
  }

  @override
  String get statsReadingTime => 'पढ़ने का समय';

  @override
  String get statsReadingTimeHint => 'पढ़ते समय मापा गया';

  @override
  String get statsPagesSeen => 'देखे गए पेज';

  @override
  String get statsStreak => 'लगातार दिन';

  @override
  String statsStreakRecord(int count) {
    return 'रिकॉर्ड: $count';
  }

  @override
  String get statsAverageRating => 'औसत रेटिंग';

  @override
  String statsRatedSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ को रेटिंग मिली',
      one: '1 सीरीज़ को रेटिंग मिली',
    );
    return '$_temp0';
  }

  @override
  String get statsChaptersOverTime => 'पढ़े अध्याय';

  @override
  String get statsPerWeek => 'प्रति सप्ताह';

  @override
  String get statsPerDay => 'प्रति दिन';

  @override
  String get statsActivityTitle => 'आप कब पढ़ते हैं';

  @override
  String get statsActivitySubtitle => 'हर दिन का एक चौकोर, पिछले छह महीनों के';

  @override
  String get statsShelfTitle => 'स्थिति के अनुसार लाइब्रेरी';

  @override
  String statsGenreOthers(int count) {
    return '$count और';
  }

  @override
  String get statsGenresTitle => 'आप जो शैलियाँ पढ़ते हैं';

  @override
  String get statsGenresSubtitle => 'आपकी शुरू की हुई सीरीज़ के आधार पर';

  @override
  String get statsRatingsTitle => 'आप कैसे रेटिंग देते हैं';

  @override
  String get statsRatingsSubtitle => 'हर रेटिंग पर कितनी सीरीज़';

  @override
  String get statsTopSeries => 'सबसे ज़्यादा पढ़ी सीरीज़';

  @override
  String get statsShapeTitle => 'लाइब्रेरी का स्वरूप';

  @override
  String get statsSyncedChapters => 'सिंक हुए अध्याय';

  @override
  String get statsStillUnread => 'अभी पढ़ने बाकी';

  @override
  String get statsOngoingSeries => 'जारी सीरीज़';

  @override
  String statsAnnouncedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय घोषित पर डाउनलोड नहीं हुए',
      one: '1 अध्याय घोषित पर डाउनलोड नहीं हुआ',
    );
    return '$_temp0';
  }

  @override
  String get statsBytesOnPhone => 'फ़ोन में घेरी जगह';

  @override
  String get statsNoHistory =>
      'इस अवधि में कुछ नहीं पढ़ा गया। इतिहास उस समय से शुरू होता है जब से ऐप ने उसे दर्ज करना शुरू किया।';

  @override
  String get dataDriveNotLinked => 'Drive जुड़ा नहीं है';

  @override
  String get dataChapterNotOnDrive => 'अध्याय Drive पर नहीं मिला';

  @override
  String get dataChapterNoPagesOnDrive => 'अध्याय के पेज Drive पर नहीं हैं';

  @override
  String get dataPageNotOnDrive => 'पेज Drive पर नहीं मिला';

  @override
  String get dataPrefetchCancelled => 'पहले से लोड करना रद्द हुआ';

  @override
  String get dataDriveAccessDenied => 'Google ने Drive की अनुमति नहीं दी';

  @override
  String get dataDriveOfflineNeverOpened =>
      'इंटरनेट नहीं है, और Drive की लाइब्रेरी इस फ़ोन पर कभी खोली नहीं गई';

  @override
  String get dataDriveSignedOut =>
      'Drive की लाइब्रेरी पढ़ने के लिए Google से साइन इन करें';

  @override
  String get dataSyncMissingFolderOrDirection => 'फ़ोल्डर या दिशा नहीं चुनी गई';

  @override
  String get dataSyncFailed => 'सिंक नहीं हो सका';

  @override
  String get dataSyncFolderUnreadable => 'फ़ोन का फ़ोल्डर पढ़ा नहीं जा रहा';

  @override
  String get dataSyncBusy => 'एक सिंक पहले से चल रहा है';

  @override
  String get dataSyncCancelled => 'सिंक रोका गया';

  @override
  String get dataSyncDirectionDownload => 'Drive से';

  @override
  String get dataSyncDirectionUpload => 'Drive पर';

  @override
  String get dataSyncDirectionBoth => 'दोनों';

  @override
  String dataServerInviteTitle(String sender) {
    return '$sender ने आपको अपने सर्वर का एक्सेस दिया है';
  }

  @override
  String dataServerInviteText(String serverName) {
    return '«$serverName» जोड़ें और वह मांगा आपके Drive पर डाउनलोड करेगा, फ़ोन बंद होने पर भी।';
  }

  @override
  String get dataServerSignInRequired =>
      'सर्वर इस्तेमाल करने के लिए Google से साइन इन करें।';

  @override
  String get dataServerNotLinked => 'कोई सर्वर जुड़ा नहीं है।';

  @override
  String dataServerUserNotNotified(String email, String url) {
    return '$email सर्वर इस्तेमाल कर सकता है, पर मैं उसे सूचित नहीं कर सका: उसे यह पता खुद भेज दें: $url।';
  }

  @override
  String get dataPickLibraryFolderTitle => 'मांगा लाइब्रेरी का फ़ोल्डर चुनें';

  @override
  String get dataCloudSignInNotEnabled =>
      'इस प्रोजेक्ट में Google से साइन इन अभी चालू नहीं है';

  @override
  String get dataCloudNoConnection => 'इंटरनेट नहीं है';

  @override
  String get dataCloudNoSignIn => 'साइन इन नहीं है';

  @override
  String get dataCloudNoIdentityToken => 'Google ने पहचान टोकन नहीं दिया';

  @override
  String get dataCloudSignInFailed => 'साइन इन नहीं हो सका';

  @override
  String get dataCloudSignInInterrupted => 'साइन इन बीच में रुक गया';

  @override
  String get dataCloudGoogleNotConfigured =>
      'इस ऐप के लिए Google कॉन्फ़िगर नहीं है';

  @override
  String get dataCloudGoogleSignInFailed => 'Google से साइन इन नहीं हो सका';

  @override
  String get dataCloudBackendUnavailable =>
      'यह सुविधा इस बिल्ड के बैकएंड पर उपलब्ध नहीं है';

  @override
  String get dataCloudTooLarge =>
      'आपका निजी डेटा बैकएंड की 16 MiB सीमा से बड़ा है: यह इस फ़ोन पर रहेगा, लेकिन सिंक नहीं होगा';

  @override
  String dataNewChaptersNotification(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नए अध्याय आए हैं',
      one: 'एक नया अध्याय आया है',
    );
    return '$_temp0';
  }

  @override
  String dataNewSiteChaptersNotification(int count, String site) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$site पर $count नए अध्याय आए हैं',
      one: '$site पर एक नया अध्याय आया है',
    );
    return '$_temp0';
  }

  @override
  String get dataArchivePhoneFolderMissing => 'फ़ोन का फ़ोल्डर नहीं चुना गया।';

  @override
  String get dataArchiveDriveFolderMissing => 'Drive का फ़ोल्डर नहीं चुना गया।';

  @override
  String dataChapterLabel(String number) {
    return 'अध्याय $number';
  }

  @override
  String get dataLibraryMissing =>
      'फ़ोल्डर मौजूद नहीं है या पढ़ा नहीं जा सकता।';

  @override
  String get dataLibraryNotIndexed =>
      'फ़ोल्डर में library.json नहीं है: लाइब्रेरी लिखने वाले आर्काइवर से इंडेक्स फिर से बनवाने होंगे।';

  @override
  String get dataLibraryUnreadable =>
      'library.json पढ़ा नहीं जा सकता या वह मान्य MALF इंडेक्स नहीं है।';

  @override
  String get dataLibraryUnsupported =>
      'library.json इस ऐप से नए फ़ॉर्मेट वर्शन का इस्तेमाल करता है।';

  @override
  String get dataReaderModeContinuous => 'लगातार';

  @override
  String get dataReaderModePaged => 'पेज-दर-पेज';

  @override
  String get dataReaderDirectionLtr => 'बाएँ → दाएँ';

  @override
  String get dataReaderDirectionRtl => 'दाएँ → बाएँ';

  @override
  String get dataReaderFitWidth => 'चौड़ाई';

  @override
  String get dataReaderFitHeight => 'ऊँचाई';

  @override
  String get dataReaderFitOriginal => 'मूल';

  @override
  String get dataReaderBackgroundBlack => 'काला';

  @override
  String get dataReaderBackgroundGrey => 'स्लेटी';

  @override
  String get dataReaderBackgroundWhite => 'सफ़ेद';

  @override
  String readerProbeFrames(String frames, String budget) {
    return 'फ़्रेम $frames · सीमा $budget ms';
  }

  @override
  String readerProbeSlow(
    String build,
    String buildMax,
    String raster,
    String rasterMax,
  ) {
    return 'धीमे UI $build (अधिकतम $buildMax ms) · GPU $raster (अधिकतम $rasterMax ms)';
  }

  @override
  String readerProbeLate(String late, String lateMax) {
    return 'देर से शुरू $late (अधिकतम $lateMax ms)';
  }

  @override
  String readerProbeScroll(String scroll, String missed, String gap) {
    return 'स्क्रोल में $scroll · छूटे $missed (अधिकतम अंतराल $gap ms)';
  }

  @override
  String readerProbeSources(
    String tiles,
    String whole,
    String phone,
    String phoneMade,
  ) {
    return 'टाइल $tiles · पूरे $whole · फ़ोन के $phone (बने $phoneMade)';
  }

  @override
  String readerProbeNative(String bands, String textures, String decodes) {
    return 'नेटिव $bands (टेक्सचर $textures) · डिकोड किए पेज $decodes';
  }

  @override
  String readerProbeDecode(
    String decode,
    String decodeMax,
    String arrival,
    String arrivalMax,
  ) {
    return 'डिकोड $decode ms (अधिकतम $decodeMax) · आगमन $arrival ms (अधिकतम $arrivalMax)';
  }

  @override
  String readerProbeMemory(
    String copy,
    String gc,
    String gcMs,
    String blocking,
    String blockingMs,
  ) {
    return 'कॉपी अधिकतम $copy ms · GC Android $gc ($gcMs ms) · ब्लॉकिंग $blocking ($blockingMs ms)';
  }

  @override
  String readerProbeWaits(String drive, String fallbacks) {
    return 'Drive से इंतज़ार $drive · Dart फ़ॉलबैक $fallbacks';
  }

  @override
  String readerProbeJumps(String corrections, String jumps, String jumped) {
    return 'सुधार $corrections · छलाँगें $jumps ($jumped px)';
  }

  @override
  String get serverCheckDaily => 'नए अध्यायों की रोज़ाना जाँच';

  @override
  String serverCheckDailyAt(String clock) {
    return 'हर दिन $clock बजे, सर्वर के समय से';
  }

  @override
  String get serverCheckDailyOff =>
      'बंद: नए अध्याय सिर्फ़ हाथ से डाउनलोड होते हैं';

  @override
  String get serverCheckByPhone =>
      'बंद: सेटिंग में चुने अनुसार, फ़ॉलो की गई सीरीज़ फ़ोन जाँचता है';

  @override
  String serverCheckLast(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ में नए अध्याय',
      one: '1 सीरीज़ में नए अध्याय',
      zero: 'कोई नया अध्याय नहीं',
    );
    return 'पिछली जाँच $when: $_temp0';
  }

  @override
  String get serverCheckTimeHelp => 'जाँच का समय';

  @override
  String get seriesRatingInviteTitle => 'आप इसे कितने अंक देंगे?';

  @override
  String get seriesRatingInviteBody =>
      'रेटिंग से लाइब्रेरी को फ़िल्टर और क्रमबद्ध किया जाता है, और यह आँकड़ों में गिनी जाती है।';

  @override
  String get seriesRatingInviteRate => 'रेटिंग दें';

  @override
  String get seriesRatingInviteIgnore => 'अनदेखा करें';

  @override
  String get seriesRatingInviteNever => 'दोबारा न पूछें';

  @override
  String get settingsRatingInvite => 'सीरीज़ खोलने पर रेटिंग माँगें';

  @override
  String get settingsRatingInviteNote =>
      'बिना रेटिंग वाली सीरीज़ के पेज पर रेटिंग देने का सुझाव दिखता है';

  @override
  String get archiveModeCard => 'सिर्फ़ कार्ड';

  @override
  String get archiveModeCardLine =>
      'कोई अध्याय नहीं: स्थिति, रेटिंग और आप कहाँ तक पहुँचे';

  @override
  String get archiveModeCardHint =>
      'अध्याय डाउनलोड किए बिना सीरीज़ को लाइब्रेरी में सहेजता है: कवर, मेटाडेटा, अध्यायों की सूची और साइट का लिंक। बताइए आप कहाँ तक पहुँचे: वह अध्याय और उससे पहले के पढ़े हुए माने जाएँगे। अध्याय बाद में डाउनलोड किए जा सकते हैं।';

  @override
  String get archiveReachedSection => 'यहाँ तक पढ़ा…';

  @override
  String get archiveReachedHint => 'आख़िरी पढ़े हुए अध्याय पर टैप करें।';

  @override
  String get archiveReachedNone => 'शुरू नहीं किया';

  @override
  String get archiveChapterReached => 'यहाँ तक पढ़ा';

  @override
  String get archiveCardServer =>
      'कार्ड फ़ोन सहेजता है: जुड़ा हुआ सर्वर सिर्फ़ अध्याय डाउनलोड करता है।';

  @override
  String get archiveCardNotesHint => 'अपने लिए एक नोट (वैकल्पिक)';

  @override
  String archiveSummaryCard(String where) {
    return 'कार्ड सहेजता है, कोई अध्याय डाउनलोड नहीं · $where';
  }

  @override
  String archiveSummaryCardReached(String number, String where) {
    return '$number तक पढ़ा हुआ कार्ड सहेजता है, कोई अध्याय डाउनलोड नहीं · $where';
  }

  @override
  String get archiveSaveCard => 'कार्ड सहेजें';

  @override
  String archiveCardQueuedSnack(String title) {
    return '“$title” का कार्ड सहेजा गया: कवर और अध्यायों की सूची जल्द ही आ जाएगी।';
  }

  @override
  String archiveCardProgress(String message) {
    return 'कार्ड · $message';
  }

  @override
  String archiveJobCard(String destination) {
    return 'कार्ड · $destination';
  }

  @override
  String archiveJobCardUpdate(String destination) {
    return 'कार्ड का अपडेट · $destination';
  }

  @override
  String archiveRecentCard(String when) {
    return 'कार्ड · $when';
  }

  @override
  String archiveCheckCards(String names) {
    return '$names के कार्ड में नए अध्याय सूची में जुड़े, डाउनलोड नहीं हुए';
  }

  @override
  String get seriesOpenSite => 'साइट पर खोलें';

  @override
  String get seriesRefreshCard => 'कार्ड अपडेट करें';

  @override
  String get seriesDownloadMore => 'और अध्याय डाउनलोड करें';

  @override
  String get seriesStartDownload => 'डाउनलोड शुरू करें';

  @override
  String get seriesStartDownloadMessage =>
      'यह सीरीज़ सिर्फ़ एक कार्ड है: अध्याय साइट पर हैं। आख़िरी पढ़े अध्याय के बाद वाले से डाउनलोड करें और यहीं पढ़ें।';

  @override
  String get seriesReadFromSite => 'साइट से पढ़ें';

  @override
  String get seriesStartReadMessage =>
      'यह सीरीज़ सिर्फ़ एक कार्ड है: अध्याय साइट पर हैं। पन्ने आते-आते उन्हें वहीं से पढ़ें, या आख़िरी पढ़े अध्याय के बाद वाले से डाउनलोड करके यहाँ रखें।';

  @override
  String get seriesDownloadFromSite => 'साइट से डाउनलोड करें';

  @override
  String get seriesDownloadFromSiteQueued => 'साइट से कतार में';

  @override
  String get coverCardBadge => 'कार्ड';

  @override
  String coverReached(String number) {
    return 'अध्याय $number तक पहुँचे';
  }

  @override
  String get libraryOnlyCards => 'केवल कार्ड';

  @override
  String get seriesReachedTitle => 'यहाँ तक पहुँचे';

  @override
  String get seriesReachedNone => 'शुरू नहीं किया';

  @override
  String seriesReachedChapter(String number) {
    return 'अध्याय $number';
  }

  @override
  String get seriesReachedSearch => 'अध्याय खोजें';

  @override
  String get seriesReachedNumberHint => 'अध्याय संख्या';

  @override
  String get seriesReachedNumberHelp =>
      'जैसे साइट पर लिखा है, उदाहरण 52। हटाने के लिए खाली छोड़ें।';

  @override
  String get seriesReachedBackTitle => 'पीछे जाएँ?';

  @override
  String seriesReachedBackMessage(String chapter) {
    return '«$chapter» के बाद के अध्याय पढ़े हुए ही चिह्नित रहेंगे: उन्हें फिर अनपढ़ा करने के लिए अध्याय सूची में निशान हटाएँ।';
  }

  @override
  String get seriesReachedBackConfirm => 'बदलें';

  @override
  String get seriesCardEmptyTitle => 'बिना अध्यायों वाला कार्ड';

  @override
  String get seriesCardEmptyMessage =>
      'Kagami इस साइट से डाउनलोड नहीं करता, लेकिन कार्ड में स्थिति, रेटिंग, नोट और पढ़ने का स्थान रहता है।';

  @override
  String get seriesLinkSite => 'साइट से जोड़ें';

  @override
  String get seriesLinkTitle => 'साइट से जोड़ें';

  @override
  String get seriesLinkMessage =>
      'किसी ऐसी साइट पर श्रृंखला का लिंक चिपकाएँ जहाँ से Kagami डाउनलोड कर सकता है। स्थिति, रेटिंग, नोट, संग्रह और पढ़ने का स्थान असली श्रृंखला पर चले जाते हैं, और यह कार्ड हटा दिया जाता है।';

  @override
  String get seriesLinkHint => 'श्रृंखला का लिंक';

  @override
  String get seriesLinkContinue => 'जारी रखें';

  @override
  String seriesLinkDone(String title) {
    return '«$title» जुड़ गई: काम पूरा होने पर श्रृंखला लाइब्रेरी में दिखेगी।';
  }

  @override
  String get seriesSwitchProvider => 'प्रोवाइडर बदलें';

  @override
  String get seriesSwitchMessage =>
      'वह प्रोवाइडर चुनें जहाँ से सीरीज़ फिर से डाउनलोड करनी है। अध्याय, पेज और मेटाडेटा वहाँ से फिर से डाउनलोड होंगे और मौजूदा कॉपी हटा दी जाएगी, Drive पर रीसायकल बिन में। स्थिति, रेटिंग, नोट, संग्रह, पढ़े गए अध्याय और पढ़ने की जगह अध्याय-दर-अध्याय नई सीरीज़ में चले जाएँगे।';

  @override
  String get seriesSwitchOther => 'दूसरा चुनने के लिए टैप करें';

  @override
  String seriesSwitchSearching(String title, String site) {
    return '$site पर \"$title\" खोजा जा रहा है…';
  }

  @override
  String seriesSwitchNotFound(String title, String site) {
    return '$site पर \"$title\" नहीं मिली। शायद वहाँ इसका दूसरा नाम है: नीचे खोजें और सही वाली चुनें।';
  }

  @override
  String seriesSwitchSearchHint(String site) {
    return '$site पर खोजें';
  }

  @override
  String seriesSwitchDone(String title, String site) {
    return '\"$title\" अब $site से आती है: काम पूरा होने पर लाइब्रेरी में दिखेगी।';
  }

  @override
  String seriesSwitchMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'पढ़े गए $count अध्याय नई साइट पर नहीं हैं और सिर्फ़ इतिहास में रहेंगे।',
      one: 'पढ़ा गया एक अध्याय नई साइट पर नहीं है और सिर्फ़ इतिहास में रहेगा।',
    );
    return '$_temp0';
  }

  @override
  String get archiveManualAction => 'बिना लिंक के जोड़ें';

  @override
  String get archiveManualUnsupported =>
      'Kagami इस साइट से डाउनलोड नहीं कर सकता: आप इसे शीर्षक और लिंक वाले कार्ड के रूप में सहेज सकते हैं, पर अध्याय डाउनलोड नहीं होंगे।';

  @override
  String get archiveManualUnsupportedAction => 'कार्ड के रूप में सहेजें';

  @override
  String get archiveManualTitle => 'मैन्युअल कार्ड';

  @override
  String get archiveManualTitleHint => 'शीर्षक';

  @override
  String get archiveManualTitleRequired => 'शीर्षक लिखें।';

  @override
  String get archiveManualLinkHint => 'सीरीज़ पेज का लिंक (वैकल्पिक)';

  @override
  String get archiveManualSupported =>
      'Kagami इस साइट को पढ़ सकता है: सामान्य रास्ते से आपको अध्यायों की सूची मिलती है और आप उन्हें डाउनलोड कर सकते हैं।';

  @override
  String get archiveManualSupportedAction => 'सामान्य रास्ता अपनाएँ';

  @override
  String get archiveManualNoDownload =>
      'इस साइट के अध्याय डाउनलोड नहीं हो सकते: केवल लिंक रहता है, और पेज बताए तो शीर्षक व कवर भी।';

  @override
  String get archiveManualReachedHint => 'इस अध्याय तक पहुँचा (जैसे 52)';

  @override
  String get archiveManualWhereDrive =>
      'कार्ड Drive में, लाइब्रेरी फ़ोल्डर में सहेजा जाएगा।';

  @override
  String get archiveManualWherePhone => 'कार्ड फ़ोन में सहेजा जाएगा।';

  @override
  String get archiveManualSave => 'कार्ड सहेजें';

  @override
  String archiveManualSaved(String title) {
    return '«$title» का कार्ड सहेज लिया गया।';
  }

  @override
  String archiveManualExists(String title) {
    return 'यह लिंक पहले से लाइब्रेरी में है: «$title»।';
  }

  @override
  String get archiveManualNeedsDrive =>
      'कार्ड को Drive में सहेजने के लिए लिखने की अनुमति चाहिए।';

  @override
  String archiveManualFailed(String error) {
    return 'कार्ड सहेजा नहीं जा सका: $error';
  }

  @override
  String get archiveImportAction => 'कई लिंक आयात करें';

  @override
  String get archiveImportTitle => 'कई लिंक आयात करें';

  @override
  String get archiveImportIntro =>
      'लिंक चिपकाएँ: ब्राउज़र के टैब, एक सूची, या JSON। हर मंगा अध्याय डाउनलोड किए बिना लाइब्रेरी में एक कार्ड बन जाता है; अध्याय के लिंक से, उस अध्याय तक पढ़ा हुआ माना जाता है।';

  @override
  String get archiveImportHint => 'लिंक वाला टेक्स्ट यहाँ चिपकाएँ…';

  @override
  String archiveImportFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लिंक मिले',
      one: 'एक लिंक मिला',
      zero: 'कोई लिंक नहीं मिला',
    );
    return '$_temp0';
  }

  @override
  String get archiveImportWhereDrive =>
      'कार्ड Drive पर, लाइब्रेरी फ़ोल्डर में सहेजे जाते हैं।';

  @override
  String get archiveImportWherePhone => 'कार्ड फ़ोन पर सहेजे जाते हैं।';

  @override
  String get archiveImportCollection => 'किसी संग्रह में जोड़ें';

  @override
  String get archiveImportCollectionNone => 'कोई संग्रह नहीं';

  @override
  String get archiveImportPause => 'लिंकों के बीच विराम';

  @override
  String get archiveImportPauseHint =>
      'सीरीज़ साइट से एक-एक करके पढ़ी जाती हैं: लंबा विराम साइटों पर कम भार डालता है।';

  @override
  String archiveImportSeconds(int seconds) {
    return '$seconds से';
  }

  @override
  String archiveImportStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लिंक आयात करें',
      one: 'एक लिंक आयात करें',
    );
    return '$_temp0';
  }

  @override
  String get archiveImportStop => 'रोकें';

  @override
  String get archiveImportResume => 'जारी रखें';

  @override
  String get archiveImportWaiting => 'प्रतीक्षा में';

  @override
  String get archiveImportRunning => 'जारी है…';

  @override
  String get archiveImportSaved => 'कार्ड के रूप में सहेजा गया';

  @override
  String archiveImportSavedReached(String chapter) {
    return 'कार्ड के रूप में सहेजा गया · अध्याय $chapter तक पढ़ा';
  }

  @override
  String get archiveImportManual =>
      'मैनुअल कार्ड: Kagami इसके अध्याय डाउनलोड नहीं कर पाएगा';

  @override
  String archiveImportKnown(String title) {
    return 'पहले से लाइब्रेरी में: “$title”';
  }

  @override
  String get archiveImportQueued => 'पहले से कतार में';

  @override
  String get archiveImportNeedsCheck => 'साइट जाँच माँग रही है';

  @override
  String get archiveImportVerify => 'जाँचें';

  @override
  String get archiveImportRetry => 'फिर कोशिश करें';

  @override
  String get archiveImportCheckHint =>
      'कुछ साइटें ब्राउज़र जाँच माँगती हैं: किसी एक पर टैप करके जाँच पूरी करें, उसी साइट के बाकी लिंक अपने आप फिर शुरू होंगे।';

  @override
  String archiveImportProgress(int done, int total) {
    return '$total में से $done';
  }

  @override
  String archiveImportCountSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्ड',
      one: '1 कार्ड',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountManual(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मैनुअल',
      one: '1 मैनुअल',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountKnown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पहले से मौजूद',
      one: '1 पहले से मौजूद',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count त्रुटियाँ',
      one: '1 त्रुटि',
    );
    return '$_temp0';
  }

  @override
  String archiveImportCountCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count जाँचने बाकी',
      one: '1 जाँचना बाकी',
    );
    return '$_temp0';
  }

  @override
  String get archiveImportLeaveTitle => 'आयात रोकें?';

  @override
  String get archiveImportLeaveBody =>
      'पहले से सहेजे कार्ड बने रहेंगे; बाकी लिंक आयात नहीं होंगे।';

  @override
  String get archiveImportLeaveConfirm => 'रोकें और बाहर निकलें';

  @override
  String get shareNoLinks => 'साझा किए गए टेक्स्ट में कोई लिंक नहीं है।';

  @override
  String dataVerifyTitle(String sites) {
    return '$sites सत्यापन माँग रहा है';
  }

  @override
  String dataVerifyText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'जाँच $count सीरीज़ नहीं पढ़ सकी। सत्यापन पूरा करने के लिए टैप करें।',
      one: 'जाँच एक सीरीज़ नहीं पढ़ सकी। सत्यापन पूरा करने के लिए टैप करें।',
    );
    return '$_temp0';
  }

  @override
  String archiveGatedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ सत्यापन की प्रतीक्षा में हैं',
      one: 'एक सीरीज़ सत्यापन की प्रतीक्षा में है',
    );
    return '$_temp0';
  }

  @override
  String archiveGatedBody(String sites) {
    return '$sites «Verify you are human» पर टिक करने को कहता है, और अपने-आप होने वाली जाँच ऐसा नहीं करती। इसे आप ख़ुद पूरा करें: जाँच इन्हीं सीरीज़ से फिर शुरू होगी।';
  }

  @override
  String get archiveGatedAction => 'सत्यापित करें';

  @override
  String get archiveGatedNothing =>
      'सत्यापन पूरा नहीं हुआ: सीरीज़ अब भी प्रतीक्षा में हैं।';

  @override
  String get archiveGatedChecking =>
      'सत्यापन पूरा हुआ, सीरीज़ जाँची जा रही हैं…';

  @override
  String archiveCheckQueuedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़ के नए अध्याय',
      one: 'एक सीरीज़ के नए अध्याय',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoCleanup => 'स्वचालित सफ़ाई';

  @override
  String get settingsAutoCleanupRead => 'पढ़े हुए अध्याय हटाएँ';

  @override
  String get settingsAutoCleanupReadNote =>
      'फ़ोन से और Drive से (ट्रैश में), अपने-आप। पढ़ने की जगह और पढ़े हुए अध्याय बने रहते हैं';

  @override
  String get settingsAutoCleanupSharedRead =>
      'किसी साझा लाइब्रेरी से पढ़ा गया अध्याय पढ़ा हुआ माना जाता है: आपके Drive की प्रति भी हट जाती है।';

  @override
  String get settingsAutoCleanupIdle => 'छोड़ी गई सीरीज़ के अध्याय हटाएँ';

  @override
  String settingsAutoCleanupIdleNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return 'बिना पढ़े अध्याय भी, जब किसी सीरीज़ को $_temp0 से नहीं पढ़ा गया हो';
  }

  @override
  String get settingsAutoCleanupPause => 'छोड़ी गई सीरीज़ को रोक दें';

  @override
  String settingsAutoCleanupPauseNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '«पढ़ रहे हैं» वाली सीरीज़ $_temp0 से न पढ़ी जाएँ तो «रुकी हुई» हो जाती हैं';
  }

  @override
  String get settingsAutoCleanupIdleAfter => 'कितने समय बाद';

  @override
  String settingsAutoCleanupDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get settingsAutoCleanupPhoneOnly =>
      'Drive पर लिखने की अनुमति के बिना, अध्याय केवल फ़ोन से हटाए जाते हैं';

  @override
  String homeUpdatesMore(int count) {
    return 'और ($count)';
  }

  @override
  String get homeUpdatesLess => 'कम दिखाएँ';

  @override
  String get settingsHomeUpdates => 'होम पर अपडेट';

  @override
  String get settingsHomeUpdatesShown => 'दिखाई जाने वाली सीरीज़';

  @override
  String get settingsHomeUpdatesShownNote => 'बाक़ी «और» छूने पर दिखती हैं';

  @override
  String settingsHomeUpdatesSeries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़',
      one: '1 सीरीज़',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeUpdatesMaxPending => 'अधिकतम नए अध्याय';

  @override
  String get settingsHomeUpdatesMaxPendingNote =>
      'आख़िरी पढ़े गए के बाद इससे ज़्यादा अध्याय वाली सीरीज़ अपडेट नहीं मानी जाती';

  @override
  String settingsHomeUpdatesChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0';
  }

  @override
  String get collectionPropsTitle => 'संग्रह के गुण';

  @override
  String get collectionPropsEntry => 'गुण';

  @override
  String get collectionsHasProps => 'सक्रिय गुण हैं';

  @override
  String get collectionPropsAutoTitle => 'स्वचालित जोड़';

  @override
  String get collectionPropsAutoNote =>
      'सभी नियमों पर खरी उतरने वाली सीरीज़ अपने आप जुड़ जाती हैं। हाथ से हटाई गई सीरीज़ वापस नहीं आती।';

  @override
  String get collectionPropsTypes => 'प्रकार';

  @override
  String get collectionPropsTags => 'शैलियाँ और टैग (सभी ज़रूरी)';

  @override
  String get collectionPropsTagSearch => 'टैग खोजें';

  @override
  String get collectionPropsShelf => 'पढ़ने की स्थिति';

  @override
  String get collectionPropsRelease => 'प्रकाशन';

  @override
  String get collectionPropsProviders => 'साइट';

  @override
  String get collectionPropsMinRating => 'न्यूनतम रेटिंग';

  @override
  String get collectionPropsFavorite => 'केवल पसंदीदा';

  @override
  String get collectionPropsTraitsTitle => 'संग्रह की सभी सीरीज़ के लिए';

  @override
  String get collectionPropsMuted => 'अपडेट म्यूट करें';

  @override
  String get collectionTraitHidden => 'छिपाएँ';

  @override
  String get collectionTraitHiddenHint =>
      'कोई सूचना नहीं; शृंखलाएँ केवल संग्रह खोलने पर दिखती हैं';

  @override
  String get collectionPropsKeepChapters => 'स्वचालित सफ़ाई से बाहर रखें';

  @override
  String get collectionPropsNoAutoPause => 'स्वचालित विराम से बाहर रखें';

  @override
  String get collectionPropsNoRatingInvite => 'रेटिंग न माँगें';

  @override
  String get collectionPropsApply => 'लागू करें';

  @override
  String get settingsReadAhead => 'पढ़ते-पढ़ते डाउनलोड';

  @override
  String get settingsReadAheadWindow => 'तैयार रखने वाले अध्याय';

  @override
  String get settingsReadAheadWindowNote =>
      'पढ़ते-पढ़ते डाउनलोड होने वाली सभी सीरीज़ में, जो अध्याय आप पढ़ रहे हैं उसके आगे कितने डाउनलोड किए हुए अध्याय रहें';

  @override
  String archiveSiteBroken(String site) {
    return 'साइट $site काम नहीं कर रही: वह बदल गई है और Kagami को अपडेट करना होगा।';
  }

  @override
  String get elsewhereTitle => 'अन्य साइटों पर';

  @override
  String get elsewhereChecking => 'अन्य साइटों पर सीरीज़ खोजी जा रही है…';

  @override
  String elsewhereChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0';
  }

  @override
  String elsewhereLatest(String chapter) {
    return 'नवीनतम: अध्याय $chapter';
  }

  @override
  String elsewhereLatestAt(String chapter, String date) {
    return 'नवीनतम: अध्याय $chapter, $date';
  }

  @override
  String elsewhereAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय आगे',
      one: '1 अध्याय आगे',
    );
    return '$_temp0';
  }

  @override
  String elsewhereBehind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय पीछे',
      one: '1 अध्याय पीछे',
    );
    return '$_temp0';
  }

  @override
  String get elsewhereSame => 'वही अध्याय';

  @override
  String get elsewhereMissing => 'यहाँ नहीं है';

  @override
  String get elsewhereBroken => 'साइट काम नहीं कर रही';

  @override
  String get elsewhereGated => 'ब्राउज़र सत्यापन माँगता है';

  @override
  String get elsewhereError => 'जवाब नहीं दिया';

  @override
  String get elsewhereSwitch => 'इस साइट पर जाएँ';

  @override
  String get elsewhereSiteAction => 'और कहाँ पढ़ें';

  @override
  String elsewhereSiteTitle(String site) {
    return '$site की सीरीज़';
  }

  @override
  String get elsewhereSiteEmpty =>
      'लाइब्रेरी की कोई सीरीज़ इस साइट से नहीं है।';

  @override
  String get elsewhereSiteUnknown => 'अभी तक अन्य साइटों पर नहीं खोजी गई';

  @override
  String get elsewhereSiteNowhere => 'अन्य साइटों पर नहीं मिली';

  @override
  String get elsewhereSiteOffline =>
      'केवल वही दिखता है जो पहले मिल चुका था। Kagami Server जुड़ा हो तो सभी सीरीज़ खोजी जाती हैं।';

  @override
  String get sitesTitle => 'साइटें';

  @override
  String get sitesEntrySubtitle => 'शामिल साइटें और जो आप जोड़ते हैं';

  @override
  String get sitesBuiltInSection => 'ऐप में शामिल';

  @override
  String get sitesAddedSection => 'जोड़ी गई';

  @override
  String get sitesNoneAdded => 'कोई साइट नहीं जोड़ी गई।';

  @override
  String get sitesNoLibrary =>
      'लाइब्रेरी के रूप में Drive या फ़ोन का फ़ोल्डर चाहिए: साइटें वहीं सहेजी जाती हैं।';

  @override
  String sitesVersion(int version) {
    return 'संस्करण $version';
  }

  @override
  String sitesReplaces(String name) {
    return '$name की जगह लेती है';
  }

  @override
  String get sitesBroken => 'फ़ाइल खराब है';

  @override
  String get sitesUpdateNow => 'अभी अपडेट करें';

  @override
  String get sitesUpdated => 'साइट अपडेट हो गई।';

  @override
  String get sitesUpToDate => 'कुछ नया नहीं: साइट अप टू डेट है।';

  @override
  String get sitesRemove => 'हटाएँ';

  @override
  String sitesRemoveTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get sitesRemoveBody =>
      'इस साइट की सीरीज़ लाइब्रेरी में रहती हैं, पर साइट लौटने तक अपडेट नहीं होतीं।';

  @override
  String get sitesAdd => 'साइट जोड़ें';

  @override
  String get sitesAddHint => 'फ़ाइल का लिंक या चिपकाया टेक्स्ट';

  @override
  String get sitesAddCheck => 'जाँचें';

  @override
  String get sitesInvalid => 'फ़ाइल मान्य नहीं है';

  @override
  String get sitesFetchFailed => 'फ़ाइल डाउनलोड नहीं हो सकी';

  @override
  String get sitesPreviewHosts => 'पन्ने यहाँ से माँगेगी';

  @override
  String get sitesTryTitle => 'इंस्टॉल से पहले आज़माएँ (वैकल्पिक)';

  @override
  String get sitesTryHint => 'एक खोज या सीरीज़ का लिंक';

  @override
  String get sitesTry => 'आज़माएँ';

  @override
  String sitesTrySeries(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: 'एक अध्याय',
    );
    return '$title: $_temp0';
  }

  @override
  String sitesTryResults(int count, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परिणाम, पहला: $first',
      one: 'एक परिणाम: $first',
      zero: 'कोई परिणाम नहीं',
    );
    return '$_temp0';
  }

  @override
  String get sitesTryFailed => 'आज़माइश विफल रही';

  @override
  String sitesFault(String phase, String field) {
    return 'चरण: $phase · फ़ील्ड: $field';
  }

  @override
  String sitesFaultPhase(String phase) {
    return 'चरण: $phase';
  }

  @override
  String get sitesInstall => 'इंस्टॉल करें';

  @override
  String sitesInstalled(String name) {
    return '$name इंस्टॉल हो गई।';
  }

  @override
  String get seriesKindManga => 'मंगा';

  @override
  String get seriesKindManhwa => 'मनह्वा';

  @override
  String get seriesKindManhua => 'मनह्वा (चीनी)';

  @override
  String get seriesKindOther => 'अन्य';

  @override
  String get collectionPropsBinding => 'अनिवार्य';

  @override
  String get collectionPropsBindingNote =>
      'केवल मापदंडों में आने वाली सीरीज़ ही संग्रह में रह सकती हैं, हाथ से जोड़ने पर भी।';

  @override
  String collectionBindingWillRemove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'मापदंडों में न आने वाली $count सीरीज़ संग्रह से बाहर हो जाएँगी',
      one: 'मापदंडों में न आने वाली एक सीरीज़ संग्रह से बाहर हो जाएगी',
    );
    return '$_temp0';
  }

  @override
  String collectionBindingRefused(String title, String collection) {
    return '«$title» «$collection» के मापदंडों में नहीं आती';
  }

  @override
  String collectionBindingRefusedMany(int count, String collection) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीरीज़',
      one: 'एक सीरीज़',
    );
    return '$_temp0 «$collection» के मापदंडों में नहीं आती';
  }

  @override
  String get collectionBindingLockTip => 'अनिवार्य संग्रह';

  @override
  String get accessDurationWeek => 'एक सप्ताह';

  @override
  String get accessDurationMonth => 'एक महीना';

  @override
  String get accessDurationQuarter => 'तीन महीने';

  @override
  String get accessDurationYear => 'एक साल';

  @override
  String get accessDurationNever => 'कभी समाप्त नहीं';

  @override
  String serverUserExpires(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString को समाप्त होगा';
  }

  @override
  String get serverUserExpired => 'समाप्त';

  @override
  String get serverUserRenew => 'नवीनीकरण';

  @override
  String serverUserRenewTitle(String email) {
    return '$email की पहुँच का नवीनीकरण';
  }

  @override
  String serverMyAccessExpires(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'आपकी पहुँच $dateString को समाप्त होगी';
  }

  @override
  String get serverAccessExpired =>
      'पहुँच समाप्त हो गई: सर्वर वाले से इसका नवीनीकरण करने को कहें';

  @override
  String dataServerExpiryTitle(String serverName) {
    return '«$serverName» तक आपकी पहुँच जल्द समाप्त होने वाली है';
  }

  @override
  String dataServerExpiryText(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString को समाप्त होगा: सर्वर वाले से इसका नवीनीकरण करने को कहें।';
  }

  @override
  String get driveShareTitle => 'मेरी लाइब्रेरी कौन पढ़ सकता है';

  @override
  String get driveShareEntryNote => 'Drive पर फ़ोल्डर कौन देख सकता है और कब तक';

  @override
  String driveShareIntro(String folder) {
    return 'जिसे चाहें उसका Google खाता जोड़ें: वह चुनी हुई अवधि तक Drive पर फ़ोल्डर «$folder» केवल पढ़ सकेगा।';
  }

  @override
  String get driveShareConsentTitle => 'Drive पर एक और अनुमति चाहिए';

  @override
  String driveShareConsentBody(String folder) {
    return 'जिसे आप जोड़ेंगे वह फ़ोल्डर «$folder» की सभी फ़ाइलें देखेगा, सिर्फ़ लाइब्रेरी नहीं। साझा करना संभालने के लिए Google एक और अनुमति माँगेगा। फ़ोल्डर में मौजूद आपके पढ़ने के डेटा की प्रतियाँ Drive के ट्रैश में चली जाएँगी।';
  }

  @override
  String get driveShareConsentContinue => 'जारी रखें';

  @override
  String get driveShareAdd => 'साझा करें';

  @override
  String driveShareInFolder(String name) {
    return 'फ़ोल्डर «$name»';
  }

  @override
  String get driveShareFromDrive => 'Drive से साझा किया गया';

  @override
  String get driveShareRemoveBody => 'वह अब फ़ोल्डर नहीं पढ़ पाएगा।';

  @override
  String get driveShareLinkAccess =>
      'लिंक वाला कोई भी या कोई डोमेन भी यह फ़ोल्डर पढ़ सकता है: इसे Drive से संभालें।';

  @override
  String get driveShareDriveSilent =>
      'Drive ने जवाब नहीं दिया: सूची अधूरी हो सकती है।';

  @override
  String get driveSharePersonalFound =>
      'फ़ोल्डर में आपके पढ़ने के डेटा की प्रतियाँ हैं (reading/backup, state.json, collections.json): जो इसे पढ़ सकता है वह इन्हें देख सकता है।';

  @override
  String get driveSharePersonalRemove => 'हटाएँ';

  @override
  String get driveSharePersonalUnchecked =>
      'जाँच नहीं हो सकी कि फ़ोल्डर में आपके पढ़ने के डेटा की प्रतियाँ अभी भी हैं या नहीं।';

  @override
  String get driveShareUnavailable =>
      'इस बैकएंड में लाइब्रेरी साझा करने की सुविधा नहीं है।';

  @override
  String driveShareLoadFailed(String message) {
    return 'यह नहीं पढ़ पा रहा कि किसके पास पहुँच है: $message';
  }

  @override
  String get driveShareNobody => 'अभी कोई नहीं।';

  @override
  String driveShareAdded(String email) {
    return '$email लाइब्रेरी पढ़ सकता है।';
  }

  @override
  String get driveShareOffline => 'कनेक्शन नहीं है: कुछ नहीं बदला।';

  @override
  String driveShareFailed(String message) {
    return 'नहीं हो पाया: $message';
  }

  @override
  String get driveShareSelf => 'यह आपका अपना पता है।';

  @override
  String get driveReceivedTitle => 'मेरे साथ साझा की गई लाइब्रेरी';

  @override
  String get driveReceivedEntryNote =>
      'दूसरों की लाइब्रेरी के निमंत्रण और एक्सेस';

  @override
  String driveReceivedInvite(String owner, String folder) {
    return '$owner ने आपको लाइब्रेरी «$folder» का केवल-पढ़ने वाला एक्सेस दिया है।';
  }

  @override
  String get driveReceivedAccept => 'स्वीकार करें';

  @override
  String get driveReceivedDecline => 'अस्वीकार करें';

  @override
  String get driveReceivedRemove => 'हटाएँ';

  @override
  String driveReceivedUntil(String owner, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$owner · $dateString तक';
  }

  @override
  String driveReceivedNoLimit(String owner) {
    return '$owner · कोई समाप्ति नहीं';
  }

  @override
  String driveReceivedExpiredRow(String owner) {
    return '$owner · एक्सेस समाप्त';
  }

  @override
  String get driveReceivedEmpty => 'अभी आपके साथ कोई लाइब्रेरी साझा नहीं है।';

  @override
  String driveReceivedNotificationTitle(String owner) {
    return '$owner ने आपके साथ एक लाइब्रेरी साझा की';
  }

  @override
  String driveReceivedNotificationText(String folder) {
    return '«$folder» स्वीकार करने के लिए Kagami खोलें।';
  }

  @override
  String driveNoticeSharedExpired(String name) {
    return '$name की लाइब्रेरी का एक्सेस समाप्त हो गया है।';
  }

  @override
  String driveNoticeSharedUnavailable(String name) {
    return '$name की लाइब्रेरी जवाब नहीं दे रही: शायद अब आपके साथ साझा नहीं है।';
  }

  @override
  String get driveNoticeSourcesUnreadable =>
      'साझा लाइब्रेरी पढ़ी नहीं जा सकीं।';

  @override
  String get driveReceivedManage => 'प्रबंधित करें';

  @override
  String get sourcesTitle => 'स्रोत';

  @override
  String get sourcesEntryNote => 'पढ़ने का क्रम और अतिरिक्त लाइब्रेरी';

  @override
  String get sourcesHelp =>
      'सभी स्रोतों की सीरीज़ एक लाइब्रेरी में मिल जाती हैं। एक सीरीज़ कई जगह हो तो पहला स्रोत चुना जाता है।';

  @override
  String get sourcesBuiltInFolder => 'फ़ोन का फ़ोल्डर';

  @override
  String get sourcesBuiltInApp => 'ऐप का स्थान';

  @override
  String get sourcesBuiltInDrive => 'Google Drive';

  @override
  String get sourcesKindWebdav => 'WebDAV / NAS';

  @override
  String get sourcesKindSmb => 'SMB';

  @override
  String get sourcesComingSoon => 'जल्द आ रहा है';

  @override
  String get sourcesStateReady => 'तैयार';

  @override
  String get sourcesStateOffline => 'ऑफ़लाइन';

  @override
  String get sourcesStateNeedsAuth => 'फिर से जोड़ें';

  @override
  String sourcesStateExpired(String date) {
    return '$date को समाप्त';
  }

  @override
  String get sourcesStateMissing => 'फ़ोल्डर नहीं मिला';

  @override
  String get sourcesStateOtherAccount => 'किसी दूसरे खाते की';

  @override
  String get sourcesReadOnlyBadge => 'केवल पढ़ने के लिए';

  @override
  String sourcesOwner(String owner) {
    return '$owner द्वारा साझा';
  }

  @override
  String get sourcesAdd => 'स्रोत जोड़ें';

  @override
  String get sourcesWebdavFolderHint => 'लाइब्रेरी फ़ोल्डर (जैसे /manga)';

  @override
  String get sourcesWebdavUserHint => 'उपयोगकर्ता';

  @override
  String get sourcesWebdavPasswordHint => 'पासवर्ड';

  @override
  String get sourcesWebdavNameHint => 'नाम (वैकल्पिक, जैसे घर का NAS)';

  @override
  String get sourcesSmbHostHint => 'कंप्यूटर का पता (जैसे 192.168.1.10)';

  @override
  String get sourcesSmbShareHint => 'शेयर (जैसे manga)';

  @override
  String get sourcesSmbUserHint => 'उपयोगकर्ता (खाली = अतिथि)';

  @override
  String get sourcesSmbDomainHint => 'डोमेन (वैकल्पिक)';

  @override
  String get sourcesSmbSealLabel => 'एन्क्रिप्शन (SMB 3)';

  @override
  String get sourcesSmbSealNote =>
      'घर के नेटवर्क के बाहर एन्क्रिप्शन ज़रूरी है: कंप्यूटर को SMB 3 आना चाहिए।';

  @override
  String get sourcesSmbPlainWarning =>
      'एन्क्रिप्शन के बिना पासवर्ड और फ़ाइलें खुली जाती हैं: केवल घर के नेटवर्क पर ठीक है।';

  @override
  String get sourcesHttpPrivateWarning =>
      'निजी नेटवर्क पर बिना एन्क्रिप्शन वाला HTTP पता: उपयोगकर्ता और पासवर्ड खुले में जाते हैं। इसे केवल घर के Wi-Fi पर इस्तेमाल करें।';

  @override
  String get sourcesHttpPublicWarning =>
      'असुरक्षित सार्वजनिक HTTP पता: पासवर्ड इंटरनेट पर खुले में जाएगा। लोकल नेटवर्क के बाहर https:// इस्तेमाल करें।';

  @override
  String get sourcesProbeButton => 'कनेक्शन जाँचें';

  @override
  String get sourcesProbing => 'जाँच जारी है…';

  @override
  String sourcesProbeSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कनेक्शन सफल: $count सीरीज़ मिलीं।',
      one: 'कनेक्शन सफल: 1 सीरीज़ मिली।',
    );
    return '$_temp0';
  }

  @override
  String get sourcesProbeAuthFailed =>
      'क्रेडेंशियल अस्वीकृत: उपयोगकर्ता और पासवर्ड जाँचें।';

  @override
  String get sourcesProbeUnreachable =>
      'पहुँच नहीं हो सकी: पता और कनेक्शन जाँचें।';

  @override
  String get sourcesProbeNoLibrary =>
      'यहाँ कोई लाइब्रेरी नहीं: फ़ोल्डर में library.json नहीं है।';

  @override
  String get sourcesSave => 'सहेजें';

  @override
  String get sourcesPasswordRewriteHint =>
      'पासवर्ड फिर से लिखें (खाली: जैसा है वैसा)';

  @override
  String get sourcesSecretNote =>
      'पासवर्ड केवल इसी फ़ोन में रहता है: बैकअप या खाते में नहीं जाता।';

  @override
  String get sourcesRemove => 'स्रोत हटाएँ';

  @override
  String get sourcesRemoveSubtitle =>
      'सेटिंग, पासवर्ड और कैश हटते हैं; पढ़ने की स्थिति बनी रहती है।';

  @override
  String sourcesRemoveConfirmTitle(String name) {
    return '“$name” हटाएँ?';
  }

  @override
  String get sourcesRemoveConfirmBody =>
      'इस फ़ोन से सेटिंग, पासवर्ड और कैश हटते हैं। पढ़ने की स्थिति, रेटिंग और इतिहास बने रहते हैं।';

  @override
  String get sourcesDismiss => 'हटाएँ';

  @override
  String get socialTitle => 'समुदाय';

  @override
  String get socialSubtitleOff => 'बंद: आपके बारे में कुछ भी बाहर नहीं जाता';

  @override
  String get socialSubtitleOn => 'प्रोफ़ाइल, रैंकिंग और पढ़ने के नोट';

  @override
  String get socialOffIntro =>
      'समुदाय बंद है: आपके फ़ोन से कुछ बाहर नहीं जाता और ऐप नेटवर्क से कुछ नहीं माँगता। नीचे वही कार्ड है जो चालू करने पर दूसरे पाठक देखेंगे।';

  @override
  String get socialNameLabel => 'उपनाम';

  @override
  String get socialNameHint => '2 से 24 अक्षर (ईमेल पता कभी नहीं)';

  @override
  String get socialBioLabel => 'परिचय (वैकल्पिक)';

  @override
  String get socialAudienceSection => 'आपकी प्रोफ़ाइल और पोस्ट कौन देखे';

  @override
  String get socialAudienceEveryone => 'सभी';

  @override
  String get socialAudienceFollowing => 'जिन्हें मैं फ़ॉलो करता हूँ';

  @override
  String get socialAudienceMutual => 'आपसी मित्र';

  @override
  String get socialAudienceEveryoneNote =>
      'इस बैकएंड पर समुदाय चालू रखने वाला हर व्यक्ति आपकी प्रोफ़ाइल, पोस्ट और रैंक देखता है।';

  @override
  String get socialAudienceFollowingNote =>
      'केवल वही लोग आपकी प्रोफ़ाइल, पोस्ट और रैंक देखते हैं जिन्हें आप पहले फ़ॉलो करते हैं।';

  @override
  String get socialAudienceMutualNote =>
      'केवल वही लोग प्रोफ़ाइल और पोस्ट देखते हैं जिन्हें आप फ़ॉलो करते हैं और जो आपको भी फ़ॉलो करते हैं। उन्हें आपका उपनाम मिलता है ताकि वे बदले में फ़ॉलो कर सकें।';

  @override
  String get socialSwitchesSection => 'आँकड़ों और शैलियों के अलावा क्या दिखाएँ';

  @override
  String get socialShowPhoto => 'खाते की फ़ोटो दिखाएँ';

  @override
  String get socialShowSeries => 'सबसे ज़्यादा पढ़े शीर्षक दिखाएँ';

  @override
  String get socialShowActivity => 'पिछले 14 दिनों की गतिविधि दिखाएँ';

  @override
  String get socialPreviewSection => 'जो बाहर जाएगा उसका सटीक पूर्वावलोकन';

  @override
  String get socialPreviewHiddenExcluded => 'छिपी सीरीज़ शामिल नहीं';

  @override
  String socialPreviewLocked(String what) {
    return '$what: प्रकाशित नहीं';
  }

  @override
  String get socialPreviewPhoto => 'फ़ोटो';

  @override
  String get socialPreviewSeries => 'शीर्षक';

  @override
  String get socialPreviewActivity => 'गतिविधि';

  @override
  String get socialWipeWarning =>
      'समुदाय बंद करने पर आपका प्रकाशित सब कुछ मिट जाता है: प्रोफ़ाइल, पोस्ट, टिप्पणियाँ, लाइक, फ़ॉलो और संदेश (दूसरों की बातचीत में भी)। ब्लॉक बने रहते हैं।';

  @override
  String get socialTurnOn => 'समुदाय चालू करें';

  @override
  String get socialTurnOff => 'समुदाय बंद करें और सब मिटाएँ';

  @override
  String get socialTabBoards => 'रैंकिंग';

  @override
  String get socialTabFeed => 'फ़ीड';

  @override
  String get socialTabPeople => 'लोग';

  @override
  String get socialBoardWeek => 'सप्ताह';

  @override
  String get socialBoardMonth => 'महीना';

  @override
  String get socialBoardAllTime => 'हमेशा';

  @override
  String get socialBoardStreak => 'लगातार दिन';

  @override
  String get socialYouBadge => 'आप';

  @override
  String socialChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अध्याय',
      one: '1 अध्याय',
    );
    return '$_temp0';
  }

  @override
  String socialStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get socialBoardEmpty => 'अभी रैंकिंग में कोई नहीं';

  @override
  String get socialFeedEmptyTitle => 'अभी कोई पोस्ट नहीं';

  @override
  String get socialFeedEmptyMessage =>
      'पाठकों के नोट, समीक्षाएँ और सुझाव यहाँ दिखेंगे।';

  @override
  String get socialPostKindNote => 'नोट';

  @override
  String get socialPostKindReview => 'समीक्षा';

  @override
  String get socialPostKindRecommendation => 'सुझाव';

  @override
  String socialSpoilerUpTo(String chapter) {
    return 'अध्याय $chapter तक स्पॉइलर';
  }

  @override
  String get socialSpoilerGeneric => 'स्पॉइलर शामिल';

  @override
  String get socialSpoilerReveal => 'फिर भी दिखाने के लिए छुएँ';

  @override
  String get socialFlaggedTitle => 'कई पाठकों ने इस सामग्री की रिपोर्ट की';

  @override
  String socialFlaggedReveal(String author) {
    return '$author द्वारा · देखने के लिए छुएँ';
  }

  @override
  String get socialSearchPeopleHint => 'उपनाम से खोजें…';

  @override
  String get socialSearchNoEmailNotice =>
      'यहाँ ईमेल पते नहीं हैं: पाठक का चुना हुआ उपनाम खोजें।';

  @override
  String get socialPeopleFollowingSection => 'फ़ॉलो किए गए';

  @override
  String get socialPeopleEmpty =>
      'आप अभी किसी को फ़ॉलो नहीं करते। उपनाम खोजें या रैंकिंग से किसी को खोलें।';

  @override
  String get socialSearchNone => 'इस उपनाम वाला कोई नहीं';

  @override
  String socialAffinityLabel(int percent) {
    return '$percent% समानता';
  }

  @override
  String get socialInCommonSection => 'साझा';

  @override
  String socialInCommonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शीर्षक साझा',
      one: '1 शीर्षक साझा',
    );
    return '$_temp0';
  }

  @override
  String get socialFollow => 'फ़ॉलो करें';

  @override
  String get socialFollowBack => 'वापस फ़ॉलो करें';

  @override
  String get socialFollowing => 'फ़ॉलो किया';

  @override
  String get socialMutual => 'मित्र';

  @override
  String get socialUnavailableTitle => 'इस बैकएंड में समुदाय नहीं है';

  @override
  String get socialUnavailableBody =>
      'आपके खाते से जुड़े सर्वर में समुदाय की तालिकाएँ नहीं हैं। ऐप का बाकी हिस्सा सामान्य रूप से चलता है।';

  @override
  String get socialNeedsAccount =>
      'समुदाय के लिए खाता चाहिए: सेटिंग्स से साइन इन करें।';

  @override
  String get socialRefusedSnack => 'यह कार्रवाई पूरी नहीं हो सकी।';

  @override
  String get socialLoadError => 'अभी समुदाय नहीं पढ़ पा रहा।';

  @override
  String get socialRetry => 'फिर कोशिश करें';

  @override
  String get socialProfileUnavailable => 'प्रोफ़ाइल उपलब्ध नहीं';

  @override
  String get socialProfilePrivate => 'निजी प्रोफ़ाइल';

  @override
  String get socialProfileGenres => 'शैलियाँ';

  @override
  String get socialProfileActivity => 'पिछले 14 दिन';

  @override
  String get socialProfileSeriesTitles => 'सबसे ज़्यादा पढ़ी';

  @override
  String get socialStatChapters => 'अध्याय';

  @override
  String get socialStatSeries => 'सीरीज़';

  @override
  String get socialStatStreak => 'लगातार दिन';

  @override
  String get socialWrite => 'लिखें';

  @override
  String get socialComposeTitle => 'नई पोस्ट';

  @override
  String get socialComposeBodyHint => 'आप क्या सोचते हैं?';

  @override
  String get socialComposeSeries => 'सीरीज़';

  @override
  String get socialComposeNoSeries => 'कोई सीरीज़ नहीं';

  @override
  String get socialComposeRating => 'रेटिंग';

  @override
  String get socialComposeSpoiler => 'स्पॉइलर है';

  @override
  String get socialComposeSpoilerChapter => 'किस अध्याय तक (वैकल्पिक)';

  @override
  String get socialComposePublish => 'प्रकाशित करें';

  @override
  String get socialRefusalEmpty => 'प्रकाशित करने से पहले कुछ लिखें।';

  @override
  String get socialRefusalTooLong => 'टेक्स्ट बहुत लंबा है।';

  @override
  String get socialRefusalHiddenSeries =>
      'यह सीरीज़ छिपी है: समुदाय में इसका नाम नहीं आता।';

  @override
  String get socialRefusalNeedsSeries =>
      'समीक्षा या सुझाव किसी सीरीज़ के बारे में होता है: एक चुनें।';

  @override
  String get socialRefusalNeedsRating => '1 से 10 तक रेटिंग चुनें।';

  @override
  String socialCommentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count टिप्पणियाँ',
      one: '1 टिप्पणी',
      zero: 'टिप्पणी करें',
    );
    return '$_temp0';
  }

  @override
  String get socialCommentsTitle => 'टिप्पणियाँ';

  @override
  String get socialCommentsEmpty => 'अभी कोई टिप्पणी नहीं';

  @override
  String get socialCommentHint => 'टिप्पणी लिखें…';

  @override
  String socialReplyHint(String author) {
    return '$author को जवाब दें…';
  }

  @override
  String get socialReply => 'जवाब दें';

  @override
  String get socialCancelReply => 'जवाब रद्द करें';

  @override
  String get socialSend => 'भेजें';

  @override
  String get socialLike => 'पसंद';

  @override
  String get socialMoreActions => 'और विकल्प';

  @override
  String get socialMute => 'म्यूट करें';

  @override
  String get socialUnmute => 'म्यूट हटाएँ';

  @override
  String get socialFollowersSection => 'आपको फ़ॉलो करते हैं';

  @override
  String get socialMutedNote =>
      'म्यूट: इसकी पोस्ट और टिप्पणियाँ यहाँ नहीं दिखेंगी।';

  @override
  String get socialRemovePost => 'पोस्ट हटाएँ';

  @override
  String get socialRemovePostConfirm =>
      'पोस्ट अपनी टिप्पणियों और पसंद के साथ हट जाएगी। पोस्ट बदली नहीं जा सकती: चाहें तो दोबारा लिखें।';

  @override
  String get socialRemoveComment => 'हटाएँ';

  @override
  String get socialUnknownReader => 'एक पाठक';

  @override
  String get socialSeriesPostsTitle => 'समुदाय में';

  @override
  String get socialSeriesPostsEmpty => 'अभी किसी ने इसके बारे में नहीं लिखा';

  @override
  String get socialSeriesTalk => 'समुदाय में चर्चा करें';

  @override
  String socialBlockPerson(String name) {
    return '$name को ब्लॉक करें';
  }

  @override
  String get socialBlockAction => 'ब्लॉक करें';

  @override
  String get socialBlockConfirm =>
      'आप दोनों में से कोई भी दूसरे की प्रोफ़ाइल, पोस्ट या टिप्पणियाँ नहीं देख पाएगा और न ही एक-दूसरे को लिख पाएगा। आपके बीच के सभी जुड़ाव हटा दिए जाएँगे। दूसरे व्यक्ति को सूचित नहीं किया जाएगा।';

  @override
  String get socialBlockedSnack => 'व्यक्ति को ब्लॉक किया गया।';

  @override
  String get socialReport => 'रिपोर्ट करें';

  @override
  String get socialReportIntro =>
      'आप इसकी रिपोर्ट क्यों कर रहे हैं? जिसकी रिपोर्ट की गई है उसे पता नहीं चलेगा, और रिपोर्ट के साथ पाठ की एक प्रति जाती है।';

  @override
  String get socialReportReasonSpam => 'स्पैम या विज्ञापन';

  @override
  String get socialReportReasonHarassment => 'उत्पीड़न या बार-बार परेशान करना';

  @override
  String get socialReportReasonSpoiler => 'बिना चेतावनी के स्पॉइलर';

  @override
  String get socialReportReasonInappropriate => 'अनुचित सामग्री';

  @override
  String get socialReportReasonOther => 'अन्य';

  @override
  String get socialReportNoteHint => 'चाहें तो एक टिप्पणी (वैकल्पिक)';

  @override
  String get socialReportSend => 'भेजें';

  @override
  String get socialReportSent => 'रिपोर्ट भेज दी गई।';

  @override
  String get messagesTitle => 'संदेश';

  @override
  String get messagesWrite => 'संदेश लिखें';

  @override
  String get messagesEmpty =>
      'अभी कोई बातचीत नहीं है। किसी की प्रोफ़ाइल से उन्हें संदेश लिखें।';

  @override
  String get messagesThreadEmpty => 'अभी कोई संदेश नहीं है।';

  @override
  String get messagesHint => 'संदेश लिखें';

  @override
  String get messagesSend => 'भेजें';

  @override
  String get messagesUnknownPerson => 'एक पाठक';

  @override
  String get messagesDeleteTitle => 'यह संदेश हटाएँ?';

  @override
  String get messagesDeleteBody => 'यह दोनों के लिए हट जाएगा।';

  @override
  String get messagesDeleteAction => 'हटाएँ';

  @override
  String messagesExtensionMine(String folder) {
    return 'आपने «$folder» के लिए और समय माँगा।';
  }

  @override
  String messagesExtensionTheirs(String name, String folder) {
    return '$name «$folder» के लिए और समय माँग रहे हैं।';
  }

  @override
  String get messagesRenew => 'नवीनीकृत करें';

  @override
  String messagesRenewed(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'साझाकरण $dateString तक नवीनीकृत किया गया।';
  }

  @override
  String get messagesAskMore => 'और समय माँगें';

  @override
  String get messagesAskSent => 'अनुरोध भेज दिया गया।';

  @override
  String get privacyTitle => 'गोपनीयता और समुदाय';

  @override
  String get privacyEntryNote =>
      'समुदाय, आपकी प्रोफ़ाइल कौन देखे, संदेश और ब्लॉक किए गए लोग';

  @override
  String get privacyOffNote =>
      'समुदाय बंद होने पर फ़ोन से कुछ बाहर नहीं जाता। नीचे के विकल्प उसे चालू करने के बाद लागू होते हैं।';

  @override
  String get privacyNeedsName =>
      'समुदाय चालू करने के लिए उपनाम और खाता चाहिए: खुलने वाली स्क्रीन में उपनाम चुनें।';

  @override
  String get privacyMessagesSection => 'मुझे कौन संदेश भेज सकता है';

  @override
  String get privacyMessagesNobody => 'कोई नहीं';

  @override
  String get privacyBlockedSection => 'ब्लॉक किए गए लोग';

  @override
  String get privacyBlockedEmpty => 'आपने किसी को ब्लॉक नहीं किया है।';

  @override
  String get privacyBlockedPerson => 'ब्लॉक किया गया व्यक्ति';

  @override
  String get privacyUnblock => 'अनब्लॉक करें';

  @override
  String messageNotificationTitle(String sender) {
    return '$sender का नया संदेश';
  }

  @override
  String driveExpiryNoticeTitle(String owner) {
    return '$owner की लाइब्रेरी की अवधि जल्द समाप्त होगी';
  }

  @override
  String driveExpiryNoticeText(String folder, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '«$folder» की अवधि $dateString को समाप्त होगी। अधिक समय माँगने के लिए Kagami खोलें।';
  }

  @override
  String get settingsBackupFolder => 'बैकअप फ़ोल्डर';

  @override
  String settingsBackupFolderChosen(String path) {
    return 'ऐप की अपनी जगह के अलावा, स्वचालित प्रति $path में भी जाती है';
  }

  @override
  String get settingsBackupFolderNone =>
      'कोई नहीं: प्रतियाँ सिर्फ़ ऐप की जगह में रहती हैं';

  @override
  String get settingsBackupFolderRefused =>
      'यह फ़ोल्डर लाइब्रेरी के किसी स्रोत के अंदर है: लाइब्रेरी साझा होती है और प्रतियों में आपका निजी डेटा होता है। कोई दूसरा चुनें।';

  @override
  String get driveShareDownloadOption => 'डाउनलोड भी कर सकता है';

  @override
  String get driveShareDownloadNote =>
      'यह ऐप्स के बीच का समझौता है, सुरक्षा नहीं: फ़ोल्डर तक पहुँच वाला कोई भी व्यक्ति Drive से, वेबसाइट से या किसी दूसरे ऐप से फ़ाइलें डाउनलोड कर सकता है। पाने वाले का Kagami तभी डाउनलोड करता है जब आप यहाँ अनुमति दें।';

  @override
  String get driveShareRowDownload => 'डाउनलोड भी';

  @override
  String get driveShareRowStreaming => 'सिर्फ़ स्ट्रीमिंग';

  @override
  String get driveShareDownloadAllow => 'डाउनलोड की अनुमति दें';

  @override
  String get driveShareDownloadDeny => 'सिर्फ़ स्ट्रीमिंग';

  @override
  String get driveShareDownloadUnavailable =>
      'इस बैकएंड को अभी डाउनलोड की अनुमति नहीं आती: साझा करना सिर्फ़ स्ट्रीमिंग रहता है।';

  @override
  String get driveReceivedCanDownload => 'आप पढ़ और डाउनलोड कर सकते हैं';

  @override
  String get driveReceivedStreamOnly => 'आप सिर्फ़ स्ट्रीमिंग में पढ़ सकते हैं';

  @override
  String get seriesArchiveOwn => 'मेरे Drive में संग्रहित करें';

  @override
  String get seriesArchiveOwnSiteMissing =>
      'इस सीरीज़ की साइट चाहिए: उसे सेटिंग्स → साइटें से इंस्टॉल करें; किसी और की लाइब्रेरी की साइटें अपने-आप इंस्टॉल नहीं होतीं।';

  @override
  String get seriesBringData => 'मेरा डेटा यहाँ लाएँ';

  @override
  String get seriesBringDataPick => 'किस सीरीज़ से?';

  @override
  String get seriesBringDataEmpty =>
      'लाइब्रेरी में किसी और सीरीज़ में आपका लाने लायक डेटा नहीं है।';

  @override
  String seriesBringDataBody(String from, String to, int matched) {
    String _temp0 = intl.Intl.pluralLogic(
      matched,
      locale: localeName,
      other: 'एक ही नंबर वाले # पढ़े हुए अध्याय',
      one: 'एक ही नंबर वाला # पढ़ा हुआ अध्याय',
    );
    return '«$from» → «$to»। स्थिति, रेटिंग, नोट्स और संग्रह लक्ष्य सीरीज़ में जाते हैं, साथ में $_temp0। ये पहले से मौजूद डेटा के साथ मिल जाते हैं: पढ़े हुए अध्याय जुड़ जाते हैं, बाकी में सबसे नया मान्य होता है। «$from» लाइब्रेरी में रहती है, आपके डेटा के बिना।';
  }

  @override
  String seriesBringDataLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '# पढ़े हुए अध्यायों के लिए उसी नंबर के अध्याय नहीं हैं: वे नहीं लाए जाते, और उनकी स्थितियाँ, इतिहास और बुकमार्क खो जाते हैं।',
      one: '# पढ़े हुए अध्याय के लिए उसी नंबर का अध्याय नहीं है: वह नहीं लाया जाता, और उसकी स्थिति, इतिहास और बुकमार्क खो जाते हैं।',
    );
    return '$_temp0';
  }

  @override
  String get seriesBringDataConfirm => 'डेटा लाएँ';

  @override
  String seriesBringDataDone(String title) {
    return 'डेटा «$title» में लाया गया।';
  }

  @override
  String get seriesBringDataNoChapters =>
      'अभी दोनों में से एक सीरीज़ के अध्याय नहीं पढ़े जा सकते: थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String sitesUnconfirmed(String name) {
    return 'पुष्टि करने तक $name ही रहेगा';
  }

  @override
  String sitesConfirmReplace(String name) {
    return '$name को बदलें';
  }

  @override
  String get serverLinkTrust =>
      'इस सर्वर को चलाने वाला व्यक्ति आपके Drive में लिख सकता है: Google जो अनुमति माँगता है वह उसी के हाथ में रहती है। केवल उसी सर्वर को जोड़ें जिस पर आप भरोसा करते हैं।';

  @override
  String get serverErrorUpdateServer =>
      'इस सर्वर को अपडेट करना होगा: जब तक यह टिकट स्वीकार नहीं करता, आपका लॉग-इन उसे नहीं भेजा जाएगा।';

  @override
  String get serverErrorTicketsUnavailable =>
      'बैकएंड सर्वरों के लिए टिकट जारी नहीं करता: आपका लॉग-इन किसी और के सर्वर को नहीं भेजा जाएगा।';

  @override
  String get serverErrorImpostor =>
      'यह सर्वर दावा करता है कि वह किसी और पते से पहले से जुड़ा सर्वर है: उसे कुछ नहीं भेजा जाएगा।';

  @override
  String get serverErrorOtherServer =>
      'इस पते पर अब कोई दूसरा सर्वर जवाब दे रहा है: उसे दोबारा जोड़ें।';

  @override
  String get serverErrorNotOwner =>
      'यह Drive फ़ोल्डर आपका नहीं है: सर्वर कुछ भी कचरे में नहीं डालेगा।';

  @override
  String get sitesOriginBuiltIn => 'शामिल';

  @override
  String get sitesOriginCatalog => 'कैटलॉग';

  @override
  String get sitesOriginUser => 'आपका';

  @override
  String get sitesCatalogBroken => 'बंद है';

  @override
  String sitesCatalogBrokenWith(String message) {
    return 'बंद है: $message';
  }

  @override
  String get sitesNeedsNewer => 'Kagami का नया संस्करण चाहिए';

  @override
  String get sitesCatalogSection => 'साइट कैटलॉग';

  @override
  String get sitesCatalogUse => 'कैटलॉग का उपयोग करें';

  @override
  String get sitesCatalogOff =>
      'बंद: सिर्फ़ शामिल साइटें और आपकी अपनी साइटें चलती हैं, और ऐप इसके लिए कोई नेटवर्क अनुरोध नहीं करता।';

  @override
  String sitesCatalogIssue(int serial, String date) {
    return 'संस्करण $serial, $date का';
  }

  @override
  String sitesCatalogChecked(String when) {
    return 'आखिरी जाँच: $when';
  }

  @override
  String get networkStillOffline =>
      'अभी भी कोई कनेक्शन नहीं है। नेटवर्क लौटते ही अपने आप फिर से कोशिश होगी।';

  @override
  String get seriesChapterCachedOffline => 'कैश में: बिना नेटवर्क के खुलता है';

  @override
  String get settingsStreamCacheTitle => 'साइट से पढ़ने का कैश';

  @override
  String settingsStreamCacheNote(String limit) {
    return 'साइट से पढ़े पन्ने $limit तक रखे जाते हैं; उसके बाद सबसे पहले खोला गया अध्याय हटा दिया जाता है';
  }

  @override
  String get settingsStreamPrefetchTitle =>
      'मोबाइल डेटा पर भी पहले से लोड करें';

  @override
  String get settingsStreamPrefetchNote =>
      'अभी ऐप Wi-Fi और मोबाइल डेटा में फ़र्क नहीं कर पाता और अगला अध्याय हमेशा पहले से लोड करता है; फ़र्क करना संभव होने पर यह स्विच काम करेगा';

  @override
  String get previewOpenSeries => 'विवरण खोलें';

  @override
  String previewProgress(int read, int total) {
    return '$total में से $read अध्याय पढ़े';
  }

  @override
  String previewNewChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नए अध्याय',
      one: '1 नया अध्याय',
    );
    return '$_temp0';
  }

  @override
  String get previewDownloadNext => 'अगला डाउनलोड करें';

  @override
  String previewLatestChapter(String number) {
    return 'नवीनतम: अध्याय $number';
  }

  @override
  String previewResume(String chapter) {
    return 'जारी रखें · $chapter';
  }
}
