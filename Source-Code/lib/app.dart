import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/firebase_bootstrap.dart';
import 'core/constants/app_constants.dart';
import 'core/constants/app_strings.dart';
import 'core/errors/failures.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/responsive.dart';
import 'data/datasources/local_storage_service.dart';
import 'data/repositories/local_expense_repository.dart';
import 'data/repositories/local_expense_request_repository.dart';
import 'data/repositories/local_group_repository.dart';
import 'data/repositories/local_notification_repository.dart';
import 'data/repositories/local_payment_repository.dart';
import 'data/repositories/local_profile_repository.dart';
import 'data/repositories/local_reminder_repository.dart';
import 'data/repositories/local_theme_repository.dart';
import 'data/repositories/realtime_sync_service.dart';
import 'di/service_locator.dart';
import 'domain/entities/app_notification.dart';
import 'domain/entities/expense_entry.dart';
import 'domain/entities/expense_group.dart';
import 'domain/entities/expense_request.dart';
import 'domain/entities/payment_record.dart';
import 'domain/entities/payment_reminder.dart';
import 'domain/entities/sync_event.dart';
import 'domain/entities/user_profile.dart';
import 'domain/repositories/realtime_sync_repository.dart';
import 'domain/usecases/access_control_service.dart';
import 'domain/usecases/sync_automatic_reminders.dart';
import 'presentation/screens/activity/activity_screen.dart';
import 'presentation/screens/analytics/analytics_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/expenses/expense_entry_screen.dart';
import 'presentation/screens/groups/groups_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/notifications/notifications_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/payments/payments_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/reminders/reminders_screen.dart';
import 'presentation/screens/requests/requests_screen.dart';
import 'presentation/screens/search/global_search_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/widgets/create_group_sheet.dart';
import 'presentation/widgets/live_sync_banner.dart';

enum _AppStage { splash, onboarding, login, register, shell }

/// Root widget configuring Material 3 themes, splash -> onboarding -> auth flow,
/// smooth tab transitions, and responsive navigation.
class SplitraApp extends StatefulWidget {
  const SplitraApp({
    super.key,
    this.localStorage,
    this.realtimeSync,
    this.skipIntro = false,
    this.splashDuration = AppConstants.splashDuration,
  });

  final LocalStorageService? localStorage;
  final RealtimeSyncRepository? realtimeSync;
  final bool skipIntro;
  final Duration splashDuration;

  @override
  State<SplitraApp> createState() => _SplitraAppState();
}

class _SplitraAppState extends State<SplitraApp> {
  int _selectedIndex = 0;
  late final LocalThemeRepository _themeRepository =
      LocalThemeRepository(widget.localStorage);
  late ThemeMode _themeMode = _themeRepository.loadThemeMode();
  late _AppStage _stage = widget.skipIntro ? _AppStage.shell : _AppStage.splash;
  late final LocalGroupRepository _groupRepository =
      LocalGroupRepository(widget.localStorage);
  late final LocalExpenseRepository _expenseRepository =
      LocalExpenseRepository(widget.localStorage);
  late final LocalExpenseRequestRepository _requestRepository =
      LocalExpenseRequestRepository(widget.localStorage);
  late final LocalPaymentRepository _paymentRepository =
      LocalPaymentRepository(widget.localStorage);
  late final LocalNotificationRepository _notificationRepository =
      LocalNotificationRepository(widget.localStorage);
  late final LocalReminderRepository _reminderRepository =
      LocalReminderRepository(widget.localStorage);
  late final LocalProfileRepository _profileRepository =
      LocalProfileRepository(widget.localStorage);
  late final RealtimeSyncRepository _realtimeSync =
      widget.realtimeSync ?? ServiceLocator.instance.realtimeSyncRepository;
  final _syncRemindersUseCase = const SyncAutomaticReminders();
  final _accessControl = const AccessControlService();
  late SyncStatus _syncStatus = _realtimeSync.currentStatus;
  late List<SyncEvent> _syncEvents = [..._realtimeSync.recentEvents];
  StreamSubscription<SyncStatus>? _syncStatusSub;
  StreamSubscription<SyncEvent>? _syncEventSub;
  StreamSubscription<List<ExpenseGroup>>? _groupsSyncSub;
  StreamSubscription<List<ExpenseEntry>>? _expensesSyncSub;
  StreamSubscription<List<ExpenseRequest>>? _requestsSyncSub;
  StreamSubscription<List<PaymentRecord>>? _paymentsSyncSub;
  late List<ExpenseGroup> _groups = _groupRepository.loadGroups();
  late List<ExpenseEntry> _expenses = _expenseRepository.loadExpenses();
  late List<ExpenseRequest> _requests = _requestRepository.loadRequests();
  late List<PaymentRecord> _payments = _paymentRepository.loadPayments();
  late List<AppNotification> _notifications =
      _notificationRepository.loadNotifications();
  late List<PaymentReminder> _reminders = _syncRemindersUseCase(
    existing: _reminderRepository.loadReminders(),
    requests: _requests,
    payments: _payments,
  );
  late UserProfile _profile = _profileRepository.loadProfile();
  late String? _userName =
      widget.localStorage?.readString(AppConstants.userNameKey);
  late String? _userEmail =
      widget.localStorage?.readString(AppConstants.userEmailKey);

