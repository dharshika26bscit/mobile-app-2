import '../core/config/firebase_bootstrap.dart';
import '../data/datasources/local_storage_service.dart';
import '../data/repositories/firebase_auth_repository.dart';
import '../data/repositories/firestore_sync_service.dart';
import '../data/repositories/realtime_sync_service.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/repositories/realtime_sync_repository.dart';

/// Lightweight dependency locator wiring core local and Firebase services.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  LocalStorageService? _localStorage;
  FirebaseBootstrapStatus _firebaseStatus = FirebaseBootstrap.status;
  AuthRepository _authRepository = LocalAuthFallbackRepository();
  FirestoreSyncService? _firestoreSyncService;
  RealtimeSyncRepository _realtimeSyncRepository = LocalRealtimeSyncService();

  LocalStorageService? get localStorage => _localStorage;
  FirebaseBootstrapStatus get firebaseStatus => _firebaseStatus;
  AuthRepository get authRepository => _authRepository;
  FirestoreSyncService? get firestoreSyncService => _firestoreSyncService;
  RealtimeSyncRepository get realtimeSyncRepository => _realtimeSyncRepository;

  Future<void> init() async {
    _localStorage = await LocalStorageService.create();
    _firebaseStatus = await FirebaseBootstrap.initialize();
    if (_firebaseStatus.isReadyForCloud) {
      _authRepository = FirebaseAuthRepository();
      _firestoreSyncService = FirestoreSyncService();
      _realtimeSyncRepository = FirestoreRealtimeSyncService();
    } else {
      _authRepository = LocalAuthFallbackRepository();
      _firestoreSyncService = null;
      _realtimeSyncRepository = LocalRealtimeSyncService();
    }
  }
}
