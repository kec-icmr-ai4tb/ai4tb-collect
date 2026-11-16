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
  String stepsDoneTitle(int count) {
    return 'படிகள் 1 முதல் $count வரை முடிந்தன';
  }

  @override
  String get stepsDoneBody =>
      'இருமல் பதிவு, எக்ஸ்-ரே மற்றும் சரிபார்ப்புப் படிகள் அடுத்த செயலிப் புதுப்பிப்பில் வரும். இந்த வருகை சேமிக்கப்பட்டுள்ளது, முடிக்கப்படாத பட்டியலில் இருக்கும்.';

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
}
