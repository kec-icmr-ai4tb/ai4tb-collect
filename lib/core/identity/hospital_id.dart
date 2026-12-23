/// How a hospital patient ID is compared: spaces at the ends removed, letters in capitals.
String normalizeHospitalId(String value) => value.trim().toUpperCase();

/// This hospital ID is already used by [studyId] at the same hospital.
class AlreadyRegistered implements Exception {
  const AlreadyRegistered(this.studyId);

  final String studyId;

  @override
  String toString() => 'AlreadyRegistered: $studyId';
}
