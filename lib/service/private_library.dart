import 'package:flutter/material.dart';
import 'package:modu_reader/models/book.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Former PIN-protected private library. Kept as a no-op so book queries and
/// sync still compile; every book is visible and syncable.
class PrivateLibrary extends ChangeNotifier {
  PrivateLibrary({SharedPreferences? preferences});

  static final instance = PrivateLibrary();
  static const storageKey = 'privateLibrary_v1';

  int revision = 0;
  int get authenticationSession => 0;
  bool isAuthenticationCurrent(int session) => true;

  set importPolicy(Future<bool?> Function(Book)? policy) {}

  bool get active => false;
  bool get unlocked => true;
  bool get hasPin => false;
  bool get corrupt => false;
  bool get hasPrivateBooks => false;
  bool get showEntry => false;
  bool get enabled => false;
  bool get privateOnly => false;
  bool get autoImport => false;
  bool get lockAfterHide => false;
  bool get hasSyncExclusions => false;

  Map<String, bool> get storedPolicyOptions => const {
        'privateOnly': false,
        'autoImport': false,
        'lockAfterHide': true,
      };

  Map<String, bool> get policyOptions => storedPolicyOptions;

  Map<String, bool> policyOptionsFor(Object? owner) => storedPolicyOptions;

  void setOptionsOverlay(Object owner, Map<String, bool> values,
      {bool Function()? isCurrent}) {}

  void clearOptionsOverlay(Object owner) {}

  Map<String, Object?> get pluginState => const {
        'active': false,
        'enabled': false,
        'unlocked': true,
        'hasPin': false,
        'privateOnly': false,
        'autoImport': false,
        'lockAfterHide': true,
      };

  bool isPrivate(Book book) => false;

  Set<String> get syncExcludedBookIds => const {};

  Set<int> get syncExcludedLocalBookIds => const {};

  bool isPrivateSource({String? md5, String? filePath}) => false;

  String get syncExclusionToken => '[]';

  bool canSyncSource({String? md5, String? filePath}) => true;

  bool canSyncBook(Book book) => true;

  bool canSyncHistory(String id, {bool unscoped = false}) => true;

  bool canRead(Book book) => true;

  bool isVisible(Book book) => true;

  bool canReadHistory(String id, {bool unscoped = false}) => true;

  Future<void> protectHistory(String id) async {}

  String bookPredicate([String alias = '']) => '1';

  String bookIdPredicate([String column = 'book_id']) => '1';

  void setPluginActive(bool value) {}

  void lock() {}

  void cancelPendingAuthentication() {}

  Future<void> setOptions(
      {bool? privateOnly,
      bool? autoImport,
      bool? lockAfterHide,
      bool Function()? isCurrent}) async {}

  Future<void> setBooksPrivate(Iterable<Book> books, bool value,
      {bool Function()? isCurrent}) async {}

  Future<void> setEnabled(bool value) async {}

  Future<void> onImported(Book book, {required bool isNew}) async {}

  Future<void> registerImportedId(Book book) async {}

  Future<bool> unlock([String pin = '']) async => true;

  Future<void> setPin(String? pin) async {}

  Future<bool> requestUnlock(BuildContext context,
          {bool force = false,
          bool Function()? isCurrent,
          Listenable? invalidation}) async =>
      true;

  Future<void> open(BuildContext context,
      {bool showPolicyOptions = true, Object? optionsOwner}) async {}

  Future<bool> authorizeDeactivate(BuildContext context) async => true;

  Future<void> clearProtection() async {}
}

class PrivateBookGate extends StatelessWidget {
  const PrivateBookGate(
      {super.key,
      required this.book,
      required this.builder,
      this.reader = false});
  final Book book;
  final WidgetBuilder builder;
  final bool reader;

  @override
  Widget build(BuildContext context) => builder(context);
}
