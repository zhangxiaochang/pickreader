class WebdavTransferResult {
  const WebdavTransferResult({
    required this.syncInfo,
    this.enabled,
    this.autoSync,
    this.wifiOnly,
    this.notifyOnComplete,
  });

  final Map<String, dynamic> syncInfo;
  final bool? enabled;
  final bool? autoSync;
  final bool? wifiOnly;
  final bool? notifyOnComplete;
}

class WebdavConfigTransfer {
  const WebdavConfigTransfer._();

  static Map<String, dynamic> createPayload({
    required Map<String, dynamic> syncInfo,
    required bool enabled,
    required bool autoSync,
    required bool wifiOnly,
    required bool notifyOnComplete,
  }) {
    final config = <String, dynamic>{
      'type': 'webdav',
      'url': syncInfo['url']?.toString() ?? '',
      'username': syncInfo['username']?.toString() ?? '',
      'autoSync': autoSync,
      'wifiOnly': wifiOnly,
      'notifyOnComplete': notifyOnComplete,
    };
    for (final key in const ['remoteRoot', 'allowInsecure']) {
      if (syncInfo.containsKey(key)) config[key] = syncInfo[key];
    }
    return <String, dynamic>{
      'backendType': 'webdav',
      'config': config,
      'password': syncInfo['password']?.toString() ?? '',
      'enabled': enabled,
    };
  }

  /// Accepts both Modu's payload and the object produced by ReadAny's sync
  /// ConfigTransfer component.
  static WebdavTransferResult parse(Map<String, dynamic> data) {
    final backendType = data['backendType'];
    if (backendType != null && backendType != 'webdav') {
      throw const FormatException('该代码不是 WebDAV 配置');
    }
    final rawConfig = data['config'];
    final config = rawConfig is Map
        ? Map<String, dynamic>.from(rawConfig)
        : Map<String, dynamic>.from(data);
    final type = config['type'];
    if (type != null && type != 'webdav') {
      throw const FormatException('该代码不是 WebDAV 配置');
    }
    final url = config['url'];
    if (url is! String) {
      throw const FormatException('WebDAV 配置缺少服务器地址');
    }
    final result = <String, dynamic>{
      ...config,
      'url': url.trim(),
      'username': config['username']?.toString() ?? '',
      'password':
          data['password']?.toString() ?? config['password']?.toString() ?? '',
    };
    return WebdavTransferResult(
      syncInfo: result,
      enabled: data['enabled'] is bool ? data['enabled'] as bool : null,
      autoSync: _readBool(config, data, 'autoSync'),
      wifiOnly: _readBool(config, data, 'wifiOnly'),
      notifyOnComplete: _readBool(config, data, 'notifyOnComplete'),
    );
  }

  static bool? _readBool(
    Map<String, dynamic> config,
    Map<String, dynamic> data,
    String key,
  ) {
    final value = config[key] ?? data[key];
    return value is bool ? value : null;
  }
}
