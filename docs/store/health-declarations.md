# Health data: what the stores are told

The answers about health data for App Store Connect and Play Console, in our
own words, taken from the code. `test/platform/health_declaration_parity_test.dart`
holds the table below against the request list (`healthSyncTypes` in
`lib/features/health/integrations/health_sync_provider.dart`), the cycle
request, the Android manifest and the Apple purpose text. A type that is not
in the table is never asked for; a row without code turns the test red.

## What the app reads

| Health Connect permission | Apple Health type | Asked when | Used for |
|---|---|---|---|
| `READ_STEPS` | Steps | The person taps Connect on the health card | Today's steps on the health card; routines that complete at a step goal |
| `READ_SLEEP` | Sleep analysis | The person taps Connect on the health card | Routines that complete after a night's sleep |
| `READ_EXERCISE` | Workouts | The person taps Connect on the health card | Routines that complete after a workout |
| `READ_MENSTRUATION` | Menstrual flow | Only when the person taps "update from health data" in cycle tracking; never in the Connect request | The latest period start in the last 90 days, shown to the person; saved only after they confirm it |

The day story reads the same three types (steps, sleep, workouts) when its
health source is switched on; it asks for nothing beyond them.

Nothing else is asked for. Heart rate, weight and blood oxygen were part of the
Connect request before; no screen showed them, so the request no longer names
them and the manifest no longer declares them.

## What the app does not do

- It writes nothing to Apple Health or Health Connect. The manifest holds no
  `WRITE_` health permission. Apple requires a purpose text for writing because
  the health framework contains writing functions; that text says nothing is
  written.
- It does not read in the background (`READ_HEALTH_DATA_IN_BACKGROUND` is not
  declared) and does not ask for older history than Health Connect gives by
  default (`READ_HEALTH_DATA_HISTORY` is not declared).
- It does not ask for clinical records (the HealthKit access list is empty).
- Health data is not used for advertising, credit, insurance or employment
  decisions, is not sold, and is not given to anyone for those purposes.

## Where the values go

Values read from Apple Health or Health Connect are kept on the device. The
app's own flows do not send them to a server. They leave the device only by an
act of the person: an export they start, text they approve for an online AI
request, or a category they share with a connected client, where such a
feature is available and turned on.

## Play Console: Health Connect declaration

One sentence per permission, for the declaration form:

- `READ_STEPS`: Steps are read to show today's steps on the health card and to
  complete routines that have a step goal.
- `READ_SLEEP`: Sleep is read to complete routines that depend on a night's
  sleep.
- `READ_EXERCISE`: Workouts are read to complete routines that depend on a
  workout.
- `READ_MENSTRUATION`: Period days are read only when the person asks to update
  the cycle from health data; the latest start is shown to them and saved only
  after they confirm it.

The privacy policy link of the permission screen opens the app's own
read-only policy page (`HealthPermissionsRationaleActivity`), which starts no
account, storage or health code.

## App Store Connect

- HealthKit capability: on, reading only, no clinical records.
- The reading purpose text (`NSHealthShareUsageDescription`) names the types
  above (steps, sleep, workouts; period days only on a cycle update) in all
  14 languages of the app. The writing purpose text
  (`NSHealthUpdateUsageDescription`) names no type: it says that nothing is
  written.
- The App Privacy answers for Health & Fitness follow `data-safety-matrix.md`;
  values read from Apple Health are not collected by the app's own flows.
