// Draws every store image (App Store and Google Play screenshots, and the
// feature graphic) and films the store videos from the app's own screens, in
// each language, straight into fastlane/. Its name does not end in
// _test.dart, so `flutter test` never runs it by accident. From the
// repository root:
//
//     fvm flutter test test/store/store_screenshots.dart
//
// Run it on Windows, like the goldens, so a re-run changes only what
// changed. The videos need `ffmpeg` on the PATH; `--name "\.jpg"` draws only
// the images.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:open_sky_finance/app/router.dart';
import 'package:open_sky_finance/app/routes.dart';
import 'package:open_sky_finance/data/database/app_database.dart';
import 'package:open_sky_finance/data/repositories/setting_keys.dart';
import 'package:open_sky_finance/services/backup/models/backup_kdf.dart';
import 'package:open_sky_finance/services/backup/models/backup_key.dart';

import '../goldens/demo_data.dart';
import '../pump_app.dart';
import 'store_shot.dart';
import 'store_videos.dart';

/// One size of screenshot a store asks for.
class _Set {
  const _Set(this.path, this.pixels, this.ratio, this.device, this.screen);

  /// Where its files go: `{locale}` is the listing's folder, `{n}` the
  /// screenshot's number.
  final String path;
  final Size pixels;

  /// How many pixels make one logical point.
  final double ratio;
  final StoreDevice device;

  /// The size the app is laid out at inside the device.
  final Size screen;
}

const _phone = Size(390, 844);
const _tablet = Size(768, 1024);

const _ios = 'fastlane/screenshots/{locale}';
const _android = 'fastlane/metadata/android/{locale}/images';

const _sets = [
  // iPhone 6.9".
  _Set('$_ios/iphone_{n}.jpg', Size(1320, 2868), 3, StoreDevice.iphone, _phone),
  // iPhone 6.3" and 6.1".
  _Set(
    '$_ios/iphone63_{n}.jpg',
    Size(1206, 2622),
    3,
    StoreDevice.iphone,
    _phone,
  ),
  // iPad 13".
  _Set('$_ios/ipad_{n}.jpg', Size(2064, 2752), 2, StoreDevice.ipad, _tablet),
  // Google Play takes nothing longer than twice its width.
  _Set(
    '$_android/phoneScreenshots/{n}.jpg',
    Size(1080, 1920),
    3,
    StoreDevice.android,
    _phone,
  ),
  _Set(
    '$_android/sevenInchScreenshots/{n}.jpg',
    Size(2048, 2732),
    2,
    StoreDevice.androidTablet,
    _tablet,
  ),
  _Set(
    '$_android/tenInchScreenshots/{n}.jpg',
    Size(2048, 2732),
    2,
    StoreDevice.androidTablet,
    _tablet,
  ),
];

/// Google Play's feature graphic.
const _featureGraphic = '$_android/featureGraphic.jpg';
const _featureGraphicPixels = Size(1024, 500);

/// The store listing's folder of each language the images are made in.
const storeListings = {'en': 'en-US', 'es': 'es-ES', 'fr': 'fr-FR'};

/// "Now" in every image: Thursday, September 17, 2026.
final _now = DateTime(2026, 9, 17, 9, 41);

/// A screen of the app on its look.
class _Screen {
  const _Screen(this.look, {this.open});

  final StoreLook look;

  /// How to get to it from Home; Home itself when `null`.
  final void Function(GoRouter router)? open;
}

void _balanceSheet(GoRouter router) => router.go(Routes.balanceSheet);
void _transactions(GoRouter router) => router.go(Routes.transactions);
void _budgets(GoRouter router) => router.go(Routes.budgets);
void _reminders(GoRouter router) => router.go(Routes.reminders);
void _backups(GoRouter router) => unawaited(router.push(Routes.backups));

/// The screens, strongest first.
const _screens = [
  _Screen(StoreLook.pine),
  _Screen(StoreLook.paper, open: _balanceSheet),
  _Screen(StoreLook.ink, open: _transactions),
  _Screen(StoreLook.pine, open: _budgets),
  _Screen(StoreLook.paper, open: _reminders),
  _Screen(StoreLook.ink, open: _backups),
];