  @override
  void initState() {
    super.initState();
    _attachRealtimeSync();
  }

  void _attachRealtimeSync() {
    final uid = ServiceLocator.instance.authRepository.currentUser?.uid ??
        'local-user';
    if (_realtimeSync is FirestoreRealtimeSyncService) {
      _realtimeSync.startListeningForEvents(uid);
    }

    _syncStatusSub = _realtimeSync.statusStream.listen((status) {
      if (!mounted) return;
      setState(() => _syncStatus = status);
    });

    _syncEventSub = _realtimeSync.eventStream.listen((event) {
      if (!mounted) return;
      setState(() {
        if (!_syncEvents.any((e) => e.id == event.id)) {
          _syncEvents = [event, ..._syncEvents].take(30).toList();
        }
      });
      if (event.isRemote) {
        _pushNotification(
          type: switch (event.action) {
            SyncActionType.requestApproved => NotificationType.approval,
            SyncActionType.requestRejected => NotificationType.rejection,
            SyncActionType.requestCreated => NotificationType.request,
            SyncActionType.paymentUpdated => NotificationType.paymentReminder,
            _ => NotificationType.groupUpdate,
          },
          title: event.action.label,
          message: event.summary,
          groupName: event.groupName,
        );
      }
    });

    _groupsSyncSub = _realtimeSync.watchGroups(uid).listen((groups) {
      if (!mounted) return;
      setState(() => _groups = groups);
      _groupRepository.saveGroups(groups);
    });
    _expensesSyncSub = _realtimeSync.watchExpenses(uid).listen((expenses) {
      if (!mounted) return;
      setState(() => _expenses = expenses);
      _expenseRepository.saveExpenses(expenses);
    });
    _requestsSyncSub = _realtimeSync.watchRequests(uid).listen((requests) {
      if (!mounted) return;
      setState(() => _requests = requests);
      _requestRepository.saveRequests(requests);
      _syncReminders();
    });
    _paymentsSyncSub = _realtimeSync.watchPayments(uid).listen((payments) {
      if (!mounted) return;
      setState(() => _payments = payments);
      _paymentRepository.savePayments(payments);
      _syncReminders();
    });
  }

  Future<void> _publishSyncEvent({
    required SyncActionType action,
    required String summary,
    String? groupId,
    String? groupName,
  }) async {
    final event = SyncEvent(
      id: 'SYN-${DateTime.now().microsecondsSinceEpoch}',
      action: action,
      actorName: _userName?.trim().isNotEmpty == true
          ? _userName!.trim()
          : _profile.name,
      summary: summary,
      timestamp: DateTime.now(),
      groupId: groupId,
      groupName: groupName,
      isRemote: false,
    );
    await _realtimeSync.publishEvent(
      event,
      ownerUid: ServiceLocator.instance.authRepository.currentUser?.uid,
    );
  }

  Future<void> _openSyncDetails(BuildContext context) async {
    await LiveSyncActivitySheet.show(
      context,
      status: _syncStatus,
      events: _syncEvents,
      groupsCount: _groups.length,
      expensesCount: _expenses.length,
      requestsCount: _requests.length,
      paymentsCount: _payments.length,
      lastSyncedAt: _realtimeSync.lastSyncedAt,
    );
  }

