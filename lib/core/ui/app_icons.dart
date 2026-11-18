import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The app's one icon style: rounded Material Symbols. Screens and the form
/// files refer to icons by these names only, so every icon is listed here
/// (which also lets release builds drop the icons that are not used).
abstract final class AppIcons {
  static const catalogue = <String, IconData>{
    // Visit steps
    'step_eligibility': Symbols.how_to_reg_rounded,
    'step_consent': Symbols.signature_rounded,
    'step_participant': Symbols.badge_rounded,
    'step_demographics': Symbols.person_rounded,
    'step_vitals': Symbols.vital_signs_rounded,
    'step_symptoms': Symbols.sick_rounded,
    'step_risk': Symbols.smoking_rooms_rounded,
    'step_cough': Symbols.pulmonology_rounded,
    'step_xray': Symbols.radiology_rounded,
    'step_review': Symbols.fact_check_rounded,
    'step_finish': Symbols.task_alt_rounded,
    // Answers
    'yes': Symbols.check_rounded,
    'no': Symbols.close_rounded,
    'dont_know': Symbols.question_mark_rounded,
    // Vitals
    'height': Symbols.height_rounded,
    'weight': Symbols.monitor_weight_rounded,
    'temperature': Symbols.thermometer_rounded,
    'heart_rate': Symbols.ecg_heart_rounded,
    'breathing': Symbols.respiratory_rate_rounded,
    'oxygen': Symbols.spo2_rounded,
    // Risk factors
    'smoking_never': Symbols.smoke_free_rounded,
    'smoking_current': Symbols.smoking_rooms_rounded,
    'alcohol': Symbols.liquor_rounded,
    'alcohol_never': Symbols.no_drinks_rounded,
    'diabetes': Symbols.glucose_rounded,
    'medicine': Symbols.pill_rounded,
    'contact': Symbols.family_restroom_rounded,
    // Cough recording
    'mic': Symbols.mic_rounded,
    'mic_off': Symbols.mic_off_rounded,
    'quiet': Symbols.volume_off_rounded,
    'fan_off': Symbols.mode_fan_off_rounded,
    'no_talking': Symbols.voice_over_off_rounded,
    'mask_off': Symbols.masks_rounded,
    'sound_wave': Symbols.graphic_eq_rounded,
    // Places
    'place_opd': Symbols.local_hospital_rounded,
    'place_ward': Symbols.bed_rounded,
    'place_lab': Symbols.science_rounded,
    'place_home': Symbols.cottage_rounded,
    'place_outdoor': Symbols.park_rounded,
    'place_other': Symbols.more_horiz_rounded,
    // X-ray and labs
    'file': Symbols.upload_file_rounded,
    'camera': Symbols.photo_camera_rounded,
    'lab_naat': Symbols.biotech_rounded,
    'lab_smear': Symbols.microbiology_rounded,
    'lab_culture': Symbols.labs_rounded,
    // App
    'home': Symbols.home_rounded,
    'records': Symbols.folder_open_rounded,
    'unfinished': Symbols.pending_actions_rounded,
    'labs': Symbols.science_rounded,
    'export': Symbols.ios_share_rounded,
    'settings': Symbols.settings_rounded,
    'activity': Symbols.manage_history_rounded,
    'people': Symbols.groups_rounded,
    'lock': Symbols.lock_rounded,
    'switch_person': Symbols.switch_account_rounded,
    'verified': Symbols.verified_user_rounded,
    'search': Symbols.search_rounded,
    'edit': Symbols.edit_rounded,
    'warning': Symbols.warning_rounded,
    'error': Symbols.error_rounded,
    'info': Symbols.info_rounded,
    'language': Symbols.translate_rounded,
  };

  /// The icon for [name], or a neutral dot if the name is unknown (form files are
  /// checked by a test, so this only guards against a typo slipping through).
  static IconData named(String name) => catalogue[name] ?? Symbols.circle_rounded;
}
