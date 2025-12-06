// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'OrderStore.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$OrderStore on _OrderStore, Store {
  Computed<int>? _$totalHargaKeranjangComputed;

  @override
  int get totalHargaKeranjang => (_$totalHargaKeranjangComputed ??=
          Computed<int>(() => super.totalHargaKeranjang,
              name: '_OrderStore.totalHargaKeranjang'))
      .value;

  late final _$keranjangAtom =
      Atom(name: '_OrderStore.keranjang', context: context);

  @override
  ObservableList<BahanModel> get keranjang {
    _$keranjangAtom.reportRead();
    return super.keranjang;
  }

  @override
  set keranjang(ObservableList<BahanModel> value) {
    _$keranjangAtom.reportWrite(value, super.keranjang, () {
      super.keranjang = value;
    });
  }

  late final _$isUploadingAtom =
      Atom(name: '_OrderStore.isUploading', context: context);

  @override
  bool get isUploading {
    _$isUploadingAtom.reportRead();
    return super.isUploading;
  }

  @override
  set isUploading(bool value) {
    _$isUploadingAtom.reportWrite(value, super.isUploading, () {
      super.isUploading = value;
    });
  }

  late final _$simpanOrderKeFirebaseAsyncAction =
      AsyncAction('_OrderStore.simpanOrderKeFirebase', context: context);

  @override
  Future<bool> simpanOrderKeFirebase(OrderModel order) {
    return _$simpanOrderKeFirebaseAsyncAction
        .run(() => super.simpanOrderKeFirebase(order));
  }

  late final _$_OrderStoreActionController =
      ActionController(name: '_OrderStore', context: context);

  @override
  void tambahItem(BahanModel itemDariFirebase, String namaKategori) {
    final _$actionInfo = _$_OrderStoreActionController.startAction(
        name: '_OrderStore.tambahItem');
    try {
      return super.tambahItem(itemDariFirebase, namaKategori);
    } finally {
      _$_OrderStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  void kurangItem(String namaBarang, String namaKategori) {
    final _$actionInfo = _$_OrderStoreActionController.startAction(
        name: '_OrderStore.kurangItem');
    try {
      return super.kurangItem(namaBarang, namaKategori);
    } finally {
      _$_OrderStoreActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
keranjang: ${keranjang},
isUploading: ${isUploading},
totalHargaKeranjang: ${totalHargaKeranjang}
    ''';
  }
}
