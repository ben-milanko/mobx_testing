// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$AssetStore on _AssetStore, Store {
  late final _$assetsMapAtom = Atom(
    name: '_AssetStore.assetsMap',
    context: context,
  );

  @override
  ObservableMap<String, Asset> get assetsMap {
    _$assetsMapAtom.reportRead();
    return super.assetsMap;
  }

  @override
  set assetsMap(ObservableMap<String, Asset> value) {
    _$assetsMapAtom.reportWrite(value, super.assetsMap, () {
      super.assetsMap = value;
    }, useDeepEquality: true);
  }

  late final _$_AssetStoreActionController = ActionController(
    name: '_AssetStore',
    context: context,
  );

  @override
  void addAsset(Asset asset) {
    final _$actionInfo = _$_AssetStoreActionController.startAction(
      name: '_AssetStore.addAsset',
    );
    try {
      return super.addAsset(asset);
    } finally {
      _$_AssetStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateAsset(String assetId, Asset updatedAsset) {
    final _$actionInfo = _$_AssetStoreActionController.startAction(
      name: '_AssetStore.updateAsset',
    );
    try {
      return super.updateAsset(assetId, updatedAsset);
    } finally {
      _$_AssetStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateAssetTitle(String assetId, String newTitle) {
    final _$actionInfo = _$_AssetStoreActionController.startAction(
      name: '_AssetStore.updateAssetTitle',
    );
    try {
      return super.updateAssetTitle(assetId, newTitle);
    } finally {
      _$_AssetStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateAssetValue(String assetId, int newValue) {
    final _$actionInfo = _$_AssetStoreActionController.startAction(
      name: '_AssetStore.updateAssetValue',
    );
    try {
      return super.updateAssetValue(assetId, newValue);
    } finally {
      _$_AssetStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeAsset(String assetId) {
    final _$actionInfo = _$_AssetStoreActionController.startAction(
      name: '_AssetStore.removeAsset',
    );
    try {
      return super.removeAsset(assetId);
    } finally {
      _$_AssetStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void replaceMap(Map<String, Asset> newMap) {
    final _$actionInfo = _$_AssetStoreActionController.startAction(
      name: '_AssetStore.replaceMap',
    );
    try {
      return super.replaceMap(newMap);
    } finally {
      _$_AssetStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
assetsMap: ${assetsMap}
    ''';
  }
}