  @override
  void dispose() {
    _syncStatusSub?.cancel();
    _syncEventSub?.cancel();
    _groupsSyncSub?.cancel();
    _expensesSyncSub?.cancel();
    _requestsSyncSub?.cancel();
    _paymentsSyncSub?.cancel();
    super.dispose();
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    _themeRepository.saveThemeMode(mode);
  }

  void _handleSplashFinished() {
    if (!mounted) return;
    setState(() => _stage = _AppStage.onboarding);
  }

  void _handleOnboardingComplete() {
    widget.localStorage?.writeBool(AppConstants.onboardingCompleteKey, true);
    if (!mounted) return;
    setState(() => _stage = _AppStage.login);
  }

  void _handleAuthenticated({required String name, required String email}) {
    widget.localStorage?.writeBool(AppConstants.isSignedInKey, true);
    final updatedProfile = _profile.copyWith(name: name, email: email);
    _profileRepository.saveProfile(updatedProfile);
    if (!mounted) return;
    setState(() {
      _profile = updatedProfile;
      _userName = name;
      _userEmail = email;
      _selectedIndex = 0;
      _stage = _AppStage.shell;
    });
  }

  Future<void> _handleUpdateProfile(UserProfile updated) async {
    setState(() {
      _profile = updated;
      _userName = updated.name;
      _userEmail = updated.email;
    });
    await _profileRepository.saveProfile(updated);
  }

  bool _verifyCurrentPassword(String currentPassword) =>
      _profileRepository.verifyPassword(currentPassword);

  Future<void> _handleChangePassword(String newPassword) =>
      _profileRepository.updatePassword(newPassword);

  void _handleSignOut() {
    widget.localStorage?.writeBool(AppConstants.isSignedInKey, false);
    ServiceLocator.instance.authRepository.signOut();
    if (!mounted) return;
    setState(() => _stage = _AppStage.login);
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  Future<void> _pushNotification({
    required NotificationType type,
    required String title,
    required String message,
    String? groupName,
  }) async {
    final entry = AppNotification(
      id: 'NTF-${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      title: title,
      message: message,
      groupName: groupName,
      createdAt: DateTime.now(),
      isRead: false,
    );
    setState(() {
      _notifications = [entry, ..._notifications];
    });
    await _notificationRepository.saveNotifications(_notifications);
  }

  Future<void> _handleMarkNotificationRead(String id) async {
    setState(() {
      _notifications = _notifications
          .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
          .toList();
    });
    await _notificationRepository.saveNotifications(_notifications);
  }

  Future<void> _handleMarkAllNotificationsRead() async {
    setState(() {
      _notifications =
          _notifications.map((item) => item.copyWith(isRead: true)).toList();
    });
    await _notificationRepository.saveNotifications(_notifications);
  }

  Future<void> _handleClearNotifications() async {
    setState(() {
      _notifications = [];
    });
    await _notificationRepository.saveNotifications(_notifications);
  }

  Future<List<AppNotification>> _handleSendPaymentReminders() async {
    final unpaid = _payments.where((p) => !p.isPaid).toList();
    if (unpaid.isEmpty) return const [];
    final now = DateTime.now();
    final created = [
      for (var i = 0; i < unpaid.length; i++)
        AppNotification(
          id: 'NTF-REM-${now.microsecondsSinceEpoch}-$i',
          type: NotificationType.paymentReminder,
          title: 'Payment reminder',
          message:
              'Reminded ${unpaid[i].memberName} about ₹${unpaid[i].remainingBalance.toStringAsFixed(2)} remaining.',
          groupName: unpaid[i].groupName,
          createdAt: now.add(Duration(milliseconds: i)),
          isRead: false,
        ),
    ];
    setState(() {
      _notifications = [...created, ..._notifications];
    });
    await _notificationRepository.saveNotifications(_notifications);
    return created;
  }

  Future<void> _openAnalytics(BuildContext context) async {
    await AnalyticsScreen.open(
      context,
      expenses: _expenses,
      payments: _payments,
      groups: _groups,
    );
  }

  Future<void> _openNotifications(BuildContext context) async {
    await NotificationsScreen.open(
      context,
      notifications: _notifications,
      onMarkRead: _handleMarkNotificationRead,
      onMarkAllRead: _handleMarkAllNotificationsRead,
      onClearAll: _handleClearNotifications,
      onSendPaymentReminders: _handleSendPaymentReminders,
    );
  }

  Future<void> _handleCreateGroup(ExpenseGroup group) async {
    setState(() {
      _groups = [group, ..._groups];
    });
    await _groupRepository.saveGroups(_groups);
    await _publishSyncEvent(
      action: SyncActionType.groupCreated,
      summary: 'Created "${group.name}" with ${group.memberCount} members.',
      groupId: group.id,
      groupName: group.name,
    );
    await _pushNotification(
      type: NotificationType.groupUpdate,
      title: 'New group created',
      message:
          'Created "${group.name}" (${group.id}) with ${group.memberCount} members.',
      groupName: group.name,
    );
  }

  Future<void> _handleUpdateGroup(ExpenseGroup updated) async {
    setState(() {
      _groups = _groups
          .map((group) => group.id == updated.id ? updated : group)
          .toList();
    });
    await _groupRepository.saveGroups(_groups);
    await _publishSyncEvent(
      action: SyncActionType.groupUpdated,
      summary: 'Updated "${updated.name}" (${updated.memberCount} members).',
      groupId: updated.id,
      groupName: updated.name,
    );
    await _pushNotification(
      type: NotificationType.groupUpdate,
      title: 'Group updated',
      message:
          'Updated members and roles in "${updated.name}" (${updated.memberCount} members).',
      groupName: updated.name,
    );
  }

  Future<void> _openCreateGroup(BuildContext context) async {
    final created = await CreateGroupSheet.show(
      context,
      existingGroups: _groups,
      initialMember: _userName,
    );
    if (created == null || !mounted) return;
    await _handleCreateGroup(created);
    if (!context.mounted) return;
    setState(() => _selectedIndex = 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Created "${created.name}" (${created.id})'),
        ),
      );
  }

