import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as digest;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;

/// LIFE-142 · taşıma paketi (A-küçük) kabı.
///
/// Düzen: `LXT1` · u32 başlık uzunluğu · düz başlık · parçalar.
/// Her parça: u32 uzunluk (şifreli metin + 16 B etiket) · şifreli metin · etiket.
/// - Parça 0 = şifreli manifest (`files[]`: ad, boyut, sha256).
/// - Sonraki parçalar = girişlerin ham baytları art arda, 64 KiB'lık dilimler.
/// - AES-256-GCM; anahtar = HKDF-SHA256(kod baytları, başlık tuzu).
///   Nonce = 4 B önek (HKDF) ‖ 8 B sayaç. AAD = SHA-256(başlık) ‖ sayaç ‖
///   "son parça" bayrağı → sıra değişimi, parça atma, KESİLME ve kurcalama
///   etiketle yakalanır.
///
/// Okuma hiçbir kalıcı yere yazmaz: yalnız çağıranın verdiği hazırlık
/// dizinine çıkarır ve her şeyi doğrular. Hata iletileri kodu içermez.
enum TransferFailure {
  /// Ne bir taşıma dosyası ne de tanınan bir başlık.
  notAPackage,

  /// Başlık biçimi bozuk / yinelenen ya da bilinmeyen alan / sınır aşımı.
  malformedHeader,

  /// Paket bu uygulamadan daha YENİ (fmt ya da veri tabanı şeması).
  newerFormat,

  /// Kod yanlış ya da dosya bozulmuş/kurcalanmış (ikisi ayırt edilemez).
  wrongCodeOrCorrupted,

  /// Dosya erken bitti (son parça yok).
  truncated,

  /// Son parçadan sonra fazladan bayt var.
  trailingData,

  /// Manifest geçersiz ya da güvensiz bir ad içeriyor.
  manifestInvalid,

  /// Açılan baytlar manifestle (boyut/sha256) uyuşmuyor.
  entryMismatch,

  /// Kaynak dosya yazma sırasında değişti.
  sourceChanged,
}

class TransferFormatException implements Exception {
  const TransferFormatException(this.failure);
  final TransferFailure failure;

  @override
  String toString() => 'TransferFormatException(${failure.name})';
}

/// Düz başlık: yalnız bu altı alan; bilinmeyen/yinelenen alan reddedilir.
final class TransferHeader {
  TransferHeader({
    required this.fmt,
    required this.app,
    required this.appVersion,
    required this.dbSchema,
    required this.createdAt,
    required Uint8List salt,
  }) : salt = Uint8List.fromList(salt);

  static const int supportedFmt = 1;
  static const String appName = 'lifeos';
  static const int saltLength = 16;

  /// Her paket için yeni, rastgele tuz (CSPRNG).
  static Uint8List freshSalt() {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(saltLength, (_) => rng.nextInt(256)),
    );
  }

  final int fmt;
  final String app;
  final String appVersion;
  final int dbSchema;
  final String createdAt;
  final Uint8List salt;

  /// Kanonik bayt: anahtarlar sıralı, boşluksuz. Okuma bu baytın BİREBİR
  /// aynısını ister; böylece yinelenen alan, ek boşluk ya da sıra oyunu ret.
  Uint8List toBytes() => Uint8List.fromList(
    utf8.encode(
      jsonEncode(<String, Object>{
        'app': app,
        'appVersion': appVersion,
        'createdAt': createdAt,
        'dbSchema': dbSchema,
        'fmt': fmt,
        'salt': base64Encode(salt),
      }),
    ),
  );

  static TransferHeader parse(Uint8List bytes) {
    const bad = TransferFormatException(TransferFailure.malformedHeader);
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw bad;
    }
    if (decoded is! Map<String, dynamic>) throw bad;
    final fmt = decoded['fmt'];
    // Daha yeni biçim başlığa alan ekleyebilir; "dosya bozuk" değil
    // "uygulamayı güncelle" denir. Hiçbir şey açılmaz.
    if (fmt is int && fmt > supportedFmt && decoded['app'] == appName) {
      throw const TransferFormatException(TransferFailure.newerFormat);
    }
    if (decoded.length != 6) throw bad;
    final app = decoded['app'];
    final appVersion = decoded['appVersion'];
    final dbSchema = decoded['dbSchema'];
    final createdAt = decoded['createdAt'];
    final saltB64 = decoded['salt'];
    if (fmt is! int ||
        app is! String ||
        appVersion is! String ||
        dbSchema is! int ||
        createdAt is! String ||
        saltB64 is! String) {
      throw bad;
    }
    final Uint8List salt;
    try {
      salt = base64Decode(saltB64);
    } on FormatException {
      throw bad;
    }
    if (salt.length != saltLength || fmt < 1 || dbSchema < 1) throw bad;
    final header = TransferHeader(
      fmt: fmt,
      app: app,
      appVersion: appVersion,
      dbSchema: dbSchema,
      createdAt: createdAt,
      salt: salt,
    );
    // Yinelenen alan jsonDecode'da sessizce birleşir; kanonik yeniden
    // kodlama kısalır → eşitlik bozulur.
    if (!_equal(header.toBytes(), bytes)) throw bad;
    return header;
  }
}

