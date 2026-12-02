// The frame around a store image: the caption, the app on a device and the
// backdrop. store_screenshots.dart draws the app's screens into it.
import 'package:flutter/material.dart';
import 'package:open_sky_finance/app/theme.dart';
import 'package:open_sky_finance/core/widgets/app_logo.dart';

/// The app's brand, as the store images use it: the colours of the light and
/// dark themes (an enum needs constants, so they are repeated here).
abstract final class StoreBrand {
  static const pine = Color(0xFF0F5C4D);
  static const pineDeep = Color(0xFF0A3F35);
  static const pineLight = Color(0xFF5FC2A8);
  static const pineTint = Color(0xFFD5EBE2);
  static const amber = Color(0xFFF0B550);
  static const paper = Color(0xFFFAF7F0);
  static const cream = Color(0xFFF3EDE2);
  static const ink = Color(0xFF1C1814);
  static const muted = Color(0xFF6A5F51);

  static const displayFont = serif;
  static const bodyFont = sans;
}

/// A store image's caption: two lines of headline, the second its keyword,
/// and a short line under them. No prices, rankings or claims: both stores
/// turn them down.
class Caption {
  const Caption({required this.top, required this.keyword, required this.line});

  final String top;
  final String keyword;
  final String line;
}

/// The device a store image shows the app on. The App Store turns down
/// another maker's device, so each store gets its own.
enum StoreDevice {
  iphone(radius: 56, top: 54, bottom: 30),
  ipad(radius: 30, top: 24, bottom: 20),
  android(radius: 44, top: 36, bottom: 0),
  androidTablet(radius: 26, top: 24, bottom: 0);

  const StoreDevice({
    required this.radius,
    required this.top,
    required this.bottom,
  });

  /// The corner of the screen.
  final double radius;

  /// What the status bar and the home indicator take from the screen.
  final double top;
  final double bottom;

  bool get isApple => this == iphone || this == ipad;
}

/// The looks the images alternate: flat colours from the app, no gradients.
enum StoreLook {
  pine(
    background: StoreBrand.pine,
    sun: StoreBrand.pineDeep,
    top: StoreBrand.paper,
    keyword: StoreBrand.amber,
    line: StoreBrand.paper,
    sticker: StoreBrand.paper,
    stickerText: StoreBrand.ink,
    stickerIcon: StoreBrand.pine,
  ),
  paper(
    background: StoreBrand.paper,
    sun: StoreBrand.pineTint,
    top: StoreBrand.ink,
    keyword: StoreBrand.pine,
    line: StoreBrand.muted,
    sticker: StoreBrand.ink,
    stickerText: StoreBrand.paper,
    stickerIcon: StoreBrand.amber,
  ),
  ink(
    background: StoreBrand.ink,
    sun: StoreBrand.pine,
    top: StoreBrand.cream,
    keyword: StoreBrand.pineLight,
    line: Color(0xFFD6CCBB),
    sticker: StoreBrand.paper,
    stickerText: StoreBrand.ink,
    stickerIcon: StoreBrand.pine,
  );

  const StoreLook({
    required this.background,
    required this.sun,
    required this.top,
    required this.keyword,
    required this.line,
    required this.sticker,
    required this.stickerText,
    required this.stickerIcon,
  });

  final Color background;

  /// The arc behind the device: the sky of the app's mark.
  final Color sun;
  final Color top;
  final Color keyword;
  final Color line;

  /// A sticker's pill, its words and its icon: the ones that stand out on
  /// this look's background and on its arc.
  final Color sticker;
  final Color stickerText;
  final Color stickerIcon;
}

/// A moment of a scene of a store video: the seconds since the scene began,
/// how long it lasts, and the colour the image had before it. A scene comes
/// in piece by piece and leaves the same way; without a moment, an image is
/// the scene at rest.
class StoreMoment {
  const StoreMoment({
    required this.at,
    required this.length,
    required this.from,
  });

