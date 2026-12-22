import 'counter_cubit.dart';

class AddErrorCubit extends CounterCubit {
  AddErrorCubit({super.onErrorCallback});

  void reportError(Object error) => addError(error);
}

class AddErrorOverrideCubit extends AddErrorCubit {
  AddErrorOverrideCubit({super.onErrorCallback});

  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    super.addError(error, stackTrace);
  }
}