/// Paketteki bir giriş (manifest satırı).
final class TransferEntryInfo {
  const TransferEntryInfo({
    required this.name,
    required this.size,
    required this.sha256,
  });
  final String name;
  final int size;
  final String sha256;

  Map<String, Object> toJson() => {
    'name': name,
    'sha256': sha256,
    'size': size,
  };
}

/// Yazılacak giriş: ad + (hazırlanmış, tutarlı) kaynak dosya.
final class TransferEntry {
  const TransferEntry(this.name, File this.file) : bytes = null;

  /// Bellekten giriş (örn. `keys.json`): diske HİÇ yazılmaz.
  TransferEntry.bytes(this.name, List<int> data)
    : file = null,
      bytes = Uint8List.fromList(data);

  final String name;
  final File? file;
  final Uint8List? bytes;

  Stream<List<int>> open() =>
      bytes != null ? Stream.value(bytes!) : file!.openRead();
}

/// Hazırlık dizinine çıkarılmış, doğrulanmış paket.
final class StagedTransfer {
  const StagedTransfer({
    required this.header,
    required this.entries,
    required this.stagingDir,
    this.memory = const {},
  });
  final TransferHeader header;
  final List<TransferEntryInfo> entries;
  final Directory stagingDir;

  /// `stage(memoryEntries: …)` ile istenen girişlerin baytları (diske yazılmaz).
  final Map<String, Uint8List> memory;

  File fileOf(String name) => File(p.join(stagingDir.path, name));
  bool has(String name) => entries.any((e) => e.name == name);
}

abstract final class TransferFormat {
  static const List<int> magic = [0x4c, 0x58, 0x54, 0x31]; // "LXT1"
  static const int chunkSize = 64 * 1024;
  static const int tagLength = 16;
  static const int maxHeaderBytes = 64 * 1024;
  static const int maxManifestBytes = 64 * 1024;
  static const int maxEntries = 256;
  static const int maxEntryNameLength = 128;
  // Cihaz verisi için gerçekçi üst sınır; bellek ayrılmaz (akış).
  static const int maxEntryBytes = 16 * 1024 * 1024 * 1024;

  /// Test seam: manifestte YALAN söyleyen ama AEAD'si geçerli paket üretir.
  @visibleForTesting
  static List<TransferEntryInfo> Function(List<TransferEntryInfo>)?
  debugManifestOverride;

  static const int codeLength = 16;

  static void _requireCode(List<int> code) {
    if (code.length != codeLength) {
      throw ArgumentError('transfer code must be $codeLength bytes');
    }
  }

  static final RegExp _safeName = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$');
  static final RegExp _hex64 = RegExp(r'^[0-9a-f]{64}$');
  static final AesGcm _aes = AesGcm.with256bits();

  static bool isSafeName(String name) =>
      name.isNotEmpty &&
      name.length <= maxEntryNameLength &&
      _safeName.hasMatch(name) &&
      !name.contains('..');

  // ── yazma ────────────────────────────────────────────────────────────

