/// L2-165 — release switches of quick intents: words that reach the chat's
/// text box from outside the app. One for each way, so that neither waits for
/// the other; each is off until it is proved on a device.
library;

/// From the system assistant of the phone (Siri, Shortcuts).
const bool kQuickIntents = false;

/// From a paired watch.
const bool kWatchIntents = false;
