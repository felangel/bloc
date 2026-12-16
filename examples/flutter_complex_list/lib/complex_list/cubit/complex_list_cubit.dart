import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_complex_list/complex_list/complex_list.dart';
import 'package:flutter_complex_list/repository.dart';

part 'complex_list_state.dart';

class ComplexListCubit extends Cubit<ComplexListState> {
  ComplexListCubit({required this._repository}) : super(const .loading());

  final Repository _repository;

  Future<void> fetchList() async {
    try {
      final items = await _repository.fetchItems();
      emit(.success(items));
    } on Exception {
      emit(const .failure());
    }
  }

  Future<void> deleteItem(String id) async {
    final deleteInProgress = state.items
        .map((item) => item.id == id ? item.copyWith(isDeleting: true) : item)
        .toList();

    emit(.success(deleteInProgress));

    unawaited(
      _repository.deleteItem(id).then((_) {
        final deleteSuccess = [...state.items]
          ..removeWhere((element) => element.id == id);
        emit(.success(deleteSuccess));
      }),
    );
  }
}
