/// Centralized UI copy for Splitra.
abstract final class AppStrings {
  // Splash & Onboarding
  static const String splashInitializing = 'Getting things ready...';
  static const String onboardingSkip = 'Skip';
  static const String onboardingNext = 'Next';
  static const String onboardingBack = 'Back';
  static const String onboardingGetStarted = 'Get started';
  static const String onboardingBadge1 = '01 · SHARED GROUPS';
  static const String onboardingTitle1 = 'Manage shared expenses';
  static const String onboardingBody1 =
      'Create groups for trips, roommates, or dinners and split every bill fairly in seconds.';
  static const String onboardingBadge2 = '02 · CONTRIBUTIONS';
  static const String onboardingTitle2 = 'Track contributions';
  static const String onboardingBody2 =
      'See who paid, compare every member’s share, and keep group balances crystal clear at a glance.';
  static const String onboardingBadge3 = '03 · LIVE ALERTS';
  static const String onboardingTitle3 = 'Get instant updates';
  static const String onboardingBody3 =
      'Stay in the loop with real-time updates whenever new expenses are added or balances are settled.';

  // Authentication
  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle =
      'Sign in to manage shared expenses and stay connected.';
  static const String registerTitle = 'Create your account';
  static const String registerSubtitle =
      'Join Splitra to split bills effortlessly with your groups.';
  static const String fullNameLabel = 'Full name';
  static const String fullNameHint = 'e.g. Dharshika R';
  static const String emailLabel = 'Email address';
  static const String emailHint = 'you@example.com';
  static const String passwordLabel = 'Password';
  static const String passwordHint = 'Enter your password';
  static const String createPasswordHint = 'At least 8 characters';
  static const String confirmPasswordLabel = 'Confirm password';
  static const String confirmPasswordHint = 'Re-enter your password';
  static const String forgotPassword = 'Forgot password?';
  static const String signInCta = 'Sign in';
  static const String createAccountCta = 'Create account';
  static const String noAccountPrompt = "Don't have an account?";
  static const String haveAccountPrompt = 'Already have an account?';
  static const String showPasswordTooltip = 'Show password';
  static const String hidePasswordTooltip = 'Hide password';
  static const String forgotPasswordTitle = 'Reset your password';
  static const String forgotPasswordSubtitle =
      'Enter the email linked to your account and we will send a password reset link.';
  static const String sendResetLinkCta = 'Send reset link';
  static const String resetSentTitle = 'Check your inbox';
  static const String backToSignIn = 'Back to sign in';
  static const String signOut = 'Sign out';
  static const String signOutSubtitle = 'Return to the login screen';
  static const String localAuthNote =
      'Demo authentication runs locally on this device.';

  // Navigation labels
  static const String navHome = 'Home';
  static const String navGroups = 'Groups';
  static const String navActivity = 'Activity';
  static const String navProfile = 'Profile';

  // Home screen
  static const String greetingSubtitle = 'Ready to split smarter today?';
  static const String balanceOverview = 'Balance overview';
  static const String overviewStats = 'Expense overview';
  static const String totalSharedExpenses = 'Total shared expenses';
  static const String pendingRequests = 'Pending requests';
  static const String completedPayments = 'Completed payments';
  static const String youAreOwed = 'You are owed';
  static const String youOwe = 'You owe';
  static const String netBalance = 'Net balance';
  static const String quickActions = 'Quick actions';
  static const String addExpense = 'Add expense';
  static const String createGroup = 'New group';
  static const String settleUp = 'Settle up';
  static const String sendRequest = 'Request';
  static const String scanBill = 'Scan bill';
  static const String yourGroups = 'Group summaries';
  static const String recentActivity = 'Recent activity';
  static const String seeAll = 'See all';
  static const String settledBadge = 'Settled up';
  static const String previewBanner = 'UI preview data';
  static const String comingSoonMessage =
      'Full interactive data persistence comes in the next step.';

