import '../services/shared_prefs_storage.dart';
import '../services/seed_data_provider.dart';

/// Generic abstract repository for Shared Preferences backed persistence.
/// Eliminates redundant caching, storage reading, fallback initialization, and CRUD logic (DRY).
abstract class BaseSharedPrefsRepository<T> {
  final IKeyValueStorage storage;
  final ISeedDataProvider seedDataProvider;
  final String storageKey;

  List<T>? _cachedItems;

  BaseSharedPrefsRepository({
    required this.storage,
    required this.seedDataProvider,
    required this.storageKey,
  });

  /// Deserialize raw JSON string into entity instance.
  T fromJson(String jsonStr);

  /// Serialize entity instance into JSON string.
  String toJson(T item);

  /// Extract primary key ID from entity instance.
  String getId(T item);

  /// Retrieve initial seed items for repository initialization.
  List<T> getInitialItems(ISeedDataProvider seedDataProvider);

  Future<List<T>> getAll() async {
    if (_cachedItems != null) return _cachedItems!;

    final rawList = await storage.getStringList(storageKey);
    if (rawList == null || rawList.isEmpty) {
      final initial = getInitialItems(seedDataProvider);
      await saveToStorage(initial);
      _cachedItems = List<T>.from(initial);
      return _cachedItems!;
    }

    try {
      _cachedItems = rawList.map((item) => fromJson(item)).toList();
      return _cachedItems!;
    } catch (_) {
      final initial = getInitialItems(seedDataProvider);
      await saveToStorage(initial);
      _cachedItems = List<T>.from(initial);
      return _cachedItems!;
    }
  }

  Future<T?> getById(String id) async {
    final items = await getAll();
    try {
      return items.firstWhere((item) => getId(item) == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> add(T item) async {
    final items = await getAll();
    items.insert(0, item);
    await saveToStorage(items);
  }

  Future<void> update(T item) async {
    final items = await getAll();
    final index = items.indexWhere((existing) => getId(existing) == getId(item));
    if (index != -1) {
      items[index] = item;
      await saveToStorage(items);
    }
  }

  Future<void> delete(String id) async {
    final items = await getAll();
    items.removeWhere((item) => getId(item) == id);
    await saveToStorage(items);
  }

  Future<void> saveToStorage(List<T> items) async {
    _cachedItems = List<T>.from(items);
    final rawList = items.map((item) => toJson(item)).toList();
    await storage.setStringList(storageKey, rawList);
  }
}

/// Generic abstract repository for In-Memory list operations.
/// Eliminates duplicate list manipulation and lookup boilerplate (DRY).
abstract class BaseInMemoryRepository<T> {
  final List<T> _items = [];

  BaseInMemoryRepository([List<T>? initial]) {
    if (initial != null) _items.addAll(initial);
  }

  /// Extract primary key ID from entity instance.
  String getId(T item);

  Future<List<T>> getAll() async => List.unmodifiable(_items);

  Future<T?> getById(String id) async {
    try {
      return _items.firstWhere((item) => getId(item) == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> add(T item) async {
    _items.insert(0, item);
  }

  Future<void> update(T item) async {
    final index = _items.indexWhere((existing) => getId(existing) == getId(item));
    if (index != -1) {
      _items[index] = item;
    }
  }

  Future<void> delete(String id) async {
    _items.removeWhere((item) => getId(item) == id);
  }

  List<T> get internalItems => _items;
}
