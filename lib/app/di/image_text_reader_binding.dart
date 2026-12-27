/// L2-065 — binds the reading of a picked photo's text.
///
/// Switch on: the phone's own reader (iPhone and Android both read on the
/// device; Android has a switch of its own on top). Switch off: the reader
/// that reads nothing, and the journal entry screen offers no entry.
library;

import 'dart:ffi' show Abi;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/search/search_switch.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';
import 'package:lifeos/features/image_text/domain/image_text_session.dart';
import 'package:lifeos/features/image_text/domain/image_text_switch.dart';
import 'package:lifeos/features/image_text/integrations/platform_image_text_reader.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show currentCaptureOwnerRef;

/// The reader for a switch state and a platform (the provider passes the
/// release switches and the running platform).
ImageTextReader imageTextReaderFor({
  required bool on,
  bool android = kImageTextReadingAndroid,
  TargetPlatform? platform,
  Abi? abi,
}) => on
    ? PlatformImageTextReader(android: android, platform: platform, abi: abi)
    : const NoImageTextReader();

final imageTextReaderProvider = Provider<ImageTextReader>(
  (ref) => imageTextReaderFor(on: kImageTextReading),
);

/// True when the journal entry screen shows the entry (switch on). The
/// entry stays on a phone that cannot read too: the screen then says so,
/// before any photo is asked for.
final imageTextEntryProvider = Provider<bool>(
  (ref) => ref.watch(imageTextReaderProvider) is! NoImageTextReader,
);

/// L2-094: whether the text of a photo is kept with the entry it was sent
/// with. Only while the search of records is on: it is kept to be found, and
/// the found record is where the person reads and deletes it.
final photoTextKeptProvider = Provider<bool>(
  (ref) => kRecordSearch && ref.watch(imageTextEntryProvider),
);

/// Makes the reading of one open screen. The screen owns it and lets its
/// photo go when it closes ([ImageTextSession.close]).
final imageTextSessionFactoryProvider = Provider<ImageTextSession Function()>(
  (ref) => () {
    final photos = ref.read(photoCaptureServiceProvider);
    return ImageTextSession(
      photos: ({required gallery}) =>
          gallery ? photos.pickFromGallery() : photos.takePhoto(),
      reader: ref.read(imageTextReaderProvider),
      owner: currentCaptureOwnerRef,
    );
  },
);