  Future<void> _handleAddExpense(ExpenseEntry entry) async {
    setState(() {
      _expenses = [entry, ..._expenses];
    });
    await _expenseRepository.saveExpenses(_expenses);
    await _publishSyncEvent(
      action: SyncActionType.expenseCreated,
      summary:
          '${entry.payerName} added "${entry.title}" (₹${entry.amount.toStringAsFixed(2)}).',
      groupId: entry.groupId,
      groupName: entry.groupName,
    );
  }

  Future<void> _handleDeleteExpense(ExpenseEntry entry) async {
    try {
      final authorizedGroups = _accessControl.filterAuthorizedGroups(
        _groups,
        userName: _userName,
        userEmail: _userEmail,
      );
      _accessControl.requirePermission(
        allowed: _accessControl.canDeleteExpense(
          entry,
          authorizedGroups: authorizedGroups,
          userName: _userName,
          userEmail: _userEmail,
        ),
        message: 'Only the payer or a group admin can remove this expense.',
      );
      setState(() {
        _expenses = _expenses.where((e) => e.id != entry.id).toList();
      });
      await _expenseRepository.saveExpenses(_expenses);
      await _publishSyncEvent(
        action: SyncActionType.expenseDeleted,
        summary: 'Removed "${entry.title}" from ${entry.groupName}.',
        groupId: entry.groupId,
        groupName: entry.groupName,
      );
    } catch (error) {
      debugPrint('Delete expense blocked: ${ErrorMapper.toUserMessage(error)}');
    }
  }

  Future<List<PaymentReminder>> _syncReminders({bool notify = true}) async {
    final synced = _syncRemindersUseCase(
      existing: _reminders,
      requests: _requests,
      payments: _payments,
    );
    if (mounted && notify) {
      setState(() => _reminders = synced);
    } else {
      _reminders = synced;
    }
    await _reminderRepository.saveReminders(_reminders);
    return _reminders;
  }

  Future<void> _handleToggleReminder(String id, bool completed) async {
    setState(() {
      _reminders = _reminders
          .map(
            (item) => item.id == id
                ? item.copyWith(
                    isCompleted: completed,
                    completedAt: completed ? DateTime.now() : null,
                    clearCompletedAt: !completed,
                  )
                : item,
          )
          .toList();
    });
    await _reminderRepository.saveReminders(_reminders);
  }