/// The captions, one a screen: two short lines of headline, the second its
/// keyword, and one line under them. No prices, rankings or other platforms:
/// store_listing_test.dart checks them.
const storeCaptions = <String, List<Caption>>{
  'en': [
    Caption(
      top: 'Your finances,',
      keyword: 'offline',
      line: 'No sign-up, no ads.\nYour data stays on your device.',
    ),
    Caption(
      top: 'Know your',
      keyword: 'net worth',
      line: 'Assets and liabilities,\non one balance sheet',
    ),
    Caption(
      top: 'Every',
      keyword: 'transaction',
      line: 'Income, expenses and transfers,\nday by day',
    ),
    Caption(
      top: 'Monthly',
      keyword: 'budgets',
      line: 'See what is left in each category',
    ),
    Caption(
      top: 'Never miss',
      keyword: 'a bill',
      line: 'Reminders for recurring\nbills and income',
    ),
    Caption(
      top: 'Backups',
      keyword: 'you control',
      line: 'Encrypted files,\nsaved where you choose',
    ),
  ],
  'es': [
    Caption(
      top: 'Tus finanzas,',
      keyword: 'sin conexión',
      line: 'Sin registro ni anuncios.\nTus datos, solo en tu dispositivo.',
    ),
    Caption(
      top: 'Conoce tu',
      keyword: 'patrimonio',
      line: 'Activos y pasivos\nen un solo balance',
    ),
    Caption(
      top: 'Todas tus',
      keyword: 'transacciones',
      line: 'Ingresos, gastos y\ntransferencias, día a día',
    ),
    Caption(
      top: 'Presupuestos',
      keyword: 'mensuales',
      line: 'Mira cuánto queda\nen cada categoría',
    ),
    Caption(
      top: 'No olvides',
      keyword: 'ninguna factura',
      line: 'Recordatorios de facturas\ne ingresos recurrentes',
    ),
    Caption(
      top: 'Tus copias,',
      keyword: 'bajo tu control',
      line: 'Archivos cifrados,\nguardados donde tú elijas',
    ),
  ],
  'fr': [
    Caption(
      top: 'Vos finances,',
      keyword: 'hors ligne',
      line: 'Sans inscription ni publicité.\nVos données restent chez vous.',
    ),
    Caption(
      top: 'Suivez votre',
      keyword: 'valeur nette',
      line: 'Actifs et passifs\ndans un seul bilan',
    ),
    Caption(
      top: 'Toutes vos',
      keyword: 'transactions',
      line: 'Revenus, dépenses et virements,\njour après jour',
    ),
    Caption(
      top: 'Budgets',
      keyword: 'mensuels',
      line: 'Voyez ce qu’il reste\ndans chaque catégorie',
    ),
    Caption(
      top: 'N’oubliez',
      keyword: 'aucune facture',
      line: 'Rappels pour les factures\net revenus récurrents',
    ),
    Caption(
      top: 'Vos sauvegardes,',
      keyword: 'sous contrôle',
      line: 'Fichiers chiffrés,\nenregistrés où vous voulez',
    ),
  ],
};

/// The caption of the feature graphic and of the videos' last scene.
const storeBannerCaptions = <String, Caption>{
  'en': Caption(
    top: 'Personal finance,',
    keyword: 'offline',
    line: 'No sign-up. No ads. No limits.',
  ),
  'es': Caption(
    top: 'Finanzas personales,',
    keyword: 'sin conexión',
    line: 'Sin registro. Sin anuncios. Sin límites.',
  ),
  'fr': Caption(
    top: 'Finances personnelles,',
    keyword: 'hors ligne',
    line: 'Sans inscription. Sans publicité. Sans limites.',
  ),
};

/// A sticker on the device's right edge, [y] down the device from its top (0)
/// to its foot (1, of which the image shows the first 0.8).
StoreSticker _sticker(IconData icon, String text, double y) =>
    StoreSticker(icon: icon, text: text, x: 1, y: y, turn: 0.05);

