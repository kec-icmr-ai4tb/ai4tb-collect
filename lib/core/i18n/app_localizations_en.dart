// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AI4TB Collect';

  @override
  String get prototypeTitle => 'Cough recorder test';

  @override
  String get languageEnglish => 'EN';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String deviceLine(String manufacturer, String model, String version) {
    return 'Phone: $manufacturer $model · Android $version';
  }

  @override
  String get unprocessedYes => '✓ Raw microphone (UNPROCESSED) is supported';

  @override
  String get unprocessedNo =>
      '⚠ Raw microphone is not supported. Using VOICE_RECOGNITION instead.';

  @override
  String get micPermissionOff =>
      'Microphone permission is off. Tap here to turn it on.';

  @override
  String get micPermissionBlocked =>
      'Microphone permission is off. Tap here to open Settings and turn it on.';

  @override
  String get recordAmbient => 'Record background (3 s)';

  @override
  String get recordCough => 'Record cough (10 s)';

  @override
  String get ambientHint =>
      'Record the room\'s background sound first, with everyone quiet.';

  @override
  String get ambientPrompt => 'Please stay quiet';

  @override
  String get coughPrompt => 'Ask the participant to cough 5 times';

  @override
  String get stop => 'Stop';

  @override
  String secondsLeft(String seconds) {
    return '$seconds s';
  }

  @override
  String get saving => 'Saving…';

  @override
  String get levelLabel => 'Sound level';

  @override
  String get tooLoud => '⚠ Too loud';

  @override
  String get recordingsTitle => 'Saved recordings';

  @override
  String get noRecordings =>
      'No recordings yet. Record the background first, then a cough.';

  @override
  String get typeAmbient => 'Background';

  @override
  String get typeSolicited => 'Cough';

  @override
  String recordedAt(String time) {
    return 'Recorded: $time';
  }

  @override
  String get formatOk => '✓ Correct format (44,100 Hz, 16-bit, mono, PCM)';

  @override
  String get formatBad => '✕ Wrong format. Please tell the developer.';

  @override
  String headerUnreadable(String error) {
    return '✕ The file could not be read: $error';
  }

  @override
  String get labelFormat => 'Format';

  @override
  String get labelSampleRate => 'Sample rate';

  @override
  String get labelBits => 'Bit depth';

  @override
  String get labelChannels => 'Channels';

  @override
  String get labelDuration => 'Length';

  @override
  String get labelSize => 'File size';

  @override
  String get labelSource => 'Microphone source';

  @override
  String get labelAutoGain => 'Auto gain';

  @override
  String get labelNoise => 'Noise suppression';

  @override
  String get labelEcho => 'Echo cancellation';

  @override
  String get labelPeak => 'Peak level';

  @override
  String get labelRms => 'Average loudness (RMS)';

  @override
  String get labelClipping => 'Clipping';

  @override
  String get labelChecksum => 'Checksum (SHA-256)';

  @override
  String get labelStopped => 'Ended by';

  @override
  String get effectOff => 'Off ✓';

  @override
  String get effectNotPresent => 'Not on this phone ✓';

  @override
  String get effectStillOn => '✕ Still on';

  @override
  String get effectUnknown => 'Unknown';

  @override
  String get sourceUnprocessed => 'UNPROCESSED (raw)';

  @override
  String get sourceVoiceRecognition => 'VOICE_RECOGNITION (fallback)';

  @override
  String get stopMaxDuration => 'Time limit';

  @override
  String get stopManual => 'Stop button';

  @override
  String get stopError => 'Error';

  @override
  String get unknownValue => 'Not known';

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
    return '$value s';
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
  String get silent => 'Silent';

  @override
  String get play => 'Play';

  @override
  String get stopPlayback => 'Stop';

  @override
  String get share => 'Share';

  @override
  String get dismiss => 'OK';

  @override
  String get errorNoPermission =>
      'Microphone permission is off. Tap the message above to turn it on.';

  @override
  String get errorMicBusy =>
      'The microphone is being used by another app. Close that app and try again.';

  @override
  String get errorMicUnavailable =>
      'The microphone could not be opened. Restart the phone and try again.';

  @override
  String get errorUnsupported =>
      'This phone cannot record at 44,100 Hz. Please tell the developer.';

  @override
  String get errorFileExists =>
      'A file with this name already exists. Nothing was overwritten. Please try again.';

  @override
  String get errorRecordFailed =>
      'Recording stopped because of an error. The file was kept.';

  @override
  String errorGeneric(String code) {
    return 'Something went wrong ($code).';
  }
}