  // Groups screen
  static const String searchGroupsHint = 'Search groups, ID, or member...';
  static const String noMatchingGroupsTitle = 'No matching groups';
  static const String noMatchingGroupsMessage =
      'Try another keyword or clear the category filter.';
  static const String clearFilter = 'Clear filter';
  static const String createGroupTitle = 'Create expense group';
  static const String createGroupSubtitle =
      'Add group details and members to start splitting shared bills.';
  static const String groupNameLabel = 'Group name';
  static const String groupNameHint = 'e.g. Ooty Road Trip';
  static const String groupDescriptionLabel = 'Description';
  static const String groupDescriptionHint =
      'e.g. Fuel, stays, and meals for the weekend';
  static const String groupCategoryLabel = 'Category';
  static const String groupMembersLabel = 'Group members';
  static const String groupMemberHint = 'Enter member name';
  static const String addMemberCta = 'Add';
  static const String membersRequiredError = 'Add at least one group member';
  static const String groupIdLabel = 'Group ID';
  static const String createGroupCta = 'Create group';
  static const String copyGroupIdTooltip = 'Copy group ID';
  static const String groupIdCopied = 'Group ID copied to clipboard';
  static const String addMemberTitle = 'Add group member';
  static const String addMemberSubtitle =
      'Invite someone by name, email address, or shareable link.';
  static const String inviteByName = 'Name';
  static const String inviteByEmail = 'Email';
  static const String inviteByLink = 'Link';
  static const String memberRoleLabel = 'Member role';
  static const String inviteLinkLabel = 'Invitation link';
  static const String copyInviteLink = 'Copy link';
  static const String inviteLinkCopied = 'Invitation link copied to clipboard';
  static const String sendInviteCta = 'Send invitation';
  static const String saveInviteLinkCta = 'Add link invite';
  static const String addMemberConfirmCta = 'Add member';
  static const String memberAddedMessage = 'Added to group';
  static const String removeMember = 'Remove member';

  // Activity / Transaction history screen
  static const String activitySummary = 'Monthly summary';
  static const String totalSplitLabel = 'Total split';
  static const String settlementsLabel = 'Settlements';
  static const String thisWeek = 'This week';
  static const String earlier = 'Earlier';
  static const String searchTransactionsHint =
      'Search title, group, ID, or category...';
  static const String noActivityTitle = 'No matching transactions';
  static const String noActivityMessage =
      'Try another keyword or clear your search and filter options.';

  // Expense entry & details
  static const String quickAddTitle = 'Add shared expense';
  static const String quickAddSubtitle =
      'Enter expense details, category, date, and who paid.';
  static const String expenseTitleLabel = 'Expense title';
  static const String expenseTitleHint = 'e.g. Weekend dinner';
  static const String expenseAmountLabel = 'Amount';
  static const String expenseAmountHint = '0.00';
  static const String expenseCategoryLabel = 'Category';
  static const String expenseDateLabel = 'Date';
  static const String expenseDescriptionLabel = 'Description';
  static const String expenseDescriptionHint =
      'Add notes, receipt details, or split context...';
  static const String payerDetailsLabel = 'Payer details';
  static const String paidByLabel = 'Paid by';
  static const String paidByHint = 'Enter payer name';
  static const String paymentModeLabel = 'Payment mode';
  static const String expenseGroupLabel = 'Group (optional)';
  static const String saveExpenseCta = 'Save expense';
  static const String expenseSavedMessage = 'Expense saved';
  static const String deleteExpense = 'Delete expense';
  static const String splitTypeLabel = 'Split method';
  static const String splitEqually = 'Equal';
  static const String splitExact = 'Exact';
  static const String splitPercent = 'Percent';
  static const String savePreviewCta = 'Save expense (preview)';

  // Expense requests
  static const String requestsTitle = 'Expense requests';
  static const String requestsSubtitle = 'Track shared payment requests';
  static const String sendRequestTitle = 'Send expense request';
  static const String sendRequestSubtitle =
      'Request a shared share from one or more group members.';
  static const String requestRecipientLabel = 'Send to';
  static const String requestAmountLabel = 'Amount per person';
  static const String requestTotalAmountLabel = 'Total amount to split';
  static const String requestReasonLabel = 'Reason';
  static const String requestReasonHint = 'e.g. Goa villa deposit share';
  static const String requestDueDateLabel = 'Due date';
  static const String requestStatusLabel = 'Status';
  static const String sendRequestCta = 'Send request';
  static const String splitAcrossSelected = 'Split total equally';
  static const String requestSentMessage = 'Expense request sent';
  static const String noRequestsTitle = 'No expense requests';
  static const String noRequestsMessage =
      'Send a shared expense request to remind group members what they owe.';
  static const String deleteRequest = 'Delete request';

  // Payment tracking
  static const String paymentsTitle = 'Payment tracking';
  static const String totalContributionsLabel = 'Total contributions';
  static const String remainingBalanceLabel = 'Remaining balance';
  static const String paidMembersTitle = 'Paid members';
  static const String unpaidMembersTitle = 'Not paid yet';
  static const String confirmPaymentTitle = 'Confirm payment';
  static const String confirmPaymentSubtitle =
      'Please verify this member’s payment before updating their status.';
  static const String confirmPaymentCta = 'Confirm paid';
  static const String revertPaymentTitle = 'Mark as unpaid?';
  static const String revertPaymentSubtitle =
      'This will restore the member’s remaining balance on the tracker.';
  static const String revertPaymentCta = 'Mark unpaid';
  static const String paymentConfirmedMessage = 'Payment confirmed';
  static const String paymentRevertedMessage = 'Marked as not paid';
  static const String noPaymentsTitle = 'No payment records';
  static const String noPaymentsMessage =
      'Try adjusting the status or group filter to view member balances.';

