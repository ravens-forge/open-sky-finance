// The store videos' encoding. Needs `ffmpeg` on the PATH.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

/// The store videos of each language. Fastlane does not upload them: the
/// App Store's goes up by hand, Google Play's through YouTube.
///
/// - `ios`: the App Store's app preview, upright. One scene a screen: its
///   colour grows over the last, the headline comes up line by line, the
///   phone rises with the app on it and its stickers pop; then the logo.
/// - `android`: Google Play's promo video, on its side: the same scenes, the
///   headline beside the phone.
const storeVideos = ['ios', 'android'];

/// Where the video [name] of [listing] goes.
String storeVideo(String listing, String name) =>
    'fastlane/videos/$listing/$name.mp4';

/// A video being written frame by frame: `ffmpeg` takes each frame's raw
/// pixels as store_screenshots.dart draws it.
class StoreVideo {
  StoreVideo._(this._path, this._ffmpeg) {
    _ffmpeg.stderr
        .transform(const SystemEncoding().decoder)
        .listen(_errors.write);
    _ffmpeg.stdout.drain<void>();
  }

  /// Starts the video at [path], of frames of [size] pixels: H.264 that
  /// every phone plays, at 30 frames a second, with the silent stereo track
  /// the App Store asks of a video without sound.
  static Future<StoreVideo> start(String path, Size size) async {
    File(path).parent.createSync(recursive: true);
    return StoreVideo._(
      path,
      await Process.start('ffmpeg', [
        '-y', '-v', 'error', //
        '-f', 'rawvideo', '-pix_fmt', 'rgba', '-framerate', '30', //
        '-s', '${size.width.round()}x${size.height.round()}', '-i', '-', //
        '-f', 'lavfi', '-i', 'anullsrc=channel_layout=stereo:sample_rate=44100',
        '-map', '0:v', '-map', '1:a', //
        '-shortest', '-c:v', 'libx264', '-profile:v', 'high', //
        '-pix_fmt', 'yuv420p', '-crf', '20', '-r', '30', //
        '-c:a', 'aac', '-movflags', '+faststart', path,
      ]),
    );
  }

  final String _path;
  final Process _ffmpeg;
  final _errors = StringBuffer();

  /// Adds a frame: its pixels, as RGBA.
  Future<void> add(ByteBuffer rgba) async {
    _ffmpeg.stdin.add(rgba.asUint8List());
    await _ffmpeg.stdin.flush();
  }

  Future<void> finish() async {
    await _ffmpeg.stdin.close();
    if (await _ffmpeg.exitCode != 0) {
      throw StateError('ffmpeg could not write $_path:\n$_errors');
    }
  }
}