  /// [destination]'a paketi yazar (önce `.partial`, sonra atomik yeniden
  /// adlandırma). Kaynaklar yazma sırasında değişirse [TransferFailure
  /// .sourceChanged]. Hata halinde `.partial` silinir.
  static Future<void> write({
    required File destination,
    required TransferHeader header,
    required List<int> code,
    required List<TransferEntry> entries,
  }) async {
    _requireCode(code);
    if (entries.isEmpty || entries.length > maxEntries) {
      throw const TransferFormatException(TransferFailure.manifestInvalid);
    }
    final seen = <String>{};
    for (final entry in entries) {
      // APFS/Android varsayılanı harf duyarsız olabilir: A.hive ≡ a.hive.
      if (!isSafeName(entry.name) || !seen.add(entry.name.toLowerCase())) {
        throw const TransferFormatException(TransferFailure.manifestInvalid);
      }
    }
    // 1. geçiş: boyut + sha256.
    final infos = <TransferEntryInfo>[];
    for (final entry in entries) {
      infos.add(await _measure(entry));
    }
    final declared = debugManifestOverride?.call(infos) ?? infos;
    final manifest = Uint8List.fromList(
      utf8.encode(
        jsonEncode({'files': declared.map((e) => e.toJson()).toList()}),
      ),
    );
    if (manifest.length > maxManifestBytes) {
      throw const TransferFormatException(TransferFailure.manifestInvalid);
    }

    final headerBytes = header.toBytes();
    if (headerBytes.length > maxHeaderBytes) {
      throw const TransferFormatException(TransferFailure.malformedHeader);
    }
    final keys = await _deriveKeys(code, header.salt);
    final headerHash = digest.sha256.convert(headerBytes).bytes;

    final partial = File('${destination.path}.partial');
    final sink = partial.openWrite();
    try {
      sink.add(magic);
      sink.add(_u32(headerBytes.length));
      sink.add(headerBytes);

      var counter = 0;
      var current = manifest;
      final iterator = StreamIterator(_dataChunks(entries, infos));
      while (true) {
        final hasNext = await iterator.moveNext();
        final box = await _seal(
          current,
          keys: keys,
          headerHash: headerHash,
          counter: counter++,
          isFinal: !hasNext,
        );
        sink.add(_u32(box.length));
        sink.add(box);
        if (counter % 16 == 0) await sink.flush(); // geri basınç
        if (!hasNext) break;
        current = iterator.current;
      }
      await sink.flush();
      await sink.close();
      await partial.rename(destination.path);
    } catch (_) {
      try {
        await sink.close();
      } catch (_) {}
      if (partial.existsSync()) partial.deleteSync();
      rethrow;
    }
  }

  static Future<TransferEntryInfo> _measure(TransferEntry entry) async {
    var size = 0;
    final out = _DigestSink();
    final input = digest.sha256.startChunkedConversion(out);
    await for (final block in entry.open()) {
      size += block.length;
      input.add(block);
    }
    input.close();
    if (size > maxEntryBytes) {
      throw const TransferFormatException(TransferFailure.manifestInvalid);
    }
    return TransferEntryInfo(
      name: entry.name,
      size: size,
      sha256: out.value.toString(),
    );
  }

  /// Girişlerin ham baytlarını tam 64 KiB'lık dilimlere böler (son dilim kısa
  /// olabilir, boş dilim yok). Okurken ikinci kez özetler: kaynak değiştiyse
  /// [TransferFailure.sourceChanged].
  static Stream<Uint8List> _dataChunks(
    List<TransferEntry> entries,
    List<TransferEntryInfo> infos,
  ) async* {
    final buffer = BytesBuilder(copy: false);
    for (var i = 0; i < entries.length; i++) {
      var size = 0;
      final out = _DigestSink();
      final input = digest.sha256.startChunkedConversion(out);
      await for (final block in entries[i].open()) {
        size += block.length;
        input.add(block);
        var offset = 0;
        while (offset < block.length) {
          final take = (chunkSize - buffer.length) < (block.length - offset)
              ? chunkSize - buffer.length
              : block.length - offset;
          buffer.add(block.sublist(offset, offset + take));
          offset += take;
          if (buffer.length == chunkSize) yield buffer.takeBytes();
        }
      }
      input.close();
      if (size != infos[i].size || out.value.toString() != infos[i].sha256) {
        throw const TransferFormatException(TransferFailure.sourceChanged);
      }
    }
    if (buffer.length > 0) yield buffer.takeBytes();
  }

