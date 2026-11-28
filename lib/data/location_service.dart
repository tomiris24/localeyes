import 'package:geolocator/geolocator.dart';

/// Why a fix could not be taken, in words a traveller can act on.
class LocationFailure implements Exception {
  const LocationFailure(this.message, {this.openSettings = SettingsTarget.none});

  final String message;

  /// Which settings screen would fix it, when one would.
  final SettingsTarget openSettings;
}

enum SettingsTarget { none, location, app }

/// The phone's GPS, behind one call.
///
/// Every refusal comes back as a [LocationFailure] with a message, so the
/// screen never has to know the geolocator's enums — and never crashes on a
/// permission the traveller said no to.
class LocationService {
  const LocationService();

  /// Checks the hardware, asks for the permission if it has not been asked
  /// yet, then takes one high-accuracy reading.
  Future<Position> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'Location is switched off on this phone. Turn it on to geotag the '
        'photo.',
        openSettings: SettingsTarget.location,
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // "Don't ask again" on Android, or "Never" on iOS: the dialog will not
    // come back, so the only way out is the app's own settings page.
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        'LocalEyes may not use your location. Allow it in Settings to geotag '
        'photos.',
        openSettings: SettingsTarget.app,
      );
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
        'Without location the photo is saved without coordinates.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  /// Opens whichever settings screen the failure points at.
  Future<void> openSettingsFor(SettingsTarget target) async => switch (target) {
    SettingsTarget.location => Geolocator.openLocationSettings(),
    SettingsTarget.app => Geolocator.openAppSettings(),
    SettingsTarget.none => Future<void>.value(),
  };
}
