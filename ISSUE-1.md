# MobX ObservableMap Observer Rebuild Experiment - Results

## Objective

Determine whether an Observer widget that accesses `store.assetsMap[assetId]` rebuilds:
- **Only** when the specific `assetId` entry changes (add/remove/modify)
- **OR** for every change to the ObservableMap (any key/value modification)

## Methodology

The experiment used a test MobX store with an `ObservableMap<String, TraxAsset>` and a widget with an Observer that accessed a specific asset via `store.assetsMap[assetId]`. The Observer tracked rebuilds for various map modification scenarios.

### Test Scenarios

1. **Initial setup**: Add watched asset, verify initial rebuild
2. **Modify watched asset**: Change properties of the asset at watched `assetId`
3. **Modify different asset**: Change properties of a different asset
4. **Add new asset**: Add a new asset with different ID
5. **Remove different asset**: Remove an asset with different ID
6. **Replace entire map**: Replace the entire map with new data (keeping watched asset)
7. **Replace entire map with different asset**: Replace map removing the watched asset

## Results

### Option 1: Direct Map Access (`store.assetsMap[assetId]`)

| Scenario | Rebuilds Before | Rebuilds After | Result |
|----------|----------------|----------------|--------|
| 1. Initial setup | 1 | 2 | Rebuilds when watched asset is added |
| 2. Modify watched asset | 1 | 2 | Rebuilds when watched asset is modified |
| 3. Modify different asset | 1 | 2 | **REBUILDS when different asset is modified** |
| 4. Add new asset | 1 | 2 | **REBUILDS when new asset is added** |
| 5. Remove different asset | 1 | 2 | **REBUILDS when different asset is removed** |
| 6. Replace entire map | 1 | 2 | Rebuilds when entire map is replaced |
| 7. Replace map (watched asset removed) | 1 | 2 | Rebuilds when map is replaced and watched asset is removed |

### Option 2: Separate Store with Computed Getter

| Scenario | Rebuilds Before | Rebuilds After | Result |
|----------|----------------|----------------|--------|
| 1. Initial setup | 1 | 2 | Rebuilds when watched asset is added |
| 2. Modify watched asset | 1 | 2 | Rebuilds when watched asset is modified |
| 3. Modify different asset | 1 | 1 | **NO REBUILD when different asset is modified** ✅ |
| 4. Add new asset | 1 | 1 | **NO REBUILD when new asset is added** ✅ |
| 5. Remove different asset | 1 | 1 | **NO REBUILD when different asset is removed** ✅ |
| 6. Replace entire map | 1 | 1 | **NO REBUILD when entire map is replaced** ✅ |
| 7. Replace map (watched asset removed) | 1 | 2 | Rebuilds when map is replaced and watched asset is removed |

## Key Findings

### Option 1: Direct Map Access

**The Observer rebuilds for EVERY change to the ObservableMap, regardless of which key/value is modified.**

When accessing `store.assetsMap[assetId]` directly inside an Observer, MobX tracks the entire ObservableMap, not just the specific index access. This means:

- ✅ The Observer rebuilds when the watched asset (`assetId`) is modified
- ⚠️ **The Observer also rebuilds when any other asset in the map is modified**
- ⚠️ **The Observer rebuilds when assets are added or removed (even if not the watched asset)**
- ⚠️ **The Observer rebuilds when the entire map is replaced**

### Option 2: Separate Store with Computed Getter

**The Observer rebuilds ONLY when the watched asset changes.**

When using a separate MobX store with `assetId` as a final argument and a `@computed` getter that accesses `_mainStore.assetsMap[assetId]`, MobX provides granular tracking:

- ✅ The Observer rebuilds when the watched asset (`assetId`) is modified
- ✅ **The Observer does NOT rebuild when other assets in the map are modified**
- ✅ **The Observer does NOT rebuild when other assets are added or removed**
- ✅ **The Observer does NOT rebuild when the entire map is replaced (if watched asset unchanged)**
- ✅ The Observer rebuilds when the watched asset is removed from the map

### Implications

1. **Performance Consideration (Option 1)**: If you have many Observer widgets each watching different assets from the same ObservableMap using direct access, they will all rebuild whenever any asset in the map changes. This could lead to unnecessary rebuilds and performance issues in large applications.

2. **Granular Tracking (Option 1)**: MobX does not provide granular tracking for ObservableMap index access when accessed directly. Accessing `map[key]` tracks the entire map, not just that specific key.

3. **Granular Tracking (Option 2)**: Using a separate store with a computed getter provides true granular tracking - the Observer only rebuilds when the specific asset being watched changes.

4. **Optimization Strategy**: Option 2 (separate store with computed getter) is the recommended approach for performance-critical code where you need to watch a specific asset without rebuilding on other map changes.

## Recommendations

### For Performance-Critical Code

**Use Option 2: Separate Store with Computed Getter** - This provides granular tracking and only rebuilds when the watched asset changes.

```dart
// Store implementation
class AssetComputedStore = _AssetComputedStore with _$AssetComputedStore;

abstract class _AssetComputedStore with Store {
  _AssetComputedStore({
    required AssetStore mainStore,
    required this.assetId,
  }) : _mainStore = mainStore;

  final AssetStore _mainStore;
  final String assetId;

  @computed
  TraxAsset? get asset => _mainStore.assetsMap[assetId];
}

// Widget implementation
class AssetWidget extends StatefulWidget {
  final String assetId;
  
  @override
  State<AssetWidget> createState() => _AssetWidgetState();
}

class _AssetWidgetState extends State<AssetWidget> {
  late final AssetComputedStore _computedStore;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_computedStore == null) {
      final mainStore = context.read<AssetStore>();
      _computedStore = AssetComputedStore(
        mainStore: mainStore,
        assetId: widget.assetId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final asset = _computedStore.asset;
        return Text(asset?.title ?? '');
      },
    );
  }
}
```

**Benefits of Option 2:**
- ✅ Only rebuilds when the watched asset changes
- ✅ No unnecessary rebuilds when other assets are modified
- ✅ Better performance in lists with many items
- ✅ True granular tracking of specific map entries

### For Current Codebase

When using `store.assetsMap[assetId]` in Observer widgets:
- Be aware that all such Observers will rebuild on any map change
- Consider the performance impact in lists with many items
- Monitor rebuild frequency in performance-critical areas
- Consider using `Observer.withBuiltChild` when the child widget tree is static

## Test Files

- Main Store: `test/common/stores/observable_map_observer_experiment_store.dart`
- Computed Store (Option 2): `test/common/stores/observable_map_observer_experiment_computed_store.dart`
- Widget (Option 1): `test/common/stores/observable_map_observer_experiment_widget.dart`
- Widget (Option 2): `test/common/stores/observable_map_observer_experiment_widget_computed.dart`
- Tests: `test/common/stores/observable_map_observer_experiment_test.dart`

## Summary

**Direct map access (`store.assetsMap[assetId]`)**: Rebuilds on every ObservableMap change.

**Separate store with computed getter**: Rebuilds only when the watched asset changes. ✅ **Recommended for performance-critical code.**

