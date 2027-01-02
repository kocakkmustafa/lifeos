// Phones of one invented account whose records travel over one server in
// memory: each has its own database file, name and clock. The screens' part is
// played by plain writes to `records`, as every writer of the app makes them.
// That server keeps the version rule of `encrypted_sync_records`. With
// LIFEOS_LOCAL_RECORDS the phones talk to the local database stack instead
// (`supabase/local/lifeos-local-stack.sh records`), each test as a new account.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:http/testing.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart'
    show kEncryptedSyncTable;
import 'package:lifeos/core/sync/record_sync_engine.dart';
import 'package:lifeos/core/sync/record_sync_server.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:sqlite3/sqlite3.dart' show AllowedArgumentCount;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'sync_devices_fixture.dart';

const kPhonesStart = 1789288200000;
String kPhonesAccount = 'synthetic-account-a';
String get kPhonesOwner => 'acct:$kPhonesAccount';

final _localStack = LocalStack.given();

/// The connection ended before the server had the request, or before the phone
/// had the answer.
enum Cut { request, answer }

class _RealHttp extends HttpOverrides {}

/// The database stack on this machine; never another one.
class LocalStack {
  LocalStack._(this._url, this._anonKey, this._serviceKey);

  static LocalStack? given() {
    final env = Platform.environment;
    final url = env['LIFEOS_LOCAL_RECORDS'];
    if (url == null) return null;
    final uri = Uri.parse(url);
    if (uri.scheme != 'http' || uri.host != '127.0.0.1') {
      throw StateError('only the stack on this machine');
    }
    return LocalStack._(
      uri,
      env['LIFEOS_LOCAL_ANON_KEY']!,
      env['LIFEOS_LOCAL_SERVICE_KEY']!,
    );
  }

  final Uri _url;
  final String _anonKey, _serviceKey;
  final _http = IOClient(
    // The test binding answers every request itself.
    HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp()),
  );
  String _token = '';

  /// A new account, signed in; answers with its id.
  Future<String> newAccount() async {
    final name = List.generate(
      24,
      (_) => Random.secure().nextInt(36),
    ).map((i) => i.toRadixString(36)).join();
    final login = jsonEncode({
      'email': 'records-$name@example.invalid',
      'password': 'Aa1!$name',
      'email_confirm': true,
    });
    Future<Json> post(String path, String key) async {
      final r = await _http.post(
        _url.resolve(path),
        headers: {
          'apikey': key,
          'authorization': 'Bearer $key',
          'content-type': 'application/json',
        },
        body: login,
      );
      if (r.statusCode >= 300) throw StateError('$path: ${r.statusCode}');
      return jsonDecode(r.body) as Json;
    }

    final user = await post('/auth/v1/admin/users', _serviceKey);
    final session = await post('/auth/v1/token?grant_type=password', _anonKey);
    _token = session['access_token'] as String;
    return user['id'] as String;
  }

  Future<http.Response> send(http.Request r) async {
    final to = http.Request(
      r.method,
      _url.replace(path: r.url.path, query: r.url.query),
    );
    to.headers
      ..addAll(r.headers)
      ..addAll({'apikey': _anonKey, 'authorization': 'Bearer $_token'});
    to.bodyBytes = r.bodyBytes;
    final answer = await http.Response.fromStream(await _http.send(to));
    return http.Response.bytes(
      answer.bodyBytes,
      answer.statusCode,
      headers: answer.headers,
      request: r,
    );
  }
}

class RecordServer {
  final memory = SyncMemoryServer();

  /// Asked for every request.
  Cut? Function(http.Request r)? cut;
  final requests = <http.Request>[];

  /// Ids erased for good.
  final erased = <String>{};

  Map<String, Json> get rows => memory.rows;

