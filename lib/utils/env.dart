/// Build-time configuration passed with `--dart-define` (see BUILD.md).
///
/// Nothing here is a secret: anything compiled into the app can be extracted
/// from it. Keys must be restricted (Android/iOS app restrictions) on the
/// provider's side.
class Env {
  Env._();

  static const String googleApiKey = String.fromEnvironment('GOOGLE_API_KEY');

  static const String leafletMapSearch = String.fromEnvironment(
      'LEAFLET_MAP_SEARCH',
      defaultValue: 'https://nominatim.openstreetmap.org/search');

  static const String leafletAddressSearch = String.fromEnvironment(
      'LEAFLET_ADDRESS_SEARCH',
      defaultValue: 'https://nominatim.openstreetmap.org/reverse');

  static const String geocodingAddrSearch = String.fromEnvironment(
      'GEOCODING_ADDR_SEARCH',
      defaultValue: 'https://maps.googleapis.com/maps/api/geocode/json');
}
