import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gemma/core/di/service_registry.dart';
import 'package:flutter_gemma/core/infrastructure/in_memory_model_repository.dart';
import 'package:flutter_gemma/core/infrastructure/platform_file_system_service.dart';
import 'package:flutter_gemma/core/services/download_service.dart';
import 'package:flutter_gemma/core/services/model_repository.dart'
    as repository;
import 'package:flutter_gemma/core/utils/file_name_utils.dart';
import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_gemma/mobile/flutter_gemma_mobile.dart';
import 'package:flutter_gemma/mobile/smart_downloader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/features/brain/integrations/flutter_gemma_local_ai_service.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _embeddingUrl =
    'https://huggingface.co/litert-community/embeddinggemma-300m/resolve/459f1d37fec9635eb1730ebdbc219bfc3226c8e7/embeddinggemma-300M_seq1024_mixed-precision.tflite';
const _tokenizerUrl =
    'https://huggingface.co/litert-community/embeddinggemma-300m/resolve/459f1d37fec9635eb1730ebdbc219bfc3226c8e7/sentencepiece.model';
const _syntheticCredential = 'hf_r38_synthetic_fixture_credential';

InferenceModelSpec _modelSpec(GemmaModelProfile profile) {
  final spec = GemmaModelSpec.forProfile(profile);
  return InferenceModelSpec(
    name: FileNameUtils.getBaseName(
      Uri.parse(spec.downloadUrl).pathSegments.last,
    ),
    modelSource: ModelSource.network(spec.downloadUrl),
    modelType: spec.modelType,
    fileType: spec.fileType,
  );
}

