import 'dart:convert';
import 'dart:ffi';

typedef _Id = Pointer<Void>;

/// Ends this iPhone app as an error of the system's own code does: an
/// `NSException` that nobody catches, raised on the main thread a moment later,
/// outside of Dart. Only the screen tests have this; the app has no such way.
void raiseUncaughtException({required String name, required String reason}) {
  final process = DynamicLibrary.process();
  final malloc = process
      .lookupFunction<
        Pointer<Uint8> Function(Size),
        Pointer<Uint8> Function(int)
      >('malloc');
  final classOf = process
      .lookupFunction<
        _Id Function(Pointer<Uint8>),
        _Id Function(Pointer<Uint8>)
      >('objc_getClass');
  final selectorOf = process
      .lookupFunction<
        _Id Function(Pointer<Uint8>),
        _Id Function(Pointer<Uint8>)
      >('sel_registerName');
  // `objc_msgSend` is called with the form of the method that is meant.
  final sendText = process
      .lookupFunction<
        _Id Function(_Id, _Id, Pointer<Uint8>),
        _Id Function(_Id, _Id, Pointer<Uint8>)
      >('objc_msgSend');
  final sendThree = process
      .lookupFunction<
        _Id Function(_Id, _Id, _Id, _Id, _Id),
        _Id Function(_Id, _Id, _Id, _Id, _Id)
      >('objc_msgSend');
  final sendOnMain = process
      .lookupFunction<
        Void Function(_Id, _Id, _Id, _Id, Bool),
        void Function(_Id, _Id, _Id, _Id, bool)
      >('objc_msgSend');

  // Never given back: the app ends here.
  Pointer<Uint8> c(String text) {
    final bytes = utf8.encode(text);
    final at = malloc(bytes.length + 1);
    at.asTypedList(bytes.length + 1)
      ..setAll(0, bytes)
      ..[bytes.length] = 0;
    return at;
  }

  _Id string(String text) => sendText(
    classOf(c('NSString')),
    selectorOf(c('stringWithUTF8String:')),
    c(text),
  );

  final error = sendThree(
    classOf(c('NSException')),
    selectorOf(c('exceptionWithName:reason:userInfo:')),
    string(name),
    string(reason),
    nullptr,
  );
  sendOnMain(
    error,
    selectorOf(c('performSelectorOnMainThread:withObject:waitUntilDone:')),
    selectorOf(c('raise')),
    nullptr,
    false,
  );
}
