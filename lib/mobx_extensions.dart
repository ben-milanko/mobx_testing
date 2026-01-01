import 'package:mobx/mobx.dart';

/// Extension for per-key observation of an ObservableMap.
extension ObservableMapKeyExtension<K, V> on ObservableMap<K, V> {
  /// Returns an [ObservableValue] that tracks only changes to the specified [key].
  ///
  /// This is more efficient than accessing `map[key]` directly when you only
  /// care about one key, as it won't trigger rebuilds when other keys change.
  ///
  /// Example usage inside an Observer:
  /// ```dart
  /// Observer(
  ///   builder: (context) {
  ///     final asset = assetsMap.observeKey(assetId).value;
  ///     if (asset == null) return const SizedBox.shrink();
  ///     return AssetListTile(asset: asset);
  ///   },
  /// )
  /// ```
  ///
  /// The listener is automatically set up when the returned value is first
  /// observed and cleaned up when it is no longer being observed.
  ///
  /// Caches the observable per map/key combination to ensure the same instance
  /// is returned when the map instance is the same, preventing unnecessary
  /// rebuilds when computed values return the same map instance.
  ObservableValue<V?> observeKey(
    K key, {
    String? name,
    ReactiveContext? context,
  }) {
    // Cache observables per map/key combination to ensure the same instance
    // is returned when the map instance is the same, preventing unnecessary
    // rebuilds when computed values return the same map instance
    final cacheKey =
        _ObserveKeyCacheKey(this, key as Object, context ?? mainContext);
    final cached = _observeKeyCache[cacheKey];
    if (cached != null) {
      return cached as ObservableValue<V?>;
    }

    final observable = _MapKeyObservable<K, V>(
      this,
      key,
      context: context,
      name: name,
    );
    _observeKeyCache[cacheKey] = observable;
    return observable;
  }
}

/// Cache key for observeKey results
class _ObserveKeyCacheKey {
  final Object map;
  final Object key;
  final ReactiveContext context;

  _ObserveKeyCacheKey(this.map, this.key, this.context);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is _ObserveKeyCacheKey &&
          identical(map, other.map) &&
          key == other.key &&
          identical(context, other.context));

  @override
  int get hashCode =>
      Object.hash(identityHashCode(map), key, identityHashCode(context));
}

/// Cache for observeKey results to prevent creating new observables
/// when the same map/key combination is accessed
final _observeKeyCache = <_ObserveKeyCacheKey, ObservableValue>{};

/// An [ObservableValue] that tracks only a specific key in an [ObservableMap].
///
/// Uses the map's [ObservableMap.observe] listener to filter for changes
/// to the specific key, avoiding rebuilds when other keys change.
class _MapKeyObservable<K, V> implements ObservableValue<V?> {
  _MapKeyObservable(
    this._map,
    this._key, {
    ReactiveContext? context,
    String? name,
  }) : _context = context ?? mainContext {
    _atom = Atom(
      name: name ?? _context.nameFor('ObservableMapKey<$K, $V>[$_key]'),
      context: _context,
      onObserved: _startListening,
      onUnobserved: _stopListening,
    );
  }

  final ObservableMap<K, V> _map;
  final K _key;
  final ReactiveContext _context;
  late final Atom _atom;
  Dispose? _disposeListener;
  V? _lastValue;

  void _startListening() {
    // Store the initial value
    _lastValue = _map.nonObservableInner[_key];

    _disposeListener = _map.observe((change) {
      if (change.key == _key) {
        final newValue = _map.nonObservableInner[_key];
        // Only report change if the value actually changed
        // This prevents rebuilds when computed values return the same map instance
        // but the specific key value hasn't changed
        if (_lastValue != newValue) {
          _lastValue = newValue;
          _atom.reportChanged();
        }
      }
    });
  }

  void _stopListening() {
    _disposeListener?.call();
    _disposeListener = null;
  }

  @override
  V? get value {
    _context.enforceReadPolicy(_atom);
    _atom.reportObserved();
    final currentValue = _map.nonObservableInner[_key];
    // Update last value if it's being read (in case it changed outside of observe)
    _lastValue = currentValue;
    return currentValue;
  }

  /// The name of this observable, useful for debugging.
  String get name => _atom.name;
}
