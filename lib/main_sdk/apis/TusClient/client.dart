import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachmentModel.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tus_client_dart/tus_client_dart.dart';
import 'package:video_player/video_player.dart';

class Tus {
  AttachmentModel? attachment = AttachmentModel();
  uploadFile(XFile? _file) async {
    //XFile? _file = await _getXFile(await FilePicker.platform.pickFiles());
    final mimetype = lookupMimeType(_file!.path);
    final tempDir = await getTemporaryDirectory();
    final tempDirectory = Directory('${tempDir.path}/${_file.name}_uploads');
    if (mimetype!.toLowerCase().contains('video')) {
      VideoPlayerController _controller;
      _controller = VideoPlayerController.file(File(_file.path));
      await _controller.initialize().then((_) {
        attachment!.height = _controller.value.size.height.toString();
        attachment!.width = _controller.value.size.width.toString();
      });
    } else {
      decodeImageFromList(
        await _file.readAsBytes(),
        (result) {
          attachment!.height = result.height.toString();
          attachment!.width = result.width.toString();
        },
      );
    }
    if (!tempDirectory.existsSync()) {
      tempDirectory.createSync(recursive: true);
    }

    final store = TusFileStore(tempDirectory);
    TusClient? _client = TusClient(
      _file,
      store: store,
      maxChunkSize: 4 * 1024 * 1024,
      retryScale: RetryScale.lineal,
    );
    await _client.upload(
      onStart: (TusClient client, Duration? estimation) {
        print(estimation);
      },
      uri: Uri.parse("http://185.216.75.88:3300/api/v1/files/upload"),
      metadata: {
        'filename': _file.name,
        'filetype': mimetype!,
        'fileExt': _file.name.split('.').last,
        'contentType': mimetype,
      },
      measureUploadSpeed: false,
      onComplete: () async {
        print("Completed!");
        tempDirectory.deleteSync(recursive: true);
        final dd = _client.uploadUrl;
        attachment!.content_type = mimetype;
        attachment!.fileExt = _file.name.split('.').last;
        attachment!.id = _client.uploadUrl!.path.split('/').last;
        print(dd);
        //setState(() => _fileUrl = _client!.uploadUrl);
      },
      onProgress: (progress, estimate) {
        print("Progress: $progress");
        print('Estimate: $estimate');
        /* setState(() {  });*/
      },
    );
  }
}

Future<XFile?> _getXFile(FilePickerResult? result) async {
  if (result != null) {
    final chosenFile = result.files.first;
    if (chosenFile.path != null) {
      // Android, iOS, Desktop
      return XFile(chosenFile.path!);
    } else {
      // Web
      return XFile.fromData(
        chosenFile.bytes!,
        name: chosenFile.name,
      );
    }
  }
  return null;
}