/// The stickers of a phone's image, by screen: something the screen itself
/// shows, said large, where it hides nothing that matters. Tablets have none:
/// their screens are too small for a sticker to point at anything.
final storeStickers = <String, List<List<StoreSticker>>>{
  'en': [
    [_sticker(Icons.star, 'Your accounts', 0.405)],
    [_sticker(Icons.trending_up, '+5.6%', 0.43)],
    [],
    [],
    [_sticker(Icons.check_circle_outline, 'In one tap', 0.5)],
    [_sticker(Icons.lock_outline, 'Encrypted', 0.145)],
  ],
  'es': [
    [_sticker(Icons.star, 'Tus cuentas', 0.405)],
    [_sticker(Icons.trending_up, '+5,6 %', 0.43)],
    [],
    [],
    [_sticker(Icons.check_circle_outline, 'Un toque', 0.555)],
    [_sticker(Icons.lock_outline, 'Cifradas', 0.145)],
  ],
  'fr': [
    [_sticker(Icons.star, 'Vos comptes', 0.405)],
    [_sticker(Icons.trending_up, '+5,6 %', 0.43)],
    [],
    [],
    [_sticker(Icons.check_circle_outline, 'En un geste', 0.56)],
    [_sticker(Icons.lock_outline, 'Chiffrées', 0.145)],
  ],
};

/// What the sample user typed (names of assets accounts, categories and
/// labels, titles), in Spanish and French; anything missing stays as it is.
const _words = <String, (String, String)>{
  'Checking': ('Cuenta corriente', 'Compte courant'),
  'Savings': ('Ahorros', 'Épargne'),
  'Travel card': ('Tarjeta de viaje', 'Carte de voyage'),
  'Wallet': ('Cartera', 'Portefeuille'),
  'Index fund': ('Fondo indexado', 'Fonds indiciel'),
  'Car loan': ('Préstamo del coche', 'Prêt auto'),
  'Old savings': ('Ahorros antiguos', 'Ancienne épargne'),
  'Salary': ('Salario', 'Salaire'),
  'Other income': ('Otros ingresos', 'Autres revenus'),
  'Housing': ('Vivienda', 'Logement'),
  'Food': ('Comida', 'Alimentation'),
  'Transport': ('Transporte', 'Transports'),
  'Utilities': ('Suministros', 'Charges'),
  'Entertainment': ('Ocio', 'Loisirs'),
  'Health': ('Salud', 'Santé'),
  'Other': ('Otros', 'Autres'),
  'Monthly pay': ('Nómina', 'Paie mensuelle'),
  'Rent': ('Alquiler', 'Loyer'),
  'HOA fees': ('Comunidad', 'Charges de copropriété'),
  'Maintenance': ('Mantenimiento', 'Entretien'),
  'Groceries': ('Supermercado', 'Courses'),
  'Restaurants': ('Restaurantes', 'Restaurants'),
  'Fuel': ('Combustible', 'Carburant'),
  'Car insurance': ('Seguro del coche', 'Assurance auto'),
  'Electricity': ('Electricidad', 'Électricité'),
  'Water': ('Agua', 'Eau'),
  'Movies & events': ('Cine y eventos', 'Cinéma et sorties'),
  'Subscriptions': ('Suscripciones', 'Abonnements'),
  'Video games': ('Videojuegos', 'Jeux vidéo'),
  'Pharmacy': ('Farmacia', 'Pharmacie'),
  'vacation': ('vacaciones', 'vacances'),
  'car': ('coche', 'voiture'),
  'work': ('trabajo', 'travail'),
  'gifts': ('regalos', 'cadeaux'),
  'home': ('casa', 'maison'),
  'Central Market': ('Mercado Central', 'Marché central'),
  'Dinner out': ('Cena fuera', 'Dîner en ville'),
  'Monthly savings': ('Ahorro mensual', 'Épargne mensuelle'),
  'Card payment': ('Pago de la tarjeta', 'Paiement de la carte'),
  'La Plaza Restaurant': ('Restaurante La Plaza', 'Restaurant La Place'),
  'Cinema': ('Cine', 'Cinéma'),
  'Online order': ('Pedido en línea', 'Commande en ligne'),
  'Gas station': ('Gasolinera', 'Station-service'),
  'Bakery': ('Panadería', 'Boulangerie'),
  'Electricity bill': ('Factura de la luz', 'Facture d’électricité'),
  'Phone bill': ('Factura del teléfono', 'Facture de téléphone'),
  'Music subscription': ('Suscripción de música', 'Abonnement musique'),
  'Property tax': ('Impuesto de bienes inmuebles', 'Taxe foncière'),
  'Documents › Open Sky Finance': (
    'Documentos › Open Sky Finance',
    'Documents › Open Sky Finance',
  ),
};

String _word(String language, String text) => switch (language) {
  'es' => _words[text]?.$1 ?? text,
  'fr' => _words[text]?.$2 ?? text,
  _ => text,
};

