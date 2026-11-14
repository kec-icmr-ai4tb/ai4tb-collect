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
}
