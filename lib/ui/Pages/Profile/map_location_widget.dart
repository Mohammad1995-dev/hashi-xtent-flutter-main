import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../constants/applocal.dart';
import '../../../constants/assets.dart';
import '../../../constants/langKeys.dart';
import '../../Widgets/customeElevatedButton.dart';

class MapLocationWidget extends StatelessWidget {
  final String title;
  final String fullAddress;
  final String lat;
  final String lng;

  MapLocationWidget(
      {required this.fullAddress,
      required this.title,
      required this.lat,
      required this.lng});

  @override
  Widget build(BuildContext context) {
    getLang(BuildContext context, String key) {
      return AppLocale.of(context).getTranslated(key);
    }

    String getTrans(key) {
      return getLang(context, key);
    }

    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(16.0),
        topRight: Radius.circular(16.0),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        color: AppColors.whiteColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(35.0),
                ),
                child: Container(
                  color: AppColors.darkGrey,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  height: 6,
                  width: 50,
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0),
                child: Text(
                  "${title} ${getLang(context, LangKey.Location)}",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: ClipRRect(
                borderRadius: BorderRadius.all(
                  Radius.circular(10.0),
                ),
                child: Image.asset(
                  Assets.mapScreenshot,
                  width: MediaQuery.of(context).size.width,
                  height: 110,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Text(
              getLang(context, LangKey.Address),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              fullAddress,
              style: TextStyle(fontSize: 16),
              maxLines: 2,
            ),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              width: MediaQuery.of(context).size.width,
              child: CustomeElevatedButton(
                color: AppColors.newFont,
                text: getLang(context, LangKey.openInMaps),
                onPressedFun: () {
                  if (lat.isEmpty || lng.isEmpty)
                    Fluttertoast.showToast(
                        msg: getLang(context, LangKey.noLocation));
                  else
                    _launchGoogleMaps(double.parse(lat), double.parse(lng));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _launchGoogleMaps(double lat, double lng) async {
    final String googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    if (await canLaunch(googleMapsUrl)) {
      await launch(googleMapsUrl);
    } else {
      throw 'Could not launch $googleMapsUrl';
    }
  }
}