  final double at;
  final double length;
  final Color from;
}

/// How far along a piece that starts [start] seconds into a scene and takes
/// [length] is at [moment], from 0 to 1 (1 without a moment); back to 0 as
/// the scene leaves.
double _come(
  StoreMoment? moment,
  double start,
  double length, [
  Curve curve = Curves.easeOutCubic,
]) {
  if (moment == null) return 1;
  final coming = curve.transform(
    ((moment.at - start) / length).clamp(0.0, 1.0),
  );
  final leaving = Curves.easeInCubic.transform(
    ((moment.at - (moment.length - 0.35)) / 0.35).clamp(0.0, 1.0),
  );
  return coming * (1 - leaving);
}

/// A look's background: flat at rest; in a video, the new colour grows from
/// the foot of the image over the one before.
class _Background extends StatelessWidget {
  const _Background(this.look, this.moment, {required this.child});

  final StoreLook look;
  final StoreMoment? moment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final moment = this.moment;
    if (moment == null) return ColoredBox(color: look.background, child: child);
    return CustomPaint(
      painter: _Reveal(
        from: moment.from,
        to: look.background,
        // It stays once it has grown: only the pieces leave.
        grown: Curves.easeOutCubic.transform((moment.at / 0.45).clamp(0, 1)),
      ),
      child: child,
    );
  }
}

class _Reveal extends CustomPainter {
  _Reveal({required this.from, required this.to, required this.grown});

  final Color from;
  final Color to;
  final double grown;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = from)
      ..drawCircle(
        Offset(size.width / 2, size.height),
        grown * (size.height + size.width),
        Paint()..color = to,
      );
  }

  @override
  bool shouldRepaint(_Reveal old) =>
      old.grown != grown || old.from != from || old.to != to;
}

/// A callout over a screenshot: something its screen shows, said large in a
/// pill that leans, like a sticker on the device. [x] places it from the
/// image's left edge (0) to its right (1), [y] down the device from its top
/// (0) to its foot (1, which the image crops).
class StoreSticker {
  const StoreSticker({
    required this.icon,
    required this.text,
    required this.x,
    required this.y,
    required this.turn,
  });

  final IconData icon;
  final String text;
  final double x;
  final double y;

  /// In radians, clockwise.
  final double turn;
}

/// One store screenshot: its caption at the top left, and under it the app's
/// [screen] on a [device] that leans by [tilt], so large that the image's
/// bottom edge crops it, in front of a flat sun, with its [stickers] on top.
/// It fills the view; every measure follows its width, so the same image
/// comes out at each size a store asks for.
class StoreShot extends StatelessWidget {
  const StoreShot({
    super.key,
    required this.caption,
    required this.look,
    required this.device,
    required this.screenSize,
    required this.screen,
    this.tilt = 0,
    this.stickers = const [],
    this.moment,
  });

  final Caption caption;
  final StoreLook look;
  final StoreDevice device;

  /// The size the app is laid out at inside the device.
  final Size screenSize;
  final Widget screen;

  /// In radians, clockwise.
  final double tilt;
  final List<StoreSticker> stickers;

  /// In a video, where its scene is.
  final StoreMoment? moment;

