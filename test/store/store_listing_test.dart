// Checks the store listings in fastlane/: the images and videos
// store_screenshots.dart writes and the texts next to them. It only reads
// files.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart';

import 'store_screenshots.dart'
    show storeBannerCaptions, storeCaptions, storeListings, storeStickers;
import 'store_videos.dart' show storeVideo, storeVideos;

const _android = 'fastlane/metadata/android/{locale}/images';

/// The store images of each language: the folder or file, how many there
/// are, and their pixels.
const _images = {
  'fastlane/screenshots/{locale}/iphone_': (6, 1320, 2868),
  'fastlane/screenshots/{locale}/iphone63_': (6, 1206, 2622),
  'fastlane/screenshots/{locale}/ipad_': (6, 2064, 2752),
  '$_android/phoneScreenshots/': (6, 1080, 1920),
  '$_android/sevenInchScreenshots/': (6, 2048, 2732),
  '$_android/tenInchScreenshots/': (6, 2048, 2732),
  '$_android/featureGraphic': (1, 1024, 500),
};

/// The longest each text of a listing may be, in characters.
const _texts = {
  'fastlane/metadata/android/{locale}/title.txt': 30,
  'fastlane/metadata/android/{locale}/short_description.txt': 80,
  'fastlane/metadata/android/{locale}/full_description.txt': 4000,
  'fastlane/metadata/ios/{locale}/name.txt': 30,
  'fastlane/metadata/ios/{locale}/subtitle.txt': 30,
  'fastlane/metadata/ios/{locale}/keywords.txt': 100,
  'fastlane/metadata/ios/{locale}/promotional_text.txt': 170,
  'fastlane/metadata/ios/{locale}/description.txt': 4000,
};

/// Words neither store takes in a screenshot: a price (the App Store counts
/// "free" as one), a ranking, or another store.
final _refused = RegExp(
  r'\b(free|gratis|gratuit\w*|price|precio|prix|discount|descuento|sale|'
  r'oferta|soldes?|promo\w*|best|mejor|meilleur\w*|top|no\.? ?1|#1|android|'
  r'google|iphone|ios|apple)\b',
  caseSensitive: false,
);

void main() {
  for (final MapEntry(key: language, value: listing) in storeListings.entries) {
    test('the $listing store images are there, in the sizes the stores take, '
        'without an alpha channel', () {
      for (final MapEntry(key: path, value: (count, width, height))
          in _images.entries) {
        final start = path.replaceFirst('{locale}', listing);
        final files = start.endsWith('/') || start.endsWith('_')
            ? [for (var n = 1; n <= count; n++) '$start$n.jpg']
            : ['$start.jpg'];
        for (final file in files) {
          final image = decodeImage(File(file).readAsBytesSync())!;
          expect((image.width, image.height), (width, height), reason: file);
          expect(image.hasAlpha, isFalse, reason: file);
        }
        // Nothing else that would be uploaded by mistake.
        if (start.endsWith('/')) {
          expect(Directory(start).listSync(), hasLength(count), reason: start);
        }
      }
      final ios = 'fastlane/screenshots/$listing';
      expect(Directory(ios).listSync(), hasLength(18), reason: ios);
    });

    test('the $listing videos are there', () {
      for (final name in storeVideos) {
        final video = File(storeVideo(listing, name));
        expect(video.existsSync(), isTrue, reason: video.path);
        expect(video.lengthSync(), greaterThan(100000), reason: video.path);
      }
    });

    test('the $listing texts fit what the stores take', () {
      for (final MapEntry(key: path, value: limit) in _texts.entries) {
        final file = File(path.replaceFirst('{locale}', listing));
        final text = file.readAsStringSync().trim();
        expect(text, isNotEmpty, reason: file.path);
        expect(text.length, lessThanOrEqualTo(limit), reason: file.path);
      }
    });

    test('the $listing captions say nothing a store turns down', () {
      for (final caption in [
        ...storeCaptions[language]!,
        storeBannerCaptions[language]!,
      ]) {
        for (final text in [caption.top, caption.keyword, caption.line]) {
          expect(_refused.hasMatch(text), isFalse, reason: text);
        }
      }
      for (final sticker in storeStickers[language]!.expand((of) => of)) {
        expect(_refused.hasMatch(sticker.text), isFalse, reason: sticker.text);
      }
    });
  }
}