  // Global search
  static const String globalSearchTitle = 'Global search';
  static const String globalSearchHint =
      'Search groups, members, expenses, transactions...';
  static const String filtersLabel = 'Filters';
  static const String applyFiltersCta = 'Apply filters';
  static const String resetFiltersCta = 'Reset all';
  static const String noSearchResultsTitle = 'No matching results';
  static const String noSearchResultsMessage =
      'Try a different search keyword or adjust your date, amount, category, or status filters.';

  // Automatic reminders
  static const String remindersTitle = 'Reminders';
  static const String remindersActiveSection = 'Active reminders';
  static const String remindersCompletedSection = 'Completed reminders';
  static const String markCompletedCta = 'Complete';
  static const String reopenReminderCta = 'Reopen';
  static const String refreshRemindersTooltip = 'Sync automatic reminders';
  static const String reminderCompletedMessage = 'Reminder marked completed';
  static const String noRemindersTitle = 'No reminders scheduled';
  static const String noRemindersMessage =
      'Automatic reminders appear here for pending expense requests and unpaid balances.';

  // Analytics dashboard
  static const String analyticsTitle = 'Analytics';
  static const String analyticsSubtitle = 'Insights & spending trends';
  static const String monthlyExpensesTitle = 'Monthly expenses';
  static const String categorySpendingTitle = 'Category-wise spending';
  static const String groupContributionsTitle = 'Group contributions';
  static const String paymentProgressTitle = 'Payment progress';

  // Notifications
  static const String notificationsTitle = 'Notifications';
  static const String markAllRead = 'Mark all read';
  static const String clearNotifications = 'Clear all';
  static const String sendReminder = 'Remind unpaid';
  static const String noNotificationsTitle = 'All caught up';
  static const String noNotificationsMessage =
      'New requests, approvals, rejections, payment reminders, and group updates will appear here.';

  // Profile screen
  static const String profileTitle = 'Profile';
  static const String profileSubtitle = 'Smart Bill Splitter';
  static const String personalDetailsTitle = 'Personal details';
  static const String accountSecurityTitle = 'Account & security';
  static const String phoneNumberLabel = 'Phone number';
  static const String phoneNumberHint = 'e.g. +91 98765 43210';
  static const String phoneNotSet = 'Add phone number';
  static const String editProfile = 'Edit profile';
  static const String editProfileSubtitle =
      'Update your name, email, and phone number';
  static const String saveChangesCta = 'Save changes';
  static const String profileUpdatedMessage = 'Profile updated';
  static const String profilePhotoTitle = 'Profile photo';
  static const String profilePhotoSubtitle =
      'Choose an avatar style or add a photo URL';
  static const String avatarStyleLabel = 'Avatar style';
  static const String photoUrlLabel = 'Photo URL (optional)';
  static const String photoUrlHint = 'https://example.com/avatar.jpg';
  static const String savePhotoCta = 'Save photo';
  static const String removePhotoCta = 'Remove photo URL';
  static const String photoUpdatedMessage = 'Profile photo updated';
  static const String changePassword = 'Change password';
  static const String changePasswordSubtitle =
      'Update your local account password';
  static const String currentPasswordLabel = 'Current password';
  static const String currentPasswordHint = 'Enter your current password';
  static const String newPasswordLabel = 'New password';
  static const String newPasswordHint = 'At least 8 characters';
  static const String confirmNewPasswordLabel = 'Confirm new password';
  static const String confirmNewPasswordHint = 'Re-enter your new password';
  static const String updatePasswordCta = 'Update password';
  static const String passwordUpdatedMessage = 'Password updated successfully';
  static const String logoutTitle = 'Log out';
  static const String logoutSubtitle = 'Sign out and return to login screen';
  static const String logoutConfirmTitle = 'Log out of Splitra?';
  static const String logoutConfirmBody =
      'Your saved groups, expenses, and profile preferences will stay safely on this device.';
  static const String cancelCta = 'Cancel';
  static const String appearance = 'Appearance';
  static const String themeModeLabel = 'Theme mode';
  static const String themeSystem = 'Auto';
  static const String themeLight = 'Light';
  static const String themeDark = 'Dark';
  static const String switchToDarkMode = 'Switch to dark mode';
  static const String switchToLightMode = 'Switch to light mode';
  static const String themeSavedMessage = 'Theme preference saved';
  static const String preferences = 'Preferences';
  static const String defaultCurrency = 'Default currency';
  static const String notifications = 'Smart reminders';
  static const String notificationsSubtitle =
      'Gentle nudges for unsettled balances';
  static const String aboutSplitra = 'About Splitra';
  static const String appVersionLabel = 'App version';
  static const String architectureLabel = 'Clean Architecture';
  static const String cloudSyncLabel = 'Firebase & Firestore';
}