  Future<void> _openReminders(BuildContext context) async {
    await RemindersScreen.open(
      context,
      reminders: _reminders,
      onToggleCompleted: _handleToggleReminder,
      onSyncReminders: _syncReminders,
    );
  }

  Future<void> _handleCreateRequests(List<ExpenseRequest> created) async {
    setState(() {
      _requests = [...created, ..._requests];
    });
    await _requestRepository.saveRequests(_requests);
    await _syncReminders();
    if (created.isEmpty) return;
    final first = created.first;
    final msg = created.length == 1
        ? 'Requested ₹${first.amount.toStringAsFixed(2)} from ${first.recipientName} for ${first.reason}.'
        : 'Sent ${created.length} requests for ${first.reason}.';
    await _pushNotification(
      type: NotificationType.request,
      title: 'New expense request',
      message: msg,
      groupName: first.groupName,
    );
    await _publishSyncEvent(
      action: SyncActionType.requestCreated,
      summary: msg,
      groupId: first.groupId,
      groupName: first.groupName,
    );
  }

  Future<void> _handleUpdateRequestStatus(
    String requestId,
    ExpenseRequestStatus status,
  ) async {
    ExpenseRequest? target;
    setState(() {
      _requests = _requests.map((r) {
        if (r.id == requestId) {
          target = r.copyWith(status: status);
          return target!;
        }
        return r;
      }).toList();
    });
    await _requestRepository.saveRequests(_requests);
    await _syncReminders();
    if (target == null) return;
    final (type, title, body) = switch (status) {
      ExpenseRequestStatus.accepted => (
          NotificationType.approval,
          'Request approved',
          '${target!.recipientName} approved ₹${target!.amount.toStringAsFixed(2)} for ${target!.reason}.',
        ),
      ExpenseRequestStatus.declined => (
          NotificationType.rejection,
          'Request rejected',
          '${target!.recipientName} rejected ₹${target!.amount.toStringAsFixed(2)} for ${target!.reason}.',
        ),
      ExpenseRequestStatus.paid => (
          NotificationType.approval,
          'Request paid',
          '${target!.recipientName} paid ₹${target!.amount.toStringAsFixed(2)} for ${target!.reason}.',
        ),
      ExpenseRequestStatus.pending => (
          NotificationType.request,
          'Request reopened',
          '${target!.recipientName} request for ${target!.reason} is pending again.',
        ),
    };
    await _pushNotification(
      type: type,
      title: title,
      message: body,
      groupName: target!.groupName,
    );
    await _publishSyncEvent(
      action: switch (status) {
        ExpenseRequestStatus.accepted => SyncActionType.requestApproved,
        ExpenseRequestStatus.declined => SyncActionType.requestRejected,
        _ => SyncActionType.requestUpdated,
      },
      summary: body,
      groupId: target!.groupId,
      groupName: target!.groupName,
    );
  }

  Future<void> _handleDeleteRequest(String requestId) async {
    setState(() {
      _requests = _requests.where((r) => r.id != requestId).toList();
    });
    await _requestRepository.saveRequests(_requests);
    await _syncReminders();
  }

  Future<void> _handleUpdatePayment(PaymentRecord updated) async {
    setState(() {
      _payments = _payments
          .map((record) => record.id == updated.id ? updated : record)
          .toList();
    });
    await _paymentRepository.savePayments(_payments);
    await _syncReminders();
    await _publishSyncEvent(
      action: SyncActionType.paymentUpdated,
      summary: updated.isPaid
          ? '${updated.memberName} confirmed ₹${updated.amountDue.toStringAsFixed(2)}.'
          : '${updated.memberName} payment marked pending.',
      groupId: updated.groupId,
      groupName: updated.groupName,
    );
    await _pushNotification(
      type: updated.isPaid
          ? NotificationType.approval
          : NotificationType.paymentReminder,
      title: updated.isPaid ? 'Payment confirmed' : 'Payment pending',
      message: updated.isPaid
          ? '${updated.memberName} paid ₹${updated.amountDue.toStringAsFixed(2)} (${updated.paymentMethod ?? 'Confirmed'}).'
          : '${updated.memberName} has ₹${updated.remainingBalance.toStringAsFixed(2)} remaining.',
      groupName: updated.groupName,
    );
  }