  // ── okuma ────────────────────────────────────────────────────────────

  /// Paketi doğrular ve [stagingDir]'e çıkarır. Çağıranın kalıcı verisine
  /// DOKUNMAZ. Başarısızlıkta çıkarılan dosyalar silinir ve
  /// [TransferFormatException] atılır.
  ///
  /// [maxDbSchema]: bu uygulamanın bildiği en yeni veri tabanı şeması; daha
  /// yenisini taşıyan paket REDDEDİLİR (hiçbir şey çıkarılmaz).
  static Future<StagedTransfer> stage({
    required File package,
    required List<int> code,
    required Directory stagingDir,
    required int maxDbSchema,
    Set<String> memoryEntries = const {},
  }) async {
    _requireCode(code);
    final memory = <String, Uint8List>{};
    final created = <File>[];
    IOSink? sink;
    RandomAccessFile? raf;
    try {
      raf = await package.open();
      final length = await raf.length();
      var position = 0;

      Future<Uint8List> read(int count) async {
        if (count > length - position) {
          throw const TransferFormatException(TransferFailure.truncated);
        }
        final bytes = await raf!.read(count);
        if (bytes.length != count) {
          throw const TransferFormatException(TransferFailure.truncated);
        }
        position += count;
        return bytes;
      }

      if (length < magic.length + 4) {
        throw const TransferFormatException(TransferFailure.notAPackage);
      }
      final head = await read(magic.length);
      if (!_equal(head, magic)) {
        throw const TransferFormatException(TransferFailure.notAPackage);
      }
      final headerLength = _readU32(await read(4));
      if (headerLength == 0 || headerLength > maxHeaderBytes) {
        throw const TransferFormatException(TransferFailure.malformedHeader);
      }
      if (headerLength > length - position) {
        throw const TransferFormatException(TransferFailure.malformedHeader);
      }
      final headerBytes = await read(headerLength);
      final header = TransferHeader.parse(headerBytes);
      if (header.app != TransferHeader.appName) {
        throw const TransferFormatException(TransferFailure.notAPackage);
      }
      // Yeni paket → eski uygulama reddeder; hiçbir şey çıkarılmadı.
      if (header.fmt > TransferHeader.supportedFmt ||
          header.dbSchema > maxDbSchema) {
        throw const TransferFormatException(TransferFailure.newerFormat);
      }

      final keys = await _deriveKeys(code, header.salt);
      final headerHash = digest.sha256.convert(headerBytes).bytes;

      // Her parça: bellek ayırmadan ÖNCE uzunluk sınırı ve kalan boyut.
      Future<({Uint8List plain, bool wasLast})> readChunk(int counter) async {
        final boxLength = _readU32(await read(4));
        if (boxLength < tagLength || boxLength > chunkSize + tagLength) {
          throw const TransferFormatException(
            TransferFailure.wrongCodeOrCorrupted,
          );
        }
        if (boxLength > length - position) {
          throw const TransferFormatException(TransferFailure.truncated);
        }
        final box = await read(boxLength);
        final isLast = position == length;
        try {
          final plain = await _open(
            box,
            keys: keys,
            headerHash: headerHash,
            counter: counter,
            isFinal: isLast,
          );
          return (plain: plain, wasLast: isLast);
        } on TransferFormatException {
          // Bayrak sınaması: yanlış kod/kurcalama ile kesilme/fazla bayt
          // ayrımı. Son parça "son değil" bayrağıyla açılıyorsa dosya
          // kesilmiş; son olmayan parça "son" bayrağıyla açılıyorsa sondan
          // sonra fazladan bayt var. Aksi halde genel hata.
          final alternative = !isLast;
          try {
            await _open(
              box,
              keys: keys,
              headerHash: headerHash,
              counter: counter,
              isFinal: alternative,
            );
          } on TransferFormatException {
            rethrow; // iki bayrakla da açılmadı: yanlış kod / bozuk
          }
          throw TransferFormatException(
            isLast ? TransferFailure.truncated : TransferFailure.trailingData,
          );
        }
      }

      // Parça 0: manifest. Etiket tutmazsa: yanlış kod ya da bozuk dosya.
      final first = await readChunk(0);
      final entries = parseManifest(first.plain);
      var expectedTotal = 0;
      for (final e in entries) {
        expectedTotal += e.size;
      }

      if (!stagingDir.existsSync()) stagingDir.createSync(recursive: true);

      var counter = 1;
      var lastSeen = first.wasLast;
      var index = 0;
      var remainingInEntry = entries.isEmpty ? 0 : entries.first.size;
      BytesBuilder? mem;
      var isOpen = false;
      digest.Digest? finished;
      _DigestSink? hashOut;
      ByteConversionSink? hasher;
      var received = 0;

      Future<void> openEntry() async {
        isOpen = true;
        if (memoryEntries.contains(entries[index].name)) {
          mem = BytesBuilder(copy: false);
          sink = null;
        } else {
          final file = File(p.join(stagingDir.path, entries[index].name));
          created.add(file);
          sink = file.openWrite();
          mem = null;
        }
        hashOut = _DigestSink();
        hasher = digest.sha256.startChunkedConversion(hashOut!);
      }

      Future<void> closeEntry() async {
        hasher!.close();
        if (sink != null) {
          await sink!.flush();
          await sink!.close();
        }
        finished = hashOut!.value;
        if (finished.toString() != entries[index].sha256) {
          throw const TransferFormatException(TransferFailure.entryMismatch);
        }
        if (mem != null) memory[entries[index].name] = mem!.takeBytes();
        sink = null;
        mem = null;
        isOpen = false;
        index++;
        remainingInEntry = index < entries.length ? entries[index].size : 0;
      }

      // Boş girişleri (boyut 0) atlayarak yaz.
      Future<void> skipEmpty() async {
        while (index < entries.length && entries[index].size == 0) {
          await openEntry();
          await closeEntry();
        }
      }

      await skipEmpty();
      while (!lastSeen) {
        final chunk = await readChunk(counter++);
        lastSeen = chunk.wasLast;
        var offset = 0;
        while (offset < chunk.plain.length) {
          if (index >= entries.length) {
            throw const TransferFormatException(TransferFailure.entryMismatch);
          }
          if (!isOpen) await openEntry();
          final take = remainingInEntry < chunk.plain.length - offset
              ? remainingInEntry
              : chunk.plain.length - offset;
          final slice = Uint8List.sublistView(
            chunk.plain,
            offset,
            offset + take,
          );
          if (mem != null) {
            mem!.add(slice);
          } else {
            sink!.add(slice);
          }
          hasher!.add(slice);
          offset += take;
          remainingInEntry -= take;
          received += take;
          if (remainingInEntry == 0) {
            await closeEntry();
            await skipEmpty();
          }
        }
      }
      if (position != length) {
        throw const TransferFormatException(TransferFailure.trailingData);
      }
      if (index != entries.length || received != expectedTotal) {
        throw const TransferFormatException(TransferFailure.entryMismatch);
      }
      await raf.close();
      raf = null;
      return StagedTransfer(
        header: header,
        entries: List.unmodifiable(entries),
        stagingDir: stagingDir,
        memory: Map.unmodifiable(memory),
      );
    } catch (_) {
      try {
        await raf?.close();
      } catch (_) {}
      // Closed before the delete: a file still being opened would otherwise
      // be created again after it.
      try {
        await sink?.close();
      } catch (_) {}
      for (final file in created) {
        try {
          if (file.existsSync()) file.deleteSync();
        } catch (_) {}
      }
      rethrow;
    }
  }