EmbeddingModelSpec _embeddingSpec() => EmbeddingModelSpec(
  name: 'model',
  modelSource: ModelSource.network(_embeddingUrl),
  tokenizerSource: ModelSource.network(_tokenizerUrl),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // background_downloader >= 9.6 queries connectivity_plus while the
  // downloader becomes ready; answer it so no real platform channel is hit.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (call) async => <String>['wifi'],
      );

  // ServiceRegistry.reset() registers downloader group callbacks. Seed its
  // storage before the first reset so consent fixtures never spawn the real
  // LocalStore isolate or touch application-support storage.
  final storage = _NoIoStorage();
  late FileDownloader downloader;
  setUpAll(() async {
    downloader = FileDownloader(persistentStorage: storage);
    await downloader.ready;
    expect(storage.initializations, 1);
  });
  tearDownAll(() {
    // destroy() enters Localstore and clears resume/paused data; unregister
    // only the callback group this fixture created instead.
    downloader.unregisterCallbacks(group: SmartDownloader.downloadGroup);
    expect(storage.initializations, 1);
    expect(storage.unexpectedCalls, isEmpty);
  });

  late _Fixture fixture;
  late FlutterGemmaPlugin originalPlugin;
  late HttpOverrides? originalHttpOverrides;

  setUp(() async {
    originalPlugin = FlutterGemmaPlugin.instance;
    originalHttpOverrides = HttpOverrides.current;
    HttpOverrides.global = _NoNetwork();
    SharedPreferences.setMockInitialValues({});
    ServiceRegistry.reset();
    fixture = await _Fixture.create();
    FlutterGemmaPlugin.instance = fixture.plugin;
    await fixture.plugin.modelManager.ensureInitialized();
  });

  tearDown(() async {
    for (final service in fixture.services) {
      await service.dispose();
    }
    FlutterGemmaPlugin.instance = originalPlugin;
    ServiceRegistry.reset();
    HttpOverrides.global = originalHttpOverrides;
    // This exact directory was created by this test's setUp. No app model,
    // credential, provider state, or shared model cache is ever used.
    await fixture.directory.delete(recursive: true);
  });

  test(
    'R38 control: fresh denied consent stays unavailable without downloads',
    () async {
      final service = fixture.service(embeddingEnabled: false);

      expect(await service.isAvailable(), isFalse);
      expect(fixture.credentialCalls, 0);
      expect(fixture.downloads.urls, isEmpty);
    },
  );

  test(
    'R38: installed primary failure cannot download missing fallback without consent',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      fixture.plugin.failModels.add(
        _modelSpec(GemmaModelProfile.standard).files.single.filename,
      );
      final service = fixture.service(embeddingEnabled: false);

      expect(await service.isAvailable(), isFalse);
      expect(fixture.downloads.urls, isEmpty);
      expect(fixture.credentialCalls, 0);
      expect((await service.activeModel()).tier, AiTier.none);
    },
  );

  test(
    'R38: activeModel status cannot download missing embedder without consent',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      final service = fixture.service();

      final active = await service.activeModel();

      expect(active.loaded, isTrue);
      expect(active.tier, AiTier.standard);
      expect(fixture.downloads.urls, isEmpty);
      expect(fixture.credentialCalls, 0);
      expect(active.capabilities, isNot(contains(AiCapability.embed)));
    },
  );

  test(
    'R38 control: installed primary works offline without credentials or reloads',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      fixture.credentialAvailable = false;
      final service = fixture.service(embeddingEnabled: false);

      expect(await service.isAvailable(), isTrue);
      expect((await service.activeModel()).tier, AiTier.standard);
      expect(await service.isAvailable(), isTrue);
      expect(fixture.plugin.modelAttempts, hasLength(1));
      expect(fixture.credentialCalls, 0);
      expect(fixture.downloads.urls, isEmpty);
    },
  );

  test(
    'R38: installed fallback remains available offline with revoked credentials',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      await fixture.seedModel(GemmaModelProfile.basic, activate: false);
      fixture.plugin.failModels.add(
        _modelSpec(GemmaModelProfile.standard).files.single.filename,
      );
      fixture.credentialAvailable = false;
      final service = fixture.service(embeddingEnabled: false);

      expect(await service.isAvailable(), isTrue);
      expect((await service.activeModel()).tier, AiTier.basic);
      expect(fixture.credentialCalls, 0);
      expect(fixture.downloads.urls, isEmpty);
    },
  );

  test(
    'R38: installed model and namespaced tokenizer load offline without credentials',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      await fixture.seedEmbedder();
      fixture.credentialAvailable = false;
      final service = fixture.service();

      expect(
        _embeddingSpec().files.last.filename,
        'embeddinggemma-300M_seq1024_mixed-precision__sentencepiece.model',
      );
      expect(await service.isAvailable(), isTrue);
      expect(await service.embed('fixture document'), [0.25, 0.75]);
      expect(
        (await service.activeModel()).capabilities,
        contains(AiCapability.embed),
      );
      expect(fixture.credentialCalls, 0);
      expect(fixture.downloads.urls, isEmpty);
    },
  );

  for (final incomplete in ['missing', 'undersized']) {
    test(
      'R38: $incomplete tokenizer fails locally without disabling installed primary',
      () async {
        await fixture.seedModel(GemmaModelProfile.standard);
        await fixture.seedEmbedder();
        final tokenizer = File(
          await fixture.files.getWriteTargetPath(
            _embeddingSpec().files.last.filename,
          ),
        );
        if (incomplete == 'missing') {
          await tokenizer.delete();
        } else {
          await tokenizer.writeAsBytes([1]);
        }
        // Metadata deliberately survives. The complete spec/file check must
        // distinguish this from a usable offline embedder.
        expect(
          await fixture.models.isInstalled(
            _embeddingSpec().files.last.filename,
          ),
          isTrue,
        );
        final service = fixture.service();

        expect(await service.isAvailable(), isTrue);
        expect(await service.embed('fixture document'), isEmpty);
        expect(fixture.credentialCalls, 0);
        expect(fixture.downloads.urls, isEmpty);
      },
    );
  }

  test(
    'gated embedding failure never advertises retrieval readiness',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      fixture.consent = true;
      fixture.downloads.beforeDownload = () async {
        throw const HttpException('Synthetic gated artifact access denied');
      };
      final service = fixture.service();

      // Existing inference remains usable; denied embedding is not reported
      // as ready. No real network, account, license acceptance or model runs.
      expect(await service.isAvailable(), isTrue);
      expect(fixture.downloads.urls, [_embeddingUrl]);
      expect(fixture.credentialCalls, 1);
      expect(
        (await service.activeModel()).capabilities,
        isNot(contains(AiCapability.embed)),
      );
      expect(await service.embed('synthetic document'), isEmpty);
      expect(fixture.downloads.urls, [_embeddingUrl]);
    },
  );

  test(
    'R38 control: consented main fallback and embedder use the gated download sink',
    () async {
      fixture.consent = true;
      fixture.plugin.failModels.add(
        _modelSpec(GemmaModelProfile.standard).files.single.filename,
      );
      final service = fixture.service();

      expect(await service.isAvailable(), isTrue);
      expect((await service.activeModel()).tier, AiTier.basic);
      expect(await service.embed('fixture document'), [0.25, 0.75]);
      expect(fixture.downloads.urls, [
        GemmaModelSpec.forProfile(GemmaModelProfile.standard).downloadUrl,
        GemmaModelSpec.forProfile(GemmaModelProfile.basic).downloadUrl,
        _embeddingUrl,
        _tokenizerUrl,
      ]);
      expect(fixture.downloads.tokens.toSet(), {_syntheticCredential});
      expect(fixture.credentialCalls, 1);
    },
  );

  test(
    'R38: consent revoked while credential resolution waits blocks install and permits retry',
    () async {
      fixture.consent = true;
      final entered = Completer<void>();
      final release = Completer<void>();
      fixture.beforeResolve = () async {
        if (!entered.isCompleted) entered.complete();
        await release.future;
      };
      final service = fixture.service(embeddingEnabled: false);
      final attempt = service.ensureReady();
      await entered.future;
      fixture.consent = false;
      release.complete();
      await attempt;

      expect(fixture.downloads.urls, isEmpty);
      expect(await service.isAvailable(), isFalse);
      fixture.consent = true;
      fixture.beforeResolve = null;
      expect(await service.isAvailable(), isTrue);
      expect(fixture.downloads.urls, [
        GemmaModelSpec.forProfile(GemmaModelProfile.standard).downloadUrl,
      ]);
    },
  );

  test(
    'R38: cached credential cannot start fallback or embedder after consent changes',
    () async {
      fixture.consent = true;
      fixture.plugin.beforeModelLoad = () async => fixture.consent = false;
      fixture.plugin.failModels.add(
        _modelSpec(GemmaModelProfile.standard).files.single.filename,
      );
      final service = fixture.service();

      await service.ensureReady();

      expect(fixture.downloads.urls, [
        GemmaModelSpec.forProfile(GemmaModelProfile.standard).downloadUrl,
      ]);
      expect(fixture.credentialCalls, 1);
    },
  );

  test(
    'R38: consent-deferred embedder retries after grant without reloading working primary',
    () async {
      await fixture.seedModel(GemmaModelProfile.standard);
      final service = fixture.service();

      expect(await service.isAvailable(), isTrue);
      expect(await service.embed('before consent'), isEmpty);
      expect(fixture.downloads.urls, isEmpty);
      fixture.consent = true;
      expect(await service.isAvailable(), isTrue);
      expect(await service.embed('after consent'), [0.25, 0.75]);
      expect(fixture.downloads.urls, [_embeddingUrl, _tokenizerUrl]);
      expect(fixture.plugin.modelAttempts, hasLength(1));
    },
  );

  test(
    'R38 control: valid initialization shares one in-flight download',
    () async {
      fixture.consent = true;
      final entered = Completer<void>();
      final release = Completer<void>();
      fixture.downloads.beforeDownload = () async {
        if (!entered.isCompleted) entered.complete();
        await release.future;
      };
      final service = fixture.service(embeddingEnabled: false);

      final first = service.ensureReady();
      final second = service.ensureReady();
      expect(identical(first, second), isTrue);
      await entered.future;
      expect(fixture.downloads.urls, hasLength(1));
      release.complete();
      await Future.wait([first, second]);

      expect(await service.isAvailable(), isTrue);
      expect(fixture.downloads.urls, hasLength(1));
      expect(fixture.credentialCalls, 1);
    },
  );
}