  Future<http.Response> send(http.Request r) async {
    requests.add(r);
    final how = cut?.call(r);
    if (how == Cut.request) throw http.ClientException('cut', r.url);
    final stack = _localStack;
    final response = stack != null
        ? await stack.send(r)
        : r.url.path.endsWith('/rpc/erase_sync_records')
        ? _erase(r)
        : await memory.send(r);
    if (how == Cut.answer) throw http.ClientException('cut', r.url);
    return response;
  }

  http.Response _erase(http.Request r) {
    final ids = (jsonDecode(r.body) as Map)['ids'] as List;
    for (final id in ids.cast<String>()) {
      rows.remove(id);
      erased.add(id);
    }
    return SyncMemoryServer.reply(r, true);
  }
}

class RecordPhone {
  RecordPhone(this.home, this.name, this.file) {
    open();
  }

  final RecordPhones home;
  final String name;
  final File file;
  late AppDatabase db;

  /// This phone's clock against the real one.
  int clock = 0;
  int get now => home.now + clock;

  /// Another installation than the one the file came from.
  String? installation;

  void open() => db = AppDatabase.forTesting(
    NativeDatabase(
      file,
      // The triggers read the time from the database; here it is the phone's.
      setup: (raw) => raw.createFunction(
        functionName: 'julianday',
        argumentCount: const AllowedArgumentCount(1),
        directOnly: false,
        function: (_) => now / 86400000 + 2440587.5,
      ),
    ),
  );

  /// The database file as it is now, to go back to.
  Future<List<int>> copy() async {
    await db.close();
    final bytes = file.readAsBytesSync();
    open();
    return bytes;
  }

  Future<void> goBackTo(List<int> bytes) async {
    await db.close();
    file.writeAsBytesSync(bytes);
    open();
  }

  RecordSyncEngine engine({Set<String>? forms, bool manual = true}) =>
      RecordSyncEngine(
        store: RecordSyncStore(db, kPhonesOwner),
        phone: installation ?? name,
        forms: forms ?? home.forms,
        server: RecordSyncServer(
          client: home.client,
          userId: kPhonesAccount,
          keyResolver: (_, _) async => home.key,
          checkCurrent: () {},
        ),
        key: home.key,
        keyVersion: 1,
        local: <T>(step) => step(),
        manual: manual,
        nowMs: () => now,
      );

  Future<RecordSyncResult> sync({bool manual = true}) =>
      engine(manual: manual).run();

  /// A run that the connection may end.
  Future<bool> trySync({bool manual = true}) async {
    try {
      await sync(manual: manual);
      return true;
    } on http.ClientException {
      return false;
    }
  }

  // --- what the screens do

