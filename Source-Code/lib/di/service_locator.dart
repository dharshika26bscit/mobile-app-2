import '../data/datasources/local_storage_service.dart';

/// Lightweight dependency locator wiring core services for Splitra.
class ServiceLocator {
  ServiceLocator._();

  static final ServiceLocator instance = ServiceLocator._();

  LocalStorageService? _localStorage;

  LocalStorageService? get localStorage => _localStorage;

  Future<void> init() async {
    _localStorage = await LocalStorageService.create();
  }
}