class _Fixture {
  _Fixture(
    this.directory,
    this.files,
    this.models,
    this.downloads,
    this.plugin,
  );

  final Directory directory;
  final _FixtureFiles files;
  final InMemoryModelRepository models;
  final _FixtureDownloads downloads;
  final _FixturePlugin plugin;
  final List<FlutterGemmaLocalAiService> services = [];
  bool consent = false;
  bool credentialAvailable = true;
  int credentialCalls = 0;
  Future<void> Function()? beforeResolve;

  static Future<_Fixture> create() async {
    final directory = await Directory.systemTemp.createTemp(
      'lifeos-r38-gemma-',
    );
    final files = _FixtureFiles(directory);
    final models = InMemoryModelRepository();
    final downloads = _FixtureDownloads(files);
    await ServiceRegistry.initialize(
      fileSystemService: files,
      modelRepository: models,
      downloadService: downloads,
    );
    final plugin = _FixturePlugin(MobileModelManager());
    return _Fixture(directory, files, models, downloads, plugin);
  }

  FlutterGemmaLocalAiService service({bool embeddingEnabled = true}) {
    final service = FlutterGemmaLocalAiService(
      credentialResolver: (provider) async {
        expect(provider, ProviderId.huggingFace);
        credentialCalls++;
        await beforeResolve?.call();
        if (!credentialAvailable) {
          throw const ProviderCredentialUnavailable('revokedLocally');
        }
        return ProviderSecret.parse(provider, _syntheticCredential);
      },
      downloadConsent: () => consent,
      embeddingEnabled: embeddingEnabled,
      // Deliberately NO isModelInstalled, initializeForDownload,
      // loadActiveModel, or installer seams. Production _init/facade/builders
      // execute; only native inference and the final network I/O are fake.
    );
    services.add(service);
    return service;
  }