  Future<RecordRow?> row(String id) =>
      (db.select(db.records)..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<List<RecordRow>> rows() => (db.select(
    db.records,
  )..orderBy([(r) => OrderingTerm(expression: r.id)])).get();

  Future<void> add(
    String id,
    String form,
    Map<String, Object?> payload, {
    String? source,
    String day = '2026-09-13',
  }) {
    final shape = anyRecordFormNamed(form)!;
    return db
        .into(db.records)
        .insert(
          RecordsCompanion.insert(
            id: id,
            ownerRef: Value(kPhonesOwner),
            sourceRef: source ?? 'new/$id',
            kind: shape.kind,
            kindVersion: shape.kindVersion,
            occurredAt: now,
            recordedAt: now,
            localDay: day,
            utcOffsetMinutes: 180,
            source: 'userStated',
            payload: jsonEncode(payload),
            form: Value(form),
            naturalKey: Value(
              naturalKeyOf(shape, localDay: day, payload: payload),
            ),
            // Tasks leave this empty, like their writer.
            updatedAt: Value(form == 'task' ? null : now),
          ),
        );
  }

  Future<void> edit(String id, Map<String, Object?> change) async {
    final r = (await row(id))!;
    final payload = {
      ...jsonDecode(r.payload) as Map<String, Object?>,
      ...change,
    };
    await _write(
      r,
      RecordsCompanion(
        payload: Value(jsonEncode(payload)),
        naturalKey: Value(
          naturalKeyOf(
            anyRecordFormNamed(r.form!)!,
            localDay: r.localDay,
            payload: payload,
          ),
        ),
      ),
    );
  }

  Future<void> delete(String id) async => _write(
    (await row(id))!,
    RecordsCompanion(deleted: const Value(true), deletedAt: Value(now)),
  );

  Future<void> restore(String id) async => _write(
    (await row(id))!,
    const RecordsCompanion(deleted: Value(false), deletedAt: Value(null)),
  );

  Future<void> _write(RecordRow r, RecordsCompanion to) =>
      (db.update(db.records)..where((x) => x.id.equals(r.id))).write(
        to.copyWith(
          revision: Value(r.revision + 1),
          updatedAt: Value(r.form == 'task' ? null : now),
        ),
      );

  // --- what is checked

  Future<Map<String, Object?>> payload(String id) async =>
      jsonDecode((await row(id))!.payload) as Map<String, Object?>;

  Future<bool> has(String id) async => (await row(id))?.deleted == false;

  Future<RecordSyncLine?> line(String id) => (db.select(
    db.recordSync,
  )..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<List<RecordSyncLine>> lines() => (db.select(
    db.recordSync,
  )..orderBy([(r) => OrderingTerm(expression: r.id)])).get();

  Future<String> writesAs() async =>
      (await db.select(db.recordSyncPlaces).getSingle()).deviceId;

  /// The living rows, without what is this phone's own.
  Future<Map<String, Object?>> shown() async => {
    for (final r in await rows())
      if (!r.deleted)
        r.id: [r.form, r.sourceRef, r.localDay, jsonDecode(r.payload)],
  };
}

class RecordPhones {
  RecordPhones({this.forms = const {'task', 'finance_goal'}});

  Set<String> forms;
  final server = RecordServer();
  final key = SecretKey(List.generate(32, (i) => (i * 7 + 1) % 256));
  late final Directory _root;
  late final SupabaseClient client;
  final phones = <String, RecordPhone>{};
  int now = kPhonesStart;

  Future<void> start() async {
    _root = await Directory.systemTemp.createTemp('lifeos_record_phones_');
    final cipher = HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256));
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${_root.path}/hive', cipher: cipher);
    if (_localStack case final stack?) {
      kPhonesAccount = await stack.newAccount();
      now = DateTime.now().millisecondsSinceEpoch;
    }
    ScopeService.setCurrentUserId(kPhonesAccount);
    client = SupabaseClient(
      'https://lifeos-record-phones.invalid',
      'synthetic-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient(server.send),
    );
  }

  RecordPhone phone(String name) => phones[name] ??= RecordPhone(
    this,
    name,
    File('${_root.path}/$name.sqlite'),
  );

  /// The ids the server holds, each with its version and last change.
  Future<Map<String, Object?>> there() async => {
    for (final row
        in await client
            .from(kEncryptedSyncTable)
            .select('id,revision,change_seq')
            .order('id')
            .limit(1000))
      '${row['id']}': [row['revision'], row['change_seq']],
  };

  /// Every phone reads and writes undisturbed until nothing changes.
  Future<void> settle() async {
    server.cut = null;
    for (var round = 0; round < 12; round++) {
      final before = server.requests.where((r) => r.method != 'GET').length;
      final rows = jsonEncode(await there());
      for (final p in phones.values) {
        now += 1000;
        await p.sync();
      }
      if (round > 0 &&
          before == server.requests.where((r) => r.method != 'GET').length &&
          rows == jsonEncode(await there())) {
        return;
      }
    }
    throw StateError('the phones never come to rest');
  }

  List<Json> get kept => HiveService.readConflictAudits(limit: 100000);

  Future<void> stop() async {
    for (final p in phones.values) {
      await p.db.close();
    }
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await _root.delete(recursive: true);
  }
}
