import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';

class Tag {
  static List<TagModel> GetTagsFromCaption(String caption) {
    List<TagModel> Tags = [];
    List<String> lines = caption.split('\n');

    for (var i = 0; i < lines.length; i++) {
      List<String> strings = lines[i].split(' ');
      for (var j = 0; j < strings.length; j++) {
        if (strings[j].startsWith('#')) {
          TagModel tag = TagModel(source_text: strings[j]);
          Tags.add(tag);
        }
      }
    }
    /*
    for (var i = 0; i < strings.length; i++) {
      if (strings[i].startsWith('#')) {
        TagModel tag = TagModel(source_text: strings[i]);
        Tags.add(tag);
      }
    }
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].trim().split(' ').length == 1 && lines[i].startsWith('#')) {
        TagModel tag = TagModel(source_text: lines[i]);
        Tags.add(tag);
      }
    }
    */
    return Tags;
  }
}
