/// L2-220a — counting of the first month. Off: no consent row R5 on the
/// screen (unless one was given before), nothing recorded on the phone,
/// nothing sent. Listed in `tool/policy/build_settings.json`.
const bool kUsageCounting = bool.fromEnvironment('ENABLE_USAGE_COUNTING');
