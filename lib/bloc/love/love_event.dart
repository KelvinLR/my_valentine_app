part of 'love_bloc.dart';

/// Base class for all love-related events.
abstract class LoveEvent {}

/// The user tapped the "send love" button.
class SendLoveEvent extends LoveEvent {}

/// A 'LOVE' payload was received from the partner device.
class LoveReceivedEvent extends LoveEvent {}

/// The user dismissed the love-received animation / dialog.
class LoveDismissedEvent extends LoveEvent {}
