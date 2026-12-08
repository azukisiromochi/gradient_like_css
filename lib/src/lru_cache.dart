/// A map that keeps at most [capacity] entries, and forgets the least
/// recently used entry when it is full.
class LruCache<K, V> {
  /// Creates an empty cache that holds up to [capacity] entries.
  LruCache(this.capacity) : assert(capacity > 0);

  /// The most entries this cache keeps.
  final int capacity;

  final _entries = <K, V>{};

  /// The number of entries in the cache.
  int get length => _entries.length;

  /// Whether the cache holds [key].
  bool containsKey(K key) => _entries.containsKey(key);

  /// Returns the value for [key], making it with [create] if it isn't in the
  /// cache yet. If [create] throws, nothing is stored.
  V putIfAbsent(K key, V Function() create) {
    if (_entries.containsKey(key)) {
      // Move the entry to the end, where the most recently used ones are.
      final value = _entries.remove(key) as V;
      _entries[key] = value;
      return value;
    }
    final value = create();
    if (_entries.length >= capacity) {
      _entries.remove(_entries.keys.first);
    }
    _entries[key] = value;
    return value;
  }

  /// Removes every entry.
  void clear() => _entries.clear();
}
