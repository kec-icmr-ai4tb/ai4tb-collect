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
}
