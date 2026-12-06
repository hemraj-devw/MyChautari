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

  /// OpenStreetMap's Nominatim policy requires an identifying User-Agent;
  /// requests with a generic one may be blocked.
  static const Map<String, String> osmHeaders = {
    'User-Agent': 'MyChautari/1.0 (https://mychautari.net)',
    'Accept': 'application/json',
  };

  static const String geocodingAddrSearch = String.fromEnvironment(
      'GEOCODING_ADDR_SEARCH',
      defaultValue: 'https://maps.googleapis.com/maps/api/geocode/json');
}
