import 'package:app_links/app_links.dart';

/// Deep links вида habitflow://habit/{id} — открывают карточку привычки.
class DeepLinkService {
  final AppLinks _appLinks = AppLinks();

  /// habitflow://habit/abc -> 'abc'
  static String? habitIdFromUri(Uri uri) {
    if (uri.scheme != 'habitflow' || uri.host != 'habit') return null;
    final segments = uri.pathSegments;
    if (segments.length != 1 || segments.first.isEmpty) return null;
    return segments.first;
  }

  static String linkForHabit(String id) => 'habitflow://habit/$id';

  Future<Uri?> getInitialLink() async {
    try {
      return await _appLinks.getInitialLink();
    } catch (_) {
      return null;
    }
  }

  Stream<Uri> get linkStream => _appLinks.uriLinkStream;
}
