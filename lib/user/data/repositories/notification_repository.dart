import '../models/notification_model.dart';
import '../mock/mock_data.dart';

class NotificationRepository {
  final List<NotificationModel> _store = List.from(MockData.notifications);

  Future<List<NotificationModel>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_store)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<int> getUnreadCount() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _store.where((n) => !n.isRead).length;
  }

  Future<void> markAsRead(String id) async {
    final idx = _store.indexWhere((n) => n.id == id);
    if (idx >= 0) _store[idx] = _store[idx].copyWith(isRead: true);
  }

  Future<void> markAllAsRead() async {
    for (int i = 0; i < _store.length; i++) {
      _store[i] = _store[i].copyWith(isRead: true);
    }
  }
}