  Future<void> seedModel(
    GemmaModelProfile profile, {
    bool activate = true,
  }) async {
    final spec = _modelSpec(profile);
    await _seedFiles(spec, repository.ModelType.inference);
    if (activate) plugin.modelManager.setActiveModel(spec);
  }

  Future<void> seedEmbedder() async {
    final spec = _embeddingSpec();
    await _seedFiles(spec, repository.ModelType.embedding);
    // Deliberately leave it inactive: the service must activate known local
    // files instead of relying on a previously restored active embedder.
  }

  Future<void> _seedFiles(ModelSpec spec, repository.ModelType type) async {
    for (final file in spec.files) {
      final target = await files.getWriteTargetPath(file.filename);
      await _writeFixtureModel(target);
      await models.saveModel(
        repository.ModelInfo(
          id: file.filename,
          source: file.source,
          installedAt: DateTime.utc(2026, 9, 8),
          sizeBytes: await files.getFileSize(target),
          type: type,
          hasLoraWeights: false,
        ),
      );
    }
  }
}

class _FixtureFiles extends PlatformFileSystemService {
  _FixtureFiles(this.directory);
  final Directory directory;

  @override
  Future<String> getWriteTargetPath(String filename) async =>
      '${directory.path}/$filename';
  @override
  Future<String> getReadTargetPath(String filename) =>
      getWriteTargetPath(filename);
  @override
  Future<String> getTargetPath(String filename) => getWriteTargetPath(filename);
  @override
  Future<String> getModelStorageDirectory() async => directory.path;
}

