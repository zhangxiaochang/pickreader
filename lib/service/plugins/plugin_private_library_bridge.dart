import 'package:flutter/material.dart';
import 'package:modu_reader/models/book.dart';
import 'package:modu_reader/models/plugin_manifest.dart';
import 'package:modu_reader/service/plugins/plugin_host.dart';
import 'package:modu_reader/service/plugins/plugin_script_runtime.dart';
import 'package:modu_reader/service/private_library.dart';

typedef PrivateLibraryBookPicker = Future<List<Book>?> Function(
    {required bool Function() isCurrent,
    bool? privateOnly,
    required bool multiple,
    required int limit});

/// Former private-library plugin bridge. Mutating APIs fail closed.
class PluginPrivateLibraryBridge {
  PluginPrivateLibraryBridge(
      {required this.context,
      required this.host,
      required this.pluginId,
      required this.isCurrent,
      this.book,
      PrivateLibrary? library})
      : library = library ?? PrivateLibrary.instance,
        _manifest = host.manifestFor(pluginId);

  final BuildContext context;
  final PluginHost host;
  final String pluginId;
  final bool Function() isCurrent;
  final Book? book;
  final PrivateLibrary library;
  final PluginManifest? _manifest;
  final _revocation = ValueNotifier<bool>(false);
  bool _disposed = false;
  final bool _didCommit = false;

  Iterable<Book> get exposedBooks => const [];
  bool get canReadExposedData => true;
  bool get didCommit => _didCommit;

  bool _current() =>
      !_disposed &&
      context.mounted &&
      isCurrent() &&
      identical(_manifest, host.manifestFor(pluginId)) &&
      host.isScriptRunnable(pluginId) &&
      (_manifest?.capabilities
              .containsAll({'library:private', 'library:private-control'}) ??
          false) &&
      library.active &&
      !library.corrupt;

  void _check() {
    if (!_current()) throw const PluginScriptFailure('cancelled');
  }

  Map<String, Object?> _state() => {
        ...library.pluginState,
        ...library.policyOptionsFor(host.development ? host : null),
      };

  Future<Object?> call(String method, Map<String, dynamic> args) async {
    _check();
    switch (method) {
      case 'privateLibrary.state':
        if (args.isNotEmpty) throw const PluginScriptFailure('permission');
        return _state();
      default:
        throw const PluginScriptFailure('permission');
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _revocation.value = true;
    _revocation.dispose();
  }
}
