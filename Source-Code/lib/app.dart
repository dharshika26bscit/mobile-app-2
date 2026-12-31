import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/responsive.dart';
import 'data/datasources/local_storage_service.dart';
import 'data/repositories/local_expense_repository.dart';
import 'data/repositories/local_expense_request_repository.dart';
import 'data/repositories/local_group_repository.dart';
import 'data/repositories/local_payment_repository.dart';
import 'domain/entities/expense_entry.dart';
import 'domain/entities/expense_group.dart';
import 'domain/entities/expense_request.dart';
import 'domain/entities/payment_record.dart';
import 'presentation/screens/activity/activity_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/expenses/expense_entry_screen.dart';
import 'presentation/screens/groups/groups_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/payments/payments_screen.dart';
import 'presentation/screens/profile/profile_screen.dart';
import 'presentation/screens/requests/requests_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/widgets/create_group_sheet.dart';

enum _AppStage { splash, onboarding, login, register, shell }

/// Root widget configuring Material 3 themes, splash -> onboarding -> auth flow,
/// smooth tab transitions, and responsive navigation.
class SplitraApp extends StatefulWidget {
  const SplitraApp({
    super.key,
    this.localStorage,
    this.skipIntro = false,
    this.splashDuration = AppConstants.splashDuration,
  });

  final LocalStorageService? localStorage;
  final bool skipIntro;
  final Duration splashDuration;

  @override
  State<SplitraApp> createState() => _SplitraAppState();
}

class _SplitraAppState extends State<SplitraApp> {
  int _selectedIndex = 0;
  late ThemeMode _themeMode = _loadInitialThemeMode();
  late _AppStage _stage = widget.skipIntro ? _AppStage.shell : _AppStage.splash;
  late final LocalGroupRepository _groupRepository =
      LocalGroupRepository(widget.localStorage);
  late final LocalExpenseRepository _expenseRepository =
      LocalExpenseRepository(widget.localStorage);
  late final LocalExpenseRequestRepository _requestRepository =
      LocalExpenseRequestRepository(widget.localStorage);
  late final LocalPaymentRepository _paymentRepository =
      LocalPaymentRepository(widget.localStorage);
  late List<ExpenseGroup> _groups = _groupRepository.loadGroups();
  late List<ExpenseEntry> _expenses = _expenseRepository.loadExpenses();
  late List<ExpenseRequest> _requests = _requestRepository.loadRequests();
  late List<PaymentRecord> _payments = _paymentRepository.loadPayments();
  late String? _userName =
      widget.localStorage?.readString(AppConstants.userNameKey);
  late String? _userEmail =
      widget.localStorage?.readString(AppConstants.userEmailKey);

  ThemeMode _loadInitialThemeMode() {
    final stored = widget.localStorage?.readString(
      AppConstants.themeModeStorageKey,
    );
    return switch (stored) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    widget.localStorage?.writeString(AppConstants.themeModeStorageKey, value);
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
    widget.localStorage?.writeString(AppConstants.userNameKey, name);
    widget.localStorage?.writeString(AppConstants.userEmailKey, email);
    if (!mounted) return;
    setState(() {
      _userName = name;
      _userEmail = email;
      _selectedIndex = 0;
      _stage = _AppStage.shell;
    });
  }

  void _handleSignOut() {
    widget.localStorage?.writeBool(AppConstants.isSignedInKey, false);
    if (!mounted) return;
    setState(() => _stage = _AppStage.login);
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  Future<void> _handleCreateGroup(ExpenseGroup group) async {
    setState(() {
      _groups = [group, ..._groups];
    });
    await _groupRepository.saveGroups(_groups);
  }

  Future<void> _handleUpdateGroup(ExpenseGroup updated) async {
    setState(() {
      _groups = _groups
          .map((group) => group.id == updated.id ? updated : group)
          .toList();
    });
    await _groupRepository.saveGroups(_groups);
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
  }

  Future<void> _handleDeleteExpense(ExpenseEntry entry) async {
    setState(() {
      _expenses = _expenses.where((e) => e.id != entry.id).toList();
    });
    await _expenseRepository.saveExpenses(_expenses);
  }

  Future<void> _handleCreateRequests(List<ExpenseRequest> created) async {
    setState(() {
      _requests = [...created, ..._requests];
    });
    await _requestRepository.saveRequests(_requests);
  }

  Future<void> _handleUpdateRequestStatus(
    String requestId,
    ExpenseRequestStatus status,
  ) async {
    setState(() {
      _requests = _requests
          .map((r) => r.id == requestId ? r.copyWith(status: status) : r)
          .toList();
    });
    await _requestRepository.saveRequests(_requests);
  }

  Future<void> _handleDeleteRequest(String requestId) async {
    setState(() {
      _requests = _requests.where((r) => r.id != requestId).toList();
    });
    await _requestRepository.saveRequests(_requests);
  }

  Future<void> _handleUpdatePayment(PaymentRecord updated) async {
    setState(() {
      _payments = _payments
          .map((record) => record.id == updated.id ? updated : record)
          .toList();
    });
    await _paymentRepository.savePayments(_payments);
  }

  Future<void> _openPayments(BuildContext context) async {
    await PaymentsScreen.open(
      context,
      records: _payments,
      onUpdateRecord: _handleUpdatePayment,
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
              onAuthenticated: _handleAuthenticated,
              onOpenRegister: () => setState(() => _stage = _AppStage.register),
            ),
          _AppStage.register => RegisterScreen(
              key: const ValueKey('register_stage'),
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

                  final screens = <Widget>[
                    HomeScreen(
                      userName: _userName,
                      groups: _groups,
                      expenses: _expenses,
                      requests: _requests,
                      onOpenGroups: () => _selectTab(1),
                      onOpenActivity: () => _selectTab(2),
                      onOpenRequests: () => _openRequests(shellContext),
                      onOpenPayments: () => _openPayments(shellContext),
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
                      onAddExpense: () => _openQuickAdd(shellContext),
                      onDeleteExpense: _handleDeleteExpense,
                    ),
                    ProfileScreen(
                      themeMode: _themeMode,
                      onThemeModeChanged: _setThemeMode,
                      userName: _userName,
                      userEmail: _userEmail,
                      onSignOut: _handleSignOut,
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
                child: children[i],
              ),
            ),
          ),
      ],
    );
  }
}
