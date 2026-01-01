import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../stores/asset_computed_store.dart';
import '../stores/asset_store.dart';

class AssetWidgetComputed extends StatefulWidget {
  final String assetId;
  final AssetStore store;

  const AssetWidgetComputed({
    super.key,
    required this.assetId,
    required this.store,
  });

  @override
  State<AssetWidgetComputed> createState() => _AssetWidgetComputedState();
}

class _AssetWidgetComputedState extends State<AssetWidgetComputed> {
  late final AssetComputedStore _computedStore;
  int _rebuildCount = 0;
  DateTime? _lastRebuildTime;
  Color _flashColor = Colors.transparent;
  String? _lastAssetHash;

  @override
  void initState() {
    super.initState();
    _computedStore = AssetComputedStore(
      mainStore: widget.store,
      assetId: widget.assetId,
    );
  }

  void _onRebuild(Asset? asset) {
    // Create a hash of the asset to detect actual changes
    final assetHash = asset != null
        ? '${asset.id}-${asset.title}-${asset.value}'
        : 'null';

    // Only count rebuilds when the asset actually changes
    if (assetHash != _lastAssetHash) {
      _lastAssetHash = assetHash;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _rebuildCount++;
            _lastRebuildTime = DateTime.now();
            _flashColor = Colors.green.withValues(alpha: 0.3);
          });

          // Reset flash color after animation
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _flashColor = Colors.transparent;
              });
            }
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: _flashColor,
        border: Border.all(color: Colors.green, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Option 2: Computed Getter',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Rebuilds: $_rebuildCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Observer(
            builder: (context) {
              final asset = _computedStore.asset;
              _onRebuild(asset);
              if (asset == null) {
                return const Text(
                  'Asset not found',
                  style: TextStyle(
                    color: Colors.red,
                    fontStyle: FontStyle.italic,
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Asset ID: ${asset.id}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Title: ${asset.title}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Description: ${asset.description}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Value: ${asset.value}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              );
            },
          ),
          if (_lastRebuildTime != null) ...[
            const SizedBox(height: 8),
            Text(
              'Last rebuild: ${_lastRebuildTime!.millisecondsSinceEpoch}',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ],
      ),
    );
  }
}
