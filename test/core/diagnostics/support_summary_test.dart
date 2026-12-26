import 'dart:collection';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/diagnostics/support_summary.dart';

const _marker = 'SYNTHETIC_PRIVATE_NOTE_TOKEN_ACCOUNT_PATH_8e4f';
final _time = DateTime.parse('2026-10-20T12:30:00+03:00');
const _keys = {
  'app_version',
  'build_number',
  'os_family',
  'generated_at_utc',
  'schema_version',
  'sync_status',
  'sync_error_code',
};

SupportSummary _build(SupportSummaryFields fields) => buildSupportSummary(
  fields: fields,
  osFamily: SupportOsFamily.android,
  generatedAt: _time,
);

class _Poison {
  @override
  String toString() => throw StateError(_marker);

  @override
  bool operator ==(Object other) => throw StateError(_marker);

  @override
  int get hashCode => 0;
}

class _KeyGuardMap extends MapBase<String, dynamic> {
  _KeyGuardMap(this._data, this.allowed);
  final Map<String, dynamic> _data;
  final Set<String> allowed;
  final readKeys = <String>{};

  @override
  dynamic operator [](Object? key) {
    if (key is! String || !allowed.contains(key)) {
      throw StateError('Forbidden metadata key access');
    }
    readKeys.add(key);
    return _data[key];
  }

  @override
  Iterable<String> get keys =>
      throw StateError('Metadata enumeration forbidden');
  @override
  void operator []=(String key, dynamic value) =>
      throw UnsupportedError('read only');
  @override
  void clear() => throw UnsupportedError('read only');
  @override
  dynamic remove(Object? key) => throw UnsupportedError('read only');
}

void main() {
  test(
    'projection reads five exact keys, never free-form diagnostics fields',
    () {
      final app = _KeyGuardMap(
        {
          'appVersion': '1.6.1',
          'buildNumber': 27,
          'schemaVersion': 9,
          'userId': _marker,
          'deviceId': _marker,
          'account': _marker,
          'path': _marker,
          'note': _marker,
          'token': _marker,
          'lastSelfCheckSummary': _marker,
          'logs': [_marker],
        },
        {'appVersion', 'buildNumber', 'schemaVersion'},
      );
      final scope = _KeyGuardMap(
        {
          'syncEnabled': true,
          'syncStatus': 'error',
          'lastSyncError': _marker,
          'lastSyncAtEpochMs': _marker,
          'conflictAudits': [_marker],
        },
        {'syncEnabled', 'syncStatus'},
      );
      final result = _build(
        SupportSummaryFields.fromMetadata(appMeta: app, scopedMeta: scope),
      );
      expect(app.readKeys, {'appVersion', 'buildNumber', 'schemaVersion'});
      expect(scope.readKeys, {'syncEnabled', 'syncStatus'});
      expect(jsonDecode(result.toJson()), {
        'app_version': '1.6.1',
        'build_number': '27',
        'os_family': 'android',
        'generated_at_utc': '2026-10-20T09:30:00.000Z',
        'schema_version': 9,
        'sync_status': 'error',
        'sync_error_code': 'sync_error',
      });
      expect(result.toJson(), isNot(contains(_marker)));
    },
  );

  test('version is only a bounded three-part numeric string', () {
    for (final invalid in <Object?>[
      null,
      161,
      1.61,
      true,
      _Poison(),
      ['1.6.1'],
      {'v': '1.6.1'},
      '',
      ' 1.6.1',
      '1.6.1 ',
      '1.6.1\n',
      '01.6.1',
      '1.6',
      '1.6.1+27',
      '1.6.1-private',
      '1000.6.1',
      '１.６.１',
      _marker,
    ]) {
      final result = _build(SupportSummaryFields(appVersion: invalid));
      expect(result.appVersion, isNull);
      expect(result.toJson(), isNot(contains(_marker)));
    }
    for (final valid in ['0.0.0', '1.6.1', '999.999.999']) {
      expect(_build(SupportSummaryFields(appVersion: valid)).appVersion, valid);
    }
  });

  test(
    'build and schema reject coercions, suffixes and out-of-bound values',
    () {
      for (final invalid in <Object?>[
        null,
        0,
        -1,
        27.0,
        true,
        1000000000,
        '027',
        '27\n',
        '27-private',
        '27 $_marker',
        _Poison(),
        ['27'],
        {'build': 27},
      ]) {
        expect(
          _build(SupportSummaryFields(buildNumber: invalid)).buildNumber,
          isNull,
        );
      }
      for (final valid in <Object>[1, 27, 999999999, '1', '27', '999999999']) {
        expect(
          _build(SupportSummaryFields(buildNumber: valid)).buildNumber,
          '$valid',
        );
      }
      for (final invalid in <Object?>[
        null,
        '9',
        9.0,
        -1,
        1000000,
        true,
        _Poison(),
      ]) {
        expect(
          _build(SupportSummaryFields(schemaVersion: invalid)).schemaVersion,
          isNull,
        );
      }
      for (final valid in [0, 9, 999999]) {
        expect(
          _build(SupportSummaryFields(schemaVersion: valid)).schemaVersion,
          valid,
        );
      }
    },
  );

  test('sync maps only typed preference plus closed saved status codes', () {
    const cases = <(Object?, Object?, String, String)>[
      (false, 'error', 'disabled', 'not_collected'),
      (true, null, 'enabled_idle', 'not_collected'),
      (true, 'syncing', 'syncing', 'not_collected'),
      (true, 'success', 'success', 'not_collected'),
      (true, 'update_app', 'update_app', 'not_collected'),
      (true, 'error', 'error', 'sync_error'),
      (null, 'success', 'unknown', 'not_collected'),
      ('true', 'error', 'unknown', 'not_collected'),
      (true, 'error\n$_marker', 'unknown', 'not_collected'),
      (true, 'ERROR', 'unknown', 'not_collected'),
    ];
    for (final (enabled, status, expectedStatus, expectedError) in cases) {
      final result = _build(
        SupportSummaryFields(syncEnabled: enabled, syncStatus: status),
      );
      expect(result.syncStatus.code, expectedStatus);
      expect(result.syncErrorCode.code, expectedError);
      expect(result.toJson(), isNot(contains(_marker)));
    }
    final poison = _build(
      SupportSummaryFields(syncEnabled: true, syncStatus: _Poison()),
    );
    expect(poison.syncStatus, SupportSyncStatus.unknown);
  });

  test(
    'all OS families serialize only enum names and output has seven keys',
    () {
      for (final family in SupportOsFamily.values) {
        final result = buildSupportSummary(
          fields: const SupportSummaryFields(),
          osFamily: family,
          generatedAt: _time,
        );
        final data = result.toJsonMap();
        expect(data.keys.toSet(), _keys);
        expect(data['os_family'], family.name);
        expect(data['generated_at_utc'], '2026-10-20T09:30:00.000Z');
        expect(data['app_version'], isNull);
        expect(data['build_number'], isNull);
        expect(data['schema_version'], isNull);
      }
    },
  );
}
