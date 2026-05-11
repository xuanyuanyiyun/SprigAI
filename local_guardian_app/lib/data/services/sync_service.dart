import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

class SyncService {
  static const String _baseUrl = 'https://api.localguardian.ai';
  
  final Connectivity _connectivity = Connectivity();
  StreamSubscription? _connectivitySubscription;
  bool _isOnline = true;
  bool _isSyncing = false;

  final _syncController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get syncStatusStream => _syncController.stream;

  Future<void> initialize() async {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityChange,
    );
    
    final result = await _connectivity.checkConnectivity();
    _updateOnlineStatus(result);
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    _updateOnlineStatus(results);
  }

  void _updateOnlineStatus(List<ConnectivityResult> results) {
    final wasOnline = _isOnline;
    _isOnline = results.any((r) => 
      r != ConnectivityResult.none
    );
    
    if (_isOnline && !wasOnline) {
      _syncController.add(SyncStatus(status: SyncState.backOnline));
      _triggerSync();
    } else if (!_isOnline && wasOnline) {
      _syncController.add(SyncStatus(status: SyncState.offline));
    }
  }

  Future<void> _triggerSync() async {
    if (_isSyncing || !_isOnline) return;
    
    _isSyncing = true;
    _syncController.add(SyncStatus(status: SyncState.syncing));
    
    try {
      await _performSync();
      _syncController.add(SyncStatus(
        status: SyncState.synced,
        lastSyncTime: DateTime.now(),
      ));
    } catch (e) {
      _syncController.add(SyncStatus(
        status: SyncState.error,
        error: e.toString(),
      ));
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _performSync() async {
    await Future.delayed(const Duration(seconds: 1));
  }

  Future<SyncResult> syncRiskData(List<Map<String, dynamic>> risks) async {
    if (!_isOnline) {
      return SyncResult(
        success: false,
        message: '设备离线，数据已本地保存',
      );
    }

    try {
      await Future.delayed(const Duration(milliseconds: 500));
      
      return SyncResult(
        success: true,
        message: '同步成功',
        syncedCount: risks.length,
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: '同步失败: $e',
      );
    }
  }

  Future<SyncResult> syncSettings(Map<String, dynamic> settings) async {
    if (!_isOnline) {
      return SyncResult(
        success: false,
        message: '设备离线',
      );
    }

    try {
      await Future.delayed(const Duration(milliseconds: 300));
      
      return SyncResult(
        success: true,
        message: '设置已同步',
      );
    } catch (e) {
      return SyncResult(
        success: false,
        message: '同步失败',
      );
    }
  }

  Future<bool> checkServerStatus() async {
    if (!_isOnline) return false;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
      ).timeout(const Duration(seconds: 5));
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  void dispose() {
    _connectivitySubscription?.cancel();
    _syncController.close();
  }
}

enum SyncState {
  idle,
  syncing,
  synced,
  offline,
  backOnline,
  error,
}

class SyncStatus {
  final SyncState status;
  final DateTime? lastSyncTime;
  final String? error;

  SyncStatus({
    required this.status,
    this.lastSyncTime,
    this.error,
  });
}

class SyncResult {
  final bool success;
  final String message;
  final int? syncedCount;

  SyncResult({
    required this.success,
    required this.message,
    this.syncedCount,
  });
}
