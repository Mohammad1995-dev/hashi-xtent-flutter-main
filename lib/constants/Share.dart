
import 'package:share_plus/share_plus.dart';
class Shares {
  Future<void> share(String shareUri) async {
    await Share.share('check out my website https://example.com', subject: 'Look what I made!');
    /*FlutterShare.share(
        title: 'Example share',
        text: 'check xtent app',
        linkUrl: shareUri,
        chooserTitle: 'share via');*/
  }
}
