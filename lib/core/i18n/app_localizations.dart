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

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageEnglish;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get languageTamil;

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

  /// No description provided for @newParticipant.
  ///
  /// In en, this message translates to:
  /// **'New participant'**
  String get newParticipant;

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

  /// No description provided for @coughPrepTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you record'**
  String get coughPrepTitle;

  /// No description provided for @coughPrepDistance.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone 15–20 cm from the mouth, microphone facing the participant.'**
  String get coughPrepDistance;

  /// No description provided for @coughPrepSeated.
  ///
  /// In en, this message translates to:
  /// **'The participant sits upright.'**
  String get coughPrepSeated;

  /// No description provided for @coughPrepMask.
  ///
  /// In en, this message translates to:
  /// **'Mask removed.'**
  String get coughPrepMask;

  /// No description provided for @coughPrepQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet room: fan or AC off if possible, no one talking.'**
  String get coughPrepQuiet;

  /// No description provided for @coughAnswerFirst.
  ///
  /// In en, this message translates to:
  /// **'Answer the questions above first, then record.'**
  String get coughAnswerFirst;

  /// No description provided for @ambientSection.
  ///
  /// In en, this message translates to:
  /// **'1 · Quiet-room sample ({seconds} s)'**
  String ambientSection(String seconds);

  /// No description provided for @ambientSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Ask everyone to stay quiet. No talking or coughing.'**
  String get ambientSectionHint;

  /// No description provided for @recordAmbientSeconds.
  ///
  /// In en, this message translates to:
  /// **'Record quiet sample ({seconds} s)'**
  String recordAmbientSeconds(String seconds);

  /// No description provided for @ambientRecorded.
  ///
  /// In en, this message translates to:
  /// **'✓ Quiet-room sample recorded'**
  String get ambientRecorded;

  /// No description provided for @ambientNoisy.
  ///
  /// In en, this message translates to:
  /// **'⚠ The room is noisy. Make it quieter if you can, then record the sample again.'**
  String get ambientNoisy;

  /// No description provided for @recordAmbientAgain.
  ///
  /// In en, this message translates to:
  /// **'Record quiet sample again'**
  String get recordAmbientAgain;

  /// No description provided for @coughSection.
  ///
  /// In en, this message translates to:
  /// **'2 · Cough recording ({seconds} s)'**
  String coughSection(String seconds);

  /// No description provided for @coughSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the participant to cough 5 times, strongly.'**
  String get coughSectionHint;

  /// No description provided for @recordCoughSeconds.
  ///
  /// In en, this message translates to:
  /// **'Record cough ({seconds} s)'**
  String recordCoughSeconds(String seconds);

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

  /// No description provided for @flagFormat.
  ///
  /// In en, this message translates to:
  /// **'The recording format is wrong. Tell the developer.'**
  String get flagFormat;

  /// No description provided for @acceptRecording.
  ///
  /// In en, this message translates to:
  /// **'Accept this recording'**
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

  /// No description provided for @labelSourceType.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get labelSourceType;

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

  /// No description provided for @xrayChooseSourceFirst.
  ///
  /// In en, this message translates to:
  /// **'First choose what you will attach.'**
  String get xrayChooseSourceFirst;

  /// No description provided for @xrayTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'For a good photo'**
  String get xrayTipsTitle;

  /// No description provided for @xrayTipFill.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with the X-ray.'**
  String get xrayTipFill;

  /// No description provided for @xrayTipGlare.
  ///
  /// In en, this message translates to:
  /// **'Avoid glare and reflections.'**
  String get xrayTipGlare;

  /// No description provided for @xrayTipSteady.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone steady and straight in front of it.'**
  String get xrayTipSteady;

  /// No description provided for @xrayTipNoFilter.
  ///
  /// In en, this message translates to:
  /// **'No filters, no zoom, no editing.'**
  String get xrayTipNoFilter;

  /// No description provided for @xrayChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get xrayChooseFile;

  /// No description provided for @xrayTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get xrayTakePhoto;

  /// No description provided for @xrayChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get xrayChoosePhoto;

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
  /// **'Search by study ID'**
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

  /// No description provided for @labTestsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No lab tests entered yet.'**
  String get labTestsEmpty;

  /// No description provided for @labAddTest.
  ///
  /// In en, this message translates to:
  /// **'Add a lab test'**
  String get labAddTest;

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

  /// No description provided for @labSaveNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this entry?'**
  String get labSaveNewTitle;

  /// No description provided for @labSaveNewBody.
  ///
  /// In en, this message translates to:
  /// **'After saving, any change needs a reason and is kept in the change history.'**
  String get labSaveNewBody;

  /// No description provided for @labSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get labSave;

  /// No description provided for @labNewTest.
  ///
  /// In en, this message translates to:
  /// **'New lab test'**
  String get labNewTest;

  /// No description provided for @labChangeTest.
  ///
  /// In en, this message translates to:
  /// **'Change lab test'**
  String get labChangeTest;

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

  /// No description provided for @picXrayPhoto.
  ///
  /// In en, this message translates to:
  /// **'X-ray · Photograph the film flat, with no glare and the whole film in the frame'**
  String get picXrayPhoto;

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
