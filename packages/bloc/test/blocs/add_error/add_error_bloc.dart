import 'package:bloc/bloc.dart';

class AddErrorBloc extends Bloc<Exception, int> {
  AddErrorBloc({required this.onErrorCallback}) : super(0) {
    on<Exception>(_onException);
  }

  final void Function(Object error, StackTrace stackTrace) onErrorCallback;

  void _onException(Exception event, Emitter<int> emit) => addError(event);

  @override
  void onError(Object error, StackTrace stackTrace) {
    onErrorCallback(error, stackTrace);
    super.onError(error, stackTrace);
  }
}
