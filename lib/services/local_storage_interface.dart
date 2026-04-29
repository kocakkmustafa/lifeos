abstract class ILocalStorage {
  Future<int> insert(String table, Map<String, dynamic> data);
  Future<List<Map<String, dynamic>>> queryAll(String table);
  Future<Map<String, dynamic>?> queryById(
      String table, String idColumn, dynamic id);
  Future<int> update(
      String table, Map<String, dynamic> data, String idColumn, dynamic id);
  Future<int> delete(String table, String idColumn, dynamic id);
}
