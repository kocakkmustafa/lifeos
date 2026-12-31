import 'package:lifeos/domain/consent/consent.dart';

/// L2-177 — where data can really go. The one source every screen reads
/// before anything is shared: a screen says the places of its flow from
/// here, never in words of its own.
enum DataPlace {
  /// Stays on this phone.
  thisPhone,

  /// The LifeOS server (Supabase).
  lifeosServer,

  /// The online AI provider, by the name the server gives (the dialog and
  /// the consent text say where it processes).
  aiProvider,

  /// The online AI, only in a text the person approves each time.
  approvedAiText,

  /// Sentry, the crash report service.
  crashService,

  /// The external AI tool the person connects.
  externalTool,

  /// The phone's own speech recognition service (the platform's or the
  /// phone maker's default; no name is said, it cannot be known). The app asks for
  /// on-device recognition nowhere, and Android falls back to its network
  /// recognizer where none is on the device: audio may be processed online.
  speechService,
}

/// A kind of data that can leave the app, its places and the consent that
/// opens it (null: it has a switch of its own, no consent record).
enum DataFlow {
  /// A text sent to the online AI (chat, journal, Z report).
  aiText([
    DataPlace.lifeosServer,
    DataPlace.aiProvider,
  ], ConsentPurpose.aiTransfer),

  /// Health data of the platform and typed by the person, used in the app.
  health([DataPlace.thisPhone], ConsentPurpose.health),

  /// Health information that goes to the AI, only inside a text the person
  /// approves.
  aiHealth([DataPlace.approvedAiText], ConsentPurpose.aiHealth),

  /// A crash report.
  crashReport([DataPlace.crashService], ConsentPurpose.crashReport),

  /// Summaries an external AI tool may read, through the LifeOS server.
  externalAccess([
    DataPlace.lifeosServer,
    DataPlace.externalTool,
  ], ConsentPurpose.externalAccess),

  /// Marks of the first month (first entry, return on day 1, 7, 30), no
  /// content, to the LifeOS server.
  usageCount([DataPlace.lifeosServer], ConsentPurpose.usageCount),

  /// Cloud sync of supported records to the person's account.
  cloudSync([DataPlace.lifeosServer], null),

  /// Speech turned into text (chat dictation, Z report): the phone's speech
  /// service; only the words, after the person edits them, go on.
  voice([DataPlace.speechService], null);

  const DataFlow(this.places, this.consent);

  final List<DataPlace> places;
  final ConsentPurpose? consent;

  /// The flow a consent opens; every consent has exactly one.
  static DataFlow ofConsent(ConsentPurpose p) =>
      values.singleWhere((f) => f.consent == p);
}
