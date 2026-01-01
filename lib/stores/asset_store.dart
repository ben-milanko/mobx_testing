import 'package:mobx/mobx.dart';

part 'asset_store.g.dart';

class Asset {
  final String id;
  String title;
  String description;
  int value;

  Asset({
    required this.id,
    required this.title,
    required this.description,
    this.value = 0,
  });

  Asset copyWith({String? id, String? title, String? description, int? value}) {
    return Asset(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      value: value ?? this.value,
    );
  }
}

class AssetStore = _AssetStore with _$AssetStore;

abstract class _AssetStore with Store {
  @observable
  ObservableMap<String, Asset> assetsMap = ObservableMap<String, Asset>();

  @action
  void addAsset(Asset asset) {
    assetsMap[asset.id] = asset;
  }

  @action
  void updateAsset(String assetId, Asset updatedAsset) {
    if (assetsMap.containsKey(assetId)) {
      assetsMap[assetId] = updatedAsset;
    }
  }

  @action
  void updateAssetTitle(String assetId, String newTitle) {
    final asset = assetsMap[assetId];
    if (asset != null) {
      assetsMap[assetId] = asset.copyWith(title: newTitle);
    }
  }

  @action
  void updateAssetValue(String assetId, int newValue) {
    final asset = assetsMap[assetId];
    if (asset != null) {
      assetsMap[assetId] = asset.copyWith(value: newValue);
    }
  }

  @action
  void removeAsset(String assetId) {
    assetsMap.remove(assetId);
  }

  @action
  void replaceMap(Map<String, Asset> newMap) {
    assetsMap = ObservableMap<String, Asset>.of(newMap);
  }
}
