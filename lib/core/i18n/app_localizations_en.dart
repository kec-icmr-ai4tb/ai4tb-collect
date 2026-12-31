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
  String get contradictionTitle => 'Please check';

  @override
  String get contradictionHint =>
      'If both answers are right, you can continue.';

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
  String get backToHome => 'Back to home';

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

  @override
  String get coughAnswerFirst =>
      'Answer the questions above first, then record.';

  @override
  String attemptNumber(String number) {
    return 'Attempt $number';
  }

  @override
  String get qualityGood => '✓ Good';

  @override
  String get qualityCheck => '⚠ Check';

  @override
  String get qualityRetry => '✕ Retry';

  @override
  String coughsDetected(String count) {
    return '$count coughs detected';
  }

  @override
  String get flagClipping => 'Too loud. Hold the phone a little further away.';

  @override
  String get flagTooQuiet =>
      'Too quiet. Move closer or ask for stronger coughs.';

  @override
  String get flagFewCoughs =>
      'Fewer than 3 coughs found. Ask for 5 strong coughs.';

  @override
  String get flagNoisy => 'Background is noisy.';

  @override
  String get flagInterrupted => 'Part of the sound is missing.';

  @override
  String get errorExternalMic =>
      'A headset or another microphone is connected. Take it off, and record with the phone\'s own microphone.';

  @override
  String get errorAppHidden =>
      'The recording was stopped because the app was left. Please record again and stay in the app.';

  @override
  String get stopAppHidden => 'App was left';

  @override
  String get resInterruptedTitle => 'Recording was interrupted';

  @override
  String get resInterruptedMsg =>
      'Part of the sound is missing. Another app or a phone call may have used the microphone, or the app was left. Record again.';

  @override
  String get flagFormat => 'The recording format is wrong. Tell the developer.';

  @override
  String get acceptRecording => 'Keep this recording';

  @override
  String get recordAgain => 'Record again';

  @override
  String get useFlagged => 'Use this recording anyway';

  @override
  String useFlaggedHint(String max) {
    return '$max attempts done. You may use a recording that failed the check, if you give a reason.';
  }

  @override
  String get flaggedTitle => 'Why use this recording?';

  @override
  String get flagReasonCannotCough => 'The participant cannot cough any more';

  @override
  String get flagReasonWeakCough => 'The cough is weak because of illness';

  @override
  String get flagReasonNoQuietPlace => 'No quieter place is available';

  @override
  String get flagReasonOther => 'Other reason';

  @override
  String get coughAccepted => '✓ Cough recording accepted';

  @override
  String coughAcceptedFlagged(String reason) {
    return '⚠ Accepted with a flag: $reason';
  }

  @override
  String get allRecordings => 'All recordings for this participant';

  @override
  String get statusPending => 'Waiting for your decision';

  @override
  String get statusAccepted => 'In use';

  @override
  String get statusFlagged => 'In use (flagged)';

  @override
  String statusRejected(String reason) {
    return 'Not used: $reason';
  }

  @override
  String get reasonReRecorded => 'quiet sample recorded again';

  @override
  String get reasonReplaced => 'another recording was accepted';

  @override
  String get reasonWorkerRetry => 'recorded again';

  @override
  String get showDetails => 'Show all details';

  @override
  String get hideDetails => 'Hide details';

  @override
  String get labelQuality => 'Check result';

  @override
  String get labelCoughs => 'Coughs detected';

  @override
  String get labelBackground => 'Background level';

  @override
  String get labelRecordedAt => 'Recorded at';

  @override
  String get deleteTestItem => 'Delete (test data)';

  @override
  String get deleteRecordingTitle => 'Delete this test recording?';

  @override
  String get deleteRecordingBody =>
      'The file is removed from the phone for good. This is only possible for test data.';

  @override
  String get delete => 'Delete';

  @override
  String get errorSaveFailed =>
      'The recording could not be saved. The file was kept. Please try again.';

  @override
  String get needCough => 'Record and accept a cough recording.';

  @override
  String get needXray => 'Attach the X-ray file.';

  @override
  String needEarlierSteps(String steps) {
    return 'Still to complete: $steps';
  }

  @override
  String get xrayFiles => 'X-ray files';

  @override
  String get xrayChooseFile => 'Choose file';

  @override
  String get xrayFileHint =>
      'Best: the original file from the hospital system (.dcm, also called DICOM). JPEG and PNG also work.';

  @override
  String get xrayView => 'View X-ray';

  @override
  String get xrayViewHint =>
      'Pinch to zoom. This is only for checking the file. The saved X-ray is not changed.';

  @override
  String get xrayPreviewFailed =>
      'The X-ray is saved, but this app cannot show its picture.';

  @override
  String get xrayRefusedType =>
      '✕ This is not an X-ray file. Choose a DICOM (.dcm), JPEG or PNG file.';

  @override
  String get xrayRefusedIndex =>
      '✕ This is only the list of files on the X-ray CD (DICOMDIR). Choose the X-ray itself. It is often in a folder called DICOM or IMAGES.';

  @override
  String get xrayRefusedNoPicture =>
      '✕ This DICOM file has no picture in it. Choose the file with the X-ray.';

  @override
  String get xrayRefusedEmpty =>
      '✕ This file is empty. Copy it to the phone again.';

  @override
  String get xrayCopying => 'Copying the file…';

  @override
  String get xrayCopiedOk => '✓ Copied exactly (checksum matches)';

  @override
  String get xrayMayContainName =>
      '⚠ May show the patient\'s name. Do not share this file.';

  @override
  String xrayCopyFailed(String error) {
    return '✕ The file could not be copied: $error';
  }

  @override
  String get xraySetAside => 'Set aside';

  @override
  String get xraySetAsideTitle => 'Why set this file aside?';

  @override
  String get xrayReasonWrongFile => 'Wrong file';

  @override
  String get xrayReasonDuplicate => 'Duplicate';

  @override
  String get xrayReasonUnreadable => 'Unclear or unreadable';

  @override
  String get xrayReasonOther => 'Other reason';

  @override
  String xraySetAsideLabel(String reason) {
    return 'Set aside: $reason';
  }

  @override
  String get deleteXrayTitle => 'Delete this test X-ray?';

  @override
  String get reviewIntro => 'Check the answers. Tap Edit to change a section.';

  @override
  String get edit => 'Edit';

  @override
  String get missingTag => '✕ Missing';

  @override
  String get notAnsweredValue => 'Not answered';

  @override
  String get reviewNoCough => '✕ No accepted cough recording yet';

  @override
  String reviewCough(String file, String count) {
    return '$file · $count coughs';
  }

  @override
  String reviewRecordingsTotal(String count) {
    return '$count recordings in total, all kept';
  }

  @override
  String reviewXrayFiles(String count) {
    return '$count X-ray file(s) attached';
  }

  @override
  String get reviewNoXray => '✕ No X-ray file attached yet';

  @override
  String get finishVisit => 'Finish visit';

  @override
  String get finishConfirmTitle => 'Finish and lock this visit?';

  @override
  String get finishConfirmBody =>
      'After this, the answers cannot be changed here. Later changes will need an amendment with a reason.';

  @override
  String get backToReview => 'Back to review';

  @override
  String get finishedTitle => 'Visit finished';

  @override
  String get finishedBody => 'Everything is saved and the visit is locked.';

  @override
  String finishedAt(String time) {
    return 'Finished: $time';
  }

  @override
  String get deleteTestData => 'Delete all test data';

  @override
  String get deleteTestDataTitle => 'Delete all test data?';

  @override
  String get deleteTestDataBody =>
      'This permanently deletes every test participant with their answers, cough recordings and X-rays, and the recorder-test files. It cannot be undone.';

  @override
  String deleteTestDataDone(String visits, String files) {
    return 'Deleted $visits test visits and $files files.';
  }

  @override
  String get deleteTestVisitTitle => 'Delete this test visit?';

  @override
  String get deleteTestVisitBody =>
      'Its answers, recordings and X-rays are deleted from the phone for good.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get devToolsTitle => 'Developer tools';

  @override
  String get devToolsHint =>
      'For checking the phone\'s microphone. Recordings made here are not linked to any participant.';

  @override
  String get pickDate => 'Choose date';

  @override
  String get noIdentifiersInText =>
      'Do not write names, phone numbers or addresses here.';

  @override
  String get homeRecords => 'Records';

  @override
  String get recordsTitle => 'Records';

  @override
  String get recordsSearchHint => 'Search by study ID or dataset ID';

  @override
  String get recordsFilterAll => 'All';

  @override
  String get recordStatusInProgress => 'In progress';

  @override
  String get recordStatusFinished => 'Finished';

  @override
  String get recordStatusEnded => 'Ended';

  @override
  String get recordStatusExcluded => 'Excluded';

  @override
  String recordsCount(String count) {
    return '$count records';
  }

  @override
  String get recordsEmpty =>
      'No records yet. Start a new participant from Home.';

  @override
  String get recordsNoMatch =>
      'No records match. Check the study ID or the filter.';

  @override
  String get badgeTest => 'TEST';

  @override
  String get recordCoughOk => '✓ Cough recording';

  @override
  String get recordCoughFlagged => '⚠ Cough recording (flagged)';

  @override
  String get recordCoughNone => 'No cough recording';

  @override
  String recordXrayCount(String count) {
    return 'X-ray files: $count';
  }

  @override
  String recordAmendedCount(String count) {
    return 'Changed after finishing: $count';
  }

  @override
  String recordStarted(String time) {
    return 'Started $time';
  }

  @override
  String get recordEndedNoConsent => 'Ended: no written consent';

  @override
  String recordEndedOther(String reason) {
    return 'Ended: $reason';
  }

  @override
  String get recordContinue => 'Continue this visit';

  @override
  String get recordAmendHint =>
      'To change an answer, tap Amend on its section. Every change is kept in the change history with its reason.';

  @override
  String recordDetailsLine(String operator, String device, String version) {
    return 'Entered by $operator on $device · form $version';
  }

  @override
  String get amend => 'Amend';

  @override
  String get amendReasonTitle => 'Why are you changing this finished visit?';

  @override
  String get amendReasonEntryMistake => 'A wrong answer was entered';

  @override
  String get amendReasonNewInformation =>
      'The participant or family gave new information';

  @override
  String get amendReasonCheckedRecords =>
      'Corrected from hospital records or by the doctor';

  @override
  String get amendReasonRecordingNeeded =>
      'A new cough recording or X-ray is needed';

  @override
  String get reasonOther => 'Other reason';

  @override
  String amendTitle(String studyId) {
    return 'Amend: $studyId';
  }

  @override
  String amendReasonLine(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get amendIntro =>
      'Change what is needed, then tap Save changes. The old answers stay in the change history.';

  @override
  String get amendSave => 'Save changes';

  @override
  String get amendDone => 'Done';

  @override
  String get amendConfirmTitle => 'Save these changes?';

  @override
  String get amendConfirmBody => 'The old values stay in the change history.';

  @override
  String amendOtherSteps(String steps) {
    return 'After this change, these sections will need answers: $steps';
  }

  @override
  String get amendDiscardTitle => 'Discard your changes?';

  @override
  String get amendDiscardBody =>
      'The changes made on this screen will not be saved.';

  @override
  String get discard => 'Discard';

  @override
  String get amendSaved => 'Changes saved.';

  @override
  String get amendNoReason =>
      'Open this from the record and choose a reason first.';

  @override
  String get excludeParticipant => 'Exclude from the dataset';

  @override
  String get excludeReasonTitle => 'Why should this participant be excluded?';

  @override
  String get excludeReasonConsentWithdrawn =>
      'The participant withdrew consent';

  @override
  String get excludeReasonNotEligible => 'Not eligible, or wrong study group';

  @override
  String get excludeReasonDuplicate => 'The same person was entered twice';

  @override
  String get excludeReasonDataProblem => 'Serious problem with the data';

  @override
  String excludeConfirmTitle(String studyId) {
    return 'Exclude $studyId?';
  }

  @override
  String get excludeConfirmBody =>
      'Nothing is deleted. The participant stays on the phone, marked as excluded, and is marked in the export. You can include them again later.';

  @override
  String get exclude => 'Exclude';

  @override
  String excludedBanner(String reason) {
    return 'Excluded from the dataset: $reason';
  }

  @override
  String excludedOn(String time, String operator) {
    return 'Excluded $time by $operator';
  }

  @override
  String get includeParticipant => 'Include in the dataset again';

  @override
  String get includeReasonTitle =>
      'Why should this participant be included again?';

  @override
  String get includeReasonMistake => 'Excluded by mistake';

  @override
  String get historyTitle => 'Change history';

  @override
  String get historyEmpty => 'No changes since the visit was finished.';

  @override
  String historyAnswer(String label, String before, String after) {
    return '$label: $before → $after';
  }

  @override
  String historyIdentifier(String label) {
    return '$label: changed (protected, not shown)';
  }

  @override
  String get historyExcluded => 'Excluded from the dataset';

  @override
  String get historyIncluded => 'Included in the dataset again';

  @override
  String historyRecordingAdded(String file) {
    return 'New recording: $file';
  }

  @override
  String historyRecordingStatus(String file, String before, String after) {
    return '$file: $before → $after';
  }

  @override
  String historyXrayAdded(String file) {
    return 'X-ray file added: $file';
  }

  @override
  String historyXraySetAside(String file) {
    return 'X-ray file set aside: $file';
  }

  @override
  String historyMeta(String time, String operator, String reason) {
    return '$time · $operator · $reason';
  }

  @override
  String get historyEmptyValue => '(empty)';

  @override
  String get statusSetAside => 'Set aside';

  @override
  String saveError(String error) {
    return '✕ This could not be saved. Please tell the developer. ($error)';
  }

  @override
  String get reasonFirstEntry => 'First entry';

  @override
  String get homeLabs => 'Add lab results';

  @override
  String get homeExport => 'Export dataset';

  @override
  String get homeNotExported => 'Not yet exported';

  @override
  String get labPendingBadge => 'Lab results pending';

  @override
  String labClassifiedLine(String value) {
    return 'Final classification: $value';
  }

  @override
  String labTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lab tests',
      one: '1 lab test',
    );
    return '$_temp0';
  }

  @override
  String get labOpen => 'Lab results';

  @override
  String labTestHeading(String number, String name) {
    return 'Lab test $number: $name';
  }

  @override
  String get labsTitle => 'Lab results';

  @override
  String get labsEmpty =>
      'No finished visits yet. Lab results can be added once a visit is finished.';

  @override
  String get labsNonePending =>
      'No one is waiting for lab results. Tap All to see everyone.';

  @override
  String labsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String get labAmendReasonTitle => 'Why are you changing this?';

  @override
  String get labSaved => 'Saved.';

  @override
  String get labSetAsideReasonTitle => 'Why should this lab test be set aside?';

  @override
  String labSetAsideTitle(String number) {
    return 'Set aside lab test $number?';
  }

  @override
  String get labSetAsideBody =>
      'It stays on the phone, marked as set aside, with your reason. It is no longer used as a result.';

  @override
  String get labNeedsFinishedVisit =>
      'Lab results can be added only after the participant\'s visit is finished.';

  @override
  String get labOpenRecord => 'Open the visit record';

  @override
  String get labClassificationTitle => 'X-ray reading and final classification';

  @override
  String get labNoClassification =>
      'No final classification yet. The lab results stay pending until it is entered.';

  @override
  String get labEnterClassification =>
      'Enter X-ray reading and final classification';

  @override
  String labEnteredBy(String time, String operator) {
    return 'Saved $time · $operator';
  }

  @override
  String get labTestsTitle => 'Lab tests';

  @override
  String get labHistoryEmpty => 'Nothing entered yet.';

  @override
  String get labNotFound =>
      'This lab entry could not be found. Go back and open it again.';

  @override
  String get labNewTest => 'New lab test';

  @override
  String get labReasonWrongParticipant => 'Entered for the wrong participant';

  @override
  String get labReasonEnteredTwice => 'The same test was entered twice';

  @override
  String historyLabAdded(String number, String test) {
    return 'Lab test $number added: $test';
  }

  @override
  String historyLabAnswer(
    String number,
    String label,
    String before,
    String after,
  ) {
    return 'Lab test $number · $label: $before → $after';
  }

  @override
  String historyLabSetAside(String number) {
    return 'Lab test $number set aside';
  }

  @override
  String historyClassificationAdded(String value) {
    return 'Final classification entered: $value';
  }

  @override
  String get exportTitle => 'Export dataset';

  @override
  String get exportIntro =>
      'Makes one ZIP file with every finished visit (answers, cough recordings, X-rays and lab results), ready to copy to a computer. Names, phone numbers and hospital numbers are never included. Nothing is deleted from the phone.';

  @override
  String get exportWhich => 'Which data?';

  @override
  String exportStudyData(String count) {
    return 'Study data ($count)';
  }

  @override
  String exportTestData(String count) {
    return 'Test data ($count)';
  }

  @override
  String get exportNoStudyData =>
      'No study data yet: everything on this phone is test data. Choose Test data to try the export.';

  @override
  String get exportNothing =>
      'Nothing to export yet: no visit has been finished.';

  @override
  String exportWillInclude(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants with a finished visit will be exported.',
      one: '1 participant with a finished visit will be exported.',
    );
    return '$_temp0';
  }

  @override
  String exportExcludedNote(String count) {
    return '$count of them are excluded: they are exported too, marked as excluded.';
  }

  @override
  String exportUnfinishedNote(String count) {
    return '$count unfinished visits are not included.';
  }

  @override
  String get exportTestNote =>
      'Test data goes into a separate file whose name starts with TEST_.';

  @override
  String get exportIncludeXray => 'Include X-ray files';

  @override
  String get exportXrayWarning =>
      'X-ray files may show the patient\'s name. They are marked \"may contain identifiers\" in the export.';

  @override
  String get exportCreate => 'Create export file';

  @override
  String get exportWorking =>
      'Creating the export file… Please keep the app open.';

  @override
  String get exportDone => 'Export file ready';

  @override
  String exportSummaryLine(String participants, String files, String size) {
    return '$participants participants · $files files · $size';
  }

  @override
  String exportAudioWithheld(String count) {
    return '$count participants did not agree to storing audio: their recordings were left out.';
  }

  @override
  String exportProblems(String count) {
    return '$count problems found (also listed in export_info.json):';
  }

  @override
  String exportProblemMissing(String file) {
    return 'File missing on the phone: $file';
  }

  @override
  String exportProblemChecksum(String file) {
    return 'File changed since it was saved (checksum differs): $file';
  }

  @override
  String get exportSaveDownloads => 'Save to Downloads (for USB)';

  @override
  String exportSavedTo(String path) {
    return 'Saved: $path';
  }

  @override
  String get exportUsbHint =>
      'To copy to a computer by USB: tap Save to Downloads, connect the phone, and open the Download/AI4TB folder. Or tap Share to send it.';

  @override
  String get exportShareHint =>
      'Tap Share and choose Files or Drive to save it, or send it to a computer.';

  @override
  String get exportHistoryTitle => 'Earlier exports';

  @override
  String get exportHistoryEmpty => 'No exports made yet.';

  @override
  String exportHistoryLine(String count, String size, String operator) {
    return '$count participants · $size · by $operator';
  }

  @override
  String get exportHadProblems => 'Problems were found in this export';

  @override
  String get exportFileGone => 'The file is no longer on the phone.';

  @override
  String get devStyleGallery => 'Style gallery';

  @override
  String get styleTabPictures => 'Pictures';

  @override
  String get styleTabMovements => 'Movements';

  @override
  String get styleTabLook => 'Colours & text';

  @override
  String get styleTabControls => 'Buttons & icons';

  @override
  String get stylePicturesHint =>
      'These pictures will be used in the visit, cough and X-ray screens. Tap a picture to play it again.';

  @override
  String get styleAnimationsOff =>
      'Animations are switched off on this phone (Remove animations), so everything is shown in its final position.';

  @override
  String get stylePlayAgain => 'Play again';

  @override
  String get picCoughSit => 'Cough guide 1 · Sit upright, mask off';

  @override
  String get picCoughPhone =>
      'Cough guide 2 · Phone one hand-span (15–20 cm) from the mouth, microphone end toward the mouth';

  @override
  String get picCoughQuiet =>
      'Cough guide 3 · Make the room quiet: no fan, no talking, no TV';

  @override
  String get picCoughStrong =>
      'Cough guide 4 · Cough strongly toward the phone, 5 times';

  @override
  String get picTooLoud =>
      'Result · Too loud: hold the phone a little further away';

  @override
  String get picTooQuiet => 'Result · Too quiet: bring the phone closer';

  @override
  String get picNoise => 'Result · Noisy background (fan, talking)';

  @override
  String get picSilence => 'Quiet-room sample · Please stay quiet';

  @override
  String get picXrayFile => 'X-ray · Pick the file on the phone';

  @override
  String get picWriteId => 'Finish · Write the study ID on the paper form';

  @override
  String get picHomeStart => 'Home · Start new participant';

  @override
  String get picWelcome => 'Setup · Welcome';

  @override
  String get picCollect => 'PIN screen · Form, cough recording and X-ray';

  @override
  String get styleColours => 'Colours';

  @override
  String get styleTextSizes => 'Text sizes';

  @override
  String get styleSampleBody =>
      'The participant sits upright and takes off the mask.';

  @override
  String get styleSampleSmall => 'Saved on this phone. Works without internet.';

  @override
  String get styleButtons => 'Buttons';

  @override
  String get styleChoices => 'Choices';

  @override
  String get styleIcons => 'Icons';

  @override
  String get styleNotAvailable => 'Not available yet';

  @override
  String get motionRise => 'Cards appearing';

  @override
  String get motionPop => 'Choosing an answer';

  @override
  String get motionOpen => 'A follow-up question opens';

  @override
  String get motionShake => 'Wrong PIN';

  @override
  String get motionGlow => 'A missing answer glows';

  @override
  String get motionTick => 'Saved';

  @override
  String get motionCountUp => 'Numbers count up';

  @override
  String get motionPage => 'Moving between steps';

  @override
  String get motionBreathe => 'Record button waiting';

  @override
  String get styleTryIt => 'Try it';

  @override
  String styleSampleCard(String n) {
    return 'Sample card $n';
  }

  @override
  String get styleShowFollowUp => 'Show the follow-up question';

  @override
  String get styleFollowUpSample => 'For how many days?';

  @override
  String get styleMissingSample => 'This question still needs an answer.';

  @override
  String styleStepSample(String n) {
    return 'Step $n';
  }

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleWorker => 'Worker';

  @override
  String get siteHub => 'Hub · Perundurai';

  @override
  String get siteOty => 'Ooty · GMCH';

  @override
  String get siteChn => 'Chennai · RGGGH';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get change => 'Change';

  @override
  String get continueLabel => 'Continue';

  @override
  String get pinDelete => 'Delete last digit';

  @override
  String pinDigitsEntered(String count, String total) {
    return '$count of $total digits entered';
  }

  @override
  String pinChooseNew(String length) {
    return 'Choose a $length-digit PIN';
  }

  @override
  String get pinRepeat => 'Enter the same PIN again';

  @override
  String get pinMismatch => 'The two PINs were different. Please start again.';

  @override
  String get pinCurrent => 'Enter your current PIN';

  @override
  String get pinChangeOwn => 'Change my PIN';

  @override
  String get pinSaved => '✓ The new PIN is saved.';

  @override
  String loginEnterPin(String length) {
    return 'Enter your $length-digit PIN';
  }

  @override
  String get loginChecking => 'Checking…';

  @override
  String loginWrongPin(String tries) {
    return 'Wrong PIN · $tries tries left';
  }

  @override
  String loginLockedFor(String time) {
    return 'Too many wrong PINs. Try again in $time.';
  }

  @override
  String get loginForgot => 'Forgot your PIN?';

  @override
  String get recoveryEnter =>
      'Type the recovery code from the study file (12 letters and numbers).';

  @override
  String get recoveryCheck => 'Check code';

  @override
  String recoveryWrong(String tries) {
    return 'That is not the recovery code · $tries tries left';
  }

  @override
  String get recoveryLocked =>
      'Too many wrong tries. Please wait a few minutes and try again.';

  @override
  String get recoveryNewCode =>
      'Your new recovery code. The old one no longer works.';

  @override
  String get recoveryCodeExplain =>
      'Write this code in the study file now. It is shown only once. It is the only way back in if the PIN is forgotten.';

  @override
  String get recoveryCodeWritten => 'I have written it down';

  @override
  String get recoveryNewTitle => 'New recovery code';

  @override
  String get recoveryRenewExplain =>
      'If the written recovery code is lost, make a new one. The old one stops working.';

  @override
  String get recoveryRenewConfirm =>
      'The old recovery code will stop working. Have the study file ready to write the new one.';

  @override
  String get recoveryRenewAction => 'Make new code';

  @override
  String get setupTitle => 'Set up this phone';

  @override
  String setupStepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get setupStart => 'Start';

  @override
  String get setupFinish => 'Finish setup';

  @override
  String get setupWelcomeTitle => 'Welcome to AI4TB Collect';

  @override
  String get setupWelcomeBody =>
      'Let\'s set up this phone. It takes about 2 minutes. You will need the study file to write down a code.';

  @override
  String get setupLanguageTitle => 'Choose the language';

  @override
  String get setupSiteTitle => 'Which site is this phone for?';

  @override
  String get setupSiteBody =>
      'The site code starts every study ID made on this phone.';

  @override
  String get setupAdminTitle => 'Your name';

  @override
  String get setupAdminBody =>
      'Your name is kept as the user of this phone. The app opens with the PIN 0000; you can change it later in Settings.';

  @override
  String get setupDeviceTitle => 'Register this phone';

  @override
  String get setupDeviceBody =>
      'Give this phone a short name and the study ID numbers it may use. Two phones at the same site must never share numbers.';

  @override
  String setupFirstId(String id) {
    return 'The first study ID will be $id.';
  }

  @override
  String get setupRecoveryTitle => 'Recovery code';

  @override
  String get setupTestTitle => 'Test mode is ON';

  @override
  String get setupTestBody =>
      'The forms are still drafts, so everything entered now is marked TEST and kept out of normal exports. Turn test mode off in Settings when the study starts.';

  @override
  String get personName => 'Name';

  @override
  String get deviceIdLabel => 'Device ID';

  @override
  String get deviceIdHelp => '2–20 letters, numbers or dashes, e.g. HUB-01';

  @override
  String get studyIdRangeLabel => 'Study ID numbers for this phone';

  @override
  String get studyIdRangeHelp =>
      'From and to: 1 to 9999. Ask the coordinator which numbers this phone may use.';

  @override
  String get rangeFrom => 'From';

  @override
  String get rangeTo => 'To';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPhone => 'This phone';

  @override
  String get settingsTestMode => 'Test mode';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingSite => 'Site';

  @override
  String get settingRangeFirst => 'First study ID number';

  @override
  String get settingRangeLast => 'Last study ID number';

  @override
  String get settingNextStudyId => 'Next real study ID';

  @override
  String get settingRangeFull => 'None left: give this phone new numbers';

  @override
  String get settingSaved => '✓ Saved.';

  @override
  String settingSiteConfirmTitle(String site) {
    return 'Change the site to $site?';
  }

  @override
  String get settingSiteConfirmBody =>
      'New participants will get study IDs starting with the new site code. Participants already entered keep their IDs.';

  @override
  String get testModeBanner => 'TEST MODE · entries are practice data';

  @override
  String get testModeIsOn => 'Test mode is on';

  @override
  String get testModeIsOff =>
      'Test mode is off: entries are real participant data';

  @override
  String get testModeExplain =>
      'In test mode, new participants get TEST- study IDs and are kept out of normal exports.';

  @override
  String get testModeOnTitle => 'Turn test mode on?';

  @override
  String get testModeOnBody =>
      'New entries will be practice data (TEST- study IDs) and kept out of normal exports.';

  @override
  String get testModeTurnOn => 'Turn on';

  @override
  String get testModeOffTitle => 'Turn test mode off?';

  @override
  String get testModeOffBody =>
      'From now on, entries are real participant data. Only do this when the study has started and the forms are final.';

  @override
  String get testModeTurnOff => 'Turn off';

  @override
  String get activityTitle => 'Activity log';

  @override
  String get activityPeople => 'People';

  @override
  String get activitySettings => 'Settings';

  @override
  String get activityParticipants => 'Participants';

  @override
  String get activityEmpty => 'Nothing logged yet.';

  @override
  String durationMinutes(String n) {
    return '$n min';
  }

  @override
  String durationSeconds(String n) {
    return '$n s';
  }

  @override
  String historyMetaNoReason(String time, String operator) {
    return '$time · $operator';
  }

  @override
  String get historyLogin => 'Signed in';

  @override
  String get historyLoginFailed => 'Wrong PIN';

  @override
  String get historyRecoveryFailed => 'Wrong recovery code';

  @override
  String historyLockedOut(String time) {
    return 'Sign-in blocked for $time after wrong tries';
  }

  @override
  String get historyAutoLocked => 'Locked automatically';

  @override
  String historySwitched(String from) {
    return 'Took over from $from';
  }

  @override
  String historyWorkerAdded(String name, String id, String role) {
    return 'Added $name ($id, $role)';
  }

  @override
  String historyWorkerDeactivated(String name, String id) {
    return 'Deactivated $name ($id)';
  }

  @override
  String historyPinReset(String name, String id) {
    return 'Reset the PIN of $name ($id)';
  }

  @override
  String historyPinChanged(String id) {
    return 'New PIN for $id';
  }

  @override
  String get historyRecoveryUsed => 'Used the recovery code';

  @override
  String get historyRecoveryRenewed => 'Made a new recovery code';

  @override
  String get historyTestModeOn => 'Test mode turned on';

  @override
  String get historyTestModeOff =>
      'Test mode turned off: entries are now real data';

  @override
  String historyTestDataDeleted(String visits, String files) {
    return 'Deleted all test data ($visits visits, $files files)';
  }

  @override
  String historyDeviceRegistered(String device, String detail) {
    return 'Phone registered as $device ($detail)';
  }

  @override
  String historyExportCreated(String file, String count) {
    return 'Export file $file ($count participants)';
  }

  @override
  String get startupFailed =>
      'The app could not open its data. Nothing has been deleted. Please tell the developer and show this message:';

  @override
  String get autoLockNote =>
      'The app locks itself after 5 minutes without a touch, and when you come back after 1 minute or more in another app. It never locks during a recording.';

  @override
  String get guideHeading => 'How to record';

  @override
  String get guideSkip => 'Skip guide';

  @override
  String get guideSeeAgain => 'See the guide again';

  @override
  String guideStepOf(String n, String total) {
    return '$n of $total';
  }

  @override
  String get guidePrevious => 'Previous picture';

  @override
  String get guideNextPicture => 'Next picture';

  @override
  String get guidePlaysItself => 'Plays by itself';

  @override
  String get guideShowParticipant => 'Show to participant';

  @override
  String get guideBackToWorker => 'Back';

  @override
  String get guideDone => 'I\'ve explained it · Next';

  @override
  String get guideTitle1 => 'Sit upright, mask off';

  @override
  String get guideLine1 =>
      'The participant sits straight on a chair and takes off the mask.';

  @override
  String get guideSay1 => 'Please sit up straight and take off your mask.';

  @override
  String get guideTitle2 => 'Hold the phone one hand-span away';

  @override
  String get guideLine2 =>
      '15–20 cm from the mouth. The bottom of the phone (the microphone) points at the mouth.';

  @override
  String get guideSay2 =>
      'The phone will be held one hand-span from your mouth.';

  @override
  String get guideTitle3 => 'Make the room quiet';

  @override
  String get guideLine3 =>
      'Fan and AC off if possible. No talking, no TV, no phones ringing.';

  @override
  String get guideSay3 => 'Please stay quiet. Nobody should talk.';

  @override
  String get guideTitle4 => 'Cough strongly, 5 times';

  @override
  String get guideLine4 =>
      'Take a deep breath and cough 5 times toward the phone. Recording stops after 10 seconds.';

  @override
  String get guideSay4 => 'Take a deep breath and cough strongly, 5 times.';

  @override
  String get coughBeforeStart => 'Before you start';

  @override
  String get coughTapToStart => 'Tap to start';

  @override
  String coughTapExplain(String ambient, String cough) {
    return 'First $ambient seconds of silence, then $cough seconds for the coughs';
  }

  @override
  String get coughStayQuiet => 'Please stay quiet';

  @override
  String get coughStayQuietHint => 'Recording the room\'s background sound';

  @override
  String get coughRecordingNow => 'Recording';

  @override
  String get coughAskFive => 'Ask for 5 strong coughs';

  @override
  String get coughStopEarly => 'Stop early';

  @override
  String get coughChecking => 'Checking the recording…';

  @override
  String get secondsWord => 'seconds';

  @override
  String get verdictGood => 'GOOD';

  @override
  String get verdictCheck => 'CHECK';

  @override
  String get verdictRetry => 'RETRY';

  @override
  String get resGoodTitle => 'Good recording';

  @override
  String get resGoodMsg => 'Listen once if you like, then keep it.';

  @override
  String get resLoudTitle => 'Too loud';

  @override
  String get resLoudMsg =>
      'Hold the phone a little further away and record again.';

  @override
  String get resQuietTitle => 'Too quiet';

  @override
  String get resQuietMsg =>
      'Bring the phone closer, or ask for stronger coughs, and record again.';

  @override
  String get resFewTitle => 'Not enough coughs';

  @override
  String get resFewMsg =>
      'Ask for 5 strong coughs within the 10 seconds and record again.';

  @override
  String get resNoisyTitle => 'Noisy background';

  @override
  String get resNoisyMsg =>
      'Turn off the fan and ask people nearby to stop talking. You may keep it, or record again.';

  @override
  String get resFormatTitle => 'Recording problem';

  @override
  String get resFormatMsg =>
      'The file is not in the right format. Record again, and tell the developer if this keeps happening.';

  @override
  String get attemptKeptRejected =>
      'This attempt is kept and marked \"rejected\".';

  @override
  String get coughSavedTitle => 'Cough recording saved';

  @override
  String coughSavedCounts(String total, String rejected) {
    return '$total attempts kept · $rejected marked rejected';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get homeStartHint => 'Consent, questions, cough, X-ray';

  @override
  String get exportStepCheck =>
      'Checking every recording and X-ray against its checksum';

  @override
  String get exportStepPack => 'Packing the files';

  @override
  String get exportStepVerify => 'Checking the ZIP file';

  @override
  String get finishWriteId => 'Write this study ID on the paper form now.';

  @override
  String get picEmptyUnfinished => 'Empty · No unfinished visits';

  @override
  String get picEmptyRecords => 'Empty · No records yet';

  @override
  String get picEmptyLabs => 'Empty · No lab results pending';

  @override
  String get picEmptyExport => 'Empty · Nothing to export';

  @override
  String get picMicOff => 'Permission · Microphone is off';

  @override
  String get permissionTurnOn => 'Turn on';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get homeDataset => 'Dataset';

  @override
  String get datasetTitle => 'Dataset';

  @override
  String get datasetTabSummary => 'Summary';

  @override
  String get datasetTabTable => 'Table';

  @override
  String get datasetIntro =>
      'Finished visits, exactly as they will go into the export. Names, phone numbers and hospital numbers are never shown here.';

  @override
  String get datasetEmpty =>
      'No finished visits yet. When a visit is finished, it appears here.';

  @override
  String datasetUnfinishedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unfinished visits are not counted yet.',
      one: '1 unfinished visit is not counted yet.',
    );
    return '$_temp0';
  }

  @override
  String datasetExcludedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count excluded participants are not counted in the summary. They stay in the table and the export, marked.',
      one: '1 excluded participant is not counted in the summary. They stay in the table and the export, marked.',
    );
    return '$_temp0';
  }

  @override
  String get statParticipants => 'Participants';

  @override
  String get statCough => 'With a cough recording';

  @override
  String get statXray => 'With a chest X-ray';

  @override
  String get statClassified => 'Final classification done';

  @override
  String statOfTotal(int total, int percent) {
    return 'of $total · $percent%';
  }

  @override
  String countPercent(int count, int percent) {
    return '$count · $percent%';
  }

  @override
  String get datasetComplete => 'What is complete';

  @override
  String get completeCough => 'Cough recording';

  @override
  String completeCoughFlagged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count of them were used with a warning (they did not pass the quality check).',
      one: '1 of them was used with a warning (it did not pass the quality check).',
    );
    return '$_temp0';
  }

  @override
  String completeNoAudioConsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants did not agree to storing audio.',
      one: '1 participant did not agree to storing audio.',
    );
    return '$_temp0';
  }

  @override
  String get completeXray => 'Chest X-ray file';

  @override
  String get completeLabTest => 'At least one lab test';

  @override
  String get completeClassified => 'Final classification';

  @override
  String get datasetPerWeek => 'Visits finished per week';

  @override
  String get datasetPerWeekHint =>
      'The last 8 weeks. Each column starts on a Monday.';

  @override
  String get datasetThisWeek => 'This week';

  @override
  String get datasetStorage => 'Space used on this phone';

  @override
  String storageRecordings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cough recordings ($count files)',
      one: 'Cough recordings (1 file)',
    );
    return '$_temp0';
  }

  @override
  String storageXrays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'X-ray files ($count files)',
      one: 'X-ray files (1 file)',
    );
    return '$_temp0';
  }

  @override
  String storageExports(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export files ($count files)',
      one: 'Export files (1 file)',
    );
    return '$_temp0';
  }

  @override
  String get storageTotal => 'Total';

  @override
  String storagePerParticipant(String size) {
    return 'About $size of recordings and X-rays per finished participant.';
  }

  @override
  String get datasetGroupMain => 'Main';

  @override
  String get datasetGroupLabs => 'Lab results';

  @override
  String get datasetGroupDetails => 'Visit details';

  @override
  String get tableStudyId => 'Study ID';

  @override
  String tableRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants · tap a row to open it',
      one: '1 participant · tap a row to open it',
    );
    return '$_temp0';
  }

  @override
  String get tableKey =>
      '— = not asked (skipped because of an earlier answer). Tap a column name to sort.';

  @override
  String get colSite => 'Site';

  @override
  String get colStarted => 'Started';

  @override
  String get colFinished => 'Finished';

  @override
  String get colWorker => 'Worker';

  @override
  String get colPhone => 'Phone';

  @override
  String get colFormVersion => 'Form version';

  @override
  String get colAppVersion => 'App version';

  @override
  String get colChanges => 'Changes after finishing';

  @override
  String get colExcludedReason => 'Why excluded';

  @override
  String get colCoughStatus => 'Cough recording';

  @override
  String get colCoughQuality => 'Quality check';

  @override
  String get colCoughCount => 'Coughs detected';

  @override
  String get colCoughDuration => 'Length';

  @override
  String get colCoughPeak => 'Loudest point';

  @override
  String get colNoise => 'Background noise';

  @override
  String get colAudioSource => 'Microphone mode';

  @override
  String get colRecordings => 'Recordings (all attempts)';

  @override
  String get colXrayFiles => 'X-ray files';

  @override
  String get colLabTests => 'Lab tests';

  @override
  String get colLabStatus => 'Lab status';

  @override
  String get valueCoughGood => 'Good';

  @override
  String get valueCoughFlagged => 'Used with warning';

  @override
  String get valueCoughNone => 'None';

  @override
  String get valueLabPending => 'Pending';

  @override
  String get valueLabClassified => 'Classified';

  @override
  String get homeUpload => 'Upload to Google Drive';

  @override
  String get uploadTitle => 'Upload to Google Drive';

  @override
  String get uploadIntro =>
      'Copies the dataset to the project\'s Google Drive, file by file. Only what is new or changed is sent, and every file is checked against Google\'s copy. Nothing is deleted from the phone. Names, phone numbers and hospital numbers are never included.';

  @override
  String get uploadAccount => 'Google account';

  @override
  String get uploadNotConnected => 'Not connected yet';

  @override
  String get uploadConnectHint =>
      'Sign in with the project\'s Google account. The app can see only the files it uploads, nothing else on that Drive.';

  @override
  String get uploadConnect => 'Connect Google account';

  @override
  String get uploadDisconnect => 'Disconnect';

  @override
  String get uploadDisconnectTitle => 'Disconnect the Google account?';

  @override
  String uploadDisconnectBody(String email) {
    return '$email will no longer be used on this phone. Nothing is deleted from the phone or from Google Drive. You can connect again later.';
  }

  @override
  String get uploadWaitingTitle => 'Waiting to upload';

  @override
  String uploadWaiting(String files, String size) {
    return '$files files · $size';
  }

  @override
  String uploadWaitingPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $count new or changed participants.',
      one: 'From 1 new or changed participant.',
      zero: 'No participant changed: only files for the whole dataset.',
    );
    return '$_temp0';
  }

  @override
  String get uploadAllDone => 'Everything is uploaded.';

  @override
  String get uploadNever => 'Nothing uploaded from this phone yet.';

  @override
  String uploadLast(String time) {
    return 'Last upload: $time';
  }

  @override
  String uploadFolder(String folder) {
    return 'Folder on Drive: $folder';
  }

  @override
  String get uploadNow => 'Upload now';

  @override
  String get uploadNeedsAccount => 'Connect the Google account first.';

  @override
  String get uploadNothing =>
      'Nothing to upload yet: no visit has been finished.';

  @override
  String get uploadMobileData =>
      'Works on Wi-Fi and on mobile data. A large upload can use a lot of mobile data.';

  @override
  String get uploadChecking => 'Checking what is already on Google Drive…';

  @override
  String get uploadWorking =>
      'Uploading… You can keep using the app, but do not close it.';

  @override
  String uploadProgress(String done, String total, String sent, String size) {
    return 'File $done of $total · $sent of $size';
  }

  @override
  String get uploadStop => 'Stop after this file';

  @override
  String get uploadDone => 'Upload finished';

  @override
  String uploadDoneLine(String sent, String replaced, String same) {
    return '$sent new files, $replaced updated, $same already there.';
  }

  @override
  String uploadMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count participants moved to another category folder, because the study group was corrected.',
      one: '1 participant moved to another category folder, because the study group was corrected.',
    );
    return '$_temp0';
  }

  @override
  String get uploadVerified =>
      'Every file sent was checked against Google\'s copy.';

  @override
  String uploadStoppedOffline(String count) {
    return 'The connection was lost after $count files. Tap Upload now to carry on: only what is missing is sent.';
  }

  @override
  String uploadStoppedFull(String count) {
    return 'Google Drive is full ($count files were sent). Make space on the Drive or buy more storage, then upload again.';
  }

  @override
  String get uploadStoppedSignIn =>
      'Google needs you to sign in again. Tap Upload now and choose the project account.';

  @override
  String uploadStoppedCancelled(String count) {
    return 'Stopped after $count files. Tap Upload now to carry on.';
  }

  @override
  String uploadFailed(String count) {
    return '$count files could not be uploaded (also listed in export_info.json on Drive):';
  }

  @override
  String get uploadNotSent => 'Not sent, please check on the phone:';

  @override
  String get uploadErrorOffline =>
      'No connection to Google Drive. Check the internet and try again.';

  @override
  String get uploadErrorFull =>
      'Google Drive is full. Make space on the Drive or buy more storage, then upload again.';

  @override
  String get uploadErrorCancelled =>
      'Sign-in was cancelled. If you did not cancel it, the Google setup may not be finished: in Google Cloud, Audience must say \"In production\".';

  @override
  String uploadErrorWrongAccount(String chosen, String expected) {
    return 'That is a different Google account ($chosen). This phone uploads to $expected. Choose that account, or tap Disconnect first.';
  }

  @override
  String uploadErrorSignIn(String detail) {
    return 'Could not sign in to Google: $detail';
  }

  @override
  String historyUpload(String count, String folder) {
    return 'Uploaded to Google Drive: $count files sent ($folder)';
  }

  @override
  String historyUploadStopped(String count, String folder) {
    return 'Upload to Google Drive stopped early: $count files sent ($folder)';
  }

  @override
  String historyCloudConnected(String email) {
    return 'Google account connected: $email';
  }

  @override
  String historyCloudDisconnected(String email) {
    return 'Google account disconnected: $email';
  }

  @override
  String get settingUploadXray => 'Upload X-ray files';

  @override
  String get typeItAgain => 'Type it again';

  @override
  String get entriesDontMatch =>
      '✕ The two entries are not the same. Please check.';

  @override
  String get problemIdCharacters => '✕ Only letters, numbers, / and -';

  @override
  String hospitalIdLine(String id) {
    return 'Hospital ID: $id';
  }

  @override
  String get alreadyRegisteredTitle => 'Already in the study';

  @override
  String alreadyRegisteredBody(String studyId) {
    return 'This patient is already in the study as $studyId. Open that record?';
  }

  @override
  String get alreadyRegisteredCheck => 'Check the number';

  @override
  String alreadyRegisteredOpen(String studyId) {
    return 'Open $studyId';
  }

  @override
  String get workingAt => 'Working at';

  @override
  String get workingAtPick => 'Which hospital are you working at?';

  @override
  String visitSiteQuestion(String site, String code) {
    return 'This patient is at $site ($code). Right?';
  }

  @override
  String get visitSiteChange => 'Change hospital';

  @override
  String get noLongerAsked => 'no longer asked';

  @override
  String get notAskedValue => 'Not asked (older form)';

  @override
  String hospitalIdUsedBy(String studyId) {
    return 'This hospital ID is already used by $studyId at this hospital. Nothing was changed.';
  }

  @override
  String get siteTestsSection => 'Tests done at each hospital';

  @override
  String siteTestsTitle(String site) {
    return 'Tests done at $site';
  }

  @override
  String get siteTestsNone => 'None';

  @override
  String get setupTestsTitle => 'Which tests are done at this hospital?';

  @override
  String setupTestsBody(String site) {
    return 'Tick every test done at $site. Only these are offered in the visit. You can change this later in Settings, also for the other hospitals.';
  }

  @override
  String get reportsWaiting => 'Reports waiting';

  @override
  String reportsWaitingCount(String count) {
    return 'Reports waiting: $count';
  }

  @override
  String get labWarnPositiveNotTb =>
      'A test is Positive, but the final diagnosis is Not TB.';

  @override
  String get labWarnConfirmedNoPositive =>
      'The final diagnosis is Confirmed TB, but no test is Positive.';

  @override
  String labWarnWaiting(String tests) {
    return 'Some tests are still waiting for their report: $tests.';
  }

  @override
  String get labCardWaiting => 'Waiting for report';

  @override
  String get labCardEntered => 'Entered';

  @override
  String get labCardNotDone => 'Not done';

  @override
  String get readbackTitle => 'Check before saving';

  @override
  String get readbackChanges => 'What changes:';

  @override
  String get readbackAsk => 'Is this the same as the written report?';

  @override
  String get readbackBack => 'Go back';

  @override
  String get readbackSave => 'Correct, save';

  @override
  String get labCopyFromReport => 'Copy from the written report.';

  @override
  String get labCheckAndSave => 'Check and save';

  @override
  String labRemoveAddedTitle(String test) {
    return 'Remove $test? It was added by mistake.';
  }

  @override
  String get labAddTestTitle => 'Which test?';

  @override
  String get labNoTestsChosen => 'No tests were chosen in the visit.';

  @override
  String get labAddUnplanned => 'Add a test that wasn\'t planned';

  @override
  String get labAddedLater => 'Added after the visit';

  @override
  String labResultNumber(String number) {
    return 'Result (lab entry $number)';
  }

  @override
  String get labRemoveAdded => 'Added by mistake';

  @override
  String get labEnterReport => 'Enter report';

  @override
  String get labScanReport => 'Scan report';

  @override
  String get labScanHint =>
      'Photograph the paper report. The app fills in the answers and you check them. The photo is deleted afterwards. You can also enter the result by hand below.';

  @override
  String get labAddAnother => 'Add another result for this test';

  @override
  String get labsFilterNoFinal => 'No final diagnosis';

  @override
  String get labsSearchHint => 'Study ID, number, or the whole hospital ID';

  @override
  String get hospitalMatchTitle => 'Is this the right patient?';

  @override
  String hospitalMatchBody(String hospitalId, String studyId) {
    return 'Hospital ID $hospitalId = Study ID $studyId. Is this the right patient?';
  }

  @override
  String get hospitalMatchOpen => 'Yes, open';

  @override
  String get hospitalMatchFound => 'Found by hospital ID: tap to check';

  @override
  String historyEntered(String question, String value) {
    return 'Entered: $question: $value';
  }

  @override
  String historyTestAddedLater(String test) {
    return 'Test added after the visit: $test';
  }

  @override
  String historyTestAddedSetAside(String test) {
    return 'Test removed (added by mistake): $test';
  }

  @override
  String get colTestsAddedLater => 'Tests added later';

  @override
  String get colTestsWaiting => 'Reports waiting';

  @override
  String get deleteParticipantSection => 'Delete a participant';

  @override
  String get deleteParticipantExplain =>
      'Use only if a person withdraws consent or was entered by mistake. Everything about them is deleted from this phone for good. Files already exported or uploaded are not touched.';

  @override
  String get deleteParticipantAction => 'Delete a participant…';

  @override
  String get deleteParticipantWhich => 'Study ID of the participant';

  @override
  String deleteParticipantNotFound(String id) {
    return 'No participant with study ID $id on this phone.';
  }

  @override
  String deleteParticipantWhy(String id) {
    return 'Why delete $id?';
  }

  @override
  String deleteParticipantTitle(String id) {
    return 'Delete $id for good?';
  }

  @override
  String deleteParticipantBody(String id) {
    return 'This deletes $id\'s visits, answers, consent, hospital ID, cough recordings, X-rays and lab results. It cannot be undone. The activity log keeps one line: who deleted it, when, and why.';
  }

  @override
  String deleteParticipantTypeAgain(String id) {
    return 'Type $id to confirm';
  }

  @override
  String deleteParticipantDone(String id, String visits, String files) {
    return 'Deleted $id ($visits visits, $files files).';
  }

  @override
  String get deleteReasonEnteredByMistake => 'Entered by mistake';

  @override
  String historyParticipantDeleted(String id, String visits, String files) {
    return 'Deleted participant $id ($visits visits, $files files)';
  }

  @override
  String get loginWelcomeTitle => 'Welcome';

  @override
  String deleteParticipantIdFreed(String id) {
    return 'Afterwards, $id and its dataset ID are free again: the next new participant gets them, so there are no gaps in the IDs.';
  }

  @override
  String deleteParticipantIdKept(String id) {
    return '$id was already exported or uploaded, so it is in files elsewhere. It and its dataset ID will not be given to anyone else.';
  }

  @override
  String datasetIdLine(String id) {
    return 'Dataset ID: $id';
  }

  @override
  String get settingNextDatasetId => 'Next real dataset ID';

  @override
  String get colDatasetId => 'Dataset ID';

  @override
  String get howToTitle => 'How to use this app';

  @override
  String get howToIntro =>
      'Short moving pictures for each part of the work. You can look at them any time: nothing is recorded or changed here.';

  @override
  String howToPictures(String count) {
    return '$count pictures';
  }

  @override
  String howToNext(String topic) {
    return 'Next: $topic';
  }

  @override
  String get howToDone => 'Done';

  @override
  String get howToVisit => 'A visit, from start to finish';

  @override
  String get howToStartLine =>
      'On Home, check that \"Working at\" shows the right hospital. Then tap Start new participant.';

  @override
  String get howToAnswer => 'Answer the questions';

  @override
  String get howToAnswerLine =>
      'One short page at a time. Every answer is saved at once. If you must stop, tap Save & exit and carry on later.';

  @override
  String get howToRecord => 'Record the cough';

  @override
  String get howToRecordLine =>
      'First the sound of the quiet room, then 5 strong coughs. The app tells you if the recording is good.';

  @override
  String get howToXrayAdd => 'Add the chest X-ray';

  @override
  String get howToXrayAddLine =>
      'If there is one, choose its file. The app keeps an exact copy.';

  @override
  String get howToFinish => 'Check, finish, write the ID';

  @override
  String get howToFinishLine =>
      'Check the answers and tap Finish visit. Then write the study ID on the paper form.';

  @override
  String get howToCough => 'Recording the cough';

  @override
  String get howToSilence => 'Tap to record, then stay silent';

  @override
  String get howToSilenceLine =>
      'Nobody speaks at first. The phone records only the sound of the room for a few seconds, before the coughs.';

  @override
  String get howToAgain => 'When a recording is not good';

  @override
  String get howToXray => 'The chest X-ray';

  @override
  String get howToXrayFile => 'Choose the X-ray file';

  @override
  String get howToXrayFileLine =>
      'Copy the X-ray file to this phone, then tap Choose file and pick it. The app keeps an exact copy. Tap View X-ray to check that it is the right one.';

  @override
  String get howToXrayLater => 'Not received yet?';

  @override
  String get howToXrayLaterLine =>
      'Choose \"Taken, but not received yet\". When the file arrives, open the visit in Records, tap Amend and add it.';

  @override
  String get howToAfter => 'After the visit';

  @override
  String get howToContinueLine =>
      'A visit you stopped waits here. Open it to carry on where you left off.';

  @override
  String get howToLabsLine =>
      'When a report arrives, open the participant here. Tap Scan report to photograph it, or Enter report to fill it in by hand. Check it against the paper, then save.';

  @override
  String get howToRecordsLine =>
      'Find a visit by its study ID. To change a finished visit, tap Amend and give the reason.';

  @override
  String get howToUploadLine =>
      'When there is internet, tap Upload now. Finished visits are copied to the project\'s Google Drive, and nothing is deleted from the phone.';

  @override
  String get devScanTest => 'Report scan test';

  @override
  String get scanTestHint =>
      'Checks how well the app reads lab reports. Nothing is saved to any participant, and the photo is deleted afterwards. Cover the patient\'s name and hospital number first.';

  @override
  String get scanTestWhich => 'Which test is the report about?';

  @override
  String get scanTestWriting => 'How is the result written?';

  @override
  String get scanPrinted => 'Printed';

  @override
  String get scanHandwritten => 'Handwritten';

  @override
  String get scanTakePhoto => 'Take photo';

  @override
  String get scanReading => 'Reading the report…';

  @override
  String get scanUnsupported =>
      'Scanning needs Android 8 or newer. On this phone, results are entered by hand.';

  @override
  String scanFailed(String error) {
    return 'The report could not be read ($error)';
  }

  @override
  String get scanCameraOff => 'Camera permission is off.';

  @override
  String scanCameraError(String error) {
    return 'The camera could not start ($error)';
  }

  @override
  String get scanCameraHint =>
      'Lay the report flat in good light. Fit it inside the frame.';

  @override
  String get scanLightOn => 'Light on';

  @override
  String get scanLightOff => 'Light off';

  @override
  String get scanCropTitle => 'Mark the report';

  @override
  String get scanCropHint => 'Drag the four dots to the corners of the report.';

  @override
  String get scanReadReport => 'Read report';

  @override
  String get scanCheckTitle => 'Does this match?';

  @override
  String get scanCheckHint =>
      'Compare each answer with the paper. To correct one, tap the right answer. Pinch the photo to zoom in.';

  @override
  String get scanFromScan => 'From the scan – please check';

  @override
  String get scanChangedByYou => 'Filled in by you';

  @override
  String get scanNotRead => 'Not found – please fill in';

  @override
  String get scanUnclear => 'Not clear – please fill in';

  @override
  String get scanMatches => 'It matches';

  @override
  String get scanReadText => 'Text the app read';

  @override
  String get scanNothingRead => 'No text was found.';

  @override
  String get scanNoticeWrongTest =>
      'This report seems to be about another test. Nothing was filled in.';

  @override
  String get scanNoticeTestNotNamed =>
      'The name of the test was not found. Check that this is the right report.';

  @override
  String get scanNoticeTrace =>
      'The report says \"trace\". The form has no answer for this yet.';

  @override
  String get scanNoticeRifIndeterminate =>
      'The report says rifampicin \"indeterminate\". The form has no answer for this yet.';

  @override
  String get scanNoticeCultureType =>
      'The culture is positive, but the type (TB or NTM) was not clear.';

  @override
  String get scanNoticeOtherSample => 'The sample is not sputum or BAL.';

  @override
  String get scanIdSame =>
      'The hospital ID on the report is this participant\'s.';

  @override
  String scanIdDifferent(String id) {
    return 'The ID on the report looks different from this participant\'s hospital ID ($id). Check that this is the right person\'s report.';
  }

  @override
  String get scanIdNotFound =>
      'This participant\'s hospital ID was not found on the report. Check the name on the paper.';

  @override
  String get scanFieldResult => 'Result';

  @override
  String get scanFieldRif => 'Rifampicin';

  @override
  String get scanFieldGrade => 'Grade';

  @override
  String get scanFieldSample => 'Sample';

  @override
  String get scanFieldDate => 'Date';

  @override
  String scanTallyTitle(String writing, String count) {
    return '$writing: $count scanned';
  }

  @override
  String scanTallyLine(
    String field,
    String correct,
    String empty,
    String wrong,
  ) {
    return '$field: $correct right, $empty left empty, $wrong wrong';
  }

  @override
  String get scanTallyClear => 'Start counting again';
}
