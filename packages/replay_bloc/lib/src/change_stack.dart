part of 'replay_cubit.dart';

typedef _Predicate<T> = bool Function(T);

class _ChangeStack<T> {
  _ChangeStack({required this._shouldReplay, this._limit});

  final Queue<_Change<T>> _history = ListQueue();
  final Queue<_Change<T>> _redos = ListQueue();
  final _Predicate<T> _shouldReplay;

  int? _limit;
  int? get limit => _limit;
  set limit(int? value) {
    _limit = value;
    _trimHistory();
  }

  List<T> get history => List<T>.unmodifiable(_history.map((c) => c._oldValue));

  bool get canRedo => _redos.any((c) => _shouldReplay(c._newValue));
  bool get canUndo => _history.any((c) => _shouldReplay(c._oldValue));

  void add(_Change<T> change) {
    if (limit != null && limit == 0) return;

    _history.addLast(change);
    _redos.clear();
    _trimHistory();
  }

  void clear() {
    _history.clear();
    _redos.clear();
  }

  void redo() {
    if (!canRedo) return;

    _Change<T> change;
    do {
      change = _redos.removeFirst();
      _history.addLast(change);
    } while (!_shouldReplay(change._newValue));

    _trimHistory();
    change.execute();
  }

  void undo() {
    if (!canUndo) return;

    _Change<T> change;
    do {
      change = _history.removeLast();
      _redos.addFirst(change);
    } while (!_shouldReplay(change._oldValue));

    change.undo();
  }

  void _trimHistory() {
    final limit = this.limit;
    if (limit == null || limit < 0) return;

    while (_history.length > limit) {
      _history.removeFirst();
    }
  }
}

class _Change<T> {
  _Change(
    this._oldValue,
    this._newValue,
    this._execute,
    this._undo,
  );

  final T _oldValue;
  final T _newValue;
  final void Function() _execute;
  final void Function(T oldValue) _undo;

  void execute() => _execute();
  void undo() => _undo(_oldValue);
}
