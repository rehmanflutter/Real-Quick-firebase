// import 'package:e_learning/Model/app_info_model.dart';
// import 'package:flutter/foundation.dart';
// import 'package:mailer/mailer.dart';
// import 'package:mailer/smtp_server.dart';

// /// SMTP delivery for export download links.
// /// - FROM (sender): email from Firebase appInfo — used to log in to Gmail and as the "From" address.
// /// - TO (recipients): user-selected emails only — the link is sent to each selected address.
// /// Credentials: Firestore appInfo (email, appPassword). Gmail: use App Password, 2FA on.
// class EmailDeliveryService {
//   static const String _auth535Message =
//       'Gmail SMTP auth failed (535). Fix: (1) In Firebase appInfo use the exact Gmail that has 2-Step Verification and set appPassword to its 16-char App Password (no spaces). (2) Open https://accounts.google.com/DisplayUnlockCaptcha in a browser, sign in with that Gmail, click Continue to allow SMTP, then try again.';

//   /// Gmail App Passwords are 16 chars (spaces shown when generated). Strip spaces, dashes, quotes, BOM.
//   static String _normalizeAppPassword(String raw) {
//     return raw
//         .replaceAll(RegExp(r'[\s\-_"]'), '')
//         .replaceAll("'", '')
//         .replaceAll('\uFEFF', '')
//         .trim();
//   }

//   /// Sends the SCORM package download link using SMTP.
//   /// FROM = Firebase appInfo email (sender). TO = [recipientEmails] (user-selected only).
//   /// Returns null on success, or an error message string on failure.
//   static Future<String?> sendScormLink({
//     required String downloadUrl,
//     required List<String> recipientEmails,
//     required String title,
//   }) async {
//     // TO = only user-selected valid addresses (no system/mailer addresses)
//     const systemDomains = ['mailer-daemon@', 'postmaster@', 'noreply@'];
//     final list = recipientEmails
//         .map((e) => e.trim().toLowerCase())
//         .where((e) =>
//             e.isNotEmpty &&
//             e.contains('@') &&
//             !systemDomains.any((d) => e.startsWith(d)))
//         .toList();
//     if (list.isEmpty) return 'No valid recipient emails selected. Select at least one email to receive the link.';

//     try {
//       final app = AppInfoModel.current;
//       final email = (app?.email ?? '').trim();
//       final rawPassword = app?.appPassword ?? '';
//       final password = _normalizeAppPassword(rawPassword);
//       if (email.isEmpty) {
//         return 'Email not set.';
//       }
//       if (password.isEmpty || password.length < 10) {
//         return 'App password missing or too short. Use Gmail App Password (16 chars).';
//       }
//       if (kDebugMode) {
//         final at = email.indexOf('@');
//         final masked = at > 2 ? '${email.substring(0, 2)}***${email.substring(at)}' : '***@***';
//         debugPrint('EmailDelivery: FROM (Firebase) $masked length=${email.length}, appPassword length=${password.length}; TO=${list.length} recipient(s)');
//       }
//       // FROM = Firebase email; authenticate with Gmail using App Password
//       final smtpServer = gmail(email, password);
//       final fromName = (app?.appName?.trim().isNotEmpty == true) ? app!.appName!.trim() : 'Real Quick';
//       final htmlBody =
//           '''
// <p>Your video export is ready.</p>
// <p><strong>${_escapeHtml(title)}</strong></p>
// <p>Download the SCORM ZIP package:</p>
// <p><a href="${_escapeHtml(downloadUrl)}">Download link</a></p>
// <p>Or copy: $downloadUrl</p>
// <p>This link may expire after some time.</p>
// ''';
//       debugPrint('EmailDelivery: sending to ${list.length} selected recipient(s): $list');
//       int sent = 0;
//       for (final to in list) {
//         try {
//           // FROM = Firebase appInfo email; TO = this user-selected recipient
//           final envelope = Message()
//             ..from = Address(email, fromName)
//             ..recipients = [Address(to)]
//             ..subject = 'Your SCORM package: $title'
//             ..html = htmlBody;
//           await send(envelope, smtpServer);
//           sent++;
//         } on MailerException catch (e) {
//           debugPrint('EmailDelivery failed to $to: $e');
//           final msg = e.message.toLowerCase();
//           if (msg.contains('535') ||
//               msg.contains('username') ||
//               msg.contains('password') ||
//               msg.contains('auth') ||
//               msg.contains('credentials')) {
//             return _auth535Message;
//           }
//           return 'Could not send to $to: ${e.message}';
//         }
//       }
//       debugPrint('EmailDelivery: sent to $sent recipient(s)');
//       return null;
//     } on MailerException catch (e) {
//       debugPrint('EmailDelivery error: $e');
//       final msg = e.message.toLowerCase();
//       if (msg.contains('535') ||
//           msg.contains('username') ||
//           msg.contains('password') ||
//           msg.contains('auth') ||
//           msg.contains('credentials')) {
//         return _auth535Message;
//       }
//       return 'Email failed: ${e.message}';
//     } catch (e, st) {
//       debugPrint('EmailDelivery error: $e $st');
//       return 'Email failed: ${e.toString()}';
//     }
//   }

