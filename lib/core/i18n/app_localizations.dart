import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'i18n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AI4TB Collect'**
  String get appTitle;

  /// No description provided for @prototypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cough recorder test'**
  String get prototypeTitle;

  /// No description provided for @deviceLine.
  ///
  /// In en, this message translates to:
  /// **'Phone: {manufacturer} {model} · Android {version}'**
  String deviceLine(String manufacturer, String model, String version);

  /// No description provided for @unprocessedYes.
  ///
  /// In en, this message translates to:
  /// **'✓ Raw microphone (UNPROCESSED) is supported'**
  String get unprocessedYes;

  /// No description provided for @unprocessedNo.
  ///
  /// In en, this message translates to:
  /// **'⚠ Raw microphone is not supported. Using VOICE_RECOGNITION instead.'**
  String get unprocessedNo;

  /// No description provided for @micPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is off. Tap here to turn it on.'**
  String get micPermissionOff;

  /// No description provided for @micPermissionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is off. Tap here to open Settings and turn it on.'**
  String get micPermissionBlocked;

  /// No description provided for @recordAmbient.
  ///
  /// In en, this message translates to:
  /// **'Record background (3 s)'**
  String get recordAmbient;

  /// No description provided for @recordCough.
  ///
  /// In en, this message translates to:
  /// **'Record cough (10 s)'**
  String get recordCough;

  /// No description provided for @ambientHint.
  ///
  /// In en, this message translates to:
  /// **'Record the room\'s background sound first, with everyone quiet.'**
  String get ambientHint;

  /// No description provided for @ambientPrompt.
  ///
  /// In en, this message translates to:
  /// **'Please stay quiet'**
  String get ambientPrompt;

  /// No description provided for @coughPrompt.
  ///
  /// In en, this message translates to:
  /// **'Ask the participant to cough 5 times'**
  String get coughPrompt;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @secondsLeft.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String secondsLeft(String seconds);

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound level'**
  String get levelLabel;

  /// No description provided for @tooLoud.
  ///
  /// In en, this message translates to:
  /// **'⚠ Too loud'**
  String get tooLoud;

  /// No description provided for @recordingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved recordings'**
  String get recordingsTitle;

  /// No description provided for @noRecordings.
  ///
  /// In en, this message translates to:
  /// **'No recordings yet. Record the background first, then a cough.'**
  String get noRecordings;

  /// No description provided for @typeAmbient.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get typeAmbient;

  /// No description provided for @typeSolicited.
  ///
  /// In en, this message translates to:
  /// **'Cough'**
  String get typeSolicited;

  /// No description provided for @recordedAt.
  ///
  /// In en, this message translates to:
  /// **'Recorded: {time}'**
  String recordedAt(String time);

  /// No description provided for @formatOk.
  ///
  /// In en, this message translates to:
  /// **'✓ Correct format (44,100 Hz, 16-bit, mono, PCM)'**
  String get formatOk;

  /// No description provided for @formatBad.
  ///
  /// In en, this message translates to:
  /// **'✕ Wrong format. Please tell the developer.'**
  String get formatBad;

  /// No description provided for @headerUnreadable.
  ///
  /// In en, this message translates to:
  /// **'✕ The file could not be read: {error}'**
  String headerUnreadable(String error);

  /// No description provided for @labelFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get labelFormat;

  /// No description provided for @labelSampleRate.
  ///
  /// In en, this message translates to:
  /// **'Sample rate'**
  String get labelSampleRate;

  /// No description provided for @labelBits.
  ///
  /// In en, this message translates to:
  /// **'Bit depth'**
  String get labelBits;

  /// No description provided for @labelChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get labelChannels;

  /// No description provided for @labelDuration.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get labelDuration;

  /// No description provided for @labelSize.
  ///
  /// In en, this message translates to:
  /// **'File size'**
  String get labelSize;

  /// No description provided for @labelSource.
  ///
  /// In en, this message translates to:
  /// **'Microphone source'**
  String get labelSource;

  /// No description provided for @labelAutoGain.
  ///
  /// In en, this message translates to:
  /// **'Auto gain'**
  String get labelAutoGain;

  /// No description provided for @labelNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise suppression'**
  String get labelNoise;

  /// No description provided for @labelEcho.
  ///
  /// In en, this message translates to:
  /// **'Echo cancellation'**
  String get labelEcho;

  /// No description provided for @labelPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak level'**
  String get labelPeak;

  /// No description provided for @labelRms.
  ///
  /// In en, this message translates to:
  /// **'Average loudness (RMS)'**
  String get labelRms;

  /// No description provided for @labelClipping.
  ///
  /// In en, this message translates to:
  /// **'Clipping'**
  String get labelClipping;

  /// No description provided for @labelChecksum.
  ///
  /// In en, this message translates to:
  /// **'Checksum (SHA-256)'**
  String get labelChecksum;

  /// No description provided for @labelStopped.
  ///
  /// In en, this message translates to:
  /// **'Ended by'**
  String get labelStopped;

  /// No description provided for @effectOff.
  ///
  /// In en, this message translates to:
  /// **'Off ✓'**
  String get effectOff;

  /// No description provided for @effectNotPresent.
  ///
  /// In en, this message translates to:
  /// **'Not on this phone ✓'**
  String get effectNotPresent;

  /// No description provided for @effectStillOn.
  ///
  /// In en, this message translates to:
  /// **'✕ Still on'**
  String get effectStillOn;

  /// No description provided for @effectUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get effectUnknown;

  /// No description provided for @sourceUnprocessed.
  ///
  /// In en, this message translates to:
  /// **'UNPROCESSED (raw)'**
  String get sourceUnprocessed;

  /// No description provided for @sourceVoiceRecognition.
  ///
  /// In en, this message translates to:
  /// **'VOICE_RECOGNITION (fallback)'**
  String get sourceVoiceRecognition;

  /// No description provided for @stopMaxDuration.
  ///
  /// In en, this message translates to:
  /// **'Time limit'**
  String get stopMaxDuration;

  /// No description provided for @stopManual.
  ///
  /// In en, this message translates to:
  /// **'Stop button'**
  String get stopManual;

  /// No description provided for @stopError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get stopError;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'Not known'**
  String get unknownValue;

  /// No description provided for @valueHz.
  ///
  /// In en, this message translates to:
  /// **'{value} Hz'**
  String valueHz(String value);

  /// No description provided for @valueBits.
  ///
  /// In en, this message translates to:
  /// **'{value}-bit'**
  String valueBits(String value);

  /// No description provided for @channelsMono.
  ///
  /// In en, this message translates to:
  /// **'1 (mono)'**
  String get channelsMono;

  /// No description provided for @channelsOther.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String channelsOther(String count);

  /// No description provided for @valueSeconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String valueSeconds(String value);

  /// No description provided for @valueKb.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String valueKb(String value);

  /// No description provided for @valueDb.
  ///
  /// In en, this message translates to:
  /// **'{value} dBFS'**
  String valueDb(String value);

  /// No description provided for @valuePercent.
  ///
  /// In en, this message translates to:
  /// **'{value} %'**
  String valuePercent(String value);

  /// No description provided for @silent.
  ///
  /// In en, this message translates to:
  /// **'Silent'**
  String get silent;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @stopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopPlayback;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get dismiss;

  /// No description provided for @errorNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is off. Tap the message above to turn it on.'**
  String get errorNoPermission;

  /// No description provided for @errorMicBusy.
  ///
  /// In en, this message translates to:
  /// **'The microphone is being used by another app. Close that app and try again.'**
  String get errorMicBusy;

  /// No description provided for @errorMicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone could not be opened. Restart the phone and try again.'**
  String get errorMicUnavailable;

  /// No description provided for @errorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot record at 44,100 Hz. Please tell the developer.'**
  String get errorUnsupported;

  /// No description provided for @errorFileExists.
  ///
  /// In en, this message translates to:
  /// **'A file with this name already exists. Nothing was overwritten. Please try again.'**
  String get errorFileExists;

  /// No description provided for @errorRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped because of an error. The file was kept.'**
  String get errorRecordFailed;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong ({code}).'**
  String errorGeneric(String code);

  /// No description provided for @testDataBanner.
  ///
  /// In en, this message translates to:
  /// **'TEST DATA · this phone is not registered yet'**
  String get testDataBanner;

  /// No description provided for @homeParticipantsToday.
  ///
  /// In en, this message translates to:
  /// **'Participants today'**
  String get homeParticipantsToday;

  /// No description provided for @homeUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Unfinished visits'**
  String get homeUnfinished;

  /// No description provided for @homeStart.
  ///
  /// In en, this message translates to:
  /// **'Start new participant'**
  String get homeStart;

  /// No description provided for @homeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue unfinished visit'**
  String get homeContinue;

  /// No description provided for @homeCoughTest.
  ///
  /// In en, this message translates to:
  /// **'Cough recorder test'**
  String get homeCoughTest;

  /// No description provided for @saveAndExit.
  ///
  /// In en, this message translates to:
  /// **'Save & exit'**
  String get saveAndExit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @stepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @stillToAnswer.
  ///
  /// In en, this message translates to:
  /// **'Still to answer: {questions}'**
  String stillToAnswer(String questions);

  /// No description provided for @pleaseCorrect.
  ///
  /// In en, this message translates to:
  /// **'Please correct: {questions}'**
  String pleaseCorrect(String questions);

  /// No description provided for @optionalTag.
  ///
  /// In en, this message translates to:
  /// **'(optional)'**
  String get optionalTag;

  /// No description provided for @answerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get answerYes;

  /// No description provided for @answerNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get answerNo;

  /// No description provided for @answerDontKnow.
  ///
  /// In en, this message translates to:
  /// **'Don\'t know'**
  String get answerDontKnow;

  /// No description provided for @problemNotANumber.
  ///
  /// In en, this message translates to:
  /// **'✕ Enter a number'**
  String get problemNotANumber;

  /// No description provided for @problemWholeNumber.
  ///
  /// In en, this message translates to:
  /// **'✕ Enter a whole number, without a decimal point'**
  String get problemWholeNumber;

  /// No description provided for @problemDecimals.
  ///
  /// In en, this message translates to:
  /// **'✕ Use at most {count} digit(s) after the decimal point'**
  String problemDecimals(int count);

  /// No description provided for @problemRange.
  ///
  /// In en, this message translates to:
  /// **'✕ Allowed: {min} to {max} {unit}'**
  String problemRange(String min, String max, String unit);

  /// No description provided for @problemBadFormat.
  ///
  /// In en, this message translates to:
  /// **'✕ This does not look right. Please check it.'**
  String get problemBadFormat;

  /// No description provided for @problemTooLong.
  ///
  /// In en, this message translates to:
  /// **'✕ Too long. At most {count} characters.'**
  String problemTooLong(int count);

  /// No description provided for @unusualValue.
  ///
  /// In en, this message translates to:
  /// **'⚠ Unusual value. Please check it is correct.'**
  String get unusualValue;

  /// No description provided for @computedHint.
  ///
  /// In en, this message translates to:
  /// **'Worked out automatically'**
  String get computedHint;

  /// No description provided for @computedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Appears when the boxes above are filled in'**
  String get computedWaiting;

  /// No description provided for @contradictionTitle.
  ///
  /// In en, this message translates to:
  /// **'Please check'**
  String get contradictionTitle;

  /// No description provided for @contradictionHint.
  ///
  /// In en, this message translates to:
  /// **'If both answers are right, you can continue.'**
  String get contradictionHint;

  /// No description provided for @checkValuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get checkValuesTitle;

  /// No description provided for @checkValuesBody.
  ///
  /// In en, this message translates to:
  /// **'These values are unusual. Please check them:'**
  String get checkValuesBody;

  /// No description provided for @checkValuesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, they are correct'**
  String get checkValuesConfirm;

  /// No description provided for @checkValuesChange.
  ///
  /// In en, this message translates to:
  /// **'Go back and change'**
  String get checkValuesChange;

  /// No description provided for @studyIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Study ID'**
  String get studyIdLabel;

  /// No description provided for @studyIdHint.
  ///
  /// In en, this message translates to:
  /// **'Write this ID on the consent form and the participant\'s papers.'**
  String get studyIdHint;

  /// No description provided for @endVisit.
  ///
  /// In en, this message translates to:
  /// **'End visit'**
  String get endVisit;

  /// No description provided for @endVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'End this visit?'**
  String get endVisitTitle;

  /// No description provided for @endVisitBody.
  ///
  /// In en, this message translates to:
  /// **'The visit will be closed and kept as \"ended\". Nothing is deleted. It will no longer be in the unfinished list.'**
  String get endVisitBody;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @unfinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unfinished visits'**
  String get unfinishedTitle;

  /// No description provided for @unfinishedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No unfinished visits.'**
  String get unfinishedEmpty;

  /// No description provided for @noStudyIdYet.
  ///
  /// In en, this message translates to:
  /// **'No study ID yet'**
  String get noStudyIdYet;

  /// No description provided for @unfinishedStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}: {name}'**
  String unfinishedStep(int current, int total, String name);

  /// No description provided for @lastSaved.
  ///
  /// In en, this message translates to:
  /// **'Last saved: {time}'**
  String lastSaved(String time);

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'✕ The last answer could not be saved. Please try again. If this keeps happening, tell the developer.'**
  String get saveFailed;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'✕ This could not be opened. Please tell the developer. ({error})'**
  String openFailed(String error);

  /// No description provided for @visitNotFound.
  ///
  /// In en, this message translates to:
  /// **'This visit could not be found.'**
  String get visitNotFound;

  /// No description provided for @coughAnswerFirst.
  ///
  /// In en, this message translates to:
  /// **'Answer the questions above first, then record.'**
  String get coughAnswerFirst;

  /// No description provided for @attemptNumber.
  ///
  /// In en, this message translates to:
  /// **'Attempt {number}'**
  String attemptNumber(String number);

  /// No description provided for @qualityGood.
  ///
  /// In en, this message translates to:
  /// **'✓ Good'**
  String get qualityGood;

  /// No description provided for @qualityCheck.
  ///
  /// In en, this message translates to:
  /// **'⚠ Check'**
  String get qualityCheck;

  /// No description provided for @qualityRetry.
  ///
  /// In en, this message translates to:
  /// **'✕ Retry'**
  String get qualityRetry;

  /// No description provided for @coughsDetected.
  ///
  /// In en, this message translates to:
  /// **'{count} coughs detected'**
  String coughsDetected(String count);

  /// No description provided for @flagClipping.
  ///
  /// In en, this message translates to:
  /// **'Too loud. Hold the phone a little further away.'**
  String get flagClipping;

  /// No description provided for @flagTooQuiet.
  ///
  /// In en, this message translates to:
  /// **'Too quiet. Move closer or ask for stronger coughs.'**
  String get flagTooQuiet;

  /// No description provided for @flagFewCoughs.
  ///
  /// In en, this message translates to:
  /// **'Fewer than 3 coughs found. Ask for 5 strong coughs.'**
  String get flagFewCoughs;

  /// No description provided for @flagNoisy.
  ///
  /// In en, this message translates to:
  /// **'Background is noisy.'**
  String get flagNoisy;

  /// No description provided for @flagInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Part of the sound is missing.'**
  String get flagInterrupted;

  /// No description provided for @errorExternalMic.
  ///
  /// In en, this message translates to:
  /// **'A headset or another microphone is connected. Take it off, and record with the phone\'s own microphone.'**
  String get errorExternalMic;

  /// No description provided for @errorAppHidden.
  ///
  /// In en, this message translates to:
  /// **'The recording was stopped because the app was left. Please record again and stay in the app.'**
  String get errorAppHidden;

  /// No description provided for @stopAppHidden.
  ///
  /// In en, this message translates to:
  /// **'App was left'**
  String get stopAppHidden;

  /// No description provided for @resInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording was interrupted'**
  String get resInterruptedTitle;

  /// No description provided for @resInterruptedMsg.
  ///
  /// In en, this message translates to:
  /// **'Part of the sound is missing. Another app or a phone call may have used the microphone, or the app was left. Record again.'**
  String get resInterruptedMsg;

  /// No description provided for @flagFormat.
  ///
  /// In en, this message translates to:
  /// **'The recording format is wrong. Tell the developer.'**
  String get flagFormat;

  /// No description provided for @acceptRecording.
  ///
  /// In en, this message translates to:
  /// **'Keep this recording'**
  String get acceptRecording;

  /// No description provided for @recordAgain.
  ///
  /// In en, this message translates to:
  /// **'Record again'**
  String get recordAgain;

  /// No description provided for @useFlagged.
  ///
  /// In en, this message translates to:
  /// **'Use this recording anyway'**
  String get useFlagged;

  /// No description provided for @useFlaggedHint.
  ///
  /// In en, this message translates to:
  /// **'{max} attempts done. You may use a recording that failed the check, if you give a reason.'**
  String useFlaggedHint(String max);

  /// No description provided for @flaggedTitle.
  ///
  /// In en, this message translates to:
  /// **'Why use this recording?'**
  String get flaggedTitle;

  /// No description provided for @flagReasonCannotCough.
  ///
  /// In en, this message translates to:
  /// **'The participant cannot cough any more'**
  String get flagReasonCannotCough;

  /// No description provided for @flagReasonWeakCough.
  ///
  /// In en, this message translates to:
  /// **'The cough is weak because of illness'**
  String get flagReasonWeakCough;

  /// No description provided for @flagReasonNoQuietPlace.
  ///
  /// In en, this message translates to:
  /// **'No quieter place is available'**
  String get flagReasonNoQuietPlace;

  /// No description provided for @flagReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get flagReasonOther;

  /// No description provided for @coughAccepted.
  ///
  /// In en, this message translates to:
  /// **'✓ Cough recording accepted'**
  String get coughAccepted;

  /// No description provided for @coughAcceptedFlagged.
  ///
  /// In en, this message translates to:
  /// **'⚠ Accepted with a flag: {reason}'**
  String coughAcceptedFlagged(String reason);

  /// No description provided for @allRecordings.
  ///
  /// In en, this message translates to:
  /// **'All recordings for this participant'**
  String get allRecordings;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your decision'**
  String get statusPending;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get statusAccepted;

  /// No description provided for @statusFlagged.
  ///
  /// In en, this message translates to:
  /// **'In use (flagged)'**
  String get statusFlagged;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not used: {reason}'**
  String statusRejected(String reason);

  /// No description provided for @reasonReRecorded.
  ///
  /// In en, this message translates to:
  /// **'quiet sample recorded again'**
  String get reasonReRecorded;

  /// No description provided for @reasonReplaced.
  ///
  /// In en, this message translates to:
  /// **'another recording was accepted'**
  String get reasonReplaced;

  /// No description provided for @reasonWorkerRetry.
  ///
  /// In en, this message translates to:
  /// **'recorded again'**
  String get reasonWorkerRetry;

  /// No description provided for @showDetails.
  ///
  /// In en, this message translates to:
  /// **'Show all details'**
  String get showDetails;

  /// No description provided for @hideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get hideDetails;

  /// No description provided for @labelQuality.
  ///
  /// In en, this message translates to:
  /// **'Check result'**
  String get labelQuality;

  /// No description provided for @labelCoughs.
  ///
  /// In en, this message translates to:
  /// **'Coughs detected'**
  String get labelCoughs;

  /// No description provided for @labelBackground.
  ///
  /// In en, this message translates to:
  /// **'Background level'**
  String get labelBackground;

  /// No description provided for @labelRecordedAt.
  ///
  /// In en, this message translates to:
  /// **'Recorded at'**
  String get labelRecordedAt;

  /// No description provided for @deleteTestItem.
  ///
  /// In en, this message translates to:
  /// **'Delete (test data)'**
  String get deleteTestItem;

  /// No description provided for @deleteRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this test recording?'**
  String get deleteRecordingTitle;

  /// No description provided for @deleteRecordingBody.
  ///
  /// In en, this message translates to:
  /// **'The file is removed from the phone for good. This is only possible for test data.'**
  String get deleteRecordingBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be saved. The file was kept. Please try again.'**
  String get errorSaveFailed;

  /// No description provided for @needCough.
  ///
  /// In en, this message translates to:
  /// **'Record and accept a cough recording.'**
  String get needCough;

  /// No description provided for @needXray.
  ///
  /// In en, this message translates to:
  /// **'Attach the X-ray file.'**
  String get needXray;

  /// No description provided for @needEarlierSteps.
  ///
  /// In en, this message translates to:
  /// **'Still to complete: {steps}'**
  String needEarlierSteps(String steps);

  /// No description provided for @xrayFiles.
  ///
  /// In en, this message translates to:
  /// **'X-ray files'**
  String get xrayFiles;

  /// No description provided for @xrayChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get xrayChooseFile;

  /// No description provided for @xrayFileHint.
  ///
  /// In en, this message translates to:
  /// **'Best: the original file from the hospital system (.dcm, also called DICOM). JPEG and PNG also work.'**
  String get xrayFileHint;

  /// No description provided for @xrayView.
  ///
  /// In en, this message translates to:
  /// **'View X-ray'**
  String get xrayView;

  /// No description provided for @xrayViewHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom. This is only for checking the file. The saved X-ray is not changed.'**
  String get xrayViewHint;

  /// No description provided for @xrayPreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'The X-ray is saved, but this app cannot show its picture.'**
  String get xrayPreviewFailed;

  /// No description provided for @xrayRefusedType.
  ///
  /// In en, this message translates to:
  /// **'✕ This is not an X-ray file. Choose a DICOM (.dcm), JPEG or PNG file.'**
  String get xrayRefusedType;

  /// No description provided for @xrayRefusedIndex.
  ///
  /// In en, this message translates to:
  /// **'✕ This is only the list of files on the X-ray CD (DICOMDIR). Choose the X-ray itself. It is often in a folder called DICOM or IMAGES.'**
  String get xrayRefusedIndex;

  /// No description provided for @xrayRefusedNoPicture.
  ///
  /// In en, this message translates to:
  /// **'✕ This DICOM file has no picture in it. Choose the file with the X-ray.'**
  String get xrayRefusedNoPicture;

  /// No description provided for @xrayRefusedEmpty.
  ///
  /// In en, this message translates to:
  /// **'✕ This file is empty. Copy it to the phone again.'**
  String get xrayRefusedEmpty;

  /// No description provided for @xrayCopying.
  ///
  /// In en, this message translates to:
  /// **'Copying the file…'**
  String get xrayCopying;

  /// No description provided for @xrayCopiedOk.
  ///
  /// In en, this message translates to:
  /// **'✓ Copied exactly (checksum matches)'**
  String get xrayCopiedOk;

  /// No description provided for @xrayMayContainName.
  ///
  /// In en, this message translates to:
  /// **'⚠ May show the patient\'s name. Do not share this file.'**
  String get xrayMayContainName;

  /// No description provided for @xrayCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'✕ The file could not be copied: {error}'**
  String xrayCopyFailed(String error);

  /// No description provided for @xraySetAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get xraySetAside;

  /// No description provided for @xraySetAsideTitle.
  ///
  /// In en, this message translates to:
  /// **'Why set this file aside?'**
  String get xraySetAsideTitle;

  /// No description provided for @xrayReasonWrongFile.
  ///
  /// In en, this message translates to:
  /// **'Wrong file'**
  String get xrayReasonWrongFile;

  /// No description provided for @xrayReasonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get xrayReasonDuplicate;

  /// No description provided for @xrayReasonUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Unclear or unreadable'**
  String get xrayReasonUnreadable;

  /// No description provided for @xrayReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get xrayReasonOther;

  /// No description provided for @xraySetAsideLabel.
  ///
  /// In en, this message translates to:
  /// **'Set aside: {reason}'**
  String xraySetAsideLabel(String reason);

  /// No description provided for @deleteXrayTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this test X-ray?'**
  String get deleteXrayTitle;

  /// No description provided for @reviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Check the answers. Tap Edit to change a section.'**
  String get reviewIntro;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @missingTag.
  ///
  /// In en, this message translates to:
  /// **'✕ Missing'**
  String get missingTag;

  /// No description provided for @notAnsweredValue.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get notAnsweredValue;

  /// No description provided for @reviewNoCough.
  ///
  /// In en, this message translates to:
  /// **'✕ No accepted cough recording yet'**
  String get reviewNoCough;

  /// No description provided for @reviewCough.
  ///
  /// In en, this message translates to:
  /// **'{file} · {count} coughs'**
  String reviewCough(String file, String count);

  /// No description provided for @reviewRecordingsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} recordings in total, all kept'**
  String reviewRecordingsTotal(String count);

  /// No description provided for @reviewXrayFiles.
  ///
  /// In en, this message translates to:
  /// **'{count} X-ray file(s) attached'**
  String reviewXrayFiles(String count);

  /// No description provided for @reviewNoXray.
  ///
  /// In en, this message translates to:
  /// **'✕ No X-ray file attached yet'**
  String get reviewNoXray;

  /// No description provided for @finishVisit.
  ///
  /// In en, this message translates to:
  /// **'Finish visit'**
  String get finishVisit;

  /// No description provided for @finishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish and lock this visit?'**
  String get finishConfirmTitle;

  /// No description provided for @finishConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'After this, the answers cannot be changed here. Later changes will need an amendment with a reason.'**
  String get finishConfirmBody;

  /// No description provided for @backToReview.
  ///
  /// In en, this message translates to:
  /// **'Back to review'**
  String get backToReview;

  /// No description provided for @finishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Visit finished'**
  String get finishedTitle;

  /// No description provided for @finishedBody.
  ///
  /// In en, this message translates to:
  /// **'Everything is saved and the visit is locked.'**
  String get finishedBody;

  /// No description provided for @finishedAt.
  ///
  /// In en, this message translates to:
  /// **'Finished: {time}'**
  String finishedAt(String time);

  /// No description provided for @deleteTestData.
  ///
  /// In en, this message translates to:
  /// **'Delete all test data'**
  String get deleteTestData;

  /// No description provided for @deleteTestDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all test data?'**
  String get deleteTestDataTitle;

  /// No description provided for @deleteTestDataBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes every test participant with their answers, cough recordings and X-rays, and the recorder-test files. It cannot be undone.'**
  String get deleteTestDataBody;

  /// No description provided for @deleteTestDataDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted {visits} test visits and {files} files.'**
  String deleteTestDataDone(String visits, String files);

  /// No description provided for @deleteTestVisitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this test visit?'**
  String get deleteTestVisitTitle;

  /// No description provided for @deleteTestVisitBody.
  ///
  /// In en, this message translates to:
  /// **'Its answers, recordings and X-rays are deleted from the phone for good.'**
  String get deleteTestVisitBody;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @devToolsTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer tools'**
  String get devToolsTitle;

  /// No description provided for @devToolsHint.
  ///
  /// In en, this message translates to:
  /// **'For checking the phone\'s microphone. Recordings made here are not linked to any participant.'**
  String get devToolsHint;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get pickDate;

  /// No description provided for @noIdentifiersInText.
  ///
  /// In en, this message translates to:
  /// **'Do not write names, phone numbers or addresses here.'**
  String get noIdentifiersInText;

  /// No description provided for @homeRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get homeRecords;

  /// No description provided for @recordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get recordsTitle;

  /// No description provided for @recordsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by study ID or dataset ID'**
  String get recordsSearchHint;

  /// No description provided for @recordsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recordsFilterAll;

  /// No description provided for @recordStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get recordStatusInProgress;

  /// No description provided for @recordStatusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get recordStatusFinished;

  /// No description provided for @recordStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get recordStatusEnded;

  /// No description provided for @recordStatusExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded'**
  String get recordStatusExcluded;

  /// No description provided for @recordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String recordsCount(String count);

  /// No description provided for @recordsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No records yet. Start a new participant from Home.'**
  String get recordsEmpty;

  /// No description provided for @recordsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No records match. Check the study ID or the filter.'**
  String get recordsNoMatch;

  /// No description provided for @badgeTest.
  ///
  /// In en, this message translates to:
  /// **'TEST'**
  String get badgeTest;

  /// No description provided for @recordCoughOk.
  ///
  /// In en, this message translates to:
  /// **'✓ Cough recording'**
  String get recordCoughOk;

  /// No description provided for @recordCoughFlagged.
  ///
  /// In en, this message translates to:
  /// **'⚠ Cough recording (flagged)'**
  String get recordCoughFlagged;

  /// No description provided for @recordCoughNone.
  ///
  /// In en, this message translates to:
  /// **'No cough recording'**
  String get recordCoughNone;

  /// No description provided for @recordXrayCount.
  ///
  /// In en, this message translates to:
  /// **'X-ray files: {count}'**
  String recordXrayCount(String count);

  /// No description provided for @recordAmendedCount.
  ///
  /// In en, this message translates to:
  /// **'Changed after finishing: {count}'**
  String recordAmendedCount(String count);

  /// No description provided for @recordStarted.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String recordStarted(String time);

  /// No description provided for @recordEndedNoConsent.
  ///
  /// In en, this message translates to:
  /// **'Ended: no written consent'**
  String get recordEndedNoConsent;

  /// No description provided for @recordEndedOther.
  ///
  /// In en, this message translates to:
  /// **'Ended: {reason}'**
  String recordEndedOther(String reason);

  /// No description provided for @recordContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue this visit'**
  String get recordContinue;

  /// No description provided for @recordAmendHint.
  ///
  /// In en, this message translates to:
  /// **'To change an answer, tap Amend on its section. Every change is kept in the change history with its reason.'**
  String get recordAmendHint;

  /// No description provided for @recordDetailsLine.
  ///
  /// In en, this message translates to:
  /// **'Entered by {operator} on {device} · form {version}'**
  String recordDetailsLine(String operator, String device, String version);

  /// No description provided for @amend.
  ///
  /// In en, this message translates to:
  /// **'Amend'**
  String get amend;

  /// No description provided for @amendReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you changing this finished visit?'**
  String get amendReasonTitle;

  /// No description provided for @amendReasonEntryMistake.
  ///
  /// In en, this message translates to:
  /// **'A wrong answer was entered'**
  String get amendReasonEntryMistake;

  /// No description provided for @amendReasonNewInformation.
  ///
  /// In en, this message translates to:
  /// **'The participant or family gave new information'**
  String get amendReasonNewInformation;

  /// No description provided for @amendReasonCheckedRecords.
  ///
  /// In en, this message translates to:
  /// **'Corrected from hospital records or by the doctor'**
  String get amendReasonCheckedRecords;

  /// No description provided for @amendReasonRecordingNeeded.
  ///
  /// In en, this message translates to:
  /// **'A new cough recording or X-ray is needed'**
  String get amendReasonRecordingNeeded;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other reason'**
  String get reasonOther;

  /// No description provided for @amendTitle.
  ///
  /// In en, this message translates to:
  /// **'Amend: {studyId}'**
  String amendTitle(String studyId);

  /// No description provided for @amendReasonLine.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String amendReasonLine(String reason);

  /// No description provided for @amendIntro.
  ///
  /// In en, this message translates to:
  /// **'Change what is needed, then tap Save changes. The old answers stay in the change history.'**
  String get amendIntro;

  /// No description provided for @amendSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get amendSave;

  /// No description provided for @amendDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get amendDone;

  /// No description provided for @amendConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Save these changes?'**
  String get amendConfirmTitle;

  /// No description provided for @amendConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The old values stay in the change history.'**
  String get amendConfirmBody;

  /// No description provided for @amendOtherSteps.
  ///
  /// In en, this message translates to:
  /// **'After this change, these sections will need answers: {steps}'**
  String amendOtherSteps(String steps);

  /// No description provided for @amendDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard your changes?'**
  String get amendDiscardTitle;

  /// No description provided for @amendDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The changes made on this screen will not be saved.'**
  String get amendDiscardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @amendSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get amendSaved;

  /// No description provided for @amendNoReason.
  ///
  /// In en, this message translates to:
  /// **'Open this from the record and choose a reason first.'**
  String get amendNoReason;

  /// No description provided for @excludeParticipant.
  ///
  /// In en, this message translates to:
  /// **'Exclude from the dataset'**
  String get excludeParticipant;

  /// No description provided for @excludeReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why should this participant be excluded?'**
  String get excludeReasonTitle;

  /// No description provided for @excludeReasonConsentWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'The participant withdrew consent'**
  String get excludeReasonConsentWithdrawn;

  /// No description provided for @excludeReasonNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Not eligible, or wrong study group'**
  String get excludeReasonNotEligible;

  /// No description provided for @excludeReasonDuplicate.
  ///
  /// In en, this message translates to:
  /// **'The same person was entered twice'**
  String get excludeReasonDuplicate;

  /// No description provided for @excludeReasonDataProblem.
  ///
  /// In en, this message translates to:
  /// **'Serious problem with the data'**
  String get excludeReasonDataProblem;

  /// No description provided for @excludeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exclude {studyId}?'**
  String excludeConfirmTitle(String studyId);

  /// No description provided for @excludeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is deleted. The participant stays on the phone, marked as excluded, and is marked in the export. You can include them again later.'**
  String get excludeConfirmBody;

  /// No description provided for @exclude.
  ///
  /// In en, this message translates to:
  /// **'Exclude'**
  String get exclude;

  /// No description provided for @excludedBanner.
  ///
  /// In en, this message translates to:
  /// **'Excluded from the dataset: {reason}'**
  String excludedBanner(String reason);

  /// No description provided for @excludedOn.
  ///
  /// In en, this message translates to:
  /// **'Excluded {time} by {operator}'**
  String excludedOn(String time, String operator);

  /// No description provided for @includeParticipant.
  ///
  /// In en, this message translates to:
  /// **'Include in the dataset again'**
  String get includeParticipant;

  /// No description provided for @includeReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why should this participant be included again?'**
  String get includeReasonTitle;

  /// No description provided for @includeReasonMistake.
  ///
  /// In en, this message translates to:
  /// **'Excluded by mistake'**
  String get includeReasonMistake;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes since the visit was finished.'**
  String get historyEmpty;

  /// No description provided for @historyAnswer.
  ///
  /// In en, this message translates to:
  /// **'{label}: {before} → {after}'**
  String historyAnswer(String label, String before, String after);

  /// No description provided for @historyIdentifier.
  ///
  /// In en, this message translates to:
  /// **'{label}: changed (protected, not shown)'**
  String historyIdentifier(String label);

  /// No description provided for @historyExcluded.
  ///
  /// In en, this message translates to:
  /// **'Excluded from the dataset'**
  String get historyExcluded;

  /// No description provided for @historyIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included in the dataset again'**
  String get historyIncluded;

  /// No description provided for @historyRecordingAdded.
  ///
  /// In en, this message translates to:
  /// **'New recording: {file}'**
  String historyRecordingAdded(String file);

  /// No description provided for @historyRecordingStatus.
  ///
  /// In en, this message translates to:
  /// **'{file}: {before} → {after}'**
  String historyRecordingStatus(String file, String before, String after);

  /// No description provided for @historyXrayAdded.
  ///
  /// In en, this message translates to:
  /// **'X-ray file added: {file}'**
  String historyXrayAdded(String file);

  /// No description provided for @historyXraySetAside.
  ///
  /// In en, this message translates to:
  /// **'X-ray file set aside: {file}'**
  String historyXraySetAside(String file);

  /// No description provided for @historyMeta.
  ///
  /// In en, this message translates to:
  /// **'{time} · {operator} · {reason}'**
  String historyMeta(String time, String operator, String reason);

  /// No description provided for @historyEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'(empty)'**
  String get historyEmptyValue;

  /// No description provided for @statusSetAside.
  ///
  /// In en, this message translates to:
  /// **'Set aside'**
  String get statusSetAside;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'✕ This could not be saved. Please tell the developer. ({error})'**
  String saveError(String error);

  /// No description provided for @reasonFirstEntry.
  ///
  /// In en, this message translates to:
  /// **'First entry'**
  String get reasonFirstEntry;

  /// No description provided for @homeLabs.
  ///
  /// In en, this message translates to:
  /// **'Add lab results'**
  String get homeLabs;

  /// No description provided for @homeExport.
  ///
  /// In en, this message translates to:
  /// **'Export dataset'**
  String get homeExport;

  /// No description provided for @homeNotExported.
  ///
  /// In en, this message translates to:
  /// **'Not yet exported'**
  String get homeNotExported;

  /// No description provided for @labPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'Lab results pending'**
  String get labPendingBadge;

  /// No description provided for @labClassifiedLine.
  ///
  /// In en, this message translates to:
  /// **'Final classification: {value}'**
  String labClassifiedLine(String value);

  /// No description provided for @labTestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lab test} other{{count} lab tests}}'**
  String labTestCount(int count);

  /// No description provided for @labOpen.
  ///
  /// In en, this message translates to:
  /// **'Lab results'**
  String get labOpen;

  /// No description provided for @labTestHeading.
  ///
  /// In en, this message translates to:
  /// **'Lab test {number}: {name}'**
  String labTestHeading(String number, String name);

  /// No description provided for @labsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab results'**
  String get labsTitle;

  /// No description provided for @labsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No finished visits yet. Lab results can be added once a visit is finished.'**
  String get labsEmpty;

  /// No description provided for @labsNonePending.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting for lab results. Tap All to see everyone.'**
  String get labsNonePending;

  /// No description provided for @labsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}}'**
  String labsCount(int count);

  /// No description provided for @labAmendReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you changing this?'**
  String get labAmendReasonTitle;

  /// No description provided for @labSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get labSaved;

  /// No description provided for @labSetAsideReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Why should this lab test be set aside?'**
  String get labSetAsideReasonTitle;

  /// No description provided for @labSetAsideTitle.
  ///
  /// In en, this message translates to:
  /// **'Set aside lab test {number}?'**
  String labSetAsideTitle(String number);

  /// No description provided for @labSetAsideBody.
  ///
  /// In en, this message translates to:
  /// **'It stays on the phone, marked as set aside, with your reason. It is no longer used as a result.'**
  String get labSetAsideBody;

  /// No description provided for @labNeedsFinishedVisit.
  ///
  /// In en, this message translates to:
  /// **'Lab results can be added only after the participant\'s visit is finished.'**
  String get labNeedsFinishedVisit;

  /// No description provided for @labOpenRecord.
  ///
  /// In en, this message translates to:
  /// **'Open the visit record'**
  String get labOpenRecord;

  /// No description provided for @labClassificationTitle.
  ///
  /// In en, this message translates to:
  /// **'X-ray reading and final classification'**
  String get labClassificationTitle;

  /// No description provided for @labNoClassification.
  ///
  /// In en, this message translates to:
  /// **'No final classification yet. The lab results stay pending until it is entered.'**
  String get labNoClassification;

  /// No description provided for @labEnterClassification.
  ///
  /// In en, this message translates to:
  /// **'Enter X-ray reading and final classification'**
  String get labEnterClassification;

  /// No description provided for @labEnteredBy.
  ///
  /// In en, this message translates to:
  /// **'Saved {time} · {operator}'**
  String labEnteredBy(String time, String operator);

  /// No description provided for @labTestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lab tests'**
  String get labTestsTitle;

  /// No description provided for @labHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing entered yet.'**
  String get labHistoryEmpty;

  /// No description provided for @labNotFound.
  ///
  /// In en, this message translates to:
  /// **'This lab entry could not be found. Go back and open it again.'**
  String get labNotFound;

  /// No description provided for @labNewTest.
  ///
  /// In en, this message translates to:
  /// **'New lab test'**
  String get labNewTest;

  /// No description provided for @labReasonWrongParticipant.
  ///
  /// In en, this message translates to:
  /// **'Entered for the wrong participant'**
  String get labReasonWrongParticipant;

  /// No description provided for @labReasonEnteredTwice.
  ///
  /// In en, this message translates to:
  /// **'The same test was entered twice'**
  String get labReasonEnteredTwice;

  /// No description provided for @historyLabAdded.
  ///
  /// In en, this message translates to:
  /// **'Lab test {number} added: {test}'**
  String historyLabAdded(String number, String test);

  /// No description provided for @historyLabAnswer.
  ///
  /// In en, this message translates to:
  /// **'Lab test {number} · {label}: {before} → {after}'**
  String historyLabAnswer(
    String number,
    String label,
    String before,
    String after,
  );

  /// No description provided for @historyLabSetAside.
  ///
  /// In en, this message translates to:
  /// **'Lab test {number} set aside'**
  String historyLabSetAside(String number);

  /// No description provided for @historyClassificationAdded.
  ///
  /// In en, this message translates to:
  /// **'Final classification entered: {value}'**
  String historyClassificationAdded(String value);

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export dataset'**
  String get exportTitle;

  /// No description provided for @exportIntro.
  ///
  /// In en, this message translates to:
  /// **'Makes one ZIP file with every finished visit (answers, cough recordings, X-rays and lab results), ready to copy to a computer. Names, phone numbers and hospital numbers are never included. Nothing is deleted from the phone.'**
  String get exportIntro;

  /// No description provided for @exportWhich.
  ///
  /// In en, this message translates to:
  /// **'Which data?'**
  String get exportWhich;

  /// No description provided for @exportStudyData.
  ///
  /// In en, this message translates to:
  /// **'Study data ({count})'**
  String exportStudyData(String count);

  /// No description provided for @exportTestData.
  ///
  /// In en, this message translates to:
  /// **'Test data ({count})'**
  String exportTestData(String count);

  /// No description provided for @exportNoStudyData.
  ///
  /// In en, this message translates to:
  /// **'No study data yet: everything on this phone is test data. Choose Test data to try the export.'**
  String get exportNoStudyData;

  /// No description provided for @exportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to export yet: no visit has been finished.'**
  String get exportNothing;

  /// No description provided for @exportWillInclude.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant with a finished visit will be exported.} other{{count} participants with a finished visit will be exported.}}'**
  String exportWillInclude(int count);

  /// No description provided for @exportExcludedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} of them are excluded: they are exported too, marked as excluded.'**
  String exportExcludedNote(String count);

  /// No description provided for @exportUnfinishedNote.
  ///
  /// In en, this message translates to:
  /// **'{count} unfinished visits are not included.'**
  String exportUnfinishedNote(String count);

  /// No description provided for @exportTestNote.
  ///
  /// In en, this message translates to:
  /// **'Test data goes into a separate file whose name starts with TEST_.'**
  String get exportTestNote;

  /// No description provided for @exportIncludeXray.
  ///
  /// In en, this message translates to:
  /// **'Include X-ray files'**
  String get exportIncludeXray;

  /// No description provided for @exportXrayWarning.
  ///
  /// In en, this message translates to:
  /// **'X-ray files may show the patient\'s name. They are marked \"may contain identifiers\" in the export.'**
  String get exportXrayWarning;

  /// No description provided for @exportCreate.
  ///
  /// In en, this message translates to:
  /// **'Create export file'**
  String get exportCreate;

  /// No description provided for @exportWorking.
  ///
  /// In en, this message translates to:
  /// **'Creating the export file… Please keep the app open.'**
  String get exportWorking;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Export file ready'**
  String get exportDone;

  /// No description provided for @exportSummaryLine.
  ///
  /// In en, this message translates to:
  /// **'{participants} participants · {files} files · {size}'**
  String exportSummaryLine(String participants, String files, String size);

  /// No description provided for @exportAudioWithheld.
  ///
  /// In en, this message translates to:
  /// **'{count} participants did not agree to storing audio: their recordings were left out.'**
  String exportAudioWithheld(String count);

  /// No description provided for @exportProblems.
  ///
  /// In en, this message translates to:
  /// **'{count} problems found (also listed in export_info.json):'**
  String exportProblems(String count);

  /// No description provided for @exportProblemMissing.
  ///
  /// In en, this message translates to:
  /// **'File missing on the phone: {file}'**
  String exportProblemMissing(String file);

  /// No description provided for @exportProblemChecksum.
  ///
  /// In en, this message translates to:
  /// **'File changed since it was saved (checksum differs): {file}'**
  String exportProblemChecksum(String file);

  /// No description provided for @exportSaveDownloads.
  ///
  /// In en, this message translates to:
  /// **'Save to Downloads (for USB)'**
  String get exportSaveDownloads;

  /// No description provided for @exportSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved: {path}'**
  String exportSavedTo(String path);

  /// No description provided for @exportUsbHint.
  ///
  /// In en, this message translates to:
  /// **'To copy to a computer by USB: tap Save to Downloads, connect the phone, and open the Download/AI4TB folder. Or tap Share to send it.'**
  String get exportUsbHint;

  /// No description provided for @exportShareHint.
  ///
  /// In en, this message translates to:
  /// **'Tap Share and choose Files or Drive to save it, or send it to a computer.'**
  String get exportShareHint;

  /// No description provided for @exportHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Earlier exports'**
  String get exportHistoryTitle;

  /// No description provided for @exportHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exports made yet.'**
  String get exportHistoryEmpty;

  /// No description provided for @exportHistoryLine.
  ///
  /// In en, this message translates to:
  /// **'{count} participants · {size} · by {operator}'**
  String exportHistoryLine(String count, String size, String operator);

  /// No description provided for @exportHadProblems.
  ///
  /// In en, this message translates to:
  /// **'Problems were found in this export'**
  String get exportHadProblems;

  /// No description provided for @exportFileGone.
  ///
  /// In en, this message translates to:
  /// **'The file is no longer on the phone.'**
  String get exportFileGone;

  /// No description provided for @devStyleGallery.
  ///
  /// In en, this message translates to:
  /// **'Style gallery'**
  String get devStyleGallery;

  /// No description provided for @styleTabPictures.
  ///
  /// In en, this message translates to:
  /// **'Pictures'**
  String get styleTabPictures;

  /// No description provided for @styleTabMovements.
  ///
  /// In en, this message translates to:
  /// **'Movements'**
  String get styleTabMovements;

  /// No description provided for @styleTabLook.
  ///
  /// In en, this message translates to:
  /// **'Colours & text'**
  String get styleTabLook;

  /// No description provided for @styleTabControls.
  ///
  /// In en, this message translates to:
  /// **'Buttons & icons'**
  String get styleTabControls;

  /// No description provided for @stylePicturesHint.
  ///
  /// In en, this message translates to:
  /// **'These pictures will be used in the visit, cough and X-ray screens. Tap a picture to play it again.'**
  String get stylePicturesHint;

  /// No description provided for @styleAnimationsOff.
  ///
  /// In en, this message translates to:
  /// **'Animations are switched off on this phone (Remove animations), so everything is shown in its final position.'**
  String get styleAnimationsOff;

  /// No description provided for @stylePlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get stylePlayAgain;

  /// No description provided for @picCoughSit.
  ///
  /// In en, this message translates to:
  /// **'Cough guide 1 · Sit upright, mask off'**
  String get picCoughSit;

  /// No description provided for @picCoughPhone.
  ///
  /// In en, this message translates to:
  /// **'Cough guide 2 · Phone one hand-span (15–20 cm) from the mouth, microphone end toward the mouth'**
  String get picCoughPhone;

  /// No description provided for @picCoughQuiet.
  ///
  /// In en, this message translates to:
  /// **'Cough guide 3 · Make the room quiet: no fan, no talking, no TV'**
  String get picCoughQuiet;

  /// No description provided for @picCoughStrong.
  ///
  /// In en, this message translates to:
  /// **'Cough guide 4 · Cough strongly toward the phone, 5 times'**
  String get picCoughStrong;

  /// No description provided for @picTooLoud.
  ///
  /// In en, this message translates to:
  /// **'Result · Too loud: hold the phone a little further away'**
  String get picTooLoud;

  /// No description provided for @picTooQuiet.
  ///
  /// In en, this message translates to:
  /// **'Result · Too quiet: bring the phone closer'**
  String get picTooQuiet;

  /// No description provided for @picNoise.
  ///
  /// In en, this message translates to:
  /// **'Result · Noisy background (fan, talking)'**
  String get picNoise;

  /// No description provided for @picSilence.
  ///
  /// In en, this message translates to:
  /// **'Quiet-room sample · Please stay quiet'**
  String get picSilence;

  /// No description provided for @picXrayFile.
  ///
  /// In en, this message translates to:
  /// **'X-ray · Pick the file on the phone'**
  String get picXrayFile;

  /// No description provided for @picWriteId.
  ///
  /// In en, this message translates to:
  /// **'Finish · Write the study ID on the paper form'**
  String get picWriteId;

  /// No description provided for @picHomeStart.
  ///
  /// In en, this message translates to:
  /// **'Home · Start new participant'**
  String get picHomeStart;

  /// No description provided for @picWelcome.
  ///
  /// In en, this message translates to:
  /// **'Setup · Welcome'**
  String get picWelcome;

  /// No description provided for @picCollect.
  ///
  /// In en, this message translates to:
  /// **'PIN screen · Form, cough recording and X-ray'**
  String get picCollect;

  /// No description provided for @styleColours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get styleColours;

  /// No description provided for @styleTextSizes.
  ///
  /// In en, this message translates to:
  /// **'Text sizes'**
  String get styleTextSizes;

  /// No description provided for @styleSampleBody.
  ///
  /// In en, this message translates to:
  /// **'The participant sits upright and takes off the mask.'**
  String get styleSampleBody;

  /// No description provided for @styleSampleSmall.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. Works without internet.'**
  String get styleSampleSmall;

  /// No description provided for @styleButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get styleButtons;

  /// No description provided for @styleChoices.
  ///
  /// In en, this message translates to:
  /// **'Choices'**
  String get styleChoices;

  /// No description provided for @styleIcons.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get styleIcons;

  /// No description provided for @styleNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get styleNotAvailable;

  /// No description provided for @motionRise.
  ///
  /// In en, this message translates to:
  /// **'Cards appearing'**
  String get motionRise;

  /// No description provided for @motionPop.
  ///
  /// In en, this message translates to:
  /// **'Choosing an answer'**
  String get motionPop;

  /// No description provided for @motionOpen.
  ///
  /// In en, this message translates to:
  /// **'A follow-up question opens'**
  String get motionOpen;

  /// No description provided for @motionShake.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get motionShake;

  /// No description provided for @motionGlow.
  ///
  /// In en, this message translates to:
  /// **'A missing answer glows'**
  String get motionGlow;

  /// No description provided for @motionTick.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get motionTick;

  /// No description provided for @motionCountUp.
  ///
  /// In en, this message translates to:
  /// **'Numbers count up'**
  String get motionCountUp;

  /// No description provided for @motionPage.
  ///
  /// In en, this message translates to:
  /// **'Moving between steps'**
  String get motionPage;

  /// No description provided for @motionBreathe.
  ///
  /// In en, this message translates to:
  /// **'Record button waiting'**
  String get motionBreathe;

  /// No description provided for @styleTryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get styleTryIt;

  /// No description provided for @styleSampleCard.
  ///
  /// In en, this message translates to:
  /// **'Sample card {n}'**
  String styleSampleCard(String n);

  /// No description provided for @styleShowFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Show the follow-up question'**
  String get styleShowFollowUp;

  /// No description provided for @styleFollowUpSample.
  ///
  /// In en, this message translates to:
  /// **'For how many days?'**
  String get styleFollowUpSample;

  /// No description provided for @styleMissingSample.
  ///
  /// In en, this message translates to:
  /// **'This question still needs an answer.'**
  String get styleMissingSample;

  /// No description provided for @styleStepSample.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String styleStepSample(String n);

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get roleWorker;

  /// No description provided for @siteHub.
  ///
  /// In en, this message translates to:
  /// **'Hub · Perundurai'**
  String get siteHub;

  /// No description provided for @siteOty.
  ///
  /// In en, this message translates to:
  /// **'Ooty · GMCH'**
  String get siteOty;

  /// No description provided for @siteChn.
  ///
  /// In en, this message translates to:
  /// **'Chennai · RGGGH'**
  String get siteChn;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @pinDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get pinDelete;

  /// No description provided for @pinDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} digits entered'**
  String pinDigitsEntered(String count, String total);

  /// No description provided for @pinChooseNew.
  ///
  /// In en, this message translates to:
  /// **'Choose a {length}-digit PIN'**
  String pinChooseNew(String length);

  /// No description provided for @pinRepeat.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get pinRepeat;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two PINs were different. Please start again.'**
  String get pinMismatch;

  /// No description provided for @pinCurrent.
  ///
  /// In en, this message translates to:
  /// **'Enter your current PIN'**
  String get pinCurrent;

  /// No description provided for @pinChangeOwn.
  ///
  /// In en, this message translates to:
  /// **'Change my PIN'**
  String get pinChangeOwn;

  /// No description provided for @pinSaved.
  ///
  /// In en, this message translates to:
  /// **'✓ The new PIN is saved.'**
  String get pinSaved;

  /// No description provided for @loginEnterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter your {length}-digit PIN'**
  String loginEnterPin(String length);

  /// No description provided for @loginChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get loginChecking;

  /// No description provided for @loginWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN · {tries} tries left'**
  String loginWrongPin(String tries);

  /// No description provided for @loginLockedFor.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong PINs. Try again in {time}.'**
  String loginLockedFor(String time);

  /// No description provided for @loginForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN?'**
  String get loginForgot;

  /// No description provided for @recoveryEnter.
  ///
  /// In en, this message translates to:
  /// **'Type the recovery code from the study file (12 letters and numbers).'**
  String get recoveryEnter;

  /// No description provided for @recoveryCheck.
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get recoveryCheck;

  /// No description provided for @recoveryWrong.
  ///
  /// In en, this message translates to:
  /// **'That is not the recovery code · {tries} tries left'**
  String recoveryWrong(String tries);

  /// No description provided for @recoveryLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong tries. Please wait a few minutes and try again.'**
  String get recoveryLocked;

  /// No description provided for @recoveryNewCode.
  ///
  /// In en, this message translates to:
  /// **'Your new recovery code. The old one no longer works.'**
  String get recoveryNewCode;

  /// No description provided for @recoveryCodeExplain.
  ///
  /// In en, this message translates to:
  /// **'Write this code in the study file now. It is shown only once. It is the only way back in if the PIN is forgotten.'**
  String get recoveryCodeExplain;

  /// No description provided for @recoveryCodeWritten.
  ///
  /// In en, this message translates to:
  /// **'I have written it down'**
  String get recoveryCodeWritten;

  /// No description provided for @recoveryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New recovery code'**
  String get recoveryNewTitle;

  /// No description provided for @recoveryRenewExplain.
  ///
  /// In en, this message translates to:
  /// **'If the written recovery code is lost, make a new one. The old one stops working.'**
  String get recoveryRenewExplain;

  /// No description provided for @recoveryRenewConfirm.
  ///
  /// In en, this message translates to:
  /// **'The old recovery code will stop working. Have the study file ready to write the new one.'**
  String get recoveryRenewConfirm;

  /// No description provided for @recoveryRenewAction.
  ///
  /// In en, this message translates to:
  /// **'Make new code'**
  String get recoveryRenewAction;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up this phone'**
  String get setupTitle;

  /// No description provided for @setupStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String setupStepOf(String step, String total);

  /// No description provided for @setupStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// No description provided for @setupFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get setupFinish;

  /// No description provided for @setupWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to AI4TB Collect'**
  String get setupWelcomeTitle;

  /// No description provided for @setupWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Let\'s set up this phone. It takes about 2 minutes. You will need the study file to write down a code.'**
  String get setupWelcomeBody;

  /// No description provided for @setupLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the language'**
  String get setupLanguageTitle;

  /// No description provided for @setupSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Which site is this phone for?'**
  String get setupSiteTitle;

  /// No description provided for @setupSiteBody.
  ///
  /// In en, this message translates to:
  /// **'The site code starts every study ID made on this phone.'**
  String get setupSiteBody;

  /// No description provided for @setupAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get setupAdminTitle;

  /// No description provided for @setupAdminBody.
  ///
  /// In en, this message translates to:
  /// **'Your name is kept as the user of this phone. The app opens with the PIN 0000; you can change it later in Settings.'**
  String get setupAdminBody;

  /// No description provided for @setupDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Register this phone'**
  String get setupDeviceTitle;

  /// No description provided for @setupDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'Give this phone a short name and the study ID numbers it may use. Two phones at the same site must never share numbers.'**
  String get setupDeviceBody;

  /// No description provided for @setupFirstId.
  ///
  /// In en, this message translates to:
  /// **'The first study ID will be {id}.'**
  String setupFirstId(String id);

  /// No description provided for @setupRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get setupRecoveryTitle;

  /// No description provided for @setupTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test mode is ON'**
  String get setupTestTitle;

  /// No description provided for @setupTestBody.
  ///
  /// In en, this message translates to:
  /// **'The forms are still drafts, so everything entered now is marked TEST and kept out of normal exports. Turn test mode off in Settings when the study starts.'**
  String get setupTestBody;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personName;

  /// No description provided for @deviceIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceIdLabel;

  /// No description provided for @deviceIdHelp.
  ///
  /// In en, this message translates to:
  /// **'2–20 letters, numbers or dashes, e.g. HUB-01'**
  String get deviceIdHelp;

  /// No description provided for @studyIdRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Study ID numbers for this phone'**
  String get studyIdRangeLabel;

  /// No description provided for @studyIdRangeHelp.
  ///
  /// In en, this message translates to:
  /// **'From and to: 1 to 9999. Ask the coordinator which numbers this phone may use.'**
  String get studyIdRangeHelp;

  /// No description provided for @rangeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get rangeFrom;

  /// No description provided for @rangeTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get rangeTo;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get settingsPhone;

  /// No description provided for @settingsTestMode.
  ///
  /// In en, this message translates to:
  /// **'Test mode'**
  String get settingsTestMode;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get settingSite;

  /// No description provided for @settingRangeFirst.
  ///
  /// In en, this message translates to:
  /// **'First study ID number'**
  String get settingRangeFirst;

  /// No description provided for @settingRangeLast.
  ///
  /// In en, this message translates to:
  /// **'Last study ID number'**
  String get settingRangeLast;

  /// No description provided for @settingNextStudyId.
  ///
  /// In en, this message translates to:
  /// **'Next real study ID'**
  String get settingNextStudyId;

  /// No description provided for @settingRangeFull.
  ///
  /// In en, this message translates to:
  /// **'None left: give this phone new numbers'**
  String get settingRangeFull;

  /// No description provided for @settingSaved.
  ///
  /// In en, this message translates to:
  /// **'✓ Saved.'**
  String get settingSaved;

  /// No description provided for @settingSiteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the site to {site}?'**
  String settingSiteConfirmTitle(String site);

  /// No description provided for @settingSiteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'New participants will get study IDs starting with the new site code. Participants already entered keep their IDs.'**
  String get settingSiteConfirmBody;

  /// No description provided for @testModeBanner.
  ///
  /// In en, this message translates to:
  /// **'TEST MODE · entries are practice data'**
  String get testModeBanner;

  /// No description provided for @testModeIsOn.
  ///
  /// In en, this message translates to:
  /// **'Test mode is on'**
  String get testModeIsOn;

  /// No description provided for @testModeIsOff.
  ///
  /// In en, this message translates to:
  /// **'Test mode is off: entries are real participant data'**
  String get testModeIsOff;

  /// No description provided for @testModeExplain.
  ///
  /// In en, this message translates to:
  /// **'In test mode, new participants get TEST- study IDs and are kept out of normal exports.'**
  String get testModeExplain;

  /// No description provided for @testModeOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn test mode on?'**
  String get testModeOnTitle;

  /// No description provided for @testModeOnBody.
  ///
  /// In en, this message translates to:
  /// **'New entries will be practice data (TEST- study IDs) and kept out of normal exports.'**
  String get testModeOnBody;

  /// No description provided for @testModeTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get testModeTurnOn;

  /// No description provided for @testModeOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn test mode off?'**
  String get testModeOffTitle;

  /// No description provided for @testModeOffBody.
  ///
  /// In en, this message translates to:
  /// **'From now on, entries are real participant data. Only do this when the study has started and the forms are final.'**
  String get testModeOffBody;

  /// No description provided for @testModeTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get testModeTurnOff;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityTitle;

  /// No description provided for @activityPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get activityPeople;

  /// No description provided for @activitySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get activitySettings;

  /// No description provided for @activityParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get activityParticipants;

  /// No description provided for @activityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet.'**
  String get activityEmpty;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String durationMinutes(String n);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{n} s'**
  String durationSeconds(String n);

  /// No description provided for @historyMetaNoReason.
  ///
  /// In en, this message translates to:
  /// **'{time} · {operator}'**
  String historyMetaNoReason(String time, String operator);

  /// No description provided for @historyLogin.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get historyLogin;

  /// No description provided for @historyLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get historyLoginFailed;

  /// No description provided for @historyRecoveryFailed.
  ///
  /// In en, this message translates to:
  /// **'Wrong recovery code'**
  String get historyRecoveryFailed;

  /// No description provided for @historyLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Sign-in blocked for {time} after wrong tries'**
  String historyLockedOut(String time);

  /// No description provided for @historyAutoLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked automatically'**
  String get historyAutoLocked;

  /// No description provided for @historySwitched.
  ///
  /// In en, this message translates to:
  /// **'Took over from {from}'**
  String historySwitched(String from);

  /// No description provided for @historyWorkerAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name} ({id}, {role})'**
  String historyWorkerAdded(String name, String id, String role);

  /// No description provided for @historyWorkerDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Deactivated {name} ({id})'**
  String historyWorkerDeactivated(String name, String id);

  /// No description provided for @historyPinReset.
  ///
  /// In en, this message translates to:
  /// **'Reset the PIN of {name} ({id})'**
  String historyPinReset(String name, String id);

  /// No description provided for @historyPinChanged.
  ///
  /// In en, this message translates to:
  /// **'New PIN for {id}'**
  String historyPinChanged(String id);

  /// No description provided for @historyRecoveryUsed.
  ///
  /// In en, this message translates to:
  /// **'Used the recovery code'**
  String get historyRecoveryUsed;

  /// No description provided for @historyRecoveryRenewed.
  ///
  /// In en, this message translates to:
  /// **'Made a new recovery code'**
  String get historyRecoveryRenewed;

  /// No description provided for @historyTestModeOn.
  ///
  /// In en, this message translates to:
  /// **'Test mode turned on'**
  String get historyTestModeOn;

  /// No description provided for @historyTestModeOff.
  ///
  /// In en, this message translates to:
  /// **'Test mode turned off: entries are now real data'**
  String get historyTestModeOff;

  /// No description provided for @historyTestDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted all test data ({visits} visits, {files} files)'**
  String historyTestDataDeleted(String visits, String files);

  /// No description provided for @historyDeviceRegistered.
  ///
  /// In en, this message translates to:
  /// **'Phone registered as {device} ({detail})'**
  String historyDeviceRegistered(String device, String detail);

  /// No description provided for @historyExportCreated.
  ///
  /// In en, this message translates to:
  /// **'Export file {file} ({count} participants)'**
  String historyExportCreated(String file, String count);

  /// No description provided for @startupFailed.
  ///
  /// In en, this message translates to:
  /// **'The app could not open its data. Nothing has been deleted. Please tell the developer and show this message:'**
  String get startupFailed;

  /// No description provided for @autoLockNote.
  ///
  /// In en, this message translates to:
  /// **'The app locks itself after 5 minutes without a touch, and when you come back after 1 minute or more in another app. It never locks during a recording.'**
  String get autoLockNote;

  /// No description provided for @guideHeading.
  ///
  /// In en, this message translates to:
  /// **'How to record'**
  String get guideHeading;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip guide'**
  String get guideSkip;

  /// No description provided for @guideSeeAgain.
  ///
  /// In en, this message translates to:
  /// **'See the guide again'**
  String get guideSeeAgain;

  /// No description provided for @guideStepOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String guideStepOf(String n, String total);

  /// No description provided for @guidePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous picture'**
  String get guidePrevious;

  /// No description provided for @guideNextPicture.
  ///
  /// In en, this message translates to:
  /// **'Next picture'**
  String get guideNextPicture;

  /// No description provided for @guidePlaysItself.
  ///
  /// In en, this message translates to:
  /// **'Plays by itself'**
  String get guidePlaysItself;

  /// No description provided for @guideShowParticipant.
  ///
  /// In en, this message translates to:
  /// **'Show to participant'**
  String get guideShowParticipant;

  /// No description provided for @guideBackToWorker.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get guideBackToWorker;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'I\'ve explained it · Next'**
  String get guideDone;

  /// No description provided for @guideTitle1.
  ///
  /// In en, this message translates to:
  /// **'Sit upright, mask off'**
  String get guideTitle1;

  /// No description provided for @guideLine1.
  ///
  /// In en, this message translates to:
  /// **'The participant sits straight on a chair and takes off the mask.'**
  String get guideLine1;

  /// No description provided for @guideSay1.
  ///
  /// In en, this message translates to:
  /// **'Please sit up straight and take off your mask.'**
  String get guideSay1;

  /// No description provided for @guideTitle2.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone one hand-span away'**
  String get guideTitle2;

  /// No description provided for @guideLine2.
  ///
  /// In en, this message translates to:
  /// **'15–20 cm from the mouth. The bottom of the phone (the microphone) points at the mouth.'**
  String get guideLine2;

  /// No description provided for @guideSay2.
  ///
  /// In en, this message translates to:
  /// **'The phone will be held one hand-span from your mouth.'**
  String get guideSay2;

  /// No description provided for @guideTitle3.
  ///
  /// In en, this message translates to:
  /// **'Make the room quiet'**
  String get guideTitle3;

  /// No description provided for @guideLine3.
  ///
  /// In en, this message translates to:
  /// **'Fan and AC off if possible. No talking, no TV, no phones ringing.'**
  String get guideLine3;

  /// No description provided for @guideSay3.
  ///
  /// In en, this message translates to:
  /// **'Please stay quiet. Nobody should talk.'**
  String get guideSay3;

  /// No description provided for @guideTitle4.
  ///
  /// In en, this message translates to:
  /// **'Cough strongly, 5 times'**
  String get guideTitle4;

  /// No description provided for @guideLine4.
  ///
  /// In en, this message translates to:
  /// **'Take a deep breath and cough 5 times toward the phone. Recording stops after 10 seconds.'**
  String get guideLine4;

  /// No description provided for @guideSay4.
  ///
  /// In en, this message translates to:
  /// **'Take a deep breath and cough strongly, 5 times.'**
  String get guideSay4;

  /// No description provided for @coughBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get coughBeforeStart;

  /// No description provided for @coughTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get coughTapToStart;

  /// No description provided for @coughTapExplain.
  ///
  /// In en, this message translates to:
  /// **'First {ambient} seconds of silence, then {cough} seconds for the coughs'**
  String coughTapExplain(String ambient, String cough);

  /// No description provided for @coughStayQuiet.
  ///
  /// In en, this message translates to:
  /// **'Please stay quiet'**
  String get coughStayQuiet;

  /// No description provided for @coughStayQuietHint.
  ///
  /// In en, this message translates to:
  /// **'Recording the room\'s background sound'**
  String get coughStayQuietHint;

  /// No description provided for @coughRecordingNow.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get coughRecordingNow;

  /// No description provided for @coughAskFive.
  ///
  /// In en, this message translates to:
  /// **'Ask for 5 strong coughs'**
  String get coughAskFive;

  /// No description provided for @coughStopEarly.
  ///
  /// In en, this message translates to:
  /// **'Stop early'**
  String get coughStopEarly;

  /// No description provided for @coughChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the recording…'**
  String get coughChecking;

  /// No description provided for @secondsWord.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get secondsWord;

  /// No description provided for @verdictGood.
  ///
  /// In en, this message translates to:
  /// **'GOOD'**
  String get verdictGood;

  /// No description provided for @verdictCheck.
  ///
  /// In en, this message translates to:
  /// **'CHECK'**
  String get verdictCheck;

  /// No description provided for @verdictRetry.
  ///
  /// In en, this message translates to:
  /// **'RETRY'**
  String get verdictRetry;

  /// No description provided for @resGoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Good recording'**
  String get resGoodTitle;

  /// No description provided for @resGoodMsg.
  ///
  /// In en, this message translates to:
  /// **'Listen once if you like, then keep it.'**
  String get resGoodMsg;

  /// No description provided for @resLoudTitle.
  ///
  /// In en, this message translates to:
  /// **'Too loud'**
  String get resLoudTitle;

  /// No description provided for @resLoudMsg.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone a little further away and record again.'**
  String get resLoudMsg;

  /// No description provided for @resQuietTitle.
  ///
  /// In en, this message translates to:
  /// **'Too quiet'**
  String get resQuietTitle;

  /// No description provided for @resQuietMsg.
  ///
  /// In en, this message translates to:
  /// **'Bring the phone closer, or ask for stronger coughs, and record again.'**
  String get resQuietMsg;

  /// No description provided for @resFewTitle.
  ///
  /// In en, this message translates to:
  /// **'Not enough coughs'**
  String get resFewTitle;

  /// No description provided for @resFewMsg.
  ///
  /// In en, this message translates to:
  /// **'Ask for 5 strong coughs within the 10 seconds and record again.'**
  String get resFewMsg;

  /// No description provided for @resNoisyTitle.
  ///
  /// In en, this message translates to:
  /// **'Noisy background'**
  String get resNoisyTitle;

  /// No description provided for @resNoisyMsg.
  ///
  /// In en, this message translates to:
  /// **'Turn off the fan and ask people nearby to stop talking. You may keep it, or record again.'**
  String get resNoisyMsg;

  /// No description provided for @resFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording problem'**
  String get resFormatTitle;

  /// No description provided for @resFormatMsg.
  ///
  /// In en, this message translates to:
  /// **'The file is not in the right format. Record again, and tell the developer if this keeps happening.'**
  String get resFormatMsg;

  /// No description provided for @attemptKeptRejected.
  ///
  /// In en, this message translates to:
  /// **'This attempt is kept and marked \"rejected\".'**
  String get attemptKeptRejected;

  /// No description provided for @coughSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Cough recording saved'**
  String get coughSavedTitle;

  /// No description provided for @coughSavedCounts.
  ///
  /// In en, this message translates to:
  /// **'{total} attempts kept · {rejected} marked rejected'**
  String coughSavedCounts(String total, String rejected);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @homeStartHint.
  ///
  /// In en, this message translates to:
  /// **'Consent, questions, cough, X-ray'**
  String get homeStartHint;

  /// No description provided for @exportStepCheck.
  ///
  /// In en, this message translates to:
  /// **'Checking every recording and X-ray against its checksum'**
  String get exportStepCheck;

  /// No description provided for @exportStepPack.
  ///
  /// In en, this message translates to:
  /// **'Packing the files'**
  String get exportStepPack;

  /// No description provided for @exportStepVerify.
  ///
  /// In en, this message translates to:
  /// **'Checking the ZIP file'**
  String get exportStepVerify;

  /// No description provided for @finishWriteId.
  ///
  /// In en, this message translates to:
  /// **'Write this study ID on the paper form now.'**
  String get finishWriteId;

  /// No description provided for @picEmptyUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Empty · No unfinished visits'**
  String get picEmptyUnfinished;

  /// No description provided for @picEmptyRecords.
  ///
  /// In en, this message translates to:
  /// **'Empty · No records yet'**
  String get picEmptyRecords;

  /// No description provided for @picEmptyLabs.
  ///
  /// In en, this message translates to:
  /// **'Empty · No lab results pending'**
  String get picEmptyLabs;

  /// No description provided for @picEmptyExport.
  ///
  /// In en, this message translates to:
  /// **'Empty · Nothing to export'**
  String get picEmptyExport;

  /// No description provided for @picMicOff.
  ///
  /// In en, this message translates to:
  /// **'Permission · Microphone is off'**
  String get picMicOff;

  /// No description provided for @permissionTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get permissionTurnOn;

  /// No description provided for @permissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// No description provided for @homeDataset.
  ///
  /// In en, this message translates to:
  /// **'Dataset'**
  String get homeDataset;

  /// No description provided for @datasetTitle.
  ///
  /// In en, this message translates to:
  /// **'Dataset'**
  String get datasetTitle;

  /// No description provided for @datasetTabSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get datasetTabSummary;

  /// No description provided for @datasetTabTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get datasetTabTable;

  /// No description provided for @datasetIntro.
  ///
  /// In en, this message translates to:
  /// **'Finished visits, exactly as they will go into the export. Names, phone numbers and hospital numbers are never shown here.'**
  String get datasetIntro;

  /// No description provided for @datasetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No finished visits yet. When a visit is finished, it appears here.'**
  String get datasetEmpty;

  /// No description provided for @datasetUnfinishedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unfinished visit is not counted yet.} other{{count} unfinished visits are not counted yet.}}'**
  String datasetUnfinishedNote(int count);

  /// No description provided for @datasetExcludedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 excluded participant is not counted in the summary. They stay in the table and the export, marked.} other{{count} excluded participants are not counted in the summary. They stay in the table and the export, marked.}}'**
  String datasetExcludedNote(int count);

  /// No description provided for @statParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get statParticipants;

  /// No description provided for @statCough.
  ///
  /// In en, this message translates to:
  /// **'With a cough recording'**
  String get statCough;

  /// No description provided for @statXray.
  ///
  /// In en, this message translates to:
  /// **'With a chest X-ray'**
  String get statXray;

  /// No description provided for @statClassified.
  ///
  /// In en, this message translates to:
  /// **'Final classification done'**
  String get statClassified;

  /// No description provided for @statOfTotal.
  ///
  /// In en, this message translates to:
  /// **'of {total} · {percent}%'**
  String statOfTotal(int total, int percent);

  /// No description provided for @countPercent.
  ///
  /// In en, this message translates to:
  /// **'{count} · {percent}%'**
  String countPercent(int count, int percent);

  /// No description provided for @datasetComplete.
  ///
  /// In en, this message translates to:
  /// **'What is complete'**
  String get datasetComplete;

  /// No description provided for @completeCough.
  ///
  /// In en, this message translates to:
  /// **'Cough recording'**
  String get completeCough;

  /// No description provided for @completeCoughFlagged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of them was used with a warning (it did not pass the quality check).} other{{count} of them were used with a warning (they did not pass the quality check).}}'**
  String completeCoughFlagged(int count);

  /// No description provided for @completeNoAudioConsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant did not agree to storing audio.} other{{count} participants did not agree to storing audio.}}'**
  String completeNoAudioConsent(int count);

  /// No description provided for @completeXray.
  ///
  /// In en, this message translates to:
  /// **'Chest X-ray file'**
  String get completeXray;

  /// No description provided for @completeLabTest.
  ///
  /// In en, this message translates to:
  /// **'At least one lab test'**
  String get completeLabTest;

  /// No description provided for @completeClassified.
  ///
  /// In en, this message translates to:
  /// **'Final classification'**
  String get completeClassified;

  /// No description provided for @datasetPerWeek.
  ///
  /// In en, this message translates to:
  /// **'Visits finished per week'**
  String get datasetPerWeek;

  /// No description provided for @datasetPerWeekHint.
  ///
  /// In en, this message translates to:
  /// **'The last 8 weeks. Each column starts on a Monday.'**
  String get datasetPerWeekHint;

  /// No description provided for @datasetThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get datasetThisWeek;

  /// No description provided for @datasetStorage.
  ///
  /// In en, this message translates to:
  /// **'Space used on this phone'**
  String get datasetStorage;

  /// No description provided for @storageRecordings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cough recordings (1 file)} other{Cough recordings ({count} files)}}'**
  String storageRecordings(int count);

  /// No description provided for @storageXrays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{X-ray files (1 file)} other{X-ray files ({count} files)}}'**
  String storageXrays(int count);

  /// No description provided for @storageExports.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Export files (1 file)} other{Export files ({count} files)}}'**
  String storageExports(int count);

  /// No description provided for @storageTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get storageTotal;

  /// No description provided for @storagePerParticipant.
  ///
  /// In en, this message translates to:
  /// **'About {size} of recordings and X-rays per finished participant.'**
  String storagePerParticipant(String size);

  /// No description provided for @datasetGroupMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get datasetGroupMain;

  /// No description provided for @datasetGroupLabs.
  ///
  /// In en, this message translates to:
  /// **'Lab results'**
  String get datasetGroupLabs;

  /// No description provided for @datasetGroupDetails.
  ///
  /// In en, this message translates to:
  /// **'Visit details'**
  String get datasetGroupDetails;

  /// No description provided for @tableStudyId.
  ///
  /// In en, this message translates to:
  /// **'Study ID'**
  String get tableStudyId;

  /// No description provided for @tableRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant · tap a row to open it} other{{count} participants · tap a row to open it}}'**
  String tableRows(int count);

  /// No description provided for @tableKey.
  ///
  /// In en, this message translates to:
  /// **'— = not asked (skipped because of an earlier answer). Tap a column name to sort.'**
  String get tableKey;

  /// No description provided for @colSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get colSite;

  /// No description provided for @colStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get colStarted;

  /// No description provided for @colFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get colFinished;

  /// No description provided for @colWorker.
  ///
  /// In en, this message translates to:
  /// **'Worker'**
  String get colWorker;

  /// No description provided for @colPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get colPhone;

  /// No description provided for @colFormVersion.
  ///
  /// In en, this message translates to:
  /// **'Form version'**
  String get colFormVersion;

  /// No description provided for @colAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get colAppVersion;

  /// No description provided for @colChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes after finishing'**
  String get colChanges;

  /// No description provided for @colExcludedReason.
  ///
  /// In en, this message translates to:
  /// **'Why excluded'**
  String get colExcludedReason;

  /// No description provided for @colCoughStatus.
  ///
  /// In en, this message translates to:
  /// **'Cough recording'**
  String get colCoughStatus;

  /// No description provided for @colCoughQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality check'**
  String get colCoughQuality;

  /// No description provided for @colCoughCount.
  ///
  /// In en, this message translates to:
  /// **'Coughs detected'**
  String get colCoughCount;

  /// No description provided for @colCoughDuration.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get colCoughDuration;

  /// No description provided for @colCoughPeak.
  ///
  /// In en, this message translates to:
  /// **'Loudest point'**
  String get colCoughPeak;

  /// No description provided for @colNoise.
  ///
  /// In en, this message translates to:
  /// **'Background noise'**
  String get colNoise;

  /// No description provided for @colAudioSource.
  ///
  /// In en, this message translates to:
  /// **'Microphone mode'**
  String get colAudioSource;

  /// No description provided for @colRecordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings (all attempts)'**
  String get colRecordings;

  /// No description provided for @colXrayFiles.
  ///
  /// In en, this message translates to:
  /// **'X-ray files'**
  String get colXrayFiles;

  /// No description provided for @colLabTests.
  ///
  /// In en, this message translates to:
  /// **'Lab tests'**
  String get colLabTests;

  /// No description provided for @colLabStatus.
  ///
  /// In en, this message translates to:
  /// **'Lab status'**
  String get colLabStatus;

  /// No description provided for @valueCoughGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get valueCoughGood;

  /// No description provided for @valueCoughFlagged.
  ///
  /// In en, this message translates to:
  /// **'Used with warning'**
  String get valueCoughFlagged;

  /// No description provided for @valueCoughNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get valueCoughNone;

  /// No description provided for @valueLabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get valueLabPending;

  /// No description provided for @valueLabClassified.
  ///
  /// In en, this message translates to:
  /// **'Classified'**
  String get valueLabClassified;

  /// No description provided for @homeUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload to Google Drive'**
  String get homeUpload;

  /// No description provided for @uploadTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload to Google Drive'**
  String get uploadTitle;

  /// No description provided for @uploadIntro.
  ///
  /// In en, this message translates to:
  /// **'Copies the dataset to the project\'s Google Drive, file by file. Only what is new or changed is sent, and every file is checked against Google\'s copy. Nothing is deleted from the phone. Names, phone numbers and hospital numbers are never included.'**
  String get uploadIntro;

  /// No description provided for @uploadAccount.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get uploadAccount;

  /// No description provided for @uploadNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected yet'**
  String get uploadNotConnected;

  /// No description provided for @uploadConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the project\'s Google account. The app can see only the files it uploads, nothing else on that Drive.'**
  String get uploadConnectHint;

  /// No description provided for @uploadConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect Google account'**
  String get uploadConnect;

  /// No description provided for @uploadDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get uploadDisconnect;

  /// No description provided for @uploadDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect the Google account?'**
  String get uploadDisconnectTitle;

  /// No description provided for @uploadDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'{email} will no longer be used on this phone. Nothing is deleted from the phone or from Google Drive. You can connect again later.'**
  String uploadDisconnectBody(String email);

  /// No description provided for @uploadWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get uploadWaitingTitle;

  /// No description provided for @uploadWaiting.
  ///
  /// In en, this message translates to:
  /// **'{files} files · {size}'**
  String uploadWaiting(String files, String size);

  /// No description provided for @uploadWaitingPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No participant changed: only files for the whole dataset.} =1{From 1 new or changed participant.} other{From {count} new or changed participants.}}'**
  String uploadWaitingPeople(int count);

  /// No description provided for @uploadAllDone.
  ///
  /// In en, this message translates to:
  /// **'Everything is uploaded.'**
  String get uploadAllDone;

  /// No description provided for @uploadNever.
  ///
  /// In en, this message translates to:
  /// **'Nothing uploaded from this phone yet.'**
  String get uploadNever;

  /// No description provided for @uploadLast.
  ///
  /// In en, this message translates to:
  /// **'Last upload: {time}'**
  String uploadLast(String time);

  /// No description provided for @uploadFolder.
  ///
  /// In en, this message translates to:
  /// **'Folder on Drive: {folder}'**
  String uploadFolder(String folder);

  /// No description provided for @uploadNow.
  ///
  /// In en, this message translates to:
  /// **'Upload now'**
  String get uploadNow;

  /// No description provided for @uploadNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'Connect the Google account first.'**
  String get uploadNeedsAccount;

  /// No description provided for @uploadNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to upload yet: no visit has been finished.'**
  String get uploadNothing;

  /// No description provided for @uploadMobileData.
  ///
  /// In en, this message translates to:
  /// **'Works on Wi-Fi and on mobile data. A large upload can use a lot of mobile data.'**
  String get uploadMobileData;

  /// No description provided for @uploadChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking what is already on Google Drive…'**
  String get uploadChecking;

  /// No description provided for @uploadWorking.
  ///
  /// In en, this message translates to:
  /// **'Uploading… You can keep using the app, but do not close it.'**
  String get uploadWorking;

  /// No description provided for @uploadProgress.
  ///
  /// In en, this message translates to:
  /// **'File {done} of {total} · {sent} of {size}'**
  String uploadProgress(String done, String total, String sent, String size);

  /// No description provided for @uploadStop.
  ///
  /// In en, this message translates to:
  /// **'Stop after this file'**
  String get uploadStop;

  /// No description provided for @uploadDone.
  ///
  /// In en, this message translates to:
  /// **'Upload finished'**
  String get uploadDone;

  /// No description provided for @uploadDoneLine.
  ///
  /// In en, this message translates to:
  /// **'{sent} new files, {replaced} updated, {same} already there.'**
  String uploadDoneLine(String sent, String replaced, String same);

  /// No description provided for @uploadMoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant moved to another category folder, because the study group was corrected.} other{{count} participants moved to another category folder, because the study group was corrected.}}'**
  String uploadMoved(int count);

  /// No description provided for @uploadVerified.
  ///
  /// In en, this message translates to:
  /// **'Every file sent was checked against Google\'s copy.'**
  String get uploadVerified;

  /// No description provided for @uploadStoppedOffline.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost after {count} files. Tap Upload now to carry on: only what is missing is sent.'**
  String uploadStoppedOffline(String count);

  /// No description provided for @uploadStoppedFull.
  ///
  /// In en, this message translates to:
  /// **'Google Drive is full ({count} files were sent). Make space on the Drive or buy more storage, then upload again.'**
  String uploadStoppedFull(String count);

  /// No description provided for @uploadStoppedSignIn.
  ///
  /// In en, this message translates to:
  /// **'Google needs you to sign in again. Tap Upload now and choose the project account.'**
  String get uploadStoppedSignIn;

  /// No description provided for @uploadStoppedCancelled.
  ///
  /// In en, this message translates to:
  /// **'Stopped after {count} files. Tap Upload now to carry on.'**
  String uploadStoppedCancelled(String count);

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} files could not be uploaded (also listed in export_info.json on Drive):'**
  String uploadFailed(String count);

  /// No description provided for @uploadNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent, please check on the phone:'**
  String get uploadNotSent;

  /// No description provided for @uploadErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to Google Drive. Check the internet and try again.'**
  String get uploadErrorOffline;

  /// No description provided for @uploadErrorFull.
  ///
  /// In en, this message translates to:
  /// **'Google Drive is full. Make space on the Drive or buy more storage, then upload again.'**
  String get uploadErrorFull;

  /// No description provided for @uploadErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled. If you did not cancel it, the Google setup may not be finished: in Google Cloud, Audience must say \"In production\".'**
  String get uploadErrorCancelled;

  /// No description provided for @uploadErrorWrongAccount.
  ///
  /// In en, this message translates to:
  /// **'That is a different Google account ({chosen}). This phone uploads to {expected}. Choose that account, or tap Disconnect first.'**
  String uploadErrorWrongAccount(String chosen, String expected);

  /// No description provided for @uploadErrorSignIn.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in to Google: {detail}'**
  String uploadErrorSignIn(String detail);

  /// No description provided for @historyUpload.
  ///
  /// In en, this message translates to:
  /// **'Uploaded to Google Drive: {count} files sent ({folder})'**
  String historyUpload(String count, String folder);

  /// No description provided for @historyUploadStopped.
  ///
  /// In en, this message translates to:
  /// **'Upload to Google Drive stopped early: {count} files sent ({folder})'**
  String historyUploadStopped(String count, String folder);

  /// No description provided for @historyCloudConnected.
  ///
  /// In en, this message translates to:
  /// **'Google account connected: {email}'**
  String historyCloudConnected(String email);

  /// No description provided for @historyCloudDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Google account disconnected: {email}'**
  String historyCloudDisconnected(String email);

  /// No description provided for @settingUploadXray.
  ///
  /// In en, this message translates to:
  /// **'Upload X-ray files'**
  String get settingUploadXray;

  /// No description provided for @typeItAgain.
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get typeItAgain;

  /// No description provided for @entriesDontMatch.
  ///
  /// In en, this message translates to:
  /// **'✕ The two entries are not the same. Please check.'**
  String get entriesDontMatch;

  /// No description provided for @problemIdCharacters.
  ///
  /// In en, this message translates to:
  /// **'✕ Only letters, numbers, / and -'**
  String get problemIdCharacters;

  /// No description provided for @hospitalIdLine.
  ///
  /// In en, this message translates to:
  /// **'Hospital ID: {id}'**
  String hospitalIdLine(String id);

  /// No description provided for @alreadyRegisteredTitle.
  ///
  /// In en, this message translates to:
  /// **'Already in the study'**
  String get alreadyRegisteredTitle;

  /// No description provided for @alreadyRegisteredBody.
  ///
  /// In en, this message translates to:
  /// **'This patient is already in the study as {studyId}. Open that record?'**
  String alreadyRegisteredBody(String studyId);

  /// No description provided for @alreadyRegisteredCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the number'**
  String get alreadyRegisteredCheck;

  /// No description provided for @alreadyRegisteredOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {studyId}'**
  String alreadyRegisteredOpen(String studyId);

  /// No description provided for @workingAt.
  ///
  /// In en, this message translates to:
  /// **'Working at'**
  String get workingAt;

  /// No description provided for @workingAtPick.
  ///
  /// In en, this message translates to:
  /// **'Which hospital are you working at?'**
  String get workingAtPick;

  /// No description provided for @visitSiteQuestion.
  ///
  /// In en, this message translates to:
  /// **'This patient is at {site} ({code}). Right?'**
  String visitSiteQuestion(String site, String code);

  /// No description provided for @visitSiteChange.
  ///
  /// In en, this message translates to:
  /// **'Change hospital'**
  String get visitSiteChange;

  /// No description provided for @noLongerAsked.
  ///
  /// In en, this message translates to:
  /// **'no longer asked'**
  String get noLongerAsked;

  /// No description provided for @notAskedValue.
  ///
  /// In en, this message translates to:
  /// **'Not asked (older form)'**
  String get notAskedValue;

  /// No description provided for @hospitalIdUsedBy.
  ///
  /// In en, this message translates to:
  /// **'This hospital ID is already used by {studyId} at this hospital. Nothing was changed.'**
  String hospitalIdUsedBy(String studyId);

  /// No description provided for @siteTestsSection.
  ///
  /// In en, this message translates to:
  /// **'Tests done at each hospital'**
  String get siteTestsSection;

  /// No description provided for @siteTestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tests done at {site}'**
  String siteTestsTitle(String site);

  /// No description provided for @siteTestsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get siteTestsNone;

  /// No description provided for @setupTestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Which tests are done at this hospital?'**
  String get setupTestsTitle;

  /// No description provided for @setupTestsBody.
  ///
  /// In en, this message translates to:
  /// **'Tick every test done at {site}. Only these are offered in the visit. You can change this later in Settings, also for the other hospitals.'**
  String setupTestsBody(String site);

  /// No description provided for @reportsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Reports waiting'**
  String get reportsWaiting;

  /// No description provided for @reportsWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'Reports waiting: {count}'**
  String reportsWaitingCount(String count);

  /// No description provided for @labWarnPositiveNotTb.
  ///
  /// In en, this message translates to:
  /// **'A test is Positive, but the final diagnosis is Not TB.'**
  String get labWarnPositiveNotTb;

  /// No description provided for @labWarnConfirmedNoPositive.
  ///
  /// In en, this message translates to:
  /// **'The final diagnosis is Confirmed TB, but no test is Positive.'**
  String get labWarnConfirmedNoPositive;

  /// No description provided for @labWarnWaiting.
  ///
  /// In en, this message translates to:
  /// **'Some tests are still waiting for their report: {tests}.'**
  String labWarnWaiting(String tests);

  /// No description provided for @labCardWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for report'**
  String get labCardWaiting;

  /// No description provided for @labCardEntered.
  ///
  /// In en, this message translates to:
  /// **'Entered'**
  String get labCardEntered;

  /// No description provided for @labCardNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get labCardNotDone;

  /// No description provided for @readbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Check before saving'**
  String get readbackTitle;

  /// No description provided for @readbackChanges.
  ///
  /// In en, this message translates to:
  /// **'What changes:'**
  String get readbackChanges;

  /// No description provided for @readbackAsk.
  ///
  /// In en, this message translates to:
  /// **'Is this the same as the written report?'**
  String get readbackAsk;

  /// No description provided for @readbackBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get readbackBack;

  /// No description provided for @readbackSave.
  ///
  /// In en, this message translates to:
  /// **'Correct, save'**
  String get readbackSave;

  /// No description provided for @labCopyFromReport.
  ///
  /// In en, this message translates to:
  /// **'Copy from the written report.'**
  String get labCopyFromReport;

  /// No description provided for @labCheckAndSave.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get labCheckAndSave;

  /// No description provided for @labRemoveAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {test}? It was added by mistake.'**
  String labRemoveAddedTitle(String test);

  /// No description provided for @labAddTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Which test?'**
  String get labAddTestTitle;

  /// No description provided for @labNoTestsChosen.
  ///
  /// In en, this message translates to:
  /// **'No tests were chosen in the visit.'**
  String get labNoTestsChosen;

  /// No description provided for @labAddUnplanned.
  ///
  /// In en, this message translates to:
  /// **'Add a test that wasn\'t planned'**
  String get labAddUnplanned;

  /// No description provided for @labAddedLater.
  ///
  /// In en, this message translates to:
  /// **'Added after the visit'**
  String get labAddedLater;

  /// No description provided for @labResultNumber.
  ///
  /// In en, this message translates to:
  /// **'Result (lab entry {number})'**
  String labResultNumber(String number);

  /// No description provided for @labRemoveAdded.
  ///
  /// In en, this message translates to:
  /// **'Added by mistake'**
  String get labRemoveAdded;

  /// No description provided for @labEnterReport.
  ///
  /// In en, this message translates to:
  /// **'Enter report'**
  String get labEnterReport;

  /// No description provided for @labScanReport.
  ///
  /// In en, this message translates to:
  /// **'Scan report'**
  String get labScanReport;

  /// No description provided for @labScanHint.
  ///
  /// In en, this message translates to:
  /// **'Photograph the paper report. The app fills in the answers and you check them. The photo is deleted afterwards. You can also enter the result by hand below.'**
  String get labScanHint;

  /// No description provided for @labAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another result for this test'**
  String get labAddAnother;

  /// No description provided for @labsFilterNoFinal.
  ///
  /// In en, this message translates to:
  /// **'No final diagnosis'**
  String get labsFilterNoFinal;

  /// No description provided for @labsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Study ID, number, or the whole hospital ID'**
  String get labsSearchHint;

  /// No description provided for @hospitalMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this the right patient?'**
  String get hospitalMatchTitle;

  /// No description provided for @hospitalMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Hospital ID {hospitalId} = Study ID {studyId}. Is this the right patient?'**
  String hospitalMatchBody(String hospitalId, String studyId);

  /// No description provided for @hospitalMatchOpen.
  ///
  /// In en, this message translates to:
  /// **'Yes, open'**
  String get hospitalMatchOpen;

  /// No description provided for @hospitalMatchFound.
  ///
  /// In en, this message translates to:
  /// **'Found by hospital ID: tap to check'**
  String get hospitalMatchFound;

  /// No description provided for @historyEntered.
  ///
  /// In en, this message translates to:
  /// **'Entered: {question}: {value}'**
  String historyEntered(String question, String value);

  /// No description provided for @historyTestAddedLater.
  ///
  /// In en, this message translates to:
  /// **'Test added after the visit: {test}'**
  String historyTestAddedLater(String test);

  /// No description provided for @historyTestAddedSetAside.
  ///
  /// In en, this message translates to:
  /// **'Test removed (added by mistake): {test}'**
  String historyTestAddedSetAside(String test);

  /// No description provided for @colTestsAddedLater.
  ///
  /// In en, this message translates to:
  /// **'Tests added later'**
  String get colTestsAddedLater;

  /// No description provided for @colTestsWaiting.
  ///
  /// In en, this message translates to:
  /// **'Reports waiting'**
  String get colTestsWaiting;

  /// No description provided for @deleteParticipantSection.
  ///
  /// In en, this message translates to:
  /// **'Delete a participant'**
  String get deleteParticipantSection;

  /// No description provided for @deleteParticipantExplain.
  ///
  /// In en, this message translates to:
  /// **'Use only if a person withdraws consent or was entered by mistake. Everything about them is deleted from this phone for good. Files already exported or uploaded are not touched.'**
  String get deleteParticipantExplain;

  /// No description provided for @deleteParticipantAction.
  ///
  /// In en, this message translates to:
  /// **'Delete a participant…'**
  String get deleteParticipantAction;

  /// No description provided for @deleteParticipantWhich.
  ///
  /// In en, this message translates to:
  /// **'Study ID of the participant'**
  String get deleteParticipantWhich;

  /// No description provided for @deleteParticipantNotFound.
  ///
  /// In en, this message translates to:
  /// **'No participant with study ID {id} on this phone.'**
  String deleteParticipantNotFound(String id);

  /// No description provided for @deleteParticipantWhy.
  ///
  /// In en, this message translates to:
  /// **'Why delete {id}?'**
  String deleteParticipantWhy(String id);

  /// No description provided for @deleteParticipantTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {id} for good?'**
  String deleteParticipantTitle(String id);

  /// No description provided for @deleteParticipantBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes {id}\'s visits, answers, consent, hospital ID, cough recordings, X-rays and lab results. It cannot be undone. The activity log keeps one line: who deleted it, when, and why.'**
  String deleteParticipantBody(String id);

  /// No description provided for @deleteParticipantTypeAgain.
  ///
  /// In en, this message translates to:
  /// **'Type {id} to confirm'**
  String deleteParticipantTypeAgain(String id);

  /// No description provided for @deleteParticipantDone.
  ///
  /// In en, this message translates to:
  /// **'Deleted {id} ({visits} visits, {files} files).'**
  String deleteParticipantDone(String id, String visits, String files);

  /// No description provided for @deleteReasonEnteredByMistake.
  ///
  /// In en, this message translates to:
  /// **'Entered by mistake'**
  String get deleteReasonEnteredByMistake;

  /// No description provided for @historyParticipantDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted participant {id} ({visits} visits, {files} files)'**
  String historyParticipantDeleted(String id, String visits, String files);

  /// No description provided for @loginWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get loginWelcomeTitle;

  /// No description provided for @deleteParticipantIdFreed.
  ///
  /// In en, this message translates to:
  /// **'Afterwards, {id} and its dataset ID are free again: the next new participant gets them, so there are no gaps in the IDs.'**
  String deleteParticipantIdFreed(String id);

  /// No description provided for @deleteParticipantIdKept.
  ///
  /// In en, this message translates to:
  /// **'{id} was already exported or uploaded, so it is in files elsewhere. It and its dataset ID will not be given to anyone else.'**
  String deleteParticipantIdKept(String id);

  /// No description provided for @datasetIdLine.
  ///
  /// In en, this message translates to:
  /// **'Dataset ID: {id}'**
  String datasetIdLine(String id);

  /// No description provided for @settingNextDatasetId.
  ///
  /// In en, this message translates to:
  /// **'Next real dataset ID'**
  String get settingNextDatasetId;

  /// No description provided for @colDatasetId.
  ///
  /// In en, this message translates to:
  /// **'Dataset ID'**
  String get colDatasetId;

  /// No description provided for @howToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use this app'**
  String get howToTitle;

  /// No description provided for @howToIntro.
  ///
  /// In en, this message translates to:
  /// **'Short moving pictures for each part of the work. You can look at them any time: nothing is recorded or changed here.'**
  String get howToIntro;

  /// No description provided for @howToPictures.
  ///
  /// In en, this message translates to:
  /// **'{count} pictures'**
  String howToPictures(String count);

  /// No description provided for @howToNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {topic}'**
  String howToNext(String topic);

  /// No description provided for @howToDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get howToDone;

  /// No description provided for @howToVisit.
  ///
  /// In en, this message translates to:
  /// **'A visit, from start to finish'**
  String get howToVisit;

  /// No description provided for @howToStartLine.
  ///
  /// In en, this message translates to:
  /// **'On Home, check that \"Working at\" shows the right hospital. Then tap Start new participant.'**
  String get howToStartLine;

  /// No description provided for @howToAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer the questions'**
  String get howToAnswer;

  /// No description provided for @howToAnswerLine.
  ///
  /// In en, this message translates to:
  /// **'One short page at a time. Every answer is saved at once. If you must stop, tap Save & exit and carry on later.'**
  String get howToAnswerLine;

  /// No description provided for @howToRecord.
  ///
  /// In en, this message translates to:
  /// **'Record the cough'**
  String get howToRecord;

  /// No description provided for @howToRecordLine.
  ///
  /// In en, this message translates to:
  /// **'First the sound of the quiet room, then 5 strong coughs. The app tells you if the recording is good.'**
  String get howToRecordLine;

  /// No description provided for @howToXrayAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the chest X-ray'**
  String get howToXrayAdd;

  /// No description provided for @howToXrayAddLine.
  ///
  /// In en, this message translates to:
  /// **'If there is one, choose its file. The app keeps an exact copy.'**
  String get howToXrayAddLine;

  /// No description provided for @howToFinish.
  ///
  /// In en, this message translates to:
  /// **'Check, finish, write the ID'**
  String get howToFinish;

  /// No description provided for @howToFinishLine.
  ///
  /// In en, this message translates to:
  /// **'Check the answers and tap Finish visit. Then write the study ID on the paper form.'**
  String get howToFinishLine;

  /// No description provided for @howToCough.
  ///
  /// In en, this message translates to:
  /// **'Recording the cough'**
  String get howToCough;

  /// No description provided for @howToSilence.
  ///
  /// In en, this message translates to:
  /// **'Tap to record, then stay silent'**
  String get howToSilence;

  /// No description provided for @howToSilenceLine.
  ///
  /// In en, this message translates to:
  /// **'Nobody speaks at first. The phone records only the sound of the room for a few seconds, before the coughs.'**
  String get howToSilenceLine;

  /// No description provided for @howToAgain.
  ///
  /// In en, this message translates to:
  /// **'When a recording is not good'**
  String get howToAgain;

  /// No description provided for @howToXray.
  ///
  /// In en, this message translates to:
  /// **'The chest X-ray'**
  String get howToXray;

  /// No description provided for @howToXrayFile.
  ///
  /// In en, this message translates to:
  /// **'Choose the X-ray file'**
  String get howToXrayFile;

  /// No description provided for @howToXrayFileLine.
  ///
  /// In en, this message translates to:
  /// **'Copy the X-ray file to this phone, then tap Choose file and pick it. The app keeps an exact copy. Tap View X-ray to check that it is the right one.'**
  String get howToXrayFileLine;

  /// No description provided for @howToXrayLater.
  ///
  /// In en, this message translates to:
  /// **'Not received yet?'**
  String get howToXrayLater;

  /// No description provided for @howToXrayLaterLine.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Taken, but not received yet\". When the file arrives, open the visit in Records, tap Amend and add it.'**
  String get howToXrayLaterLine;

  /// No description provided for @howToAfter.
  ///
  /// In en, this message translates to:
  /// **'After the visit'**
  String get howToAfter;

  /// No description provided for @howToContinueLine.
  ///
  /// In en, this message translates to:
  /// **'A visit you stopped waits here. Open it to carry on where you left off.'**
  String get howToContinueLine;

  /// No description provided for @howToLabsLine.
  ///
  /// In en, this message translates to:
  /// **'When a report arrives, open the participant here. Tap Scan report to photograph it, or Enter report to fill it in by hand. Check it against the paper, then save.'**
  String get howToLabsLine;

  /// No description provided for @howToRecordsLine.
  ///
  /// In en, this message translates to:
  /// **'Find a visit by its study ID. To change a finished visit, tap Amend and give the reason.'**
  String get howToRecordsLine;

  /// No description provided for @howToUploadLine.
  ///
  /// In en, this message translates to:
  /// **'When there is internet, tap Upload now. Finished visits are copied to the project\'s Google Drive, and nothing is deleted from the phone.'**
  String get howToUploadLine;

  /// No description provided for @devScanTest.
  ///
  /// In en, this message translates to:
  /// **'Report scan test'**
  String get devScanTest;

  /// No description provided for @scanTestHint.
  ///
  /// In en, this message translates to:
  /// **'Checks how well the app reads lab reports. Nothing is saved to any participant, and the photo is deleted afterwards. Cover the patient\'s name and hospital number first.'**
  String get scanTestHint;

  /// No description provided for @scanTestWhich.
  ///
  /// In en, this message translates to:
  /// **'Which test is the report about?'**
  String get scanTestWhich;

  /// No description provided for @scanTestWriting.
  ///
  /// In en, this message translates to:
  /// **'How is the result written?'**
  String get scanTestWriting;

  /// No description provided for @scanPrinted.
  ///
  /// In en, this message translates to:
  /// **'Printed'**
  String get scanPrinted;

  /// No description provided for @scanHandwritten.
  ///
  /// In en, this message translates to:
  /// **'Handwritten'**
  String get scanHandwritten;

  /// No description provided for @scanTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get scanTakePhoto;

  /// No description provided for @scanReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the report…'**
  String get scanReading;

  /// No description provided for @scanUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Scanning needs Android 8 or newer. On this phone, results are entered by hand.'**
  String get scanUnsupported;

  /// No description provided for @scanFailed.
  ///
  /// In en, this message translates to:
  /// **'The report could not be read ({error})'**
  String scanFailed(String error);

  /// No description provided for @scanCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is off.'**
  String get scanCameraOff;

  /// No description provided for @scanCameraError.
  ///
  /// In en, this message translates to:
  /// **'The camera could not start ({error})'**
  String scanCameraError(String error);

  /// No description provided for @scanCameraHint.
  ///
  /// In en, this message translates to:
  /// **'Lay the report flat in good light. Fit it inside the frame.'**
  String get scanCameraHint;

  /// No description provided for @scanLightOn.
  ///
  /// In en, this message translates to:
  /// **'Light on'**
  String get scanLightOn;

  /// No description provided for @scanLightOff.
  ///
  /// In en, this message translates to:
  /// **'Light off'**
  String get scanLightOff;

  /// No description provided for @scanCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark the report'**
  String get scanCropTitle;

  /// No description provided for @scanCropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the four dots to the corners of the report.'**
  String get scanCropHint;

  /// No description provided for @scanReadReport.
  ///
  /// In en, this message translates to:
  /// **'Read report'**
  String get scanReadReport;

  /// No description provided for @scanCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Does this match?'**
  String get scanCheckTitle;

  /// No description provided for @scanCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Compare each answer with the paper. To correct one, tap the right answer. Pinch the photo to zoom in.'**
  String get scanCheckHint;

  /// No description provided for @scanFromScan.
  ///
  /// In en, this message translates to:
  /// **'From the scan – please check'**
  String get scanFromScan;

  /// No description provided for @scanChangedByYou.
  ///
  /// In en, this message translates to:
  /// **'Filled in by you'**
  String get scanChangedByYou;

  /// No description provided for @scanNotRead.
  ///
  /// In en, this message translates to:
  /// **'Not found – please fill in'**
  String get scanNotRead;

  /// No description provided for @scanUnclear.
  ///
  /// In en, this message translates to:
  /// **'Not clear – please fill in'**
  String get scanUnclear;

  /// No description provided for @scanMatches.
  ///
  /// In en, this message translates to:
  /// **'It matches'**
  String get scanMatches;

  /// No description provided for @scanReadText.
  ///
  /// In en, this message translates to:
  /// **'Text the app read'**
  String get scanReadText;

  /// No description provided for @scanNothingRead.
  ///
  /// In en, this message translates to:
  /// **'No text was found.'**
  String get scanNothingRead;

  /// No description provided for @scanNoticeWrongTest.
  ///
  /// In en, this message translates to:
  /// **'This report seems to be about another test. Nothing was filled in.'**
  String get scanNoticeWrongTest;

  /// No description provided for @scanNoticeTestNotNamed.
  ///
  /// In en, this message translates to:
  /// **'The name of the test was not found. Check that this is the right report.'**
  String get scanNoticeTestNotNamed;

  /// No description provided for @scanNoticeTrace.
  ///
  /// In en, this message translates to:
  /// **'The report says \"trace\". The form has no answer for this yet.'**
  String get scanNoticeTrace;

  /// No description provided for @scanNoticeRifIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'The report says rifampicin \"indeterminate\". The form has no answer for this yet.'**
  String get scanNoticeRifIndeterminate;

  /// No description provided for @scanNoticeCultureType.
  ///
  /// In en, this message translates to:
  /// **'The culture is positive, but the type (TB or NTM) was not clear.'**
  String get scanNoticeCultureType;

  /// No description provided for @scanNoticeOtherSample.
  ///
  /// In en, this message translates to:
  /// **'The sample is not sputum or BAL.'**
  String get scanNoticeOtherSample;

  /// No description provided for @scanIdSame.
  ///
  /// In en, this message translates to:
  /// **'The hospital ID on the report is this participant\'s.'**
  String get scanIdSame;

  /// No description provided for @scanIdDifferent.
  ///
  /// In en, this message translates to:
  /// **'The ID on the report looks different from this participant\'s hospital ID ({id}). Check that this is the right person\'s report.'**
  String scanIdDifferent(String id);

  /// No description provided for @scanIdNotFound.
  ///
  /// In en, this message translates to:
  /// **'This participant\'s hospital ID was not found on the report. Check the name on the paper.'**
  String get scanIdNotFound;

  /// No description provided for @scanFieldResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get scanFieldResult;

  /// No description provided for @scanFieldRif.
  ///
  /// In en, this message translates to:
  /// **'Rifampicin'**
  String get scanFieldRif;

  /// No description provided for @scanFieldGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get scanFieldGrade;

  /// No description provided for @scanFieldSample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get scanFieldSample;

  /// No description provided for @scanFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get scanFieldDate;

  /// No description provided for @scanTallyTitle.
  ///
  /// In en, this message translates to:
  /// **'{writing}: {count} scanned'**
  String scanTallyTitle(String writing, String count);

  /// No description provided for @scanTallyLine.
  ///
  /// In en, this message translates to:
  /// **'{field}: {correct} right, {empty} left empty, {wrong} wrong'**
  String scanTallyLine(
    String field,
    String correct,
    String empty,
    String wrong,
  );

  /// No description provided for @scanTallyClear.
  ///
  /// In en, this message translates to:
  /// **'Start counting again'**
  String get scanTallyClear;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
