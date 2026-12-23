/// The overall dataset ID: one series across all hubs (APP_BRIEF §4).
const datasetIdBase = 'AI4TB';

String datasetIdPrefix({required bool isTest}) => isTest ? 'TEST-$datasetIdBase' : datasetIdBase;

String datasetIdOf(int serial, {required bool isTest}) => '${datasetIdPrefix(isTest: isTest)}-${serial.toString().padLeft(4, '0')}';
