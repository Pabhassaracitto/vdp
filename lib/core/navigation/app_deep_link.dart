/// Small, pure parser for the hash routes used by the web preview.
///
/// Beta uses routes such as `#/vithi?javana=009` and `#/compare?a=009`, while
/// the Flutter matrix already accepts `?view=associations`. Keep both forms so
/// a shared example does not depend on which hybrid surface opened it. Beta's
/// three-digit citta IDs are normalized to the Flutter data's `CI_` IDs.
class AppDeepLink {
  const AppDeepLink({
    required this.route,
    required this.queryParameters,
  });

  final String route;
  final Map<String, String> queryParameters;

  bool get isVithi => route == 'vithi';
  bool get isMatrix => route == 'matrix' || route == 'compare';

  String? get vithiId => queryParameters['vithi'];

  /// One-based moment number. Invalid, zero and negative values are ignored.
  int? get moment {
    final value = int.tryParse(queryParameters['moment'] ?? '');
    return value != null && value > 0 ? value : null;
  }

  String? get cittaId => _canonicalCittaId(
        queryParameters['citta'] ?? queryParameters['a'],
      );
  String? get javanaId => _canonicalCittaId(queryParameters['javana']);
  String? get cetasikaId => queryParameters['cetasika'];
  String? get direction => queryParameters['direction'];
  bool get wantsAssociationExplorer =>
      queryParameters['view'] == 'associations' || route == 'compare';

  /// Parses a complete browser URL, a hash fragment, or a bare query string.
  /// Returns null for an empty or malformed location.
  static AppDeepLink? parse(String location) {
    if (location.trim().isEmpty) return null;
    final uri = Uri.tryParse(location);
    if (uri == null) return null;

    if (uri.hasScheme) {
      if (uri.hasFragment) return _parseFragment(uri.fragment);
      return AppDeepLink(route: 'home', queryParameters: uri.queryParameters);
    }
    if (uri.hasFragment || location.startsWith('#')) {
      return _parseFragment(uri.fragment);
    }
    if (uri.path.startsWith('/')) return _parseFragment(uri.toString());
    return AppDeepLink(route: 'home', queryParameters: uri.queryParameters);
  }

  static String? _canonicalCittaId(String? value) {
    if (value == null) return null;
    return RegExp(r'^\d{3}$').hasMatch(value) ? 'CI_$value' : value;
  }

  static AppDeepLink? _parseFragment(String fragment) {
    var value = fragment.trim();
    if (value.isEmpty) return null;
    if (value.startsWith('#')) value = value.substring(1);
    if (value.isEmpty) return null;

    final uri = Uri.tryParse(value);
    if (uri == null) return null;
    final segments = uri.path.split('/').where((part) => part.isNotEmpty);
    final route = segments.isEmpty ? 'home' : segments.last.toLowerCase();
    return AppDeepLink(route: route, queryParameters: uri.queryParameters);
  }
}
