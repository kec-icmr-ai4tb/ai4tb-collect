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

  @override
  String get testDataBanner => 'TEST DATA · this phone is not registered yet';

  @override
  String get homeParticipantsToday => 'Participants today';

  @override
  String get homeUnfinished => 'Unfinished visits';

  @override
  String get homeStart => 'Start new participant';

  @override
  String get homeContinue => 'Continue unfinished visit';

  @override
  String get homeCoughTest => 'Cough recorder test';

  @override
  String get saveAndExit => 'Save & exit';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get cancel => 'Cancel';

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String stillToAnswer(String questions) {
    return 'Still to answer: $questions';
  }

  @override
  String pleaseCorrect(String questions) {
    return 'Please correct: $questions';
  }

  @override
  String get optionalTag => '(optional)';

  @override
  String get answerYes => 'Yes';

  @override
  String get answerNo => 'No';

  @override
  String get answerDontKnow => 'Don\'t know';

  @override
  String get problemNotANumber => '✕ Enter a number';

  @override
  String get problemWholeNumber =>
      '✕ Enter a whole number, without a decimal point';

  @override
  String problemDecimals(int count) {
    return '✕ Use at most $count digit(s) after the decimal point';
  }

  @override
  String problemRange(String min, String max, String unit) {
    return '✕ Allowed: $min to $max $unit';
  }

  @override
  String get problemBadFormat => '✕ This does not look right. Please check it.';

  @override
  String problemTooLong(int count) {
    return '✕ Too long. At most $count characters.';
  }

  @override
  String get unusualValue => '⚠ Unusual value. Please check it is correct.';

  @override
  String get computedHint => 'Worked out automatically';

  @override
  String get computedWaiting => 'Appears when the boxes above are filled in';

  @override
  String get checkValuesTitle => 'Are you sure?';

  @override
  String get checkValuesBody => 'These values are unusual. Please check them:';

  @override
  String get checkValuesConfirm => 'Yes, they are correct';

  @override
  String get checkValuesChange => 'Go back and change';

  @override
  String get studyIdLabel => 'Study ID';

  @override
  String get studyIdHint =>
      'Write this ID on the consent form and the participant\'s papers.';

  @override
  String get endVisit => 'End visit';

  @override
  String get endVisitTitle => 'End this visit?';

  @override
  String get endVisitBody =>
      'The visit will be closed and kept as \"ended\". Nothing is deleted. It will no longer be in the unfinished list.';

  @override
  String stepsDoneTitle(int count) {
    return 'Steps 1 to $count are complete';
  }

  @override
  String get stepsDoneBody =>
      'The cough recording, X-ray and review steps come in the next app update. This visit is saved and stays in the unfinished list.';

  @override
  String get backToHome => 'Back to home';

  @override
  String get newParticipant => 'New participant';

  @override
  String get unfinishedTitle => 'Unfinished visits';

  @override
  String get unfinishedEmpty => 'No unfinished visits.';

  @override
  String get noStudyIdYet => 'No study ID yet';

  @override
  String unfinishedStep(int current, int total, String name) {
    return 'Step $current of $total: $name';
  }

  @override
  String lastSaved(String time) {
    return 'Last saved: $time';
  }

  @override
  String get saveFailed =>
      '✕ The last answer could not be saved. Please try again. If this keeps happening, tell the developer.';

  @override
  String openFailed(String error) {
    return '✕ This could not be opened. Please tell the developer. ($error)';
  }

  @override
  String get visitNotFound => 'This visit could not be found.';
}
