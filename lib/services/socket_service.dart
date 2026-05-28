import 'package:socket_io_client/socket_io_client.dart' as io;
import '../profile_data_store.dart';
import 'chat_unread_notifier.dart';

const String _kSocketUrl =
    'https://factorybridge-backend-production-5b48.up.railway.app';

class SocketService {
  SocketService._();
  static final SocketService instance = SocketService._();

  io.Socket? _socket;

  void init() {
    if (_socket != null) return;
    _socket = io.io(_kSocketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket?.onConnect((_) {
      final myId = UserProfileStore.instance.userId;
      if (myId != null && myId.isNotEmpty) {
        _socket?.emit('join_room', myId);
      }
    });

    _socket?.onDisconnect((_) {});

    _socket?.on('receive_message', (data) async {
      // When any message arrives for this user, refresh unread counts
      try {
        await ChatUnreadNotifier.instance.refresh();
      } catch (_) {}
    });

    // Try to connect explicitly
    if (!(_socket?.connected ?? false)) _socket?.connect();
  }

  void dispose() {
    _socket?.off('receive_message');
    _socket?.off('connect');
    _socket?.off('disconnect');
    _socket?.dispose();
    _socket = null;
  }
}
