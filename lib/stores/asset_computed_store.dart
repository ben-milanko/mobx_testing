import 'package:mobx/mobx.dart';
import 'asset_store.dart';

part 'asset_computed_store.g.dart';

class AssetComputedStore = _AssetComputedStore with _$AssetComputedStore;

abstract class _AssetComputedStore with Store {
  _AssetComputedStore({
    required AssetStore mainStore,
    required this.assetId,
  }) : _mainStore = mainStore;

  final AssetStore _mainStore;
  final String assetId;

  @computed
  Asset? get asset => _mainStore.assetsMap[assetId];
}

