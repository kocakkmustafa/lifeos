/// This barrel file exposes all data models (Drift generated rows and companions)
/// to the rest of the application, EXCEPT for the AppDatabase and DAOs.
/// The Presentation layer must import this instead of `app_database.dart` directly.

export '../../data/db/app_database.dart' hide AppDatabase;
