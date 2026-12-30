import 'dart:io';

/// A ZIP over 4 GB ends with a note that its real figures are elsewhere. The `archive` package also
/// writes that note into the disk number, and Windows then takes the ZIP for one part of several and
/// refuses it. The disk is always number 0. Smaller files are left as they are.
void repairLargeZip(File zip) {
  final file = zip.openSync(mode: FileMode.append);
  try {
    final end = file.lengthSync() - 22;
    if (end < 0) return;
    file.setPositionSync(end);
    final record = file.readSync(8);
    if (record[0] != 0x50 || record[1] != 0x4b || record[2] != 5 || record[3] != 6) return;
    if (record[6] != 0xff || record[7] != 0xff) return;
    file.setPositionSync(end + 6);
    file.writeFromSync(const [0, 0]);
    file.flushSync();
  } finally {
    file.closeSync();
  }
}