  /// How much of the device's height always shows.
  static const _shown = 0.8;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: _Background(
      look,
      moment,
      child: LayoutBuilder(
        builder: (context, space) {
          // A tablet's image is squarer: smaller words leave the device room.
          final isTall = space.maxHeight > space.maxWidth * 1.6;
          final unit = space.maxWidth / 100 * (isTall ? 1 : 0.72);
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // The sun, rising behind the device.
                Positioned(
                  left: space.maxWidth * (isTall ? -0.14 : 0.06),
                  right: space.maxWidth * (isTall ? -0.14 : 0.06),
                  top: space.maxHeight * (isTall ? 0.36 : 0.4),
                  child: Transform.scale(
                    scale: _come(moment, 0.05, 0.6, Curves.easeOutBack),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: look.sun, width: 9 * unit),
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        8 * unit,
                        space.maxHeight * 0.05,
                        8 * unit,
                        7 * unit,
                      ),
                      child: StoreHeadline(
                        caption: caption,
                        look: look,
                        unit: unit,
                        moment: moment,
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, room) {
                          final frame = StoreDeviceFrame.sizeOf(screenSize);
                          final hang = (room.maxWidth - 4 * unit) / 2;
                          final width = room.maxWidth * (isTall ? 0.82 : 0.76);
                          final height = room.maxHeight / _shown;
                          final scale =
                              width / frame.width < height / frame.height
                              ? width / frame.width
                              : height / frame.height;
                          return OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: 0,
                            minHeight: 0,
                            maxHeight: double.infinity,
                            child: Transform.translate(
                              // Up from under the image.
                              offset: Offset(
                                0,
                                (1 - _come(moment, 0.2, 0.65)) *
                                    room.maxHeight *
                                    1.1,
                              ),
                              child: Transform.rotate(
                                angle: tilt,
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: frame.width * scale,
                                  height: frame.height * scale,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      StoreDeviceFrame(
                                        device: device,
                                        screenSize: screenSize,
                                        child: screen,
                                      ),
                                      // Out to the image's edges, so a
                                      // sticker hangs off the device's side.
                                      for (final (index, sticker)
                                          in stickers.indexed)
                                        Positioned(
                                          left: frame.width * scale / 2 - hang,
                                          right: frame.width * scale / 2 - hang,
                                          top: 0,
                                          bottom: 0,
                                          child: Align(
                                            alignment: FractionalOffset(
                                              sticker.x,
                                              sticker.y,
                                            ),
                                            child: Transform.scale(
                                              scale: _come(
                                                moment,
                                                0.95 + 0.22 * index,
                                                0.3,
                                                Curves.easeOutBack,
                                              ),
                                              child: _Sticker(
                                                sticker,
                                                look: look,
                                                unit: unit,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// A [StoreSticker], in the colours that stand out on [look].
class _Sticker extends StatelessWidget {
  const _Sticker(this.sticker, {required this.look, required this.unit});

  final StoreSticker sticker;
  final StoreLook look;
  final double unit;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: sticker.turn,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: look.sticker,
        borderRadius: BorderRadius.circular(99),
        boxShadow: [
          BoxShadow(
            color: const Color(0x40000000),
            blurRadius: 5 * unit,
            offset: Offset(0, 2 * unit),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          3.6 * unit,
          2.4 * unit,
          4.6 * unit,
          2.4 * unit,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(sticker.icon, size: 6 * unit, color: look.stickerIcon),
            SizedBox(width: 1.8 * unit),
            Text(
              sticker.text,
              style: TextStyle(
                fontFamily: StoreBrand.bodyFont,
                fontWeight: FontWeight.w600,
                fontSize: 4.6 * unit,
                height: 1.1,
                color: look.stickerText,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The last scene of a store video: the logo and the headline on the app's
/// pine, in the middle of the image.
class StoreEnd extends StatelessWidget {
  const StoreEnd({super.key, required this.caption, required this.moment});

  final Caption caption;
  final StoreMoment moment;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: _Background(
      StoreLook.pine,
      moment,
      child: LayoutBuilder(
        builder: (context, space) {
          final isTall = space.maxHeight > space.maxWidth;
          final width = space.maxWidth * (isTall ? 0.84 : 0.46);
          return Center(
            child: SizedBox(
              width: width,
              child: StoreHeadline(
                caption: caption,
                look: StoreLook.pine,
                unit: width / 100,
                logo: true,
                // It holds to the end: nothing follows it.
                moment: StoreMoment(
                  at: moment.at,
                  length: double.infinity,
                  from: moment.from,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// A wide store image (the feature graphic, the App Store's header and
/// search result): the logo and the headline beside the app on a phone, both
/// inside [safe], the part of the image every device shows.
class StoreBanner extends StatelessWidget {
  const StoreBanner({
    super.key,
    required this.caption,
    required this.look,
    required this.device,
    required this.screenSize,
    required this.screen,
    required this.safe,
    this.moment,
  });

  final Caption caption;
  final StoreLook look;
  final StoreDevice device;
  final Size screenSize;
  final Widget screen;

  /// The part every device shows, as fractions of the image.
  final Rect safe;

  /// In a video, where its scene is.
  final StoreMoment? moment;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: _Background(
      look,
      moment,
      child: LayoutBuilder(
        builder: (context, space) {
          final box = Rect.fromLTRB(
            safe.left * space.maxWidth,
            safe.top * space.maxHeight,
            safe.right * space.maxWidth,
            safe.bottom * space.maxHeight,
          );
          // The headline takes the left of the box, as wide as a phone image.
          final unit = box.width * 0.58 / 100;
          // The sun, behind the phone and clear of the words.
          final phone = box.right - box.width * 0.19;
          final sun = (phone - box.left - box.width * 0.6) * 2;
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: phone - sun / 2,
                  top: space.maxHeight * 0.6 - sun / 2,
                  width: sun,
                  height: sun,
                  child: Transform.scale(
                    scale: _come(moment, 0.05, 0.6, Curves.easeOutBack),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: look.sun, width: 9 * unit),
                      ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: box,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 58,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: StoreHeadline(
                            caption: caption,
                            look: look,
                            unit: unit,
                            logo: true,
                            moment: moment,
                          ),
                        ),
                      ),
                      SizedBox(width: box.width * 0.04),
                      Expanded(
                        flex: 38,
                        // Taller than the box: a device that crops the image
                        // still shows the app.
                        child: OverflowBox(
                          maxHeight: space.maxHeight * 0.86,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              (1 - _come(moment, 0.2, 0.65)) * space.maxHeight,
                            ),
                            child: FittedBox(
                              child: SizedBox.fromSize(
                                size: StoreDeviceFrame.sizeOf(screenSize),
                                child: StoreDeviceFrame(
                                  device: device,
                                  screenSize: screenSize,
                                  child: screen,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// The headline's two lines in the app's display font, from the left, a
/// rule under its keyword, and the line under them. Each line is
/// made smaller only if it does not fit.
class StoreHeadline extends StatelessWidget {
  const StoreHeadline({
    super.key,
    required this.caption,
    required this.look,
    required this.unit,
    this.logo = false,
    this.moment,
  });

  final Caption caption;
  final StoreLook look;

  /// In a video, where its scene is: its lines come up one after another.
  final StoreMoment? moment;

  /// A hundredth of the width the headline is drawn for.
  final double unit;

  /// With the logo above it.
  final bool logo;

  @override
  Widget build(BuildContext context) {
    Widget line(String text, Color color, {bool stroke = false}) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Text(
            text,
            maxLines: 1,
            style: TextStyle(
              fontFamily: StoreBrand.displayFont,
              fontWeight: FontWeight.w600,
              fontSize: 15.5 * unit,
              height: 1,
              letterSpacing: -0.3 * unit,
              color: color,
              decoration: TextDecoration.none,
            ),
          ),
          if (stroke)
            Positioned(
              left: 0,
              right: 0,
              bottom: -1.6 * unit,
              height: 0.9 * unit,
              child: ColoredBox(color: look.top),
            ),
        ],
      ),
    );
    var pieces = 0;
    Widget piece(Widget child) {
      final come = _come(moment, 0.1 + 0.09 * pieces++, 0.4);
      return Opacity(
        opacity: come,
        child: Transform.translate(
          offset: Offset(0, (1 - come) * 7 * unit),
          child: child,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (logo) ...[
          piece(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: Size(8 * unit * AppLogoPainter.aspectRatio, 8 * unit),
                  painter: AppLogoPainter(look.keyword, look.top),
                ),
                SizedBox(width: 3 * unit),
                Text(
                  'Open Sky Finance',
                  style: TextStyle(
                    fontFamily: StoreBrand.displayFont,
                    fontWeight: FontWeight.w500,
                    fontSize: 7 * unit,
                    height: 1,
                    color: look.top,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 6 * unit),
        ],
        piece(line(caption.top, look.top)),
        piece(line(caption.keyword, look.keyword, stroke: true)),
        SizedBox(height: 6 * unit),
        piece(
          Text(
            caption.line,
            maxLines: 2,
            style: TextStyle(
              fontFamily: StoreBrand.bodyFont,
              fontSize: 4.7 * unit,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: look.line,
              decoration: TextDecoration.none,
            ),
          ),
        ),
      ],
    );
  }
}

/// The device: a dark body with a thin metal rim and a shadow, the app laid
/// out on its screen at [screenSize], and the system's status bar over it.
/// Drawn at [sizeOf] its screen; whoever places it scales it.
class StoreDeviceFrame extends StatelessWidget {
  const StoreDeviceFrame({
    super.key,
    required this.device,
    required this.screenSize,
    required this.child,
  });

  final StoreDevice device;
  final Size screenSize;
  final Widget child;

  static const _bezel = 11.0;

  /// The device around a screen of [screenSize].
  static Size sizeOf(Size screenSize) =>
      Size(screenSize.width + 2 * _bezel, screenSize.height + 2 * _bezel);

  @override
  Widget build(BuildContext context) {
    final view = MediaQuery.of(context);
    final insets = EdgeInsets.only(top: device.top, bottom: device.bottom);
    return FittedBox(
      child: Container(
        padding: const EdgeInsets.all(_bezel),
        decoration: BoxDecoration(
          color: StoreBrand.ink,
          borderRadius: BorderRadius.circular(device.radius + _bezel),
          border: Border.all(color: const Color(0xFF8A8580), width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 50,
              offset: Offset(0, 24),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(device.radius),
          child: SizedBox.fromSize(
            size: screenSize,
            child: Stack(
              children: [
                MediaQuery(
                  data: view.copyWith(
                    size: screenSize,
                    padding: insets,
                    viewPadding: insets,
                    viewInsets: EdgeInsets.zero,
                  ),
                  child: child,
                ),
                _SystemBars(device),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The time and the signal, Wi-Fi and battery icons, around the iPhone's
/// Dynamic Island or the Android camera, and the iPhone's home indicator.
class _SystemBars extends StatelessWidget {
  const _SystemBars(this.device);

  final StoreDevice device;

  @override
  Widget build(BuildContext context) {
    final isPhone =
        device == StoreDevice.iphone || device == StoreDevice.android;
    final side = device == StoreDevice.iphone ? 34.0 : 22.0;
    const ink = StoreBrand.ink;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            left: side,
            right: side,
            top: 0,
            height: device.top,
            child: Row(
              children: [
                Text(
                  '9:41',
                  style: TextStyle(
                    fontFamily: StoreBrand.bodyFont,
                    fontSize: isPhone ? 16 : 13,
                    fontWeight: FontWeight.w700,
                    color: ink,
                    decoration: TextDecoration.none,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.signal_cellular_alt,
                  size: isPhone ? 17 : 14,
                  color: ink,
                ),
                const SizedBox(width: 5),
                Icon(Icons.wifi, size: isPhone ? 17 : 14, color: ink),
                const SizedBox(width: 5),
                Icon(Icons.battery_full, size: isPhone ? 19 : 15, color: ink),
              ],
            ),
          ),
          if (device == StoreDevice.iphone)
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.only(top: 11),
                width: 118,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF111111),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          if (device == StoreDevice.android)
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: const EdgeInsets.only(top: 11),
                width: 13,
                height: 13,
                decoration: const BoxDecoration(
                  color: Color(0xFF111111),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          if (device.isApple)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                width: isPhone ? 134 : 220,
                height: 5,
                decoration: BoxDecoration(
                  color: ink,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
