import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_valentine_app/data/bluetooth_service.dart';

part 'love_event.dart';
part 'love_state.dart';

/// BLoC responsible for sending and receiving "love" payloads
/// between connected Valentine devices.
class LoveBloc extends Bloc<LoveEvent, LoveState> {
  final BluetoothService _bluetoothService;

  late final StreamSubscription<bool> _loveReceivedSub;

  LoveBloc({required BluetoothService bluetoothService})
      : _bluetoothService = bluetoothService,
        super(LoveInitial()) {
    // -----------------------------------------------------------------------
    // Event handlers
    // -----------------------------------------------------------------------
    on<SendLoveEvent>(_onSendLove);
    on<LoveReceivedEvent>(_onLoveReceived);
    on<LoveDismissedEvent>(_onLoveDismissed);

    // -----------------------------------------------------------------------
    // Subscribe to incoming love payloads from the service
    // -----------------------------------------------------------------------
    _loveReceivedSub = _bluetoothService.loveReceivedStream.listen(
      (_) => add(LoveReceivedEvent()),
    );
  }

  // -------------------------------------------------------------------------
  // Handlers
  // -------------------------------------------------------------------------

  Future<void> _onSendLove(
    SendLoveEvent event,
    Emitter<LoveState> emit,
  ) async {
    try {
      emit(LoveSending());
      await _bluetoothService.sendLove();
      emit(LoveSent());

      // Return to initial state after a short delay so the UI can show
      // a brief "sent" feedback before resetting.
      await Future<void>.delayed(const Duration(seconds: 2));
      emit(LoveInitial());
    } catch (e) {
      emit(LoveError('Erro ao enviar amor: $e'));
    }
  }

  void _onLoveReceived(
    LoveReceivedEvent event,
    Emitter<LoveState> emit,
  ) {
    emit(LoveReceived());
  }

  void _onLoveDismissed(
    LoveDismissedEvent event,
    Emitter<LoveState> emit,
  ) {
    emit(LoveInitial());
  }

  // -------------------------------------------------------------------------
  // Cleanup
  // -------------------------------------------------------------------------
  @override
  Future<void> close() {
    _loveReceivedSub.cancel();
    return super.close();
  }
}
