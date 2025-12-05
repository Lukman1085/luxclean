// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'OrderStore.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$OrderStore on _OrderStore, Store {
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

  @override
  String toString() {
    return '''
isUploading: ${isUploading}
    ''';
  }
}
