extension GoRouterStrings on String {
  String removeAllSlashes() {
    return replaceAll('/', '');
  }

  String subPageRemoveSlashes() {
    return replaceAll('/', '');
  }

  String goRouterFixKeySubPage({required bool isSubPage}) {
    if (isSubPage) {
      return replaceAll('/', '');
    } else {
      return this;
    }
  }

  /// Returns the first page path, e.g.:
  /// "/" => "/"
  /// "/home" => "/home"
  /// "/home/details" => "/home"
  String get firstPage {
    final uri = Uri.parse(this);

    if (uri.pathSegments.isEmpty) {
      return '/'; // root page
    }

    return '/${uri.pathSegments.first}';
  }

  /// `/` → true
  bool get isAppRoot {
    final uri = Uri.parse(this);
    return uri.pathSegments.isEmpty;
  }

  /// `/home` → true
  /// `/home/details` → false
  bool get isFirstLevel {
    final uri = Uri.parse(this);
    return uri.pathSegments.length <= 1;
  }

  /// Root of a branch (StatefulShellRoute)
  /// `/tab1` → true
  /// `/tab1/page` → false
  bool get isBranchRoot {
    final uri = Uri.parse(this);
    return uri.pathSegments.length == 1;
  }

  /// Count of `/` in path
  int get slashCount {
    return split('/').where((e) => e.isNotEmpty).length;
  }
}
