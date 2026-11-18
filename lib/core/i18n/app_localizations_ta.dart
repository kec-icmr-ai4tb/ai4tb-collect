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
  String get languageEnglish => 'EN';

  @override
  String get languageTamil => 'தமிழ்';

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
  String get newParticipant => 'புதிய பங்கேற்பாளர்';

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
  String get coughPrepTitle => 'பதிவு செய்வதற்கு முன்';

  @override
  String get coughPrepDistance =>
      'தொலைபேசியை வாயிலிருந்து 15–20 செ.மீ தூரத்தில், மைக் பங்கேற்பாளரை நோக்கி இருக்கும்படி பிடிக்கவும்.';

  @override
  String get coughPrepSeated => 'பங்கேற்பாளர் நிமிர்ந்து அமர வேண்டும்.';

  @override
  String get coughPrepMask => 'முகக்கவசம் அகற்றப்பட வேண்டும்.';

  @override
  String get coughPrepQuiet =>
      'அமைதியான அறை: முடிந்தால் மின்விசிறி அல்லது AC அணைக்கவும், யாரும் பேசக்கூடாது.';

  @override
  String get coughAnswerFirst =>
      'முதலில் மேலே உள்ள கேள்விகளுக்குப் பதிலளித்து, பிறகு பதிவு செய்யவும்.';

  @override
  String ambientSection(String seconds) {
    return '1 · அமைதியான அறை மாதிரி ($seconds வி)';
  }

  @override
  String get ambientSectionHint =>
      'அனைவரையும் அமைதியாக இருக்கச் சொல்லவும். பேசவோ இருமவோ கூடாது.';

  @override
  String recordAmbientSeconds(String seconds) {
    return 'அமைதி மாதிரியைப் பதிவு செய் ($seconds வி)';
  }

  @override
  String get ambientRecorded => '✓ அமைதியான அறை மாதிரி பதிவானது';

  @override
  String get ambientNoisy =>
      '⚠ அறையில் சத்தம் உள்ளது. முடிந்தால் அமைதியாக்கி, மாதிரியை மீண்டும் பதிவு செய்யவும்.';

  @override
  String get recordAmbientAgain => 'அமைதி மாதிரியை மீண்டும் பதிவு செய்';

  @override
  String coughSection(String seconds) {
    return '2 · இருமல் பதிவு ($seconds வி)';
  }

  @override
  String get coughSectionHint => 'பங்கேற்பாளரை 5 முறை வலுவாக இருமச் சொல்லவும்.';

  @override
  String recordCoughSeconds(String seconds) {
    return 'இருமலைப் பதிவு செய் ($seconds வி)';
  }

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
  String get flagFormat => 'பதிவின் வடிவம் தவறு. டெவலப்பரிடம் தெரிவிக்கவும்.';

  @override
  String get acceptRecording => 'இந்தப் பதிவை ஏற்கவும்';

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
  String get labelSourceType => 'மூலம்';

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
  String get xrayChooseSourceFirst =>
      'முதலில் எதை இணைக்கப் போகிறீர்கள் எனத் தேர்வு செய்யவும்.';

  @override
  String get xrayTipsTitle => 'நல்ல புகைப்படத்துக்கு';

  @override
  String get xrayTipFill => 'எக்ஸ்-ரே முழுப் படத்தையும் நிரப்பட்டும்.';

  @override
  String get xrayTipGlare =>
      'ஒளிக்கூச்சம் மற்றும் பிரதிபலிப்பைத் தவிர்க்கவும்.';

  @override
  String get xrayTipSteady => 'தொலைபேசியை அசையாமல், நேராக எதிரே பிடிக்கவும்.';

  @override
  String get xrayTipNoFilter => 'ஃபில்டர், ஜூம், திருத்தம் எதுவும் வேண்டாம்.';

  @override
  String get xrayChooseFile => 'கோப்பைத் தேர்வு செய்';

  @override
  String get xrayTakePhoto => 'புகைப்படம் எடு';

  @override
  String get xrayChoosePhoto => 'புகைப்படத்தைத் தேர்வு செய்';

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
  String get recordsSearchHint => 'ஆய்வு எண் மூலம் தேடவும்';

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
  String get labTestsEmpty =>
      'இன்னும் ஆய்வகப் பரிசோதனை எதுவும் பதிவு செய்யப்படவில்லை.';

  @override
  String get labAddTest => 'ஆய்வகப் பரிசோதனையைச் சேர்க்கவும்';

  @override
  String get labHistoryEmpty => 'இன்னும் எதுவும் பதிவு செய்யப்படவில்லை.';

  @override
  String get labNotFound =>
      'இந்த ஆய்வகப் பதிவைக் கண்டுபிடிக்க முடியவில்லை. பின்சென்று மீண்டும் திறக்கவும்.';

  @override
  String get labSaveNewTitle => 'இதைச் சேமிக்கவா?';

  @override
  String get labSaveNewBody =>
      'சேமித்த பிறகு, எந்த மாற்றத்துக்கும் காரணம் தேவை; அது மாற்ற வரலாற்றில் வைக்கப்படும்.';

  @override
  String get labSave => 'சேமி';

  @override
  String get labNewTest => 'புதிய ஆய்வகப் பரிசோதனை';

  @override
  String get labChangeTest => 'ஆய்வகப் பரிசோதனையை மாற்று';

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
  String get picXrayPhoto =>
      'எக்ஸ்-ரே · படச்சுருளை நேராக, ஒளிக்கூச்சம் இல்லாமல், முழுவதும் சட்டத்துக்குள் வருமாறு படம் எடுங்கள்';

  @override
  String get picWriteId =>
      'நிறைவு · ஆய்வு எண்ணைக் காகிதப் படிவத்தில் எழுதுங்கள்';

  @override
  String get picHomeStart => 'முகப்பு · புதிய பங்கேற்பாளரைத் தொடங்கு';

  @override
  String get picWelcome => 'அமைப்பு · வரவேற்பு';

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
}