//   static String _escapeHtml(String s) {
//     return s
//         .replaceAll('&', '&amp;')
//         .replaceAll('<', '&lt;')
//         .replaceAll('>', '&gt;')
//         .replaceAll('"', '&quot;');
//   }
// }
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:flutter/foundation.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

/// SMTP delivery for export download links. Credentials from Firestore
/// appInfo document (email, appPassword). Gmail: use App Password, 2FA on.
class EmailDeliveryService {
  static String _normalizeAppPassword(String raw) {
    return raw
        .replaceAll(RegExp(r'\s'), '')
        .replaceAll('"', '')
        .replaceAll("'", '')
        .trim();
  }

  /// Sends the SCORM package download link to the selected recipient emails using SMTP.
  /// Email is sent ONLY to the addresses in [recipientEmails] (user-selected); never to system addresses.
  /// Returns null on success, or an error message string on failure.
  static Future<String?> sendScormLink({
    required String downloadUrl,
    required List<String> recipientEmails,
    required String title,
  }) async {
    // Only user-selected emails; exclude any system/mailer addresses
    const systemDomains = ['mailer-daemon@', 'postmaster@', 'noreply@'];
    final list = recipientEmails
        .map((e) => e.trim().toLowerCase())
        .where(
          (e) =>
              e.isNotEmpty &&
              e.contains('@') &&
              !systemDomains.any((d) => e.startsWith(d)),
        )
        .toList();
    if (list.isEmpty)
      return 'No valid recipient emails selected. Select at least one email to receive the link.';

    try {
      final appInfo = await FirestoreService().getAppInfo();
      // Manual SMTP credentials (Gmail: use App Password with 2FA enabled)
      const email = 'rahman848b@gmail.com';
      const appPassword = 'vspk prra qiwp xkxn';
      final password = _normalizeAppPassword(appPassword);
      if (email.isEmpty) {
        return 'Email not set.';
      }
      if (password.isEmpty || password.length < 10) {
        return 'App password missing or too short. Use Gmail App Password (16 chars).';
      }
      // Use mailer's Gmail helper (correct auth + port for App Passwords)
      final smtpServer = gmail(email, password);
      final fromName = appInfo.appName?.trim().isNotEmpty == true
          ? appInfo.appName!.trim()
          : 'Real Quick';
      final htmlBody =
          '''
<p>Your video export is ready.</p>
<p><strong>${_escapeHtml(title)}</strong></p>
<p>Download the SCORM ZIP package:</p>
<p><a href="${_escapeHtml(downloadUrl)}">Download link</a></p>
<p>Or copy: $downloadUrl</p>
<p>This link may expire after some time.</p>
''';
      debugPrint(
        'EmailDelivery: sending to ${list.length} selected recipient(s): $list',
      );
      int sent = 0;
      for (final to in list) {
        try {
          // To = only this user-selected email (no CC/BCC)
          final envelope = Message()
            ..from = Address(email, fromName)
            ..recipients = [Address(to)]
            ..subject = 'Your SCORM package: $title'
            ..html = htmlBody;
          await send(envelope, smtpServer);
          sent++;
        } on MailerException catch (e) {
          debugPrint('EmailDelivery failed to $to: $e');
          final msg = e.message.toLowerCase();
          if (msg.contains('535') ||
              msg.contains('username') ||
              msg.contains('password') ||
              msg.contains('auth') ||
              msg.contains('credentials')) {
            return 'Gmail SMTP auth failed (535). In Firebase appInfo set correct email and a Gmail App Password (Google Account → Security → 2-Step Verification → App passwords).';
          }
          return 'Could not send to $to: ${e.message}';
        }
      }
      debugPrint('EmailDelivery: sent to $sent recipient(s)');
      return null;
    } on MailerException catch (e) {
      debugPrint('EmailDelivery error: $e');
      final msg = e.message.toLowerCase();
      if (msg.contains('535') ||
          msg.contains('username') ||
          msg.contains('password') ||
          msg.contains('auth') ||
          msg.contains('credentials')) {
        return 'Gmail SMTP auth failed (535). In Firebase appInfo set correct email and a Gmail App Password (Google Account → Security → 2-Step Verification → App passwords).';
      }
      return 'Email failed: ${e.message}';
    } catch (e, st) {
      debugPrint('EmailDelivery error: $e $st');
      return 'Email failed: ${e.toString()}';
    }
  }

  static String _escapeHtml(String s) {
    return s
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
  }
}
