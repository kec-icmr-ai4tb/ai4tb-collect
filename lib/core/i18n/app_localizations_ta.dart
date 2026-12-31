// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'AI4TB Collect';

  @override
  String get prototypeTitle => 'இருமல் பதிவு சோதனை';

  @override
  String deviceLine(String manufacturer, String model, String version) {
    return 'கைபேசி: $manufacturer $model · Android $version';
  }

  @override
  String get unprocessedYes =>
      '✓ மூல ஒலிவாங்கி (UNPROCESSED) ஆதரிக்கப்படுகிறது';

  @override
  String get unprocessedNo =>
      '⚠ மூல ஒலிவாங்கி ஆதரிக்கப்படவில்லை. அதற்குப் பதிலாக VOICE_RECOGNITION பயன்படுத்தப்படுகிறது.';

  @override
  String get micPermissionOff =>
      'ஒலிவாங்கி அனுமதி முடக்கப்பட்டுள்ளது. இயக்க இங்கே தட்டவும்.';

  @override
  String get micPermissionBlocked =>
      'ஒலிவாங்கி அனுமதி முடக்கப்பட்டுள்ளது. அமைப்புகளைத் திறந்து இயக்க இங்கே தட்டவும்.';

  @override
  String get recordAmbient => 'பின்னணி ஒலியைப் பதிவு செய் (3 வி)';

  @override
  String get recordCough => 'இருமலைப் பதிவு செய் (10 வி)';

  @override
  String get ambientHint =>
      'முதலில், அனைவரும் அமைதியாக இருக்கும்போது அறையின் பின்னணி ஒலியைப் பதிவு செய்யவும்.';

  @override
  String get ambientPrompt => 'தயவுசெய்து அமைதியாக இருங்கள்';

  @override
  String get coughPrompt => 'பங்கேற்பாளரை 5 முறை இருமச் சொல்லுங்கள்';

  @override
  String get stop => 'நிறுத்து';

  @override
  String secondsLeft(String seconds) {
    return '$seconds வி';
  }

  @override
  String get saving => 'சேமிக்கிறது…';

  @override
  String get levelLabel => 'ஒலி அளவு';

  @override
  String get tooLoud => '⚠ ஒலி மிக அதிகம்';

  @override
  String get recordingsTitle => 'சேமித்த பதிவுகள்';

  @override
  String get noRecordings =>
      'இன்னும் பதிவுகள் இல்லை. முதலில் பின்னணி ஒலியையும், பிறகு இருமலையும் பதிவு செய்யவும்.';

  @override
  String get typeAmbient => 'பின்னணி';

  @override
  String get typeSolicited => 'இருமல்';

  @override
  String recordedAt(String time) {
    return 'பதிவு நேரம்: $time';
  }

  @override
  String get formatOk => '✓ சரியான வடிவம் (44,100 Hz, 16-bit, mono, PCM)';

  @override
  String get formatBad => '✕ தவறான வடிவம். டெவலப்பரிடம் தெரிவிக்கவும்.';

  @override
  String headerUnreadable(String error) {
    return '✕ கோப்பைப் படிக்க முடியவில்லை: $error';
  }

  @override
  String get labelFormat => 'வடிவம்';

  @override
  String get labelSampleRate => 'மாதிரி வீதம்';

  @override
  String get labelBits => 'பிட் ஆழம்';

  @override
  String get labelChannels => 'சேனல்கள்';

  @override
  String get labelDuration => 'நீளம்';

  @override
  String get labelSize => 'கோப்பு அளவு';

  @override
  String get labelSource => 'ஒலிவாங்கி மூலம்';

  @override
  String get labelAutoGain => 'தானியங்கி ஒலிப்பெருக்கம்';

  @override
  String get labelNoise => 'இரைச்சல் குறைப்பு';

  @override
  String get labelEcho => 'எதிரொலி நீக்கம்';

  @override
  String get labelPeak => 'உச்ச ஒலி அளவு';

  @override
  String get labelRms => 'சராசரி ஒலி அளவு (RMS)';

  @override
  String get labelClipping => 'ஒலிச் சிதைவு (clipping)';

  @override
  String get labelChecksum => 'சரிபார்ப்புக் குறியீடு (SHA-256)';

  @override
  String get labelStopped => 'முடிந்த விதம்';

  @override
  String get effectOff => 'முடக்கப்பட்டது ✓';

  @override
  String get effectNotPresent => 'இந்தக் கைபேசியில் இல்லை ✓';

  @override
  String get effectStillOn => '✕ இன்னும் இயங்குகிறது';

  @override
  String get effectUnknown => 'தெரியவில்லை';

  @override
  String get sourceUnprocessed => 'UNPROCESSED (மூல ஒலி)';

  @override
  String get sourceVoiceRecognition => 'VOICE_RECOGNITION (மாற்று)';

  @override
  String get stopMaxDuration => 'நேர வரம்பு';

  @override
  String get stopManual => 'நிறுத்து பொத்தான்';

  @override
  String get stopError => 'பிழை';

  @override
  String get unknownValue => 'தெரியவில்லை';

  @override
  String valueHz(String value) {
    return '$value Hz';
  }

  @override
  String valueBits(String value) {
    return '$value-bit';
  }

  @override
  String get channelsMono => '1 (mono)';

  @override
  String channelsOther(String count) {
    return '$count';
  }

  @override
  String valueSeconds(String value) {
    return '$value வி';
  }

  @override
  String valueKb(String value) {
    return '$value KB';
  }

  @override
  String valueDb(String value) {
    return '$value dBFS';
  }

  @override
  String valuePercent(String value) {
    return '$value %';
  }

  @override
  String get silent => 'ஒலி இல்லை';

  @override
  String get play => 'இயக்கு';

  @override
  String get stopPlayback => 'நிறுத்து';

  @override
  String get share => 'பகிர்';

  @override
  String get dismiss => 'சரி';

  @override
  String get errorNoPermission =>
      'ஒலிவாங்கி அனுமதி முடக்கப்பட்டுள்ளது. இயக்க மேலே உள்ள செய்தியைத் தட்டவும்.';

  @override
  String get errorMicBusy =>
      'ஒலிவாங்கியை வேறு செயலி பயன்படுத்துகிறது. அதை மூடிவிட்டு மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorMicUnavailable =>
      'ஒலிவாங்கியைத் திறக்க முடியவில்லை. கைபேசியை மறுதொடக்கம் செய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorUnsupported =>
      'இந்தக் கைபேசியால் 44,100 Hz-இல் பதிவு செய்ய முடியாது. டெவலப்பரிடம் தெரிவிக்கவும்.';

  @override
  String get errorFileExists =>
      'இதே பெயரில் ஒரு கோப்பு ஏற்கனவே உள்ளது. எதுவும் மேலெழுதப்படவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorRecordFailed =>
      'பிழை காரணமாகப் பதிவு நின்றது. கோப்பு வைக்கப்பட்டுள்ளது.';

  @override
  String errorGeneric(String code) {
    return 'ஏதோ தவறு நடந்தது ($code).';
  }

  @override
  String get testDataBanner =>
      'சோதனைத் தரவு · இந்தக் கைபேசி இன்னும் பதிவு செய்யப்படவில்லை';

  @override
  String get homeParticipantsToday => 'இன்றைய பங்கேற்பாளர்கள்';

  @override
  String get homeUnfinished => 'முடிக்கப்படாத வருகைகள்';

  @override
  String get homeStart => 'புதிய பங்கேற்பாளரைத் தொடங்கு';

  @override
  String get homeContinue => 'முடிக்கப்படாத வருகையைத் தொடர்';

  @override
  String get homeCoughTest => 'இருமல் பதிவுச் சோதனை';

  @override
  String get saveAndExit => 'சேமித்து வெளியேறு';

  @override
  String get back => 'பின்செல்';

  @override
  String get next => 'அடுத்து';

  @override
  String get cancel => 'ரத்து செய்';

  @override
  String stepProgress(int current, int total) {
    return 'படி $current / $total';
  }

  @override
  String stillToAnswer(String questions) {
    return 'இன்னும் பதிலளிக்க வேண்டியவை: $questions';
  }

  @override
  String pleaseCorrect(String questions) {
    return 'திருத்த வேண்டியவை: $questions';
  }

  @override
  String get optionalTag => '(விருப்பத்தேர்வு)';

  @override
  String get answerYes => 'ஆம்';

  @override
  String get answerNo => 'இல்லை';

  @override
  String get answerDontKnow => 'தெரியாது';

  @override
  String get problemNotANumber => '✕ ஒரு எண்ணை உள்ளிடவும்';

  @override
  String get problemWholeNumber =>
      '✕ தசமப் புள்ளி இல்லாமல் முழு எண்ணை உள்ளிடவும்';

  @override
  String problemDecimals(int count) {
    return '✕ தசமப் புள்ளிக்குப் பின் அதிகபட்சம் $count இலக்கம்';
  }

  @override
  String problemRange(String min, String max, String unit) {
    return '✕ அனுமதிக்கப்பட்டது: $min முதல் $max $unit';
  }

  @override
  String get problemBadFormat => '✕ இது சரியாகத் தெரியவில்லை. சரிபார்க்கவும்.';

  @override
  String problemTooLong(int count) {
    return '✕ மிக நீளம். அதிகபட்சம் $count எழுத்துகள்.';
  }

  @override
  String get unusualValue =>
      '⚠ வழக்கத்துக்கு மாறான மதிப்பு. சரியானதா எனச் சரிபார்க்கவும்.';

  @override
  String get computedHint => 'தானாகக் கணக்கிடப்பட்டது';

  @override
  String get computedWaiting => 'மேலே உள்ள பெட்டிகள் நிரப்பப்பட்டதும் தோன்றும்';

  @override
  String get contradictionTitle => 'சரிபார்க்கவும்';

  @override
  String get contradictionHint => 'இரண்டு பதில்களும் சரி என்றால், தொடரலாம்.';

  @override
  String get checkValuesTitle => 'உறுதியாகத் தெரியுமா?';

  @override
  String get checkValuesBody =>
      'இந்த மதிப்புகள் வழக்கத்துக்கு மாறானவை. சரிபார்க்கவும்:';

  @override
  String get checkValuesConfirm => 'ஆம், இவை சரியானவை';

  @override
  String get checkValuesChange => 'பின்சென்று மாற்று';

  @override
  String get studyIdLabel => 'ஆய்வு எண் (Study ID)';

  @override
  String get studyIdHint =>
      'இந்த எண்ணை ஒப்புதல் படிவத்திலும் பங்கேற்பாளரின் ஆவணங்களிலும் எழுதவும்.';

  @override
  String get endVisit => 'வருகையை முடி';

  @override
  String get endVisitTitle => 'இந்த வருகையை முடிக்கவா?';

  @override
  String get endVisitBody =>
      'வருகை மூடப்பட்டு \"முடிந்தது\" என வைக்கப்படும். எதுவும் நீக்கப்படாது. இது முடிக்கப்படாத பட்டியலில் இனி இருக்காது.';

  @override
  String get backToHome => 'முகப்புக்குத் திரும்பு';

  @override
  String get unfinishedTitle => 'முடிக்கப்படாத வருகைகள்';

  @override
  String get unfinishedEmpty => 'முடிக்கப்படாத வருகைகள் இல்லை.';

  @override
  String get noStudyIdYet => 'இன்னும் ஆய்வு எண் இல்லை';

  @override
  String unfinishedStep(int current, int total, String name) {
    return 'படி $current / $total: $name';
  }

  @override
  String lastSaved(String time) {
    return 'கடைசியாகச் சேமித்தது: $time';
  }

  @override
  String get saveFailed =>
      '✕ கடைசி பதிலைச் சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும். இது தொடர்ந்தால், டெவலப்பரிடம் தெரிவிக்கவும்.';

  @override
  String openFailed(String error) {
    return '✕ இதைத் திறக்க முடியவில்லை. டெவலப்பரிடம் தெரிவிக்கவும். ($error)';
  }

  @override
  String get visitNotFound => 'இந்த வருகையைக் கண்டுபிடிக்க முடியவில்லை.';

  @override
  String get coughAnswerFirst =>
      'முதலில் மேலே உள்ள கேள்விகளுக்குப் பதிலளித்து, பிறகு பதிவு செய்யவும்.';

  @override
  String attemptNumber(String number) {
    return 'முயற்சி $number';
  }

  @override
  String get qualityGood => '✓ நன்று';

  @override
  String get qualityCheck => '⚠ சரிபார்க்கவும்';

  @override
  String get qualityRetry => '✕ மீண்டும் பதிவு செய்யவும்';

  @override
  String coughsDetected(String count) {
    return '$count இருமல்கள் கண்டறியப்பட்டன';
  }

  @override
  String get flagClipping =>
      'சத்தம் அதிகம். தொலைபேசியைச் சற்றுத் தள்ளிப் பிடிக்கவும்.';

  @override
  String get flagTooQuiet =>
      'சத்தம் குறைவு. அருகில் வரவும் அல்லது வலுவாக இருமச் சொல்லவும்.';

  @override
  String get flagFewCoughs =>
      '3-க்கும் குறைவான இருமல்களே கண்டறியப்பட்டன. 5 வலுவான இருமல்களைக் கேட்கவும்.';

  @override
  String get flagNoisy => 'பின்னணியில் சத்தம் உள்ளது.';

  @override
  String get flagInterrupted => 'ஒலியின் ஒரு பகுதி இல்லை.';

  @override
  String get errorExternalMic =>
      'ஹெட்செட் அல்லது வேறு ஒலிவாங்கி இணைக்கப்பட்டுள்ளது. அதை அகற்றிவிட்டு, கைபேசியின் சொந்த ஒலிவாங்கியில் பதிவு செய்யவும்.';

  @override
  String get errorAppHidden =>
      'செயலியை விட்டு வெளியேறியதால் பதிவு நிறுத்தப்பட்டது. செயலியிலேயே இருந்து மீண்டும் பதிவு செய்யவும்.';

  @override
  String get stopAppHidden => 'செயலியை விட்டு வெளியேறியது';

  @override
  String get resInterruptedTitle => 'பதிவு தடைபட்டது';

  @override
  String get resInterruptedMsg =>
      'ஒலியின் ஒரு பகுதி இல்லை. வேறு செயலி அல்லது அழைப்பு ஒலிவாங்கியைப் பயன்படுத்தியிருக்கலாம், அல்லது செயலியை விட்டு வெளியேறியிருக்கலாம். மீண்டும் பதிவு செய்யவும்.';

  @override
  String get flagFormat => 'பதிவின் வடிவம் தவறு. டெவலப்பரிடம் தெரிவிக்கவும்.';

  @override
  String get acceptRecording => 'இந்தப் பதிவை வைத்துக்கொள்ளவும்';

  @override
  String get recordAgain => 'மீண்டும் பதிவு செய்';

  @override
  String get useFlagged => 'இருந்தாலும் இந்தப் பதிவைப் பயன்படுத்து';

  @override
  String useFlaggedHint(String max) {
    return '$max முயற்சிகள் முடிந்தன. காரணம் தெரிவித்தால், சோதனையில் தோல்வியடைந்த பதிவைப் பயன்படுத்தலாம்.';
  }

  @override
  String get flaggedTitle => 'இந்தப் பதிவை ஏன் பயன்படுத்துகிறீர்கள்?';

  @override
  String get flagReasonCannotCough => 'பங்கேற்பாளரால் மேலும் இரும முடியவில்லை';

  @override
  String get flagReasonWeakCough => 'நோயின் காரணமாக இருமல் பலவீனமாக உள்ளது';

  @override
  String get flagReasonNoQuietPlace => 'அமைதியான இடம் கிடைக்கவில்லை';

  @override
  String get flagReasonOther => 'வேறு காரணம்';

  @override
  String get coughAccepted => '✓ இருமல் பதிவு ஏற்கப்பட்டது';

  @override
  String coughAcceptedFlagged(String reason) {
    return '⚠ குறிப்புடன் ஏற்கப்பட்டது: $reason';
  }

  @override
  String get allRecordings => 'இந்தப் பங்கேற்பாளரின் அனைத்துப் பதிவுகளும்';

  @override
  String get statusPending => 'உங்கள் முடிவுக்காகக் காத்திருக்கிறது';

  @override
  String get statusAccepted => 'பயன்பாட்டில் உள்ளது';

  @override
  String get statusFlagged => 'பயன்பாட்டில் உள்ளது (குறிப்புடன்)';

  @override
  String statusRejected(String reason) {
    return 'பயன்படுத்தப்படவில்லை: $reason';
  }

  @override
  String get reasonReRecorded => 'அமைதி மாதிரி மீண்டும் பதிவானது';

  @override
  String get reasonReplaced => 'வேறு பதிவு ஏற்கப்பட்டது';

  @override
  String get reasonWorkerRetry => 'மீண்டும் பதிவு செய்யப்பட்டது';

  @override
  String get showDetails => 'அனைத்து விவரங்களையும் காட்டு';

  @override
  String get hideDetails => 'விவரங்களை மறை';

  @override
  String get labelQuality => 'சோதனை முடிவு';

  @override
  String get labelCoughs => 'கண்டறியப்பட்ட இருமல்கள்';

  @override
  String get labelBackground => 'பின்னணி ஒலி அளவு';

  @override
  String get labelRecordedAt => 'பதிவு நேரம்';

  @override
  String get deleteTestItem => 'நீக்கு (சோதனைத் தரவு)';

  @override
  String get deleteRecordingTitle => 'இந்தச் சோதனைப் பதிவை நீக்கவா?';

  @override
  String get deleteRecordingBody =>
      'கோப்பு தொலைபேசியிலிருந்து நிரந்தரமாக நீக்கப்படும். இது சோதனைத் தரவுக்கு மட்டுமே சாத்தியம்.';

  @override
  String get delete => 'நீக்கு';

  @override
  String get errorSaveFailed =>
      'பதிவைச் சேமிக்க முடியவில்லை. கோப்பு வைக்கப்பட்டுள்ளது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get needCough => 'இருமலைப் பதிவு செய்து ஏற்கவும்.';

  @override
  String get needXray => 'எக்ஸ்-ரே கோப்பை இணைக்கவும்.';

  @override
  String needEarlierSteps(String steps) {
    return 'இன்னும் முடிக்க வேண்டியவை: $steps';
  }

  @override
  String get xrayFiles => 'எக்ஸ்-ரே கோப்புகள்';

  @override
  String get xrayChooseFile => 'கோப்பைத் தேர்வு செய்';

  @override
  String get xrayFileHint =>
      'சிறந்தது: மருத்துவமனை அமைப்பிலிருந்து வரும் அசல் கோப்பு (.dcm, அதாவது DICOM). JPEG, PNG கோப்புகளும் ஏற்கப்படும்.';

  @override
  String get xrayView => 'எக்ஸ்-ரேயைப் பார்';

  @override
  String get xrayViewHint =>
      'பெரிதாக்க இரண்டு விரல்களால் விரிக்கவும். இது கோப்பைச் சரிபார்க்க மட்டுமே. சேமித்த எக்ஸ்-ரே மாறாது.';

  @override
  String get xrayPreviewFailed =>
      'எக்ஸ்-ரே சேமிக்கப்பட்டது, ஆனால் அதன் படத்தை இந்தச் செயலியில் காட்ட முடியவில்லை.';

  @override
  String get xrayRefusedType =>
      '✕ இது எக்ஸ்-ரே கோப்பு அல்ல. DICOM (.dcm), JPEG அல்லது PNG கோப்பைத் தேர்வு செய்யவும்.';

  @override
  String get xrayRefusedIndex =>
      '✕ இது எக்ஸ்-ரே CD-யில் உள்ள கோப்புகளின் பட்டியல் மட்டுமே (DICOMDIR). எக்ஸ்-ரே கோப்பையே தேர்வு செய்யவும். அது பெரும்பாலும் DICOM அல்லது IMAGES என்ற கோப்புறையில் இருக்கும்.';

  @override
  String get xrayRefusedNoPicture =>
      '✕ இந்த DICOM கோப்பில் படம் இல்லை. எக்ஸ்-ரே உள்ள கோப்பைத் தேர்வு செய்யவும்.';

  @override
  String get xrayRefusedEmpty =>
      '✕ இந்தக் கோப்பு காலியாக உள்ளது. அதை மீண்டும் கைபேசிக்கு நகலெடுக்கவும்.';

  @override
  String get xrayCopying => 'கோப்பு நகலெடுக்கப்படுகிறது…';

  @override
  String get xrayCopiedOk =>
      '✓ சரியாக நகலெடுக்கப்பட்டது (சரிபார்ப்பு எண் பொருந்துகிறது)';

  @override
  String get xrayMayContainName =>
      '⚠ நோயாளியின் பெயர் இருக்கலாம். இந்தக் கோப்பைப் பகிர வேண்டாம்.';

  @override
  String xrayCopyFailed(String error) {
    return '✕ கோப்பை நகலெடுக்க முடியவில்லை: $error';
  }

  @override
  String get xraySetAside => 'ஒதுக்கி வை';

  @override
  String get xraySetAsideTitle => 'இந்தக் கோப்பை ஏன் ஒதுக்குகிறீர்கள்?';

  @override
  String get xrayReasonWrongFile => 'தவறான கோப்பு';

  @override
  String get xrayReasonDuplicate => 'நகல்';

  @override
  String get xrayReasonUnreadable => 'தெளிவில்லை அல்லது படிக்க முடியவில்லை';

  @override
  String get xrayReasonOther => 'வேறு காரணம்';

  @override
  String xraySetAsideLabel(String reason) {
    return 'ஒதுக்கப்பட்டது: $reason';
  }

  @override
  String get deleteXrayTitle => 'இந்தச் சோதனை எக்ஸ்-ரேயை நீக்கவா?';

  @override
  String get reviewIntro =>
      'பதில்களைச் சரிபார்க்கவும். ஒரு பகுதியை மாற்ற \"திருத்து\" அழுத்தவும்.';

  @override
  String get edit => 'திருத்து';

  @override
  String get missingTag => '✕ இல்லை';

  @override
  String get notAnsweredValue => 'பதில் இல்லை';

  @override
  String get reviewNoCough => '✕ இன்னும் ஏற்கப்பட்ட இருமல் பதிவு இல்லை';

  @override
  String reviewCough(String file, String count) {
    return '$file · $count இருமல்கள்';
  }

  @override
  String reviewRecordingsTotal(String count) {
    return 'மொத்தம் $count பதிவுகள், அனைத்தும் வைக்கப்பட்டுள்ளன';
  }

  @override
  String reviewXrayFiles(String count) {
    return '$count எக்ஸ்-ரே கோப்பு(கள்) இணைக்கப்பட்டன';
  }

  @override
  String get reviewNoXray => '✕ இன்னும் எக்ஸ்-ரே கோப்பு இணைக்கப்படவில்லை';

  @override
  String get finishVisit => 'வருகையை நிறைவு செய்';

  @override
  String get finishConfirmTitle => 'இந்த வருகையை நிறைவு செய்து பூட்டவா?';

  @override
  String get finishConfirmBody =>
      'இதன் பிறகு பதில்களை இங்கே மாற்ற முடியாது. பின்னர் மாற்றங்களுக்குக் காரணத்துடன் திருத்தம் தேவை.';

  @override
  String get backToReview => 'சரிபார்ப்புக்குத் திரும்பு';

  @override
  String get finishedTitle => 'வருகை நிறைவடைந்தது';

  @override
  String get finishedBody => 'அனைத்தும் சேமிக்கப்பட்டு, வருகை பூட்டப்பட்டது.';

  @override
  String finishedAt(String time) {
    return 'நிறைவு: $time';
  }

  @override
  String get deleteTestData => 'அனைத்துச் சோதனைத் தரவையும் நீக்கு';

  @override
  String get deleteTestDataTitle => 'அனைத்துச் சோதனைத் தரவையும் நீக்கவா?';

  @override
  String get deleteTestDataBody =>
      'இது அனைத்துச் சோதனைப் பங்கேற்பாளர்களையும், அவர்களின் பதில்கள், இருமல் பதிவுகள், எக்ஸ்-ரேக்கள் மற்றும் பதிவுக்கருவிச் சோதனைக் கோப்புகளையும் நிரந்தரமாக நீக்கும். இதை மீட்க முடியாது.';

  @override
  String deleteTestDataDone(String visits, String files) {
    return '$visits சோதனை வருகைகளும் $files கோப்புகளும் நீக்கப்பட்டன.';
  }

  @override
  String get deleteTestVisitTitle => 'இந்தச் சோதனை வருகையை நீக்கவா?';

  @override
  String get deleteTestVisitBody =>
      'இதன் பதில்கள், பதிவுகள், எக்ஸ்-ரேக்கள் தொலைபேசியிலிருந்து நிரந்தரமாக நீக்கப்படும்.';

  @override
  String appVersion(String version) {
    return 'பதிப்பு $version';
  }

  @override
  String get devToolsTitle => 'டெவலப்பர் கருவிகள்';

  @override
  String get devToolsHint =>
      'தொலைபேசியின் மைக்கைச் சரிபார்க்க. இங்கு செய்யும் பதிவுகள் எந்தப் பங்கேற்பாளருடனும் இணைக்கப்படவில்லை.';

  @override
  String get pickDate => 'தேதியைத் தேர்வு செய்';

  @override
  String get noIdentifiersInText =>
      'இங்கே பெயர், தொலைபேசி எண் அல்லது முகவரி எழுத வேண்டாம்.';

  @override
  String get homeRecords => 'பதிவுகள்';

  @override
  String get recordsTitle => 'பதிவுகள்';

  @override
  String get recordsSearchHint =>
      'ஆய்வு எண் அல்லது தரவுத்தொகுப்பு எண் மூலம் தேடவும்';

  @override
  String get recordsFilterAll => 'அனைத்தும்';

  @override
  String get recordStatusInProgress => 'நடைபெறுகிறது';

  @override
  String get recordStatusFinished => 'முடிந்தது';

  @override
  String get recordStatusEnded => 'நிறுத்தப்பட்டது';

  @override
  String get recordStatusExcluded => 'விலக்கப்பட்டது';

  @override
  String recordsCount(String count) {
    return '$count பதிவுகள்';
  }

  @override
  String get recordsEmpty =>
      'இன்னும் பதிவுகள் இல்லை. முகப்புத் திரையில் புதிய பங்கேற்பாளரைத் தொடங்கவும்.';

  @override
  String get recordsNoMatch =>
      'பொருந்தும் பதிவுகள் இல்லை. ஆய்வு எண்ணையோ வடிகட்டியையோ சரிபார்க்கவும்.';

  @override
  String get badgeTest => 'சோதனை';

  @override
  String get recordCoughOk => '✓ இருமல் பதிவு';

  @override
  String get recordCoughFlagged => '⚠ இருமல் பதிவு (குறிப்புடன்)';

  @override
  String get recordCoughNone => 'இருமல் பதிவு இல்லை';

  @override
  String recordXrayCount(String count) {
    return 'எக்ஸ்-ரே கோப்புகள்: $count';
  }

  @override
  String recordAmendedCount(String count) {
    return 'முடித்த பின் மாற்றங்கள்: $count';
  }

  @override
  String recordStarted(String time) {
    return 'தொடங்கியது $time';
  }

  @override
  String get recordEndedNoConsent =>
      'நிறுத்தப்பட்டது: எழுத்துப்பூர்வ ஒப்புதல் இல்லை';

  @override
  String recordEndedOther(String reason) {
    return 'நிறுத்தப்பட்டது: $reason';
  }

  @override
  String get recordContinue => 'இந்த வருகையைத் தொடர்';

  @override
  String get recordAmendHint =>
      'ஒரு பதிலை மாற்ற, அதன் பகுதியில் \"திருத்தம்\" அழுத்தவும். ஒவ்வொரு மாற்றமும் காரணத்துடன் மாற்ற வரலாற்றில் சேமிக்கப்படும்.';

  @override
  String recordDetailsLine(String operator, String device, String version) {
    return 'பதிவு செய்தவர் $operator · $device · படிவம் $version';
  }

  @override
  String get amend => 'திருத்தம்';

  @override
  String get amendReasonTitle => 'முடிந்த இந்த வருகையை ஏன் மாற்றுகிறீர்கள்?';

  @override
  String get amendReasonEntryMistake => 'தவறான பதில் பதிவு செய்யப்பட்டது';

  @override
  String get amendReasonNewInformation =>
      'பங்கேற்பாளர் அல்லது குடும்பத்தினர் புதிய தகவல் கொடுத்தனர்';

  @override
  String get amendReasonCheckedRecords =>
      'மருத்துவமனைப் பதிவுகள் அல்லது மருத்துவர் மூலம் திருத்தப்பட்டது';

  @override
  String get amendReasonRecordingNeeded =>
      'புதிய இருமல் பதிவு அல்லது எக்ஸ்-ரே தேவை';

  @override
  String get reasonOther => 'வேறு காரணம்';

  @override
  String amendTitle(String studyId) {
    return 'திருத்தம்: $studyId';
  }

  @override
  String amendReasonLine(String reason) {
    return 'காரணம்: $reason';
  }

  @override
  String get amendIntro =>
      'தேவையானதை மாற்றி, \"மாற்றங்களைச் சேமி\" அழுத்தவும். பழைய பதில்கள் மாற்ற வரலாற்றில் இருக்கும்.';

  @override
  String get amendSave => 'மாற்றங்களைச் சேமி';

  @override
  String get amendDone => 'முடிந்தது';

  @override
  String get amendConfirmTitle => 'இந்த மாற்றங்களைச் சேமிக்கவா?';

  @override
  String get amendConfirmBody => 'பழைய மதிப்புகள் மாற்ற வரலாற்றில் இருக்கும்.';

  @override
  String amendOtherSteps(String steps) {
    return 'இந்த மாற்றத்துக்குப் பின், இந்தப் பகுதிகளில் பதில்கள் தேவை: $steps';
  }

  @override
  String get amendDiscardTitle => 'உங்கள் மாற்றங்களைக் கைவிடவா?';

  @override
  String get amendDiscardBody =>
      'இந்தத் திரையில் செய்த மாற்றங்கள் சேமிக்கப்படாது.';

  @override
  String get discard => 'கைவிடு';

  @override
  String get amendSaved => 'மாற்றங்கள் சேமிக்கப்பட்டன.';

  @override
  String get amendNoReason =>
      'பதிவிலிருந்து இதைத் திறந்து முதலில் ஒரு காரணத்தைத் தேர்வு செய்யவும்.';

  @override
  String get excludeParticipant => 'தரவுத்தொகுப்பிலிருந்து விலக்கு';

  @override
  String get excludeReasonTitle => 'இந்தப் பங்கேற்பாளரை ஏன் விலக்க வேண்டும்?';

  @override
  String get excludeReasonConsentWithdrawn =>
      'பங்கேற்பாளர் ஒப்புதலைத் திரும்பப் பெற்றார்';

  @override
  String get excludeReasonNotEligible =>
      'தகுதியில்லை, அல்லது தவறான ஆய்வுக் குழு';

  @override
  String get excludeReasonDuplicate =>
      'ஒரே நபர் இரண்டு முறை பதிவு செய்யப்பட்டார்';

  @override
  String get excludeReasonDataProblem => 'தரவில் கடுமையான பிரச்சனை';

  @override
  String excludeConfirmTitle(String studyId) {
    return '$studyId ஐ விலக்கவா?';
  }

  @override
  String get excludeConfirmBody =>
      'எதுவும் நீக்கப்படாது. பங்கேற்பாளர் விலக்கப்பட்டவர் எனக் குறிக்கப்பட்டு தொலைபேசியில் இருப்பார், ஏற்றுமதியிலும் குறிக்கப்படுவார். பின்னர் மீண்டும் சேர்க்கலாம்.';

  @override
  String get exclude => 'விலக்கு';

  @override
  String excludedBanner(String reason) {
    return 'தரவுத்தொகுப்பிலிருந்து விலக்கப்பட்டது: $reason';
  }

  @override
  String excludedOn(String time, String operator) {
    return 'விலக்கப்பட்டது $time · $operator';
  }

  @override
  String get includeParticipant => 'தரவுத்தொகுப்பில் மீண்டும் சேர்';

  @override
  String get includeReasonTitle =>
      'இந்தப் பங்கேற்பாளரை ஏன் மீண்டும் சேர்க்க வேண்டும்?';

  @override
  String get includeReasonMistake => 'தவறுதலாக விலக்கப்பட்டது';

  @override
  String get historyTitle => 'மாற்ற வரலாறு';

  @override
  String get historyEmpty => 'வருகை முடிந்த பின் எந்த மாற்றமும் இல்லை.';

  @override
  String historyAnswer(String label, String before, String after) {
    return '$label: $before → $after';
  }

  @override
  String historyIdentifier(String label) {
    return '$label: மாற்றப்பட்டது (பாதுகாக்கப்பட்டது, காட்டப்படவில்லை)';
  }

  @override
  String get historyExcluded => 'தரவுத்தொகுப்பிலிருந்து விலக்கப்பட்டது';

  @override
  String get historyIncluded => 'தரவுத்தொகுப்பில் மீண்டும் சேர்க்கப்பட்டது';

  @override
  String historyRecordingAdded(String file) {
    return 'புதிய பதிவு: $file';
  }

  @override
  String historyRecordingStatus(String file, String before, String after) {
    return '$file: $before → $after';
  }

  @override
  String historyXrayAdded(String file) {
    return 'எக்ஸ்-ரே கோப்பு சேர்க்கப்பட்டது: $file';
  }

  @override
  String historyXraySetAside(String file) {
    return 'எக்ஸ்-ரே கோப்பு ஒதுக்கி வைக்கப்பட்டது: $file';
  }

  @override
  String historyMeta(String time, String operator, String reason) {
    return '$time · $operator · $reason';
  }

  @override
  String get historyEmptyValue => '(காலி)';

  @override
  String get statusSetAside => 'ஒதுக்கி வைக்கப்பட்டது';

  @override
  String saveError(String error) {
    return '✕ இதைச் சேமிக்க முடியவில்லை. டெவலப்பரிடம் தெரிவிக்கவும். ($error)';
  }

  @override
  String get reasonFirstEntry => 'முதல் பதிவு';

  @override
  String get homeLabs => 'ஆய்வக முடிவுகளைச் சேர்க்கவும்';

  @override
  String get homeExport => 'தரவை ஏற்றுமதி செய்யவும்';

  @override
  String get homeNotExported => 'இன்னும் ஏற்றுமதி செய்யப்படாதவை';

  @override
  String get labPendingBadge => 'ஆய்வக முடிவுகள் நிலுவையில்';

  @override
  String labClassifiedLine(String value) {
    return 'இறுதி வகைப்பாடு: $value';
  }

  @override
  String labTestCount(int count) {
    return '$count ஆய்வகப் பரிசோதனைகள்';
  }

  @override
  String get labOpen => 'ஆய்வக முடிவுகள்';

  @override
  String labTestHeading(String number, String name) {
    return 'ஆய்வகப் பரிசோதனை $number: $name';
  }

  @override
  String get labsTitle => 'ஆய்வக முடிவுகள்';

  @override
  String get labsEmpty =>
      'இன்னும் எந்த வருகையும் முடிக்கப்படவில்லை. வருகை முடிந்த பிறகே ஆய்வக முடிவுகளைச் சேர்க்கலாம்.';

  @override
  String get labsNonePending =>
      'யாருக்கும் ஆய்வக முடிவுகள் நிலுவையில் இல்லை. அனைவரையும் பார்க்க \'அனைத்தும்\' என்பதைத் தட்டவும்.';

  @override
  String labsCount(int count) {
    return '$count பங்கேற்பாளர்கள்';
  }

  @override
  String get labAmendReasonTitle => 'இதை ஏன் மாற்றுகிறீர்கள்?';

  @override
  String get labSaved => 'சேமிக்கப்பட்டது.';

  @override
  String get labSetAsideReasonTitle =>
      'இந்த ஆய்வகப் பரிசோதனையை ஏன் ஒதுக்கி வைக்க வேண்டும்?';

  @override
  String labSetAsideTitle(String number) {
    return 'ஆய்வகப் பரிசோதனை $number-ஐ ஒதுக்கி வைக்கவா?';
  }

  @override
  String get labSetAsideBody =>
      'இது உங்கள் காரணத்துடன், ஒதுக்கி வைக்கப்பட்டதாகக் குறிக்கப்பட்டு, தொலைபேசியிலேயே இருக்கும். இனி முடிவாகப் பயன்படுத்தப்படாது.';

  @override
  String get labNeedsFinishedVisit =>
      'பங்கேற்பாளரின் வருகை முடிந்த பிறகே ஆய்வக முடிவுகளைச் சேர்க்க முடியும்.';

  @override
  String get labOpenRecord => 'வருகைப் பதிவைத் திறக்கவும்';

  @override
  String get labClassificationTitle =>
      'எக்ஸ்-ரே அறிக்கை மற்றும் இறுதி வகைப்பாடு';

  @override
  String get labNoClassification =>
      'இன்னும் இறுதி வகைப்பாடு இல்லை. அது பதிவு செய்யப்படும் வரை ஆய்வக முடிவுகள் நிலுவையில் இருக்கும்.';

  @override
  String get labEnterClassification =>
      'எக்ஸ்-ரே அறிக்கை மற்றும் இறுதி வகைப்பாட்டைப் பதிவு செய்யவும்';

  @override
  String labEnteredBy(String time, String operator) {
    return 'சேமித்தது: $time · $operator';
  }

  @override
  String get labTestsTitle => 'ஆய்வகப் பரிசோதனைகள்';

  @override
  String get labHistoryEmpty => 'இன்னும் எதுவும் பதிவு செய்யப்படவில்லை.';

  @override
  String get labNotFound =>
      'இந்த ஆய்வகப் பதிவைக் கண்டுபிடிக்க முடியவில்லை. பின்சென்று மீண்டும் திறக்கவும்.';

  @override
  String get labNewTest => 'புதிய ஆய்வகப் பரிசோதனை';

  @override
  String get labReasonWrongParticipant =>
      'தவறான பங்கேற்பாளருக்குப் பதிவு செய்யப்பட்டது';

  @override
  String get labReasonEnteredTwice =>
      'அதே பரிசோதனை இருமுறை பதிவு செய்யப்பட்டது';

  @override
  String historyLabAdded(String number, String test) {
    return 'ஆய்வகப் பரிசோதனை $number சேர்க்கப்பட்டது: $test';
  }

  @override
  String historyLabAnswer(
    String number,
    String label,
    String before,
    String after,
  ) {
    return 'ஆய்வகப் பரிசோதனை $number · $label: $before → $after';
  }

  @override
  String historyLabSetAside(String number) {
    return 'ஆய்வகப் பரிசோதனை $number ஒதுக்கி வைக்கப்பட்டது';
  }

  @override
  String historyClassificationAdded(String value) {
    return 'இறுதி வகைப்பாடு பதிவு செய்யப்பட்டது: $value';
  }

  @override
  String get exportTitle => 'தரவை ஏற்றுமதி செய்தல்';

  @override
  String get exportIntro =>
      'முடிக்கப்பட்ட ஒவ்வொரு வருகையையும் (பதில்கள், இருமல் பதிவுகள், எக்ஸ்-ரே, ஆய்வக முடிவுகள்) ஒரே ZIP கோப்பாக உருவாக்கும்; இதைக் கணினிக்கு நகலெடுக்கலாம். பெயர்கள், தொலைபேசி எண்கள், மருத்துவமனை எண்கள் ஒருபோதும் சேர்க்கப்படாது. தொலைபேசியிலிருந்து எதுவும் நீக்கப்படாது.';

  @override
  String get exportWhich => 'எந்தத் தரவு?';

  @override
  String exportStudyData(String count) {
    return 'ஆய்வுத் தரவு ($count)';
  }

  @override
  String exportTestData(String count) {
    return 'சோதனைத் தரவு ($count)';
  }

  @override
  String get exportNoStudyData =>
      'இன்னும் ஆய்வுத் தரவு இல்லை: இந்தத் தொலைபேசியில் உள்ளவை அனைத்தும் சோதனைத் தரவு. ஏற்றுமதியை முயற்சிக்க \'சோதனைத் தரவு\' என்பதைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get exportNothing =>
      'ஏற்றுமதி செய்ய இன்னும் எதுவும் இல்லை: எந்த வருகையும் முடிக்கப்படவில்லை.';

  @override
  String exportWillInclude(int count) {
    return 'வருகை முடிந்த $count பங்கேற்பாளர்கள் ஏற்றுமதி செய்யப்படுவார்கள்.';
  }

  @override
  String exportExcludedNote(String count) {
    return 'அவர்களில் $count பேர் விலக்கப்பட்டவர்கள்: அவர்களும் \'விலக்கப்பட்டது\' எனக் குறிக்கப்பட்டு ஏற்றுமதி செய்யப்படுவார்கள்.';
  }

  @override
  String exportUnfinishedNote(String count) {
    return 'முடிக்கப்படாத $count வருகைகள் சேர்க்கப்படாது.';
  }

  @override
  String get exportTestNote =>
      'சோதனைத் தரவு TEST_ எனத் தொடங்கும் தனிக் கோப்பில் வைக்கப்படும்.';

  @override
  String get exportIncludeXray => 'எக்ஸ்-ரே கோப்புகளைச் சேர்க்கவும்';

  @override
  String get exportXrayWarning =>
      'எக்ஸ்-ரே கோப்புகளில் நோயாளியின் பெயர் இருக்கலாம். ஏற்றுமதியில் அவை \"அடையாளத் தகவல் இருக்கலாம்\" எனக் குறிக்கப்படும்.';

  @override
  String get exportCreate => 'ஏற்றுமதிக் கோப்பை உருவாக்கவும்';

  @override
  String get exportWorking =>
      'ஏற்றுமதிக் கோப்பு உருவாக்கப்படுகிறது… செயலியைத் திறந்தே வைத்திருக்கவும்.';

  @override
  String get exportDone => 'ஏற்றுமதிக் கோப்பு தயார்';

  @override
  String exportSummaryLine(String participants, String files, String size) {
    return '$participants பங்கேற்பாளர்கள் · $files கோப்புகள் · $size';
  }

  @override
  String exportAudioWithheld(String count) {
    return '$count பங்கேற்பாளர்கள் ஒலிப்பதிவைச் சேமிக்க ஒப்புக்கொள்ளவில்லை: அவர்களின் பதிவுகள் சேர்க்கப்படவில்லை.';
  }

  @override
  String exportProblems(String count) {
    return '$count சிக்கல்கள் கண்டறியப்பட்டன (export_info.json-இலும் உள்ளன):';
  }

  @override
  String exportProblemMissing(String file) {
    return 'தொலைபேசியில் கோப்பு இல்லை: $file';
  }

  @override
  String exportProblemChecksum(String file) {
    return 'சேமித்த பிறகு கோப்பு மாறியுள்ளது (checksum பொருந்தவில்லை): $file';
  }

  @override
  String get exportSaveDownloads => 'Downloads-இல் சேமிக்கவும் (USB-க்கு)';

  @override
  String exportSavedTo(String path) {
    return 'சேமிக்கப்பட்டது: $path';
  }

  @override
  String get exportUsbHint =>
      'USB மூலம் கணினிக்கு நகலெடுக்க: Downloads-இல் சேமித்து, தொலைபேசியை இணைத்து, Download/AI4TB கோப்புறையைத் திறக்கவும். அல்லது அனுப்ப \'பகிர்\' என்பதைத் தட்டவும்.';

  @override
  String get exportShareHint =>
      '\'பகிர்\' என்பதைத் தட்டி, சேமிக்க Files அல்லது Drive-ஐத் தேர்ந்தெடுக்கவும், அல்லது கணினிக்கு அனுப்பவும்.';

  @override
  String get exportHistoryTitle => 'முந்தைய ஏற்றுமதிகள்';

  @override
  String get exportHistoryEmpty => 'இன்னும் ஏற்றுமதி எதுவும் செய்யப்படவில்லை.';

  @override
  String exportHistoryLine(String count, String size, String operator) {
    return '$count பங்கேற்பாளர்கள் · $size · $operator';
  }

  @override
  String get exportHadProblems => 'இந்த ஏற்றுமதியில் சிக்கல்கள் கண்டறியப்பட்டன';

  @override
  String get exportFileGone => 'இந்தக் கோப்பு இனி தொலைபேசியில் இல்லை.';

  @override
  String get devStyleGallery => 'வடிவமைப்புக் காட்சியகம்';

  @override
  String get styleTabPictures => 'படங்கள்';

  @override
  String get styleTabMovements => 'அசைவுகள்';

  @override
  String get styleTabLook => 'நிறங்கள் & எழுத்து';

  @override
  String get styleTabControls => 'பொத்தான்கள் & குறியீடுகள்';

  @override
  String get stylePicturesHint =>
      'இந்தப் படங்கள் வருகை, இருமல் பதிவு மற்றும் எக்ஸ்-ரே திரைகளில் பயன்படுத்தப்படும். மீண்டும் இயக்க படத்தைத் தொடவும்.';

  @override
  String get styleAnimationsOff =>
      'இந்தத் தொலைபேசியில் அசைவூட்டங்கள் அணைக்கப்பட்டுள்ளன, எனவே அனைத்தும் இறுதி நிலையில் காட்டப்படுகின்றன.';

  @override
  String get stylePlayAgain => 'மீண்டும் இயக்கு';

  @override
  String get picCoughSit =>
      'இருமல் வழிகாட்டி 1 · நிமிர்ந்து உட்காருங்கள், முகக்கவசத்தைக் கழற்றுங்கள்';

  @override
  String get picCoughPhone =>
      'இருமல் வழிகாட்டி 2 · கைபேசி வாயிலிருந்து ஒரு சாண் (15–20 செ.மீ.) தூரத்தில், மைக் முனை வாயை நோக்கி';

  @override
  String get picCoughQuiet =>
      'இருமல் வழிகாட்டி 3 · அறையை அமைதியாக்குங்கள்: மின்விசிறி, பேச்சு, டிவி வேண்டாம்';

  @override
  String get picCoughStrong =>
      'இருமல் வழிகாட்டி 4 · கைபேசியை நோக்கி 5 முறை வலுவாக இருமுங்கள்';

  @override
  String get picTooLoud =>
      'முடிவு · சத்தம் அதிகம்: கைபேசியைச் சற்றுத் தள்ளிப் பிடியுங்கள்';

  @override
  String get picTooQuiet =>
      'முடிவு · சத்தம் குறைவு: கைபேசியை அருகில் கொண்டு வாருங்கள்';

  @override
  String get picNoise => 'முடிவு · பின்னணியில் சத்தம் (மின்விசிறி, பேச்சு)';

  @override
  String get picSilence => 'அமைதி மாதிரி · தயவுசெய்து அமைதியாக இருங்கள்';

  @override
  String get picXrayFile => 'எக்ஸ்-ரே · கைபேசியில் கோப்பைத் தேர்ந்தெடுங்கள்';

  @override
  String get picWriteId =>
      'நிறைவு · ஆய்வு எண்ணைக் காகிதப் படிவத்தில் எழுதுங்கள்';

  @override
  String get picHomeStart => 'முகப்பு · புதிய பங்கேற்பாளரைத் தொடங்கு';

  @override
  String get picWelcome => 'அமைப்பு · வரவேற்பு';

  @override
  String get picCollect => 'PIN திரை · படிவம், இருமல் பதிவு மற்றும் எக்ஸ்-ரே';

  @override
  String get styleColours => 'நிறங்கள்';

  @override
  String get styleTextSizes => 'எழுத்து அளவுகள்';

  @override
  String get styleSampleBody =>
      'பங்கேற்பாளர் நிமிர்ந்து உட்கார்ந்து முகக்கவசத்தைக் கழற்றுகிறார்.';

  @override
  String get styleSampleSmall =>
      'இந்தத் தொலைபேசியில் சேமிக்கப்பட்டது. இணையம் இல்லாமலும் வேலை செய்யும்.';

  @override
  String get styleButtons => 'பொத்தான்கள்';

  @override
  String get styleChoices => 'தேர்வுகள்';

  @override
  String get styleIcons => 'குறியீடுகள்';

  @override
  String get styleNotAvailable => 'இன்னும் கிடைக்கவில்லை';

  @override
  String get motionRise => 'அட்டைகள் தோன்றுதல்';

  @override
  String get motionPop => 'பதிலைத் தேர்ந்தெடுத்தல்';

  @override
  String get motionOpen => 'தொடர் கேள்வி திறத்தல்';

  @override
  String get motionShake => 'தவறான PIN';

  @override
  String get motionGlow => 'விடுபட்ட பதில் ஒளிர்தல்';

  @override
  String get motionTick => 'சேமிக்கப்பட்டது';

  @override
  String get motionCountUp => 'எண்கள் ஏறுதல்';

  @override
  String get motionPage => 'படிகளுக்கு இடையே நகர்தல்';

  @override
  String get motionBreathe => 'பதிவு பொத்தான் காத்திருத்தல்';

  @override
  String get styleTryIt => 'முயன்று பாருங்கள்';

  @override
  String styleSampleCard(String n) {
    return 'மாதிரி அட்டை $n';
  }

  @override
  String get styleShowFollowUp => 'தொடர் கேள்வியைக் காட்டு';

  @override
  String get styleFollowUpSample => 'எத்தனை நாட்களாக?';

  @override
  String get styleMissingSample => 'இந்தக் கேள்விக்கு இன்னும் பதில் தேவை.';

  @override
  String styleStepSample(String n) {
    return 'படி $n';
  }

  @override
  String get roleAdmin => 'நிர்வாகி';

  @override
  String get roleWorker => 'பணியாளர்';

  @override
  String get siteHub => 'மையம் · பெருந்துறை';

  @override
  String get siteOty => 'ஊட்டி · அரசு மருத்துவக் கல்லூரி மருத்துவமனை';

  @override
  String get siteChn => 'சென்னை · ராஜீவ் காந்தி அரசு பொது மருத்துவமனை';

  @override
  String get save => 'சேமி';

  @override
  String get done => 'முடிந்தது';

  @override
  String get change => 'மாற்று';

  @override
  String get continueLabel => 'தொடர்க';

  @override
  String get pinDelete => 'கடைசி எண்ணை அழி';

  @override
  String pinDigitsEntered(String count, String total) {
    return '$total இல் $count எண்கள் உள்ளிடப்பட்டன';
  }

  @override
  String pinChooseNew(String length) {
    return '$length இலக்க PIN ஐத் தேர்ந்தெடுக்கவும்';
  }

  @override
  String get pinRepeat => 'அதே PIN ஐ மீண்டும் உள்ளிடவும்';

  @override
  String get pinMismatch => 'இரண்டு PIN களும் வேறுபட்டன. மீண்டும் தொடங்கவும்.';

  @override
  String get pinCurrent => 'உங்கள் தற்போதைய PIN ஐ உள்ளிடவும்';

  @override
  String get pinChangeOwn => 'என் PIN ஐ மாற்று';

  @override
  String get pinSaved => '✓ புதிய PIN சேமிக்கப்பட்டது.';

  @override
  String loginEnterPin(String length) {
    return 'உங்கள் $length இலக்க PIN ஐ உள்ளிடவும்';
  }

  @override
  String get loginChecking => 'சரிபார்க்கிறது…';

  @override
  String loginWrongPin(String tries) {
    return 'தவறான PIN · இன்னும் $tries முயற்சிகள்';
  }

  @override
  String loginLockedFor(String time) {
    return 'பல தவறான PIN கள். $time கழித்து மீண்டும் முயலவும்.';
  }

  @override
  String get loginForgot => 'PIN மறந்துவிட்டதா?';

  @override
  String get recoveryEnter =>
      'ஆய்வுக் கோப்பில் உள்ள மீட்புக் குறியீட்டைத் தட்டச்சு செய்யவும் (12 எழுத்துகள் மற்றும் எண்கள்).';

  @override
  String get recoveryCheck => 'குறியீட்டைச் சரிபார்';

  @override
  String recoveryWrong(String tries) {
    return 'இது மீட்புக் குறியீடு அல்ல · இன்னும் $tries முயற்சிகள்';
  }

  @override
  String get recoveryLocked =>
      'பல தவறான முயற்சிகள். சில நிமிடங்கள் காத்திருந்து மீண்டும் முயலவும்.';

  @override
  String get recoveryNewCode =>
      'உங்கள் புதிய மீட்புக் குறியீடு. பழையது இனி வேலை செய்யாது.';

  @override
  String get recoveryCodeExplain =>
      'இந்தக் குறியீட்டை இப்போதே ஆய்வுக் கோப்பில் எழுதுங்கள். இது ஒருமுறை மட்டுமே காட்டப்படும். PIN மறந்தால் உள்நுழைய இதுவே ஒரே வழி.';

  @override
  String get recoveryCodeWritten => 'நான் எழுதி வைத்துவிட்டேன்';

  @override
  String get recoveryNewTitle => 'புதிய மீட்புக் குறியீடு';

  @override
  String get recoveryRenewExplain =>
      'எழுதி வைத்த மீட்புக் குறியீடு தொலைந்தால், புதியதை உருவாக்கவும். பழையது வேலை செய்யாது.';

  @override
  String get recoveryRenewConfirm =>
      'பழைய மீட்புக் குறியீடு வேலை செய்யாது. புதியதை எழுத ஆய்வுக் கோப்பைத் தயாராக வைத்திருங்கள்.';

  @override
  String get recoveryRenewAction => 'புதிய குறியீடு';

  @override
  String get setupTitle => 'இந்தத் தொலைபேசியை அமைக்கவும்';

  @override
  String setupStepOf(String step, String total) {
    return 'படி $step / $total';
  }

  @override
  String get setupStart => 'தொடங்கு';

  @override
  String get setupFinish => 'அமைப்பை முடி';

  @override
  String get setupWelcomeTitle => 'AI4TB Collect க்கு வரவேற்கிறோம்';

  @override
  String get setupWelcomeBody =>
      'இந்தத் தொலைபேசியை அமைப்போம். சுமார் 2 நிமிடங்கள் ஆகும். ஒரு குறியீட்டை எழுத ஆய்வுக் கோப்பு தேவைப்படும்.';

  @override
  String get setupLanguageTitle => 'மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get setupSiteTitle => 'இந்தத் தொலைபேசி எந்த மையத்துக்கானது?';

  @override
  String get setupSiteBody =>
      'இந்தத் தொலைபேசியில் உருவாகும் ஒவ்வொரு ஆய்வு எண்ணும் மையக் குறியீட்டுடன் தொடங்கும்.';

  @override
  String get setupAdminTitle => 'உங்கள் பெயர்';

  @override
  String get setupAdminBody =>
      'உங்கள் பெயர் இந்தத் தொலைபேசியின் பயனராகச் சேமிக்கப்படும். செயலி 0000 என்ற PIN உடன் திறக்கும்; பின்னர் அமைப்புகளில் மாற்றலாம்.';

  @override
  String get setupDeviceTitle => 'இந்தத் தொலைபேசியைப் பதிவு செய்யவும்';

  @override
  String get setupDeviceBody =>
      'இந்தத் தொலைபேசிக்கு ஒரு சிறிய பெயரும், அது பயன்படுத்தக்கூடிய ஆய்வு எண்களும் கொடுக்கவும். ஒரே மையத்தின் இரண்டு தொலைபேசிகள் ஒரே எண்களைப் பகிரக்கூடாது.';

  @override
  String setupFirstId(String id) {
    return 'முதல் ஆய்வு எண் $id ஆக இருக்கும்.';
  }

  @override
  String get setupRecoveryTitle => 'மீட்புக் குறியீடு';

  @override
  String get setupTestTitle => 'சோதனை முறை இயக்கத்தில் உள்ளது';

  @override
  String get setupTestBody =>
      'படிவங்கள் இன்னும் வரைவுகள், எனவே இப்போது உள்ளிடுவது அனைத்தும் TEST எனக் குறிக்கப்பட்டு வழக்கமான ஏற்றுமதியில் சேர்க்கப்படாது. ஆய்வு தொடங்கும்போது அமைப்புகளில் சோதனை முறையை அணைக்கவும்.';

  @override
  String get personName => 'பெயர்';

  @override
  String get deviceIdLabel => 'சாதன எண்';

  @override
  String get deviceIdHelp =>
      '2–20 எழுத்துகள், எண்கள் அல்லது கோடுகள், எ.கா. HUB-01';

  @override
  String get studyIdRangeLabel => 'இந்தத் தொலைபேசிக்கான ஆய்வு எண்கள்';

  @override
  String get studyIdRangeHelp =>
      'இருந்து, வரை: 1 முதல் 9999. இந்தத் தொலைபேசி எந்த எண்களைப் பயன்படுத்தலாம் என ஒருங்கிணைப்பாளரிடம் கேளுங்கள்.';

  @override
  String get rangeFrom => 'இருந்து';

  @override
  String get rangeTo => 'வரை';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get settingsPhone => 'இந்தத் தொலைபேசி';

  @override
  String get settingsTestMode => 'சோதனை முறை';

  @override
  String get settingsLanguage => 'மொழி';

  @override
  String get settingsSecurity => 'பாதுகாப்பு';

  @override
  String get settingsAbout => 'பற்றி';

  @override
  String get settingSite => 'மையம்';

  @override
  String get settingRangeFirst => 'முதல் ஆய்வு எண்';

  @override
  String get settingRangeLast => 'கடைசி ஆய்வு எண்';

  @override
  String get settingNextStudyId => 'அடுத்த உண்மையான ஆய்வு எண்';

  @override
  String get settingRangeFull =>
      'எதுவும் இல்லை: இந்தத் தொலைபேசிக்கு புதிய எண்கள் கொடுக்கவும்';

  @override
  String get settingSaved => '✓ சேமிக்கப்பட்டது.';

  @override
  String settingSiteConfirmTitle(String site) {
    return 'மையத்தை $site ஆக மாற்றவா?';
  }

  @override
  String get settingSiteConfirmBody =>
      'புதிய பங்கேற்பாளர்களின் ஆய்வு எண்கள் புதிய மையக் குறியீட்டுடன் தொடங்கும். ஏற்கனவே உள்ளிட்டவர்களின் எண்கள் மாறாது.';

  @override
  String get testModeBanner => 'சோதனை முறை · உள்ளீடுகள் பயிற்சித் தரவு';

  @override
  String get testModeIsOn => 'சோதனை முறை இயக்கத்தில் உள்ளது';

  @override
  String get testModeIsOff =>
      'சோதனை முறை அணைக்கப்பட்டது: உள்ளீடுகள் உண்மையான பங்கேற்பாளர் தரவு';

  @override
  String get testModeExplain =>
      'சோதனை முறையில், புதிய பங்கேற்பாளர்களுக்கு TEST- ஆய்வு எண்கள் கிடைக்கும்; வழக்கமான ஏற்றுமதியில் சேர்க்கப்படாது.';

  @override
  String get testModeOnTitle => 'சோதனை முறையை இயக்கவா?';

  @override
  String get testModeOnBody =>
      'புதிய உள்ளீடுகள் பயிற்சித் தரவாக (TEST- ஆய்வு எண்கள்) இருக்கும்; வழக்கமான ஏற்றுமதியில் சேர்க்கப்படாது.';

  @override
  String get testModeTurnOn => 'இயக்கு';

  @override
  String get testModeOffTitle => 'சோதனை முறையை அணைக்கவா?';

  @override
  String get testModeOffBody =>
      'இனிமேல், உள்ளீடுகள் உண்மையான பங்கேற்பாளர் தரவு. ஆய்வு தொடங்கி, படிவங்கள் இறுதியான பின்பே இதைச் செய்யவும்.';

  @override
  String get testModeTurnOff => 'அணை';

  @override
  String get activityTitle => 'செயல்பாட்டுப் பதிவு';

  @override
  String get activityPeople => 'நபர்கள்';

  @override
  String get activitySettings => 'அமைப்புகள்';

  @override
  String get activityParticipants => 'பங்கேற்பாளர்கள்';

  @override
  String get activityEmpty => 'இன்னும் எதுவும் பதிவாகவில்லை.';

  @override
  String durationMinutes(String n) {
    return '$n நிமி';
  }

  @override
  String durationSeconds(String n) {
    return '$n வினா';
  }

  @override
  String historyMetaNoReason(String time, String operator) {
    return '$time · $operator';
  }

  @override
  String get historyLogin => 'உள்நுழைந்தார்';

  @override
  String get historyLoginFailed => 'தவறான PIN';

  @override
  String get historyRecoveryFailed => 'தவறான மீட்புக் குறியீடு';

  @override
  String historyLockedOut(String time) {
    return 'தவறான முயற்சிகளுக்குப் பின் $time உள்நுழைவு தடுக்கப்பட்டது';
  }

  @override
  String get historyAutoLocked => 'தானாகப் பூட்டப்பட்டது';

  @override
  String historySwitched(String from) {
    return '$from இடமிருந்து பொறுப்பேற்றார்';
  }

  @override
  String historyWorkerAdded(String name, String id, String role) {
    return '$name ஐச் சேர்த்தார் ($id, $role)';
  }

  @override
  String historyWorkerDeactivated(String name, String id) {
    return '$name ஐச் செயலிழக்கச் செய்தார் ($id)';
  }

  @override
  String historyPinReset(String name, String id) {
    return '$name இன் PIN ஐ மாற்றினார் ($id)';
  }

  @override
  String historyPinChanged(String id) {
    return '$id க்கு புதிய PIN';
  }

  @override
  String get historyRecoveryUsed => 'மீட்புக் குறியீட்டைப் பயன்படுத்தினார்';

  @override
  String get historyRecoveryRenewed =>
      'புதிய மீட்புக் குறியீட்டை உருவாக்கினார்';

  @override
  String get historyTestModeOn => 'சோதனை முறை இயக்கப்பட்டது';

  @override
  String get historyTestModeOff =>
      'சோதனை முறை அணைக்கப்பட்டது: உள்ளீடுகள் இனி உண்மையான தரவு';

  @override
  String historyTestDataDeleted(String visits, String files) {
    return 'எல்லா சோதனைத் தரவும் நீக்கப்பட்டது ($visits வருகைகள், $files கோப்புகள்)';
  }

  @override
  String historyDeviceRegistered(String device, String detail) {
    return 'தொலைபேசி $device ஆகப் பதிவு செய்யப்பட்டது ($detail)';
  }

  @override
  String historyExportCreated(String file, String count) {
    return 'ஏற்றுமதிக் கோப்பு $file ($count பங்கேற்பாளர்கள்)';
  }

  @override
  String get startupFailed =>
      'செயலியால் அதன் தரவைத் திறக்க முடியவில்லை. எதுவும் நீக்கப்படவில்லை. டெவலப்பரிடம் தெரிவித்து இந்தச் செய்தியைக் காட்டவும்:';

  @override
  String get autoLockNote =>
      '5 நிமிடங்கள் தொடாமல் இருந்தால், அல்லது வேறு செயலியில் 1 நிமிடம் அல்லது அதற்கு மேல் இருந்து திரும்பினால், செயலி தானாகப் பூட்டிக்கொள்ளும். பதிவின்போது ஒருபோதும் பூட்டாது.';

  @override
  String get guideHeading => 'பதிவு செய்வது எப்படி';

  @override
  String get guideSkip => 'வழிகாட்டியைத் தவிர்';

  @override
  String get guideSeeAgain => 'வழிகாட்டியை மீண்டும் பார்';

  @override
  String guideStepOf(String n, String total) {
    return '$n / $total';
  }

  @override
  String get guidePrevious => 'முந்தைய படம்';

  @override
  String get guideNextPicture => 'அடுத்த படம்';

  @override
  String get guidePlaysItself => 'தானாக இயங்கும்';

  @override
  String get guideShowParticipant => 'பங்கேற்பாளருக்குக் காட்டு';

  @override
  String get guideBackToWorker => 'திரும்பு';

  @override
  String get guideDone => 'விளக்கிவிட்டேன் · அடுத்து';

  @override
  String get guideTitle1 =>
      'நிமிர்ந்து உட்காருங்கள், முகக்கவசத்தைக் கழற்றுங்கள்';

  @override
  String get guideLine1 =>
      'பங்கேற்பாளர் நாற்காலியில் நேராக அமர்ந்து முகக்கவசத்தைக் கழற்றுகிறார்.';

  @override
  String get guideSay1 => 'நிமிர்ந்து உட்காருங்கள். முகக்கவசத்தை கழற்றுங்கள்.';

  @override
  String get guideTitle2 => 'கைபேசியை ஒரு சாண் தூரத்தில் பிடியுங்கள்';

  @override
  String get guideLine2 =>
      'வாயிலிருந்து 15–20 செ.மீ. கைபேசியின் கீழ்ப்பகுதி (மைக்) வாயை நோக்கி இருக்கும்.';

  @override
  String get guideSay2 =>
      'கைபேசி உங்கள் வாயிலிருந்து ஒரு சாண் தூரத்தில் இருக்கும்.';

  @override
  String get guideTitle3 => 'அறையை அமைதியாக்குங்கள்';

  @override
  String get guideLine3 =>
      'முடிந்தால் மின்விசிறி, ஏசி அணைக்கவும். பேச்சு, டிவி, தொலைபேசி ஒலி வேண்டாம்.';

  @override
  String get guideSay3 => 'அமைதியாக இருங்கள். யாரும் பேச வேண்டாம்.';

  @override
  String get guideTitle4 => '5 முறை வலுவாக இருமுங்கள்';

  @override
  String get guideLine4 =>
      'ஆழமாக மூச்சு இழுத்து கைபேசியை நோக்கி 5 முறை இருமச் சொல்லுங்கள். 10 விநாடிகளில் பதிவு நின்றுவிடும்.';

  @override
  String get guideSay4 => 'ஆழமாக மூச்சு இழுத்து, 5 முறை வலுவாக இருமுங்கள்.';

  @override
  String get coughBeforeStart => 'தொடங்கும் முன்';

  @override
  String get coughTapToStart => 'தொடங்க தட்டவும்';

  @override
  String coughTapExplain(String ambient, String cough) {
    return 'முதலில் $ambient விநாடிகள் அமைதி, பிறகு இருமலுக்கு $cough விநாடிகள்';
  }

  @override
  String get coughStayQuiet => 'தயவுசெய்து அமைதியாக இருங்கள்';

  @override
  String get coughStayQuietHint => 'அறையின் பின்னணி ஒலி பதிவாகிறது';

  @override
  String get coughRecordingNow => 'பதிவாகிறது';

  @override
  String get coughAskFive => '5 முறை வலுவாக இருமச் சொல்லுங்கள்';

  @override
  String get coughStopEarly => 'முன்கூட்டியே நிறுத்து';

  @override
  String get coughChecking => 'பதிவைச் சரிபார்க்கிறது…';

  @override
  String get secondsWord => 'விநாடிகள்';

  @override
  String get verdictGood => 'நன்று';

  @override
  String get verdictCheck => 'சரிபார்';

  @override
  String get verdictRetry => 'மீண்டும்';

  @override
  String get resGoodTitle => 'நல்ல பதிவு';

  @override
  String get resGoodMsg =>
      'விரும்பினால் ஒருமுறை கேட்டுவிட்டு, வைத்துக்கொள்ளுங்கள்.';

  @override
  String get resLoudTitle => 'சத்தம் அதிகம்';

  @override
  String get resLoudMsg =>
      'கைபேசியைச் சற்றுத் தள்ளிப் பிடித்து மீண்டும் பதிவு செய்யுங்கள்.';

  @override
  String get resQuietTitle => 'சத்தம் குறைவு';

  @override
  String get resQuietMsg =>
      'கைபேசியை அருகில் கொண்டுவாருங்கள், அல்லது வலுவாக இருமச் சொல்லி மீண்டும் பதிவு செய்யுங்கள்.';

  @override
  String get resFewTitle => 'போதுமான இருமல் இல்லை';

  @override
  String get resFewMsg =>
      '10 விநாடிகளுக்குள் 5 முறை வலுவாக இருமச் சொல்லி மீண்டும் பதிவு செய்யுங்கள்.';

  @override
  String get resNoisyTitle => 'பின்னணியில் சத்தம்';

  @override
  String get resNoisyMsg =>
      'மின்விசிறியை அணைத்து, அருகில் உள்ளவர்களைப் பேச வேண்டாம் என்று சொல்லுங்கள். இதை வைத்துக்கொள்ளலாம், அல்லது மீண்டும் பதிவு செய்யலாம்.';

  @override
  String get resFormatTitle => 'பதிவில் சிக்கல்';

  @override
  String get resFormatMsg =>
      'கோப்பு சரியான வடிவத்தில் இல்லை. மீண்டும் பதிவு செய்யுங்கள்; தொடர்ந்தால் டெவலப்பரிடம் தெரிவியுங்கள்.';

  @override
  String get attemptKeptRejected =>
      'இந்த முயற்சி வைக்கப்பட்டு \"நிராகரிக்கப்பட்டது\" எனக் குறிக்கப்படுகிறது.';

  @override
  String get coughSavedTitle => 'இருமல் பதிவு சேமிக்கப்பட்டது';

  @override
  String coughSavedCounts(String total, String rejected) {
    return '$total முயற்சிகள் வைக்கப்பட்டுள்ளன · $rejected நிராகரிக்கப்பட்டவை';
  }

  @override
  String get greetingMorning => 'காலை வணக்கம்';

  @override
  String get greetingAfternoon => 'மதிய வணக்கம்';

  @override
  String get greetingEvening => 'மாலை வணக்கம்';

  @override
  String get homeStartHint => 'ஒப்புதல், கேள்விகள், இருமல், எக்ஸ்-ரே';

  @override
  String get exportStepCheck =>
      'ஒவ்வொரு பதிவையும் எக்ஸ்-ரேயையும் அதன் சரிபார்ப்புக் குறியுடன் ஒப்பிடுகிறது';

  @override
  String get exportStepPack => 'கோப்புகளைச் சேர்க்கிறது';

  @override
  String get exportStepVerify => 'ZIP கோப்பைச் சரிபார்க்கிறது';

  @override
  String get finishWriteId =>
      'இந்த ஆய்வு எண்ணை இப்போதே காகிதப் படிவத்தில் எழுதுங்கள்.';

  @override
  String get picEmptyUnfinished => 'காலி · முடிக்கப்படாத வருகைகள் இல்லை';

  @override
  String get picEmptyRecords => 'காலி · இன்னும் பதிவுகள் இல்லை';

  @override
  String get picEmptyLabs => 'காலி · நிலுவையில் உள்ள ஆய்வக முடிவுகள் இல்லை';

  @override
  String get picEmptyExport => 'காலி · ஏற்றுமதி செய்ய எதுவும் இல்லை';

  @override
  String get picMicOff => 'அனுமதி · மைக் அணைக்கப்பட்டுள்ளது';

  @override
  String get permissionTurnOn => 'இயக்கு';

  @override
  String get permissionOpenSettings => 'அமைப்புகளைத் திற';

  @override
  String get homeDataset => 'தரவுத்தொகுப்பு';

  @override
  String get datasetTitle => 'தரவுத்தொகுப்பு';

  @override
  String get datasetTabSummary => 'சுருக்கம்';

  @override
  String get datasetTabTable => 'அட்டவணை';

  @override
  String get datasetIntro =>
      'முடிக்கப்பட்ட வருகைகள், ஏற்றுமதியில் செல்வது போலவே. பெயர், தொலைபேசி எண், மருத்துவமனை எண் ஆகியவை இங்கே ஒருபோதும் காட்டப்படாது.';

  @override
  String get datasetEmpty =>
      'இன்னும் முடிக்கப்பட்ட வருகைகள் இல்லை. ஒரு வருகை முடிந்ததும் இங்கே தோன்றும்.';

  @override
  String datasetUnfinishedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'முடிக்கப்படாத $count வருகைகள் இன்னும் கணக்கில் சேர்க்கப்படவில்லை.',
      one: 'முடிக்கப்படாத 1 வருகை இன்னும் கணக்கில் சேர்க்கப்படவில்லை.',
    );
    return '$_temp0';
  }

  @override
  String datasetExcludedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'விலக்கப்பட்ட $count பங்கேற்பாளர்கள் சுருக்கத்தில் கணக்கிடப்படவில்லை. அவர்கள் அட்டவணையிலும் ஏற்றுமதியிலும் குறிக்கப்பட்டு இருப்பார்கள்.',
      one: 'விலக்கப்பட்ட 1 பங்கேற்பாளர் சுருக்கத்தில் கணக்கிடப்படவில்லை. அவர் அட்டவணையிலும் ஏற்றுமதியிலும் குறிக்கப்பட்டு இருப்பார்.',
    );
    return '$_temp0';
  }

  @override
  String get statParticipants => 'பங்கேற்பாளர்கள்';

  @override
  String get statCough => 'இருமல் பதிவு உள்ளவர்கள்';

  @override
  String get statXray => 'நெஞ்சு எக்ஸ்-ரே உள்ளவர்கள்';

  @override
  String get statClassified => 'இறுதி வகைப்பாடு முடிந்தது';

  @override
  String statOfTotal(int total, int percent) {
    return '$total இல் · $percent%';
  }

  @override
  String countPercent(int count, int percent) {
    return '$count · $percent%';
  }

  @override
  String get datasetComplete => 'எவை முழுமையாக உள்ளன';

  @override
  String get completeCough => 'இருமல் பதிவு';

  @override
  String completeCoughFlagged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'அவற்றில் $count எச்சரிக்கையுடன் பயன்படுத்தப்பட்டன (தரச் சோதனையில் தேறவில்லை).',
      one: 'அவற்றில் 1 எச்சரிக்கையுடன் பயன்படுத்தப்பட்டது (தரச் சோதனையில் தேறவில்லை).',
    );
    return '$_temp0';
  }

  @override
  String completeNoAudioConsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பங்கேற்பாளர்கள் ஒலிப்பதிவைச் சேமிக்க ஒப்புக்கொள்ளவில்லை.',
      one: '1 பங்கேற்பாளர் ஒலிப்பதிவைச் சேமிக்க ஒப்புக்கொள்ளவில்லை.',
    );
    return '$_temp0';
  }

  @override
  String get completeXray => 'நெஞ்சு எக்ஸ்-ரே கோப்பு';

  @override
  String get completeLabTest => 'குறைந்தது ஒரு ஆய்வகப் பரிசோதனை';

  @override
  String get completeClassified => 'இறுதி வகைப்பாடு';

  @override
  String get datasetPerWeek => 'வாரந்தோறும் முடிக்கப்பட்ட வருகைகள்';

  @override
  String get datasetPerWeekHint =>
      'கடைசி 8 வாரங்கள். ஒவ்வொரு நெடுவரிசையும் திங்கள்கிழமை தொடங்குகிறது.';

  @override
  String get datasetThisWeek => 'இந்த வாரம்';

  @override
  String get datasetStorage => 'இந்தத் தொலைபேசியில் பயன்படுத்தப்பட்ட இடம்';

  @override
  String storageRecordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இருமல் பதிவுகள் ($count கோப்புகள்)',
      one: 'இருமல் பதிவுகள் (1 கோப்பு)',
    );
    return '$_temp0';
  }

  @override
  String storageXrays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'எக்ஸ்-ரே கோப்புகள் ($count கோப்புகள்)',
      one: 'எக்ஸ்-ரே கோப்புகள் (1 கோப்பு)',
    );
    return '$_temp0';
  }

  @override
  String storageExports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஏற்றுமதிக் கோப்புகள் ($count கோப்புகள்)',
      one: 'ஏற்றுமதிக் கோப்புகள் (1 கோப்பு)',
    );
    return '$_temp0';
  }

  @override
  String get storageTotal => 'மொத்தம்';

  @override
  String storagePerParticipant(String size) {
    return 'முடிக்கப்பட்ட ஒவ்வொரு பங்கேற்பாளருக்கும் சுமார் $size பதிவுகள் மற்றும் எக்ஸ்-ரே.';
  }

  @override
  String get datasetGroupMain => 'முக்கியமானவை';

  @override
  String get datasetGroupLabs => 'ஆய்வக முடிவுகள்';

  @override
  String get datasetGroupDetails => 'வருகை விவரங்கள்';

  @override
  String get tableStudyId => 'ஆய்வு எண்';

  @override
  String tableRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பங்கேற்பாளர்கள் · திறக்க ஒரு வரிசையைத் தொடவும்',
      one: '1 பங்கேற்பாளர் · திறக்க ஒரு வரிசையைத் தொடவும்',
    );
    return '$_temp0';
  }

  @override
  String get tableKey =>
      '— = கேட்கப்படவில்லை (முந்தைய பதிலால் தவிர்க்கப்பட்டது). வரிசைப்படுத்த நெடுவரிசைப் பெயரைத் தொடவும்.';

  @override
  String get colSite => 'மையம்';

  @override
  String get colStarted => 'தொடங்கியது';

  @override
  String get colFinished => 'முடிந்தது';

  @override
  String get colWorker => 'பணியாளர்';

  @override
  String get colPhone => 'தொலைபேசி';

  @override
  String get colFormVersion => 'படிவப் பதிப்பு';

  @override
  String get colAppVersion => 'செயலிப் பதிப்பு';

  @override
  String get colChanges => 'முடித்த பின் மாற்றங்கள்';

  @override
  String get colExcludedReason => 'விலக்கியதற்கான காரணம்';

  @override
  String get colCoughStatus => 'இருமல் பதிவு';

  @override
  String get colCoughQuality => 'தரச் சோதனை';

  @override
  String get colCoughCount => 'கண்டறியப்பட்ட இருமல்கள்';

  @override
  String get colCoughDuration => 'நீளம்';

  @override
  String get colCoughPeak => 'அதிகபட்ச ஒலி';

  @override
  String get colNoise => 'பின்னணி இரைச்சல்';

  @override
  String get colAudioSource => 'மைக்ரோஃபோன் முறை';

  @override
  String get colRecordings => 'பதிவுகள் (எல்லா முயற்சிகளும்)';

  @override
  String get colXrayFiles => 'எக்ஸ்-ரே கோப்புகள்';

  @override
  String get colLabTests => 'ஆய்வகப் பரிசோதனைகள்';

  @override
  String get colLabStatus => 'ஆய்வக நிலை';

  @override
  String get valueCoughGood => 'நன்று';

  @override
  String get valueCoughFlagged => 'எச்சரிக்கையுடன் பயன்படுத்தப்பட்டது';

  @override
  String get valueCoughNone => 'இல்லை';

  @override
  String get valueLabPending => 'நிலுவையில்';

  @override
  String get valueLabClassified => 'வகைப்படுத்தப்பட்டது';

  @override
  String get homeUpload => 'Google Drive-இல் பதிவேற்றவும்';

  @override
  String get uploadTitle => 'Google Drive-இல் பதிவேற்றவும்';

  @override
  String get uploadIntro =>
      'தரவுத்தொகுப்பை திட்டத்தின் Google Drive-க்கு ஒவ்வொரு கோப்பாக நகலெடுக்கிறது. புதியவை அல்லது மாற்றப்பட்டவை மட்டுமே அனுப்பப்படும்; ஒவ்வொரு கோப்பும் Google-இன் நகலுடன் சரிபார்க்கப்படும். தொலைபேசியிலிருந்து எதுவும் நீக்கப்படாது. பெயர், தொலைபேசி எண், மருத்துவமனை எண் ஒருபோதும் சேர்க்கப்படாது.';

  @override
  String get uploadAccount => 'Google கணக்கு';

  @override
  String get uploadNotConnected => 'இன்னும் இணைக்கப்படவில்லை';

  @override
  String get uploadConnectHint =>
      'திட்டத்தின் Google கணக்கில் உள்நுழையவும். செயலி தான் பதிவேற்றும் கோப்புகளை மட்டுமே பார்க்க முடியும்; அந்த Drive-இல் உள்ள வேறு எதையும் பார்க்காது.';

  @override
  String get uploadConnect => 'Google கணக்கை இணைக்கவும்';

  @override
  String get uploadDisconnect => 'இணைப்பைத் துண்டிக்கவும்';

  @override
  String get uploadDisconnectTitle => 'Google கணக்கின் இணைப்பைத் துண்டிக்கவா?';

  @override
  String uploadDisconnectBody(String email) {
    return '$email இனி இந்தத் தொலைபேசியில் பயன்படுத்தப்படாது. தொலைபேசியிலிருந்தோ Google Drive-இலிருந்தோ எதுவும் நீக்கப்படாது. பின்னர் மீண்டும் இணைக்கலாம்.';
  }

  @override
  String get uploadWaitingTitle => 'பதிவேற்றக் காத்திருப்பவை';

  @override
  String uploadWaiting(String files, String size) {
    return '$files கோப்புகள் · $size';
  }

  @override
  String uploadWaitingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'புதிய அல்லது மாற்றப்பட்ட $count பங்கேற்பாளர்களிடமிருந்து.',
      one: 'புதிய அல்லது மாற்றப்பட்ட 1 பங்கேற்பாளரிடமிருந்து.',
      zero: 'எந்தப் பங்கேற்பாளரும் மாறவில்லை: முழுத் தரவுத்தொகுப்புக்கான கோப்புகள் மட்டும்.',
    );
    return '$_temp0';
  }

  @override
  String get uploadAllDone => 'அனைத்தும் பதிவேற்றப்பட்டுவிட்டன.';

  @override
  String get uploadNever =>
      'இந்தத் தொலைபேசியிலிருந்து இன்னும் எதுவும் பதிவேற்றப்படவில்லை.';

  @override
  String uploadLast(String time) {
    return 'கடைசிப் பதிவேற்றம்: $time';
  }

  @override
  String uploadFolder(String folder) {
    return 'Drive-இல் உள்ள கோப்புறை: $folder';
  }

  @override
  String get uploadNow => 'இப்போது பதிவேற்றவும்';

  @override
  String get uploadNeedsAccount => 'முதலில் Google கணக்கை இணைக்கவும்.';

  @override
  String get uploadNothing =>
      'பதிவேற்ற இன்னும் எதுவும் இல்லை: எந்த வருகையும் முடிக்கப்படவில்லை.';

  @override
  String get uploadMobileData =>
      'Wi-Fi மற்றும் மொபைல் டேட்டா இரண்டிலும் வேலை செய்யும். பெரிய பதிவேற்றம் அதிக மொபைல் டேட்டாவைப் பயன்படுத்தலாம்.';

  @override
  String get uploadChecking =>
      'Google Drive-இல் ஏற்கெனவே உள்ளவற்றைச் சரிபார்க்கிறது…';

  @override
  String get uploadWorking =>
      'பதிவேற்றுகிறது… செயலியைத் தொடர்ந்து பயன்படுத்தலாம், ஆனால் மூட வேண்டாம்.';

  @override
  String uploadProgress(String done, String total, String sent, String size) {
    return 'கோப்பு $done / $total · $sent / $size';
  }

  @override
  String get uploadStop => 'இந்தக் கோப்புக்குப் பின் நிறுத்தவும்';

  @override
  String get uploadDone => 'பதிவேற்றம் முடிந்தது';

  @override
  String uploadDoneLine(String sent, String replaced, String same) {
    return '$sent புதிய கோப்புகள், $replaced புதுப்பிக்கப்பட்டவை, $same ஏற்கெனவே உள்ளவை.';
  }

  @override
  String uploadMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ஆய்வுக் குழு திருத்தப்பட்டதால் $count பங்கேற்பாளர்கள் வேறு வகைக் கோப்புறைக்கு மாற்றப்பட்டனர்.',
      one: 'ஆய்வுக் குழு திருத்தப்பட்டதால் 1 பங்கேற்பாளர் வேறு வகைக் கோப்புறைக்கு மாற்றப்பட்டார்.',
    );
    return '$_temp0';
  }

  @override
  String get uploadVerified =>
      'அனுப்பிய ஒவ்வொரு கோப்பும் Google-இன் நகலுடன் சரிபார்க்கப்பட்டது.';

  @override
  String uploadStoppedOffline(String count) {
    return '$count கோப்புகளுக்குப் பின் இணைப்பு துண்டிக்கப்பட்டது. தொடர \"இப்போது பதிவேற்றவும்\" அழுத்தவும்: விடுபட்டவை மட்டுமே அனுப்பப்படும்.';
  }

  @override
  String uploadStoppedFull(String count) {
    return 'Google Drive நிரம்பிவிட்டது ($count கோப்புகள் அனுப்பப்பட்டன). Drive-இல் இடம் ஒதுக்கவும் அல்லது கூடுதல் சேமிப்பிடம் வாங்கவும், பின்னர் மீண்டும் பதிவேற்றவும்.';
  }

  @override
  String get uploadStoppedSignIn =>
      'Google மீண்டும் உள்நுழையக் கேட்கிறது. \"இப்போது பதிவேற்றவும்\" அழுத்தி, திட்டக் கணக்கைத் தேர்ந்தெடுக்கவும்.';

  @override
  String uploadStoppedCancelled(String count) {
    return '$count கோப்புகளுக்குப் பின் நிறுத்தப்பட்டது. தொடர \"இப்போது பதிவேற்றவும்\" அழுத்தவும்.';
  }

  @override
  String uploadFailed(String count) {
    return '$count கோப்புகளைப் பதிவேற்ற முடியவில்லை (Drive-இல் உள்ள export_info.json-இலும் உள்ளன):';
  }

  @override
  String get uploadNotSent => 'அனுப்பப்படவில்லை, தொலைபேசியில் சரிபார்க்கவும்:';

  @override
  String get uploadErrorOffline =>
      'Google Drive-உடன் இணைப்பு இல்லை. இணையத்தைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get uploadErrorFull =>
      'Google Drive நிரம்பிவிட்டது. Drive-இல் இடம் ஒதுக்கவும் அல்லது கூடுதல் சேமிப்பிடம் வாங்கவும், பின்னர் மீண்டும் பதிவேற்றவும்.';

  @override
  String get uploadErrorCancelled =>
      'உள்நுழைவு ரத்து செய்யப்பட்டது. நீங்கள் ரத்து செய்யவில்லை என்றால், Google அமைப்பு முடியாமல் இருக்கலாம்: Google Cloud-இல் Audience \"In production\" என்று இருக்க வேண்டும்.';

  @override
  String uploadErrorWrongAccount(String chosen, String expected) {
    return 'அது வேறு Google கணக்கு ($chosen). இந்தத் தொலைபேசி $expected-க்குப் பதிவேற்றுகிறது. அந்தக் கணக்கைத் தேர்ந்தெடுக்கவும், அல்லது முதலில் இணைப்பைத் துண்டிக்கவும்.';
  }

  @override
  String uploadErrorSignIn(String detail) {
    return 'Google-இல் உள்நுழைய முடியவில்லை: $detail';
  }

  @override
  String historyUpload(String count, String folder) {
    return 'Google Drive-இல் பதிவேற்றப்பட்டது: $count கோப்புகள் அனுப்பப்பட்டன ($folder)';
  }

  @override
  String historyUploadStopped(String count, String folder) {
    return 'Google Drive பதிவேற்றம் முன்கூட்டியே நின்றது: $count கோப்புகள் அனுப்பப்பட்டன ($folder)';
  }

  @override
  String historyCloudConnected(String email) {
    return 'Google கணக்கு இணைக்கப்பட்டது: $email';
  }

  @override
  String historyCloudDisconnected(String email) {
    return 'Google கணக்கின் இணைப்பு துண்டிக்கப்பட்டது: $email';
  }

  @override
  String get settingUploadXray => 'எக்ஸ்-ரே கோப்புகளைப் பதிவேற்றவும்';

  @override
  String get typeItAgain => 'மீண்டும் தட்டச்சு செய்யவும்';

  @override
  String get entriesDontMatch =>
      '✕ இரண்டு பதிவுகளும் ஒன்றாக இல்லை. சரிபார்க்கவும்.';

  @override
  String get problemIdCharacters => '✕ எழுத்துகள், எண்கள், / மற்றும் - மட்டும்';

  @override
  String hospitalIdLine(String id) {
    return 'மருத்துவமனை அடையாள எண்: $id';
  }

  @override
  String get alreadyRegisteredTitle => 'ஏற்கனவே ஆய்வில் உள்ளார்';

  @override
  String alreadyRegisteredBody(String studyId) {
    return 'இந்த நோயாளி ஏற்கனவே $studyId ஆக ஆய்வில் உள்ளார். அந்தப் பதிவைத் திறக்கவா?';
  }

  @override
  String get alreadyRegisteredCheck => 'எண்ணைச் சரிபார்';

  @override
  String alreadyRegisteredOpen(String studyId) {
    return '$studyId ஐத் திற';
  }

  @override
  String get workingAt => 'பணியிடம்';

  @override
  String get workingAtPick =>
      'நீங்கள் எந்த மருத்துவமனையில் பணியாற்றுகிறீர்கள்?';

  @override
  String visitSiteQuestion(String site, String code) {
    return 'இந்த நோயாளி $site ($code) இல் உள்ளார். சரியா?';
  }

  @override
  String get visitSiteChange => 'மருத்துவமனையை மாற்று';

  @override
  String get noLongerAsked => 'இனி கேட்கப்படுவதில்லை';

  @override
  String get notAskedValue => 'கேட்கப்படவில்லை (பழைய படிவம்)';

  @override
  String hospitalIdUsedBy(String studyId) {
    return 'இந்த மருத்துவமனை அடையாள எண் இந்த மருத்துவமனையில் ஏற்கனவே $studyId க்குப் பயன்படுத்தப்பட்டுள்ளது. எதுவும் மாற்றப்படவில்லை.';
  }

  @override
  String get siteTestsSection =>
      'ஒவ்வொரு மருத்துவமனையிலும் செய்யப்படும் பரிசோதனைகள்';

  @override
  String siteTestsTitle(String site) {
    return '$site இல் செய்யப்படும் பரிசோதனைகள்';
  }

  @override
  String get siteTestsNone => 'எதுவும் இல்லை';

  @override
  String get setupTestsTitle =>
      'இந்த மருத்துவமனையில் எந்தப் பரிசோதனைகள் செய்யப்படுகின்றன?';

  @override
  String setupTestsBody(String site) {
    return '$site இல் செய்யப்படும் ஒவ்வொரு பரிசோதனையையும் டிக் செய்யவும். வருகையில் இவை மட்டுமே காட்டப்படும். இதையும் மற்ற மருத்துவமனைகளுக்கானதையும் பின்னர் அமைப்புகளில் மாற்றலாம்.';
  }

  @override
  String get reportsWaiting => 'அறிக்கைகள் காத்திருப்பு';

  @override
  String reportsWaitingCount(String count) {
    return 'காத்திருக்கும் அறிக்கைகள்: $count';
  }

  @override
  String get labWarnPositiveNotTb =>
      'ஒரு பரிசோதனை பாசிட்டிவ், ஆனால் இறுதி முடிவு காசநோய் இல்லை.';

  @override
  String get labWarnConfirmedNoPositive =>
      'இறுதி முடிவு உறுதிசெய்யப்பட்ட காசநோய், ஆனால் எந்தப் பரிசோதனையும் பாசிட்டிவ் இல்லை.';

  @override
  String labWarnWaiting(String tests) {
    return 'சில பரிசோதனைகளின் அறிக்கை இன்னும் வரவில்லை: $tests.';
  }

  @override
  String get labCardWaiting => 'அறிக்கைக்காகக் காத்திருப்பு';

  @override
  String get labCardEntered => 'பதிவு செய்யப்பட்டது';

  @override
  String get labCardNotDone => 'செய்யப்படவில்லை';

  @override
  String get readbackTitle => 'சேமிக்கும் முன் சரிபார்க்கவும்';

  @override
  String get readbackChanges => 'என்ன மாறுகிறது:';

  @override
  String get readbackAsk => 'இது எழுதப்பட்ட அறிக்கையுடன் ஒன்றாக உள்ளதா?';

  @override
  String get readbackBack => 'திரும்பிச் செல்';

  @override
  String get readbackSave => 'சரி, சேமி';

  @override
  String get labCopyFromReport => 'எழுதப்பட்ட அறிக்கையிலிருந்து நகலெடுக்கவும்.';

  @override
  String get labCheckAndSave => 'சரிபார்த்துச் சேமி';

  @override
  String labRemoveAddedTitle(String test) {
    return '$test ஐ நீக்கவா? இது தவறுதலாகச் சேர்க்கப்பட்டது.';
  }

  @override
  String get labAddTestTitle => 'எந்தப் பரிசோதனை?';

  @override
  String get labNoTestsChosen =>
      'வருகையில் எந்தப் பரிசோதனையும் தேர்வு செய்யப்படவில்லை.';

  @override
  String get labAddUnplanned => 'திட்டமிடாத பரிசோதனையைச் சேர்';

  @override
  String get labAddedLater => 'வருகைக்குப் பின் சேர்க்கப்பட்டது';

  @override
  String labResultNumber(String number) {
    return 'முடிவு (ஆய்வகப் பதிவு $number)';
  }

  @override
  String get labRemoveAdded => 'தவறுதலாகச் சேர்க்கப்பட்டது';

  @override
  String get labEnterReport => 'அறிக்கையைப் பதிவு செய்';

  @override
  String get labScanReport => 'அறிக்கையை ஸ்கேன் செய்';

  @override
  String get labScanHint =>
      'காகித அறிக்கையைப் புகைப்படம் எடுக்கவும். ஆப் பதில்களை நிரப்பும், நீங்கள் சரிபார்க்கவும். பிறகு புகைப்படம் நீக்கப்படும். கீழே கையாலும் முடிவை உள்ளிடலாம்.';

  @override
  String get labAddAnother => 'இந்தப் பரிசோதனைக்கு மற்றொரு முடிவைச் சேர்';

  @override
  String get labsFilterNoFinal => 'இறுதி முடிவு இல்லை';

  @override
  String get labsSearchHint =>
      'ஆய்வு எண், வரிசை எண் அல்லது முழு மருத்துவமனை அடையாள எண்';

  @override
  String get hospitalMatchTitle => 'இவர் சரியான நோயாளியா?';

  @override
  String hospitalMatchBody(String hospitalId, String studyId) {
    return 'மருத்துவமனை அடையாள எண் $hospitalId = ஆய்வு எண் $studyId. இவர் சரியான நோயாளியா?';
  }

  @override
  String get hospitalMatchOpen => 'ஆம், திற';

  @override
  String get hospitalMatchFound =>
      'மருத்துவமனை அடையாள எண் மூலம் கண்டறியப்பட்டது: சரிபார்க்கத் தட்டவும்';

  @override
  String historyEntered(String question, String value) {
    return 'பதிவு செய்யப்பட்டது: $question: $value';
  }

  @override
  String historyTestAddedLater(String test) {
    return 'வருகைக்குப் பின் பரிசோதனை சேர்க்கப்பட்டது: $test';
  }

  @override
  String historyTestAddedSetAside(String test) {
    return 'பரிசோதனை நீக்கப்பட்டது (தவறுதலாகச் சேர்க்கப்பட்டது): $test';
  }

  @override
  String get colTestsAddedLater => 'பின்னர் சேர்க்கப்பட்ட பரிசோதனைகள்';

  @override
  String get colTestsWaiting => 'காத்திருக்கும் அறிக்கைகள்';

  @override
  String get deleteParticipantSection => 'பங்கேற்பாளரை நீக்கு';

  @override
  String get deleteParticipantExplain =>
      'ஒருவர் ஒப்புதலைத் திரும்பப் பெற்றால் அல்லது தவறாகப் பதிவு செய்யப்பட்டால் மட்டும் பயன்படுத்தவும். அவரைப் பற்றிய அனைத்தும் இந்தத் தொலைபேசியிலிருந்து நிரந்தரமாக நீக்கப்படும். ஏற்கனவே ஏற்றுமதி அல்லது பதிவேற்றம் செய்த கோப்புகள் மாறாது.';

  @override
  String get deleteParticipantAction => 'பங்கேற்பாளரை நீக்கு…';

  @override
  String get deleteParticipantWhich => 'பங்கேற்பாளரின் ஆய்வு எண்';

  @override
  String deleteParticipantNotFound(String id) {
    return 'ஆய்வு எண் $id கொண்ட பங்கேற்பாளர் இந்தத் தொலைபேசியில் இல்லை.';
  }

  @override
  String deleteParticipantWhy(String id) {
    return '$id ஏன் நீக்கப்படுகிறது?';
  }

  @override
  String deleteParticipantTitle(String id) {
    return '$id நிரந்தரமாக நீக்கவா?';
  }

  @override
  String deleteParticipantBody(String id) {
    return '$id இன் வருகைகள், பதில்கள், ஒப்புதல், மருத்துவமனை எண், இருமல் பதிவுகள், எக்ஸ்-ரே மற்றும் ஆய்வக முடிவுகள் நீக்கப்படும். இதைத் திரும்பப் பெற முடியாது. செயல்பாட்டுப் பதிவில் ஒரு வரி மட்டும் இருக்கும்: யார், எப்போது, ஏன் நீக்கினார்கள்.';
  }

  @override
  String deleteParticipantTypeAgain(String id) {
    return 'உறுதிசெய்ய $id என்று தட்டச்சு செய்யவும்';
  }

  @override
  String deleteParticipantDone(String id, String visits, String files) {
    return '$id நீக்கப்பட்டது ($visits வருகைகள், $files கோப்புகள்).';
  }

  @override
  String get deleteReasonEnteredByMistake => 'தவறாகப் பதிவு செய்யப்பட்டது';

  @override
  String historyParticipantDeleted(String id, String visits, String files) {
    return 'பங்கேற்பாளர் $id நீக்கப்பட்டார் ($visits வருகைகள், $files கோப்புகள்)';
  }

  @override
  String get loginWelcomeTitle => 'வரவேற்கிறோம்';

  @override
  String deleteParticipantIdFreed(String id) {
    return 'பின்னர் $id மற்றும் அதன் தரவுத்தொகுப்பு எண் மீண்டும் காலியாகும்: அடுத்த புதிய பங்கேற்பாளருக்கு வழங்கப்படும், எனவே எண்களில் இடைவெளி இருக்காது.';
  }

  @override
  String deleteParticipantIdKept(String id) {
    return '$id ஏற்கனவே ஏற்றுமதி அல்லது பதிவேற்றம் செய்யப்பட்டது, எனவே வேறு கோப்புகளில் உள்ளது. இதுவும் இதன் தரவுத்தொகுப்பு எண்ணும் வேறு யாருக்கும் வழங்கப்படாது.';
  }

  @override
  String datasetIdLine(String id) {
    return 'தரவுத்தொகுப்பு எண்: $id';
  }

  @override
  String get settingNextDatasetId => 'அடுத்த உண்மையான தரவுத்தொகுப்பு எண்';

  @override
  String get colDatasetId => 'தரவுத்தொகுப்பு எண்';

  @override
  String get howToTitle => 'இந்தச் செயலியைப் பயன்படுத்தும் முறை';

  @override
  String get howToIntro =>
      'வேலையின் ஒவ்வொரு பகுதிக்கும் சிறிய அசையும் படங்கள். எப்போது வேண்டுமானாலும் பார்க்கலாம்: இங்கே எதுவும் பதிவாகாது, எதுவும் மாறாது.';

  @override
  String howToPictures(String count) {
    return '$count படங்கள்';
  }

  @override
  String howToNext(String topic) {
    return 'அடுத்து: $topic';
  }

  @override
  String get howToDone => 'முடிந்தது';

  @override
  String get howToVisit => 'ஒரு வருகை, தொடக்கம் முதல் நிறைவு வரை';

  @override
  String get howToStartLine =>
      'முகப்பில் \"பணியிடம்\" சரியான மருத்துவமனையைக் காட்டுகிறதா என்று பாருங்கள். பிறகு \"புதிய பங்கேற்பாளரைத் தொடங்கு\" அழுத்துங்கள்.';

  @override
  String get howToAnswer => 'கேள்விகளுக்குப் பதிலளியுங்கள்';

  @override
  String get howToAnswerLine =>
      'ஒரு நேரத்தில் ஒரு சிறிய பக்கம். ஒவ்வொரு பதிலும் உடனே சேமிக்கப்படும். நிறுத்த வேண்டுமானால் \"சேமித்து வெளியேறு\" அழுத்தி, பிறகு தொடருங்கள்.';

  @override
  String get howToRecord => 'இருமலைப் பதிவு செய்யுங்கள்';

  @override
  String get howToRecordLine =>
      'முதலில் அமைதியான அறையின் ஒலி, பிறகு 5 பலமான இருமல்கள். பதிவு நன்றாக உள்ளதா என்று செயலி சொல்லும்.';

  @override
  String get howToXrayAdd => 'மார்பு எக்ஸ்-ரேயைச் சேருங்கள்';

  @override
  String get howToXrayAddLine =>
      'எக்ஸ்-ரே இருந்தால், அதன் கோப்பைத் தேர்வு செய்யுங்கள். செயலி அதன் சரியான நகலை வைத்திருக்கும்.';

  @override
  String get howToFinish => 'சரிபார்த்து, நிறைவு செய்து, எண்ணை எழுதுங்கள்';

  @override
  String get howToFinishLine =>
      'பதில்களைச் சரிபார்த்து \"வருகையை நிறைவு செய்\" அழுத்துங்கள். பிறகு ஆய்வு எண்ணைக் காகிதப் படிவத்தில் எழுதுங்கள்.';

  @override
  String get howToCough => 'இருமலைப் பதிவு செய்தல்';

  @override
  String get howToSilence => 'பதிவைத் தொடங்கி, அமைதியாக இருங்கள்';

  @override
  String get howToSilenceLine =>
      'முதலில் யாரும் பேசக் கூடாது. இருமலுக்கு முன், சில வினாடிகள் அறையின் ஒலி மட்டுமே பதிவாகும்.';

  @override
  String get howToAgain => 'பதிவு சரியாக இல்லாதபோது';

  @override
  String get howToXray => 'மார்பு எக்ஸ்-ரே';

  @override
  String get howToXrayFile => 'எக்ஸ்-ரே கோப்பைத் தேர்வு செய்யுங்கள்';

  @override
  String get howToXrayFileLine =>
      'எக்ஸ்-ரே கோப்பை இந்தக் கைபேசியில் நகலெடுத்து, \"கோப்பைத் தேர்வு செய்\" அழுத்தி அதைத் தேர்ந்தெடுங்கள். செயலி அதன் சரியான நகலை வைத்திருக்கும். சரியான எக்ஸ்-ரேதானா என்று பார்க்க \"எக்ஸ்-ரேயைப் பார்\" அழுத்துங்கள்.';

  @override
  String get howToXrayLater => 'இன்னும் கிடைக்கவில்லையா?';

  @override
  String get howToXrayLaterLine =>
      '\"எடுக்கப்பட்டது, ஆனால் இன்னும் கிடைக்கவில்லை\" என்பதைத் தேர்வு செய்யுங்கள். கோப்பு வந்ததும், பதிவுகளில் அந்த வருகையைத் திறந்து, \"திருத்தம்\" அழுத்தி அதைச் சேருங்கள்.';

  @override
  String get howToAfter => 'வருகைக்குப் பிறகு';

  @override
  String get howToContinueLine =>
      'நீங்கள் நிறுத்திய வருகை இங்கே காத்திருக்கும். அதைத் திறந்து விட்ட இடத்திலிருந்து தொடருங்கள்.';

  @override
  String get howToLabsLine =>
      'அறிக்கை வந்ததும், இங்கே பங்கேற்பாளரைத் திறக்கவும். புகைப்படம் எடுக்க \"அறிக்கையை ஸ்கேன் செய்\", கையால் நிரப்ப \"அறிக்கையைப் பதிவு செய்\" என்பதைத் தொடவும். காகிதத்துடன் சரிபார்த்துச் சேமிக்கவும்.';

  @override
  String get howToRecordsLine =>
      'ஆய்வு எண் மூலம் வருகையைத் தேடுங்கள். நிறைவு செய்த வருகையை மாற்ற, \"திருத்தம்\" அழுத்தி காரணத்தைக் கொடுங்கள்.';

  @override
  String get howToUploadLine =>
      'இணையம் இருக்கும்போது \"இப்போது பதிவேற்றவும்\" அழுத்துங்கள். நிறைவு செய்த வருகைகள் திட்டத்தின் Google Drive-க்கு நகலெடுக்கப்படும்; கைபேசியிலிருந்து எதுவும் நீக்கப்படாது.';

  @override
  String get devScanTest => 'அறிக்கை ஸ்கேன் சோதனை';

  @override
  String get scanTestHint =>
      'ஆய்வக அறிக்கைகளை ஆப் எவ்வளவு சரியாகப் படிக்கிறது என்பதைச் சோதிக்கிறது. எந்தப் பங்கேற்பாளருக்கும் எதுவும் சேமிக்கப்படாது; புகைப்படம் பிறகு நீக்கப்படும். முதலில் நோயாளியின் பெயரையும் மருத்துவமனை எண்ணையும் மறைக்கவும்.';

  @override
  String get scanTestWhich => 'அறிக்கை எந்தப் பரிசோதனையைப் பற்றியது?';

  @override
  String get scanTestWriting => 'முடிவு எப்படி எழுதப்பட்டுள்ளது?';

  @override
  String get scanPrinted => 'அச்சிடப்பட்டது';

  @override
  String get scanHandwritten => 'கையால் எழுதப்பட்டது';

  @override
  String get scanTakePhoto => 'புகைப்படம் எடு';

  @override
  String get scanReading => 'அறிக்கை படிக்கப்படுகிறது…';

  @override
  String get scanUnsupported =>
      'ஸ்கேன் செய்ய Android 8 அல்லது புதியது தேவை. இந்த போனில் முடிவுகளைக் கையால் உள்ளிடவும்.';

  @override
  String scanFailed(String error) {
    return 'அறிக்கையைப் படிக்க முடியவில்லை ($error)';
  }

  @override
  String get scanCameraOff => 'கேமரா அனுமதி இல்லை.';

  @override
  String scanCameraError(String error) {
    return 'கேமராவைத் தொடங்க முடியவில்லை ($error)';
  }

  @override
  String get scanCameraHint =>
      'நல்ல வெளிச்சத்தில் அறிக்கையைத் தட்டையாக வைக்கவும். சட்டகத்துக்குள் பொருத்தவும்.';

  @override
  String get scanLightOn => 'விளக்கு போடு';

  @override
  String get scanLightOff => 'விளக்கு அணை';

  @override
  String get scanCropTitle => 'அறிக்கையைக் குறிக்கவும்';

  @override
  String get scanCropHint =>
      'நான்கு புள்ளிகளையும் அறிக்கையின் மூலைகளுக்கு இழுக்கவும்.';

  @override
  String get scanReadReport => 'அறிக்கையைப் படி';

  @override
  String get scanCheckTitle => 'இது பொருந்துகிறதா?';

  @override
  String get scanCheckHint =>
      'ஒவ்வொரு பதிலையும் காகிதத்துடன் ஒப்பிடவும். திருத்த, சரியான பதிலைத் தொடவும். படத்தைப் பெரிதாக்க இரு விரல்களால் விரிக்கவும்.';

  @override
  String get scanFromScan => 'ஸ்கேனிலிருந்து – சரிபார்க்கவும்';

  @override
  String get scanChangedByYou => 'நீங்கள் நிரப்பியது';

  @override
  String get scanNotRead => 'கிடைக்கவில்லை – நிரப்பவும்';

  @override
  String get scanUnclear => 'தெளிவாக இல்லை – நிரப்பவும்';

  @override
  String get scanMatches => 'பொருந்துகிறது';

  @override
  String get scanReadText => 'ஆப் படித்த உரை';

  @override
  String get scanNothingRead => 'எந்த உரையும் கிடைக்கவில்லை.';

  @override
  String get scanNoticeWrongTest =>
      'இந்த அறிக்கை வேறு பரிசோதனையைப் பற்றியது போல் தெரிகிறது. எதுவும் நிரப்பப்படவில்லை.';

  @override
  String get scanNoticeTestNotNamed =>
      'பரிசோதனையின் பெயர் கிடைக்கவில்லை. இது சரியான அறிக்கையா எனப் பார்க்கவும்.';

  @override
  String get scanNoticeTrace =>
      'அறிக்கையில் \"trace\" என்று உள்ளது. படிவத்தில் இதற்கான பதில் இன்னும் இல்லை.';

  @override
  String get scanNoticeRifIndeterminate =>
      'அறிக்கையில் ரிஃபாம்பிசின் \"indeterminate\" என்று உள்ளது. படிவத்தில் இதற்கான பதில் இன்னும் இல்லை.';

  @override
  String get scanNoticeCultureType =>
      'கல்ச்சர் பாசிட்டிவ், ஆனால் வகை (TB அல்லது NTM) தெளிவாக இல்லை.';

  @override
  String get scanNoticeOtherSample => 'மாதிரி சளி அல்லது BAL அல்ல.';

  @override
  String get scanIdSame =>
      'அறிக்கையில் உள்ள மருத்துவமனை எண் இந்தப் பங்கேற்பாளருடையது.';

  @override
  String scanIdDifferent(String id) {
    return 'அறிக்கையில் உள்ள எண் இந்தப் பங்கேற்பாளரின் மருத்துவமனை எண்ணிலிருந்து ($id) வேறுபட்டது போல் தெரிகிறது. இது சரியான நபரின் அறிக்கையா எனப் பார்க்கவும்.';
  }

  @override
  String get scanIdNotFound =>
      'இந்தப் பங்கேற்பாளரின் மருத்துவமனை எண் அறிக்கையில் கிடைக்கவில்லை. காகிதத்தில் உள்ள பெயரைச் சரிபார்க்கவும்.';

  @override
  String get scanFieldResult => 'முடிவு';

  @override
  String get scanFieldRif => 'ரிஃபாம்பிசின்';

  @override
  String get scanFieldGrade => 'தரம்';

  @override
  String get scanFieldSample => 'மாதிரி';

  @override
  String get scanFieldDate => 'தேதி';

  @override
  String scanTallyTitle(String writing, String count) {
    return '$writing: $count ஸ்கேன்';
  }

  @override
  String scanTallyLine(
    String field,
    String correct,
    String empty,
    String wrong,
  ) {
    return '$field: $correct சரி, $empty காலி, $wrong தவறு';
  }

  @override
  String get scanTallyClear => 'எண்ணிக்கையை மீண்டும் தொடங்கு';
}
