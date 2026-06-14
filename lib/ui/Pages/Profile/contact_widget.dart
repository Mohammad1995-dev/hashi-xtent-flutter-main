import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constants/applocal.dart';
import '../../../constants/assets.dart';
import '../../../constants/langKeys.dart';
import 'dart:io' as io;
import 'package:android_intent_plus/android_intent.dart';


class ContactWidget extends StatelessWidget {
  final String phone;
  final String whatsapp;
  final String email;

  ContactWidget({
    required this.whatsapp,
    required this.phone,
    required this.email,
  });

  void _launchPhone() async {
    final url = 'tel:$phone';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchEmail() async {
    final gmailUrl = Uri.parse('mailto:$email?to=$email&subject=Subject&body=Body'); // Adjust if needed
    final outlookUrl = Uri.parse('mailto:$email?to=$email&subject=Subject&body=Body'); // Adjust if needed
    final mailtoUrl = Uri.parse('mailto:$email');
    if (Platform.isAndroid) {
      final AndroidIntent intent = AndroidIntent(
        action: 'android.intent.action.MAIN',
        category: 'android.intent.category.APP_EMAIL',
      );

      intent.launch().catchError((e) {});
    } else if (Platform.isIOS) {
      launch('message://').catchError((e) {});
    }

    // try {
    //   if (io.Platform.isAndroid) {
    //     // For Android
    //     final intent = AndroidIntent(
    //       action: 'android.intent.action.MAIN',
    //       package: 'com.google.android.gm', // Gmail package
    //       componentName: 'com.google.android.gm/com.google.android.gm.GmailActivity',
    //       data: 'mailto:$email',
    //       flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
    //     );
    //     await intent.launch();
    //   } else if (io.Platform.isIOS) {
    //     // For iOS
    //     if (await canLaunchUrl(gmailUrl)) {
    //       await launchUrl(gmailUrl);
    //     } else if (await canLaunchUrl(outlookUrl)) {
    //       await launchUrl(outlookUrl);
    //     } else if (await canLaunchUrl(mailtoUrl)) {
    //       await launchUrl(mailtoUrl);
    //     } else {
    //       throw 'Could not launch email app';
    //     }
    //   }
    // } catch (e) {
    //   print('Error launching email app: $e');
    //   throw 'Could not launch email app';
    // }
  }

  void _launchWhatsApp() async {
    final url = 'https://wa.me/$whatsapp';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  Widget _buildContactItem(Widget icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          icon,
          SizedBox(height: 5),
          Text(label, style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(16.0),
        topRight: Radius.circular(16.0),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        color: AppColors.whiteColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildContactItem(
              Icon(Icons.phone, color: Colors.blue),
              getLang(context, LangKey.phone),
              _launchPhone,
            ),
            _buildContactItem(
              SvgIcon(SvgIcons.whatsapp, size: 26),
              getLang(context, LangKey.whatsapp),
              _launchWhatsApp,
            ),
            _buildContactItem(
              Icon(Icons.email, color: Colors.red),
              getLang(context, LangKey.Email),
              _launchEmail,
            ),
          ],
        ),
      ),
    );
  }
}
