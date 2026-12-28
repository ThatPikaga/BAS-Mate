import 'dart:io';

import 'package:share_plus/share_plus.dart';

Future<void> shareText(String text, {String? subject}) async {
  await SharePlus.instance.share(
    ShareParams(text: text, subject: subject),
  );
}

Future<void> shareFile(
  File file, {
  String? subject,
  String? text,
  String? fileName,
}) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path)],
      subject: subject,
      text: text,
      fileNameOverrides: fileName == null ? null : [fileName],
    ),
  );
}
