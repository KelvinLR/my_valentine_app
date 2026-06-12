part of 'love_bloc.dart';

/// Base class for all love-related states.
abstract class LoveState {}

/// Nothing is happening — idle state.
class LoveInitial extends LoveState {}

/// A love payload is being sent to the partner.
class LoveSending extends LoveState {}

/// The love payload was sent successfully.
class LoveSent extends LoveState {}

/// A love payload was received from the partner.
/// The UI should display a heart animation or overlay.
class LoveReceived extends LoveState {}

/// An error occurred while sending or receiving love.
class LoveError extends LoveState {
  final String message;
  LoveError(this.message);
}
