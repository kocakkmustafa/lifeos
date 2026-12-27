/// L2-151 — what one source (a platform or a file format) gives to the strip
/// (requests/L2-151.md section 3.2). Pure Dart: the platform call lives in the
/// adapter's own file of its row (152 to 160).
library;

import 'dart:typed_data';

import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// A file the person picked; the file guard of main has run before.
class SourceFile {
  const SourceFile({
    required this.name,
    required this.bytes,
    this.options = const {},
  });
  final String name;
  final Uint8List bytes;

  /// The person's choices for this file that the adapter asked for (a bank
  /// statement's sign rule, currency, decimal separator); empty = none.
  final Map<String, String> options;
  int get size => bytes.length;
}

class SourceReadRequest {
  const SourceReadRequest({
    required this.ownerRef,
    required this.types,
    required this.from,
    required this.to,
    this.file,
  });

  /// Taken once at the start of the read.
  final String ownerRef;

  /// What the person chose.
  final Set<String> types;
  final DateTime from;
  final DateTime to;
  final SourceFile? file;
}

abstract interface class SourceCancel {
  bool get cancelled;
}

/// A cancel flag the screen sets.
class SourceCancelFlag implements SourceCancel {
  @override
  bool cancelled = false;
}

/// Why a source cannot even be asked for access now. Each one has its own
/// sentence and its own way on; none of them is "could not read".
enum SourceBlock {
  /// The permission belongs to an account and nobody is signed in.
  signIn,

  /// The signed-in person has not given the app's own permission.
  consent,

  /// This phone has no such store.
  notHere,

  /// The store is not installed or needs an update.
  needsUpdate,
}

/// An adapter whose store may be closed before the platform is asked.
abstract interface class SourceGate {
  /// null = it can be asked. Throws when that cannot be told.
  Future<SourceBlock?> blocked();

  /// Leads to where the store is installed or updated
  /// ([SourceBlock.needsUpdate]).
  Future<void> getStore();
}

/// The platform's own access sheet did not open or broke: nothing is known
/// about the person's answer, so it is no refusal.
class SourceSheetFailed implements Exception {
  const SourceSheetFailed();
}

abstract interface class SourceAdapter {
  SourceId get sourceId;
  KindRelease get release;

  /// Types it can read.
  Set<String> get types;
  Future<Map<String, TypeAccess>> access(Set<String> types);

  /// Platform dialog; files: always granted.
  Future<Map<String, TypeAccess>> askAccess(Set<String> types);
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel);

  /// One record as a proposal of an existing kind; null = not shown, counted
  /// as a reject with its reason ([rejectReason]).
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds);

  /// Why [toProposal] gave null for [rec] ('no_target_yet', ...).
  String rejectReason(SourceRecord rec);
}