  Future<void> _openPayments(BuildContext context) async {
    await PaymentsScreen.open(
      context,
      records: _payments,
      onUpdateRecord: _handleUpdatePayment,
    );
  }

  Future<void> _openGlobalSearch(BuildContext context) async {
    await GlobalSearchScreen.open(
      context,
      groups: _groups,
      expenses: _expenses,
      payments: _payments,
      onUpdateGroup: _handleUpdateGroup,
      onDeleteExpense: _handleDeleteExpense,
      onUpdatePayment: _handleUpdatePayment,
    );
  }

  Future<void> _openRequests(BuildContext context) async {
    await RequestsScreen.open(
      context,
      requests: _requests,
      groups: _groups,
      onCreateRequests: _handleCreateRequests,
      onUpdateStatus: _handleUpdateRequestStatus,
      onDeleteRequest: _handleDeleteRequest,
      senderName: _userName,
    );
  }

  Future<void> _openQuickAdd(BuildContext context) async {
    final created = await ExpenseEntryScreen.open(
      context,
      groups: _groups,
      existingExpenses: _expenses,
      defaultPayerName: _userName,
    );
    if (created == null || !mounted) return;
    await _handleAddExpense(created);
    if (!context.mounted) return;
    setState(() => _selectedIndex = 2);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.expenseSavedMessage}: "${created.title}"',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      themeAnimationDuration: const Duration(milliseconds: 280),
      themeAnimationCurve: Curves.easeOutCubic,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayStyleFor(brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        child: switch (_stage) {
          _AppStage.splash => SplashScreen(
              key: const ValueKey('splash_stage'),
              duration: widget.splashDuration,
              onFinished: _handleSplashFinished,
            ),
          _AppStage.onboarding => OnboardingScreen(
              key: const ValueKey('onboarding_stage'),
              onComplete: _handleOnboardingComplete,
            ),
          _AppStage.login => LoginScreen(
              key: const ValueKey('login_stage'),
              themeMode: _themeMode,
              onThemeModeChanged: _setThemeMode,
              onAuthenticated: _handleAuthenticated,
              onOpenRegister: () => setState(() => _stage = _AppStage.register),
            ),
          _AppStage.register => RegisterScreen(
              key: const ValueKey('register_stage'),
              themeMode: _themeMode,
              onThemeModeChanged: _setThemeMode,
              onAuthenticated: _handleAuthenticated,
              onOpenLogin: () => setState(() => _stage = _AppStage.login),
            ),
          _AppStage.shell => KeyedSubtree(
              key: const ValueKey('shell_stage'),
              child: Builder(
                builder: (shellContext) {
                  final isExpanded = Responsive.isExpanded(shellContext);
                  final borderColor =
                      Theme.of(shellContext).dividerTheme.color;

                  final unreadNotifications =
                      _notifications.where((n) => !n.isRead).length;
                  final activeReminders =
                      _reminders.where((r) => !r.isCompleted).length;

                  final screens = <Widget>[
                    HomeScreen(
                      userName: _userName,
                      groups: _groups,
                      expenses: _expenses,
                      requests: _requests,
                      unreadNotificationsCount: unreadNotifications,
                      activeRemindersCount: activeReminders,
                      onOpenGroups: () => _selectTab(1),
                      onOpenActivity: () => _selectTab(2),
                      onOpenRequests: () => _openRequests(shellContext),
                      onOpenPayments: () => _openPayments(shellContext),
                      onOpenAnalytics: () => _openAnalytics(shellContext),
                      onOpenReminders: () => _openReminders(shellContext),
                      onOpenSearch: () => _openGlobalSearch(shellContext),
                      onOpenNotifications: () =>
                          _openNotifications(shellContext),
                      themeMode: _themeMode,
                      onThemeModeChanged: _setThemeMode,
                      syncStatus: _syncStatus,
                      syncEventCount: _syncEvents.length,
                      onOpenSyncDetails: () => _openSyncDetails(shellContext),
                      onUpdateRequestStatus: _handleUpdateRequestStatus,
                      onQuickAddExpense: () => _openQuickAdd(shellContext),
                      onCreateGroup: () => _openCreateGroup(shellContext),
                      onUpdateGroup: _handleUpdateGroup,
                    ),
                    GroupsScreen(
                      groups: _groups,
                      onCreateGroup: _handleCreateGroup,
                      onUpdateGroup: _handleUpdateGroup,
                      initialMember: _userName,
                    ),
                    ActivityScreen(
                      expenses: _expenses,
                      payments: _payments,
                      onAddExpense: () => _openQuickAdd(shellContext),
                      onDeleteExpense: _handleDeleteExpense,
                      onUpdatePayment: _handleUpdatePayment,
                    ),
                    ProfileScreen(
                      themeMode: _themeMode,
                      onThemeModeChanged: _setThemeMode,
                      profile: _profile,
                      userName: _userName,
                      userEmail: _userEmail,
                      onUpdateProfile: _handleUpdateProfile,
                      onVerifyCurrentPassword: _verifyCurrentPassword,
                      onChangePassword: _handleChangePassword,
                      activeRemindersCount: activeReminders,
                      onOpenReminders: () => _openReminders(shellContext),
                      onSignOut: _handleSignOut,
                      cloudStatusLabel: FirebaseBootstrap.status.shortLabel,
                    ),
                  ];

                  final body = _SmoothFadeIndexedStack(
                    index: _selectedIndex,
                    children: screens,
                  );

                  final showFab = _selectedIndex != 3;

                  if (isExpanded) {
                    return Scaffold(
                      body: Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: _selectTab,
                            labelType: NavigationRailLabelType.all,
                            leading: Padding(
                              padding: const EdgeInsets.only(
                                top: 12,
                                bottom: 20,
                              ),
                              child: FloatingActionButton(
                                tooltip: AppStrings.addExpense,
                                onPressed: () => _openQuickAdd(shellContext),
                                child: const Icon(Icons.add_rounded),
                              ),
                            ),
                            destinations: const [
                              NavigationRailDestination(
                                icon: Icon(Icons.home_outlined),
                                selectedIcon: Icon(Icons.home_rounded),
                                label: Text(AppStrings.navHome),
                              ),
                              NavigationRailDestination(
                                icon: Icon(Icons.groups_outlined),
                                selectedIcon: Icon(Icons.groups_rounded),
                                label: Text(AppStrings.navGroups),
                              ),
                              NavigationRailDestination(
                                icon: Icon(Icons.receipt_long_outlined),
                                selectedIcon: Icon(Icons.receipt_long_rounded),
                                label: Text(AppStrings.navActivity),
                              ),
                              NavigationRailDestination(
                                icon: Icon(Icons.person_outline_rounded),
                                selectedIcon: Icon(Icons.person_rounded),
                                label: Text(AppStrings.navProfile),
                              ),
                            ],
                          ),
                          VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: borderColor,
                          ),
                          Expanded(child: body),
                        ],
                      ),
                    );
                  }

                  return Scaffold(
                    body: body,
                    floatingActionButton: showFab
                        ? FloatingActionButton.extended(
                            onPressed: () => _openQuickAdd(shellContext),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Split'),
                          )
                        : null,
                    bottomNavigationBar: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: borderColor ?? Colors.transparent,
                            width: 1,
                          ),
                        ),
                      ),
                      child: NavigationBar(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: _selectTab,
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: AppStrings.navHome,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.groups_outlined),
                            selectedIcon: Icon(Icons.groups_rounded),
                            label: AppStrings.navGroups,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.receipt_long_outlined),
                            selectedIcon: Icon(Icons.receipt_long_rounded),
                            label: AppStrings.navActivity,
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.person_outline_rounded),
                            selectedIcon: Icon(Icons.person_rounded),
                            label: AppStrings.navProfile,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}

/// Preserves each tab's scroll/input state while softly fading on switches.
class _SmoothFadeIndexedStack extends StatelessWidget {
  const _SmoothFadeIndexedStack({
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          IgnorePointer(
            ignoring: i != index,
            child: AnimatedOpacity(
              opacity: i == index ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: TickerMode(
                enabled: i == index,
                child: RepaintBoundary(child: children[i]),
              ),
            ),
          ),
      ],
    );
  }
}