  @visibleForTesting
  static List<TransferEntryInfo> parseManifest(Uint8List bytes) {
    const bad = TransferFormatException(TransferFailure.manifestInvalid);
    if (bytes.length > maxManifestBytes) throw bad;
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw bad;
    }
    if (decoded is! Map<String, dynamic> || decoded.length != 1) throw bad;
    final files = decoded['files'];
    if (files is! List || files.isEmpty || files.length > maxEntries) throw bad;
    final entries = <TransferEntryInfo>[];
    final seen = <String>{};
    for (final raw in files) {
      if (raw is! Map<String, dynamic> || raw.length != 3) throw bad;
      final name = raw['name'];
      final size = raw['size'];
      final sha = raw['sha256'];
      if (name is! String ||
          size is! int ||
          sha is! String ||
          !isSafeName(name) ||
          size < 0 ||
          size > maxEntryBytes ||
          !_hex64.hasMatch(sha) ||
          !seen.add(name.toLowerCase())) {
        throw bad;
      }
      entries.add(TransferEntryInfo(name: name, size: size, sha256: sha));
    }
    // Kanonik yeniden kodlama: yinelenen alan / sıra oyunu / fazla boşluk ret.
    final canonical = utf8.encode(
      jsonEncode({'files': entries.map((e) => e.toJson()).toList()}),
    );
    if (!_equal(canonical, bytes)) throw bad;
    return entries;
  }

  // ── şifreleme yardımcıları ───────────────────────────────────────────

  static Future<_Keys> _deriveKeys(List<int> code, Uint8List salt) async {
    final secret = SecretKey(code);
    final encKey = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: secret,
      nonce: salt,
      info: utf8.encode('lifeos.transfer.v1.enc'),
    );
    final prefix =
        await (await Hkdf(hmac: Hmac.sha256(), outputLength: 4).deriveKey(
          secretKey: secret,
          nonce: salt,
          info: utf8.encode('lifeos.transfer.v1.nonce'),
        )).extractBytes();
    return _Keys(encKey, Uint8List.fromList(prefix));
  }

  static List<int> _nonce(Uint8List prefix, int counter) {
    final nonce = Uint8List(12)..setRange(0, 4, prefix);
    ByteData.sublistView(nonce).setUint64(4, counter);
    return nonce;
  }

  static List<int> _aad(List<int> headerHash, int counter, bool isFinal) {
    final aad = Uint8List(headerHash.length + 9)
      ..setRange(0, headerHash.length, headerHash);
    final view = ByteData.sublistView(aad);
    view.setUint64(headerHash.length, counter);
    aad[headerHash.length + 8] = isFinal ? 1 : 0;
    return aad;
  }

  static Future<Uint8List> _seal(
    Uint8List plain, {
    required _Keys keys,
    required List<int> headerHash,
    required int counter,
    required bool isFinal,
  }) async {
    final box = await _aes.encrypt(
      plain,
      secretKey: keys.key,
      nonce: _nonce(keys.noncePrefix, counter),
      aad: _aad(headerHash, counter, isFinal),
    );
    return Uint8List.fromList([...box.cipherText, ...box.mac.bytes]);
  }

  static Future<Uint8List> _open(
    Uint8List box, {
    required _Keys keys,
    required List<int> headerHash,
    required int counter,
    required bool isFinal,
  }) async {
    final cipherText = Uint8List.sublistView(box, 0, box.length - tagLength);
    final mac = Mac(Uint8List.sublistView(box, box.length - tagLength));
    try {
      final plain = await _aes.decrypt(
        SecretBox(
          cipherText,
          nonce: _nonce(keys.noncePrefix, counter),
          mac: mac,
        ),
        secretKey: keys.key,
        aad: _aad(headerHash, counter, isFinal),
      );
      return Uint8List.fromList(plain);
    } on SecretBoxAuthenticationError {
      throw const TransferFormatException(TransferFailure.wrongCodeOrCorrupted);
    }
  }

  static Uint8List _u32(int value) {
    final out = Uint8List(4);
    ByteData.sublistView(out).setUint32(0, value);
    return out;
  }

  static int _readU32(Uint8List bytes) =>
      ByteData.sublistView(bytes).getUint32(0);
}

final class _Keys {
  _Keys(this.key, this.noncePrefix);
  final SecretKey key;
  final Uint8List noncePrefix;
}

/// `crypto` parça-parça özetinin çıktısını tutar.
final class _DigestSink implements Sink<digest.Digest> {
  late digest.Digest value;
  @override
  void add(digest.Digest data) => value = data;
  @override
  void close() {}
}

bool _equal(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
