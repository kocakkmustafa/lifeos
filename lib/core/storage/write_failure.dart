import 'package:hive_ce/hive_ce.dart';

/// LIFE-099c2b7-hata: kullanıcıya "kaydedilemedi" diye gösterilecek yazım
/// hatası mı? Kapı hatası (`StateError`), olağan `Exception` ve depolama hatası
/// (`HiveError`; hive_ce'de `Error`'dan türer) evet. Diğer `Error`'lar
/// (TypeError, ArgumentError ...) programlama hatasıdır: yakalanmaz, çökme
/// raporlamasına yayılır. Özellik katmanı depolama paketini import etmediği
/// için ayrım burada yapılır.
bool isUserVisibleWriteFailure(Object e) =>
    e is StateError || e is Exception || e is HiveError;
