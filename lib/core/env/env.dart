// =============================================================================
// LifeOS Environment Variables — Envied Pattern Reference
// =============================================================================
//
// This file is a PLACEHOLDER showing the envied pattern for secure API key
// management. Envied is not yet added to pubspec.yaml.
//
// SETUP STEPS (when ready):
// 1. Add to pubspec.yaml:
//      dependencies:
//        envied: ^0.5.4
//      dev_dependencies:
//        envied_generator: ^0.5.4
//        build_runner: ^2.4.0
//
// 2. Create .env at project root (already in .gitignore):
//      OPENWEATHER_API_KEY=your_key_here
//      SUPABASE_URL=your_url_here
//      SUPABASE_ANON_KEY=your_key_here
//
// 3. Uncomment the code below and run:
//      dart run build_runner build
//
// =============================================================================
//
// import 'package:envied/envied.dart';
//
// part 'env.g.dart';
//
// @Envied(path: '.env')
// abstract class Env {
//   /// OpenWeatherMap API key — obfuscated in compiled binary
//   @EnviedField(varName: 'OPENWEATHER_API_KEY', obfuscate: true)
//   static final String openWeatherApiKey = _Env.openWeatherApiKey;
//
//   /// Supabase project URL
//   @EnviedField(varName: 'SUPABASE_URL', obfuscate: true)
//   static final String supabaseUrl = _Env.supabaseUrl;
//
//   /// Supabase anonymous key — obfuscated
//   @EnviedField(varName: 'SUPABASE_ANON_KEY', obfuscate: true)
//   static final String supabaseAnonKey = _Env.supabaseAnonKey;
// }
//
// USAGE:
//   import 'package:lifeos/core/env/env.dart';
//   WeatherService.instance.setApiKey(Env.openWeatherApiKey);
//
// SECURITY NOTES:
// - obfuscate: true prevents keys from appearing as plain strings in the binary
// - .env must NEVER be committed to git (already in .gitignore)
// - For CI/CD, set environment variables in your build system
// =============================================================================