Future<void> _writeFixtureModel(String target) async {
  final handle = await File(target).open(mode: FileMode.write);
  try {
    // Sparse synthetic file meets the dependency's existence/size check;
    // fake inference below never opens a model in FFI or a native runtime.
    await handle.truncate(1024 * 1024);
  } finally {
    await handle.close();
  }
}

class _FixtureDownloads implements DownloadService {
  _FixtureDownloads(this.files);
  final _FixtureFiles files;
  final List<String> urls = [];
  final List<String?> tokens = [];
  Future<void> Function()? beforeDownload;

  @override
  Future<void> download(
    String url,
    String targetPath, {
    String? token,
    CancelToken? cancelToken,
  }) async {
    urls.add(url);
    tokens.add(token);
    await beforeDownload?.call();
    if (!targetPath.startsWith('${files.directory.path}/')) {
      throw StateError('Download target escaped the test-owned directory');
    }
    await _writeFixtureModel(targetPath);
  }

  @override
  Stream<int> downloadWithProgress(
    String url,
    String targetPath, {
    String? token,
    int maxRetries = 10,
    CancelToken? cancelToken,
    bool? foreground,
  }) async* {
    await download(url, targetPath, token: token, cancelToken: cancelToken);
    yield 100;
  }
}

class _FixturePlugin extends FlutterGemmaPlugin {
  _FixturePlugin(this.modelManager);
  @override
  final ModelFileManager modelManager;
  final Set<String> failModels = {};
  final List<String> modelAttempts = [];
  Future<void> Function()? beforeModelLoad;

  @override
  Future<InferenceModel> createModel({
    required ModelType modelType,
    ModelFileType fileType = ModelFileType.task,
    int maxTokens = 1024,
    PreferredBackend? preferredBackend,
    PreferredBackend? preferredVisionBackend,
    PreferredBackend? preferredAudioBackend,
    List<int>? loraRanks,
    int? maxNumImages,
    bool supportImage = false,
    bool supportAudio = false,
    bool? enableSpeculativeDecoding,
    int? maxConcurrentSessions,
    ActivationDataType? activationDataType,
  }) async {
    final spec = modelManager.activeInferenceModel;
    if (spec == null || !await modelManager.isModelInstalled(spec)) {
      throw StateError('No complete local model');
    }
    final id = spec.files.first.filename;
    modelAttempts.add(id);
    await beforeModelLoad?.call();
    if (failModels.contains(id)) {
      throw StateError('Synthetic native model load failure');
    }
    return _FixtureInferenceModel();
  }

  @override
  Future<EmbeddingModel> createEmbeddingModel({
    String? modelPath,
    String? tokenizerPath,
    PreferredBackend? preferredBackend,
  }) async {
    final spec = modelManager.activeEmbeddingModel;
    if (spec == null || !await modelManager.isModelInstalled(spec)) {
      throw StateError('No complete local embedder and tokenizer');
    }
    return _FixtureEmbeddingModel();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError(
    'Unconfigured native API: ${invocation.memberName}',
  );
}

class _FixtureInferenceModel extends InferenceModel {
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Inference is outside this consent test');
}

class _FixtureEmbeddingModel extends EmbeddingModel {
  @override
  Future<List<double>> generateEmbedding(
    String text, {
    TaskType taskType = TaskType.retrievalQuery,
  }) async => [0.25, 0.75];
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnsupportedError(
    'Unconfigured embedding API: ${invocation.memberName}',
  );
}

class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('Real network is forbidden in R38 tests');
}

class _NoIoStorage implements PersistentStorage {
  int initializations = 0;
  final List<Symbol> unexpectedCalls = [];

  @override
  Future<void> initialize() async {
    initializations++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    unexpectedCalls.add(invocation.memberName);
    throw StateError(
      'Unexpected downloader storage I/O: ${invocation.memberName}',
    );
  }
}