/// The sample data in [language], with weekly automatic backups, encrypted,
/// the last one this morning.
Future<void> _seed(AppDatabase db, String language) async {
  await seedDemo(db, tr: (text) => _word(language, text));
  for (final (key, value) in [
    (
      SettingKeys.lastBackupAt,
      DateTime(2026, 9, 17, 9, 12).toUtc().toIso8601String(),
    ),
    (SettingKeys.lastBackupDestination, 'automatic'),
    (SettingKeys.lastBackupSize, '219136'),
    (SettingKeys.autoBackupEnabled, 'true'),
    (SettingKeys.autoBackupFolder, 'content://tree/documents'),
    (
      SettingKeys.autoBackupFolderName,
      _word(language, 'Documents › Open Sky Finance'),
    ),
    // As if a password had been set (the costs are not used).
    (
      SettingKeys.backupKey,
      const BackupKey(salt: [1], bytes: [2], kdf: BackupKdf()).toJson(),
    ),
  ]) {
    await db.settingsRepository.set(key, value);
  }
}

void main() {
  for (final set in _sets) {
    final isTablet = set.screen == _tablet;
    for (final MapEntry(key: language, value: listing)
        in storeListings.entries) {
      for (final (i, screen) in _screens.indexed) {
        final path = set.path
            .replaceFirst('{locale}', listing)
            .replaceFirst('{n}', '${i + 1}');
        testWidgets(path, (tester) async {
          await _draw(
            tester,
            path: path,
            pixels: set.pixels,
            ratio: set.ratio,
            language: language,
            screen: screen,
            frame: (app) => StoreShot(
              caption: storeCaptions[language]![i],
              look: screen.look,
              device: set.device,
              screenSize: set.screen,
              screen: app,
              // One way, then the other.
              tilt: (i.isEven ? -1 : 1) * (isTablet ? 0.02 : 0.035),
              stickers: isTablet ? const [] : storeStickers[language]![i],
            ),
          );
        });
      }
    }
  }

  for (final MapEntry(key: language, value: listing) in storeListings.entries) {
    final path = _featureGraphic.replaceFirst('{locale}', listing);
    testWidgets(path, (tester) async {
      await _draw(
        tester,
        path: path,
        pixels: _featureGraphicPixels,
        ratio: 2,
        language: language,
        screen: _screens.first,
        frame: (app) => StoreBanner(
          caption: storeBannerCaptions[language]!,
          look: StoreLook.pine,
          device: StoreDevice.android,
          screenSize: _phone,
          screen: app,
          safe: const Rect.fromLTRB(0.08, 0.1, 0.92, 0.9),
        ),
      );
    });
  }

  for (final MapEntry(key: language, value: listing) in storeListings.entries) {
    // The App Store's app preview, upright on an iPhone.
    testWidgets(storeVideo(listing, 'ios'), (tester) async {
      await _film(
        tester,
        path: storeVideo(listing, 'ios'),
        pixels: const Size(886, 1920),
        language: language,
        scene: (i, app, moment) => StoreShot(
          caption: storeCaptions[language]![i],
          look: _screens[i].look,
          device: StoreDevice.iphone,
          screenSize: _phone,
          screen: app,
          tilt: (i.isEven ? -1 : 1) * 0.035,
          stickers: storeStickers[language]![i],
          moment: moment,
        ),
      );
    }, timeout: const Timeout(Duration(minutes: 20)));

    // Google Play's promo video, which YouTube plays on its side.
    testWidgets(storeVideo(listing, 'android'), (tester) async {
      await _film(
        tester,
        path: storeVideo(listing, 'android'),
        pixels: const Size(1920, 1080),
        language: language,
        scene: (i, app, moment) => StoreBanner(
          caption: storeCaptions[language]![i],
          look: _screens[i].look,
          device: StoreDevice.android,
          screenSize: _phone,
          screen: app,
          safe: const Rect.fromLTRB(0.09, 0.1, 0.91, 0.9),
          moment: moment,
        ),
      );
    }, timeout: const Timeout(Duration(minutes: 20)));
  }
}

/// How long a scene of a video lasts, and its last one, in seconds. Six
/// scenes of 2.6 s and the end make 17.6 s: the App Store takes 15 to 30.
const _sceneLength = 2.6;
const _endLength = 2.0;

