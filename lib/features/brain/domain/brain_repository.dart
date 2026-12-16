import 'package:lifeos/features/brain/domain/cell.dart';

/// Beyin grafiği üzerindeki tüm okuma/yazma işlemlerinin SÖZLEŞMESİ (domain).
///
/// SAF domain arayüzü — hiçbir implementasyon/Drift importu yok. Gerçek
/// implementasyonlar `data/` katmanında: önce `InMemoryBrainRepository`
/// (test + erken MVP), sonra Drift(sqlite3mc) + ObjectBox-HNSW destekli kalıcı
/// implementasyon (aynı arayüzü uygular → çağıran kod değişmez).
abstract class BrainRepository {
  /// Hücreyi ekle/güncelle (id'ye göre upsert).
  Future<void> upsertCell(Cell cell);

  /// Kenarı ekle/güncelle (id'ye göre upsert).
  Future<void> upsertEdge(Edge edge);

  Future<Cell?> cellById(String id);

  /// Filtrelenmiş hücre sorgusu. [since]/[until] `occurredAt` penceresidir
  /// (since dahil, until hariç).
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  });

  /// [cellId]'ye değen TÜM kenarlar (from VEYA to), istenirse türe göre.
  Future<List<Edge>> edgesOf(String cellId, {EdgeType? type});

  /// [cellId]'den [hops] adımda ulaşılabilen komşu hücreler (yönsüz gezinme;
  /// tohum hariç). GraphRAG'in 1-hop komşuluk toplaması bunu kullanır.
  Future<List<Cell>> neighbors(String cellId, {int hops = 1, EdgeType? type});

  /// Hücreyi ve ona değen tüm kenarları sil.
  Future<void> removeCell(String id);

  Future<int> cellCount();
}

/// LIFE-099c2b5: kayıt-silme kilidini ZATEN tutan çağıran için silme yolu.
/// `removeCell` kayıt kilidini (guard) ister; KeyedFifoLock yeniden girişli
/// değildir, kilit gövdesinden `removeCell` çağırmak kendini kilitler.
abstract interface class BrainLockedRemoval {
  /// `removeCell` ile aynı silme, indeks temizliği ve `erased` çağrısı; yalnız
  /// guard (kayıt kilidi) yoktur. Çağıran aynı kimliğin kilidini tutmalıdır.
  Future<void> removeCellLocked(String id);
}
