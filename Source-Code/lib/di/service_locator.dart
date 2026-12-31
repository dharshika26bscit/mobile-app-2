import '../core/config/firebase_bootstrap.dart';
import '../data/datasources/local_storage_service.dart';
import '../data/repositories/firebase_auth_repository.dart';
import '../data/repositories/firestore_sync_service.dart';
import '../domain/repositories/auth_repository.dart';

/// Lightweight dependency locator wiring core local and Firebase services.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  LocalStorageService? _localStorage;
  FirebaseBootstrapStatus _firebaseStatus = FirebaseBootstrap.status;
  AuthRepository _authRepository = LocalAuthFallbackRepository();
  FirestoreSyncService? _firestoreSyncService;

  LocalStorageService? get localStorage => _localStorage;
  FirebaseBootstrapStatus get firebaseStatus => _firebaseStatus;
  AuthRepository get authRepository => _authRepository;
  FirestoreSyncService? get firestoreSyncService => _firestoreSyncService;

  Future<void> init() async {
    _localStorage = await LocalStorageService.create();
    _firebaseStatus = await FirebaseBootstrap.initialize();
    if (_firebaseStatus.isReadyForCloud) {
      _authRepository = FirebaseAuthRepository();
      _firestoreSyncService = FirestoreSyncService();
    } else {
      _authRepository = LocalAuthFallbackRepository();
      _firestoreSyncService = null;
    }
  }
}