/// A video's frames are two pixels to one logical point.
const _filmRatio = 2.0;

/// Films every screen in [language], each as [scene] draws it at each
/// moment, then the logo, on a view of [pixels], into the video at [path].
Future<void> _film(
  WidgetTester tester, {
  required String path,
  required Size pixels,
  required String language,
  required Widget Function(int index, Widget app, StoreMoment moment) scene,
}) async {
  _stage(tester, pixels, _filmRatio);
  final key = GlobalKey();
  final video = (await tester.runAsync(() => StoreVideo.start(path, pixels)))!;
  // The seconds since the scene on screen began.
  final at = ValueNotifier(0.0);
  addTearDown(at.dispose);

  /// Films [length] seconds, thirty frames a second.
  Future<void> roll(double length) async {
    for (var frame = 0; frame < (length * 30).round(); frame++) {
      at.value = frame / 30;
      await tester.pump();
      final rgba = await _pixels(tester, key, _filmRatio);
      await tester.runAsync(() => video.add(rgba));
    }
  }

  debugDisableShadows = false;
  try {
    // The first scene grows over the colour the last one leaves.
    var from = StoreLook.pine.background;
    for (final (index, screen) in _screens.indexed) {
      final before = from;
      at.value = 0;
      // The app is built once a scene: only the frame around it is rebuilt.
      await _open(
        tester,
        language,
        screen,
        (app) => RepaintBoundary(
          key: key,
          child: ValueListenableBuilder(
            valueListenable: at,
            builder: (context, at, _) => scene(
              index,
              app,
              StoreMoment(at: at, length: _sceneLength, from: before),
            ),
          ),
        ),
      );
      await roll(_sceneLength);
      from = screen.look.background;
    }
    final last = from;
    at.value = 0;
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ValueListenableBuilder(
          valueListenable: at,
          builder: (context, at, _) => StoreEnd(
            caption: storeBannerCaptions[language]!,
            moment: StoreMoment(at: at, length: _endLength, from: last),
          ),
        ),
      ),
    );
    // The last app's streams close on a timer: let it run before the test
    // ends.
    await settle(tester);
    await roll(_endLength);
  } finally {
    debugDisableShadows = true;
  }
  await tester.runAsync(video.finish);
}

/// Sets the view to [pixels] at [ratio] of them a point.
void _stage(WidgetTester tester, Size pixels, double ratio) {
  tester.view
    ..devicePixelRatio = ratio
    ..physicalSize = pixels;
  addTearDown(tester.view.reset);
}

/// The app in [language] on [screen], with the sample data, inside [wrap].
Future<ProviderContainer> _open(
  WidgetTester tester,
  String language,
  _Screen screen,
  Widget Function(Widget app) wrap,
) async {
  final container = await pumpApp(
    tester,
    locale: language,
    showHome: screen.open == null,
    now: _now,
    seed: (db) => _seed(db, language),
    wrap: wrap,
  );
  if (screen.open case final open?) {
    open(container.read(routerProvider));
    await settle(tester);
  }
  return container;
}

/// The pixels of what [key] draws, as RGBA.
Future<ByteBuffer> _pixels(
  WidgetTester tester,
  GlobalKey key,
  double ratio,
) async => (await tester.runAsync(() async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: ratio);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  return bytes!.buffer;
}))!;

/// Draws [screen] in [language] inside [frame] on a view of [pixels], and
/// writes it to [path].
Future<void> _draw(
  WidgetTester tester, {
  required String path,
  required Size pixels,
  required double ratio,
  required String language,
  required _Screen screen,
  required Widget Function(Widget app) frame,
}) async {
  _stage(tester, pixels, ratio);
  final key = GlobalKey();
  // The test binding draws shadows as solid outlines unless told not to.
  debugDisableShadows = false;
  try {
    await _open(
      tester,
      language,
      screen,
      (app) => RepaintBoundary(key: key, child: frame(app)),
    );
    // A JPEG: both stores take it, it has no alpha channel, which they turn
    // down, and it weighs a fraction of a PNG.
    final image = img.Image.fromBytes(
      width: pixels.width.round(),
      height: pixels.height.round(),
      bytes: await _pixels(tester, key, ratio),
      numChannels: 4,
    );
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(
        img.encodeJpg(image, quality: 92, chroma: img.JpegChroma.yuv444),
      );
  } finally {
    debugDisableShadows = true;
  }
}
