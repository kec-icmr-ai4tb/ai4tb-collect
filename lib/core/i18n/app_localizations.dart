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
