import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import '../stores/asset_store.dart';
import '../widgets/asset_widget_direct.dart';
import '../widgets/asset_widget_computed.dart';

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  late final AssetStore _store;
  final String _watchedAssetId = 'asset-1';
  int _counter = 0;

  @override
  void initState() {
    super.initState();
    _store = AssetStore();
    // Initialize with some assets
    _store.addAsset(Asset(
      id: _watchedAssetId,
      title: 'Watched Asset',
      description: 'This is the asset being watched',
      value: 100,
    ));
    _store.addAsset(Asset(
      id: 'asset-2',
      title: 'Other Asset 1',
      description: 'This asset is not being watched',
      value: 200,
    ));
    _store.addAsset(Asset(
      id: 'asset-3',
      title: 'Other Asset 2',
      description: 'This asset is also not being watched',
      value: 300,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MobX ObservableMap Observer Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Visual Demonstration of ObservableMap Observer Behavior',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Watching Asset ID: asset-1',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.blue,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Side by side comparison
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AssetWidgetDirect(
                    assetId: _watchedAssetId,
                    store: _store,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AssetWidgetComputed(
                    assetId: _watchedAssetId,
                    store: _store,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Test Scenarios',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: _modifyWatchedAsset,
                  icon: const Icon(Icons.edit),
                  label: const Text('1. Modify Watched Asset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _modifyDifferentAsset,
                  icon: const Icon(Icons.edit_note),
                  label: const Text('2. Modify Different Asset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addNewAsset,
                  icon: const Icon(Icons.add),
                  label: const Text('3. Add New Asset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _removeDifferentAsset,
                  icon: const Icon(Icons.delete),
                  label: const Text('4. Remove Different Asset'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _replaceEntireMap,
                  icon: const Icon(Icons.swap_horiz),
                  label: const Text('5. Replace Entire Map'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _replaceMapWithoutWatched,
                  icon: const Icon(Icons.swap_vert),
                  label: const Text('6. Replace Map (Remove Watched)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'All Assets in Map',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Observer(
              builder: (context) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _store.assetsMap.entries.map((entry) {
                      final isWatched = entry.key == _watchedAssetId;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isWatched ? Colors.blue[50] : Colors.white,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: isWatched ? Colors.blue : Colors.grey[300]!,
                            width: isWatched ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (isWatched)
                              const Icon(
                                Icons.visibility,
                                color: Colors.blue,
                                size: 16,
                              ),
                            if (isWatched) const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${entry.key}: ${entry.value.title} (value: ${entry.value.value})',
                                style: TextStyle(
                                  fontWeight: isWatched
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isWatched ? Colors.blue : Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Expected Behavior',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Option 1 (Direct Access):',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('• Rebuilds on EVERY map change'),
                  Text('• Rebuilds when watched asset changes'),
                  Text('• Rebuilds when other assets change'),
                  SizedBox(height: 8),
                  Text(
                    'Option 2 (Computed Getter):',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('• Rebuilds ONLY when watched asset changes'),
                  Text('• Does NOT rebuild when other assets change'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _modifyWatchedAsset() {
    _counter++;
    _store.updateAssetTitle(
      _watchedAssetId,
      'Watched Asset (Modified $_counter)',
    );
    _store.updateAssetValue(_watchedAssetId, 100 + _counter);
  }

  void _modifyDifferentAsset() {
    _counter++;
    final otherAssetId = 'asset-2';
    if (_store.assetsMap.containsKey(otherAssetId)) {
      _store.updateAssetTitle(
        otherAssetId,
        'Other Asset 1 (Modified $_counter)',
      );
      _store.updateAssetValue(otherAssetId, 200 + _counter);
    }
  }

  void _addNewAsset() {
    _counter++;
    final newId = 'asset-new-$_counter';
    _store.addAsset(Asset(
      id: newId,
      title: 'New Asset $_counter',
      description: 'This is a newly added asset',
      value: 400 + _counter,
    ));
  }

  void _removeDifferentAsset() {
    final otherAssetId = 'asset-3';
    if (_store.assetsMap.containsKey(otherAssetId)) {
      _store.removeAsset(otherAssetId);
    }
  }

  void _replaceEntireMap() {
    _counter++;
    final newMap = <String, Asset>{
      _watchedAssetId: Asset(
        id: _watchedAssetId,
        title: 'Watched Asset (Replaced)',
        description: 'Map was replaced but watched asset kept',
        value: 500 + _counter,
      ),
      'asset-2': Asset(
        id: 'asset-2',
        title: 'Other Asset 1 (Replaced)',
        description: 'This asset was replaced',
        value: 600 + _counter,
      ),
    };
    _store.replaceMap(newMap);
  }

  void _replaceMapWithoutWatched() {
    _counter++;
    final newMap = <String, Asset>{
      'asset-2': Asset(
        id: 'asset-2',
        title: 'Other Asset 1 (Replaced)',
        description: 'Watched asset was removed',
        value: 700 + _counter,
      ),
    };
    _store.replaceMap(newMap);
  }
}

