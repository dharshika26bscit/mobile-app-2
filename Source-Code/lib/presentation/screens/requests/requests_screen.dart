import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_group.dart';
import '../../../domain/entities/expense_request.dart';
import '../../utils/request_style.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/expense_request_card.dart';
import '../../widgets/send_request_sheet.dart';
import '../../widgets/summary_stat_card.dart';

/// Full screen displaying shared expense requests, summary KPIs, status filters,
/// and controls to send new requests or update request statuses.
class RequestsScreen extends StatefulWidget {
  const RequestsScreen({
    super.key,
    required this.requests,
    required this.groups,
    required this.onCreateRequests,
    required this.onUpdateStatus,
    this.onDeleteRequest,
    this.senderName,
  });

  final List<ExpenseRequest> requests;
  final List<ExpenseGroup> groups;
  final Future<void> Function(List<ExpenseRequest> created) onCreateRequests;
  final Future<void> Function(String requestId, ExpenseRequestStatus status)
      onUpdateStatus;
  final Future<void> Function(String requestId)? onDeleteRequest;
  final String? senderName;

  static Future<void> open(
    BuildContext context, {
    required List<ExpenseRequest> requests,
    required List<ExpenseGroup> groups,
    required Future<void> Function(List<ExpenseRequest> created)
        onCreateRequests,
    required Future<void> Function(
      String requestId,
      ExpenseRequestStatus status,
    ) onUpdateStatus,
    Future<void> Function(String requestId)? onDeleteRequest,
    String? senderName,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RequestsScreen(
          requests: requests,
          groups: groups,
          onCreateRequests: onCreateRequests,
          onUpdateStatus: onUpdateStatus,
          onDeleteRequest: onDeleteRequest,
          senderName: senderName,
        ),
      ),
    );
  }

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  late List<ExpenseRequest> _requests = widget.requests;
  ExpenseRequestStatus? _selectedStatus;

  List<ExpenseRequest> get _filteredRequests {
    final sorted = [..._requests]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_selectedStatus == null) return sorted;
    return sorted.where((r) => r.status == _selectedStatus).toList();
  }

  Future<void> _openSendRequest() async {
    final created = await SendRequestSheet.show(
      context,
      groups: widget.groups,
      existingRequests: _requests,
      senderName: widget.senderName,
    );
    if (created == null || created.isEmpty || !mounted) return;

    setState(() {
      _requests = [...created, ..._requests];
    });
    await widget.onCreateRequests(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            created.length == 1
                ? '${AppStrings.requestSentMessage} to ${created.first.recipientName}'
                : 'Sent ${created.length} expense requests',
          ),
        ),
      );
  }

  Future<void> _updateStatus(
    String requestId,
    ExpenseRequestStatus nextStatus,
  ) async {
    setState(() {
      _requests = _requests
          .map((r) => r.id == requestId ? r.copyWith(status: nextStatus) : r)
          .toList();
    });
    await widget.onUpdateStatus(requestId, nextStatus);
    if (!mounted) return;
    final label = RequestStyle.statusLabel(nextStatus);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Request marked $label — dashboard updated'),
        ),
      );
  }

  Future<void> _deleteRequest(String requestId) async {
    setState(() {
      _requests = _requests.where((r) => r.id != requestId).toList();
    });
    await widget.onDeleteRequest?.call(requestId);
  }

  @override
  Widget build(BuildContext context) {
    final paddingH = Responsive.horizontalPadding(context);
    final brightness = Theme.of(context).brightness;
    final filtered = _filteredRequests;

    final pending = _requests
        .where((r) => r.status == ExpenseRequestStatus.pending)
        .toList();
    final approved = _requests
        .where(
          (r) =>
              r.status == ExpenseRequestStatus.accepted ||
              r.status == ExpenseRequestStatus.paid,
        )
        .toList();
    final rejected = _requests
        .where((r) => r.status == ExpenseRequestStatus.declined)
        .toList();
    final pendingTotal = pending.fold<double>(0, (sum, r) => sum + r.amount);
    final approvedTotal = approved.fold<double>(0, (sum, r) => sum + r.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.requestsTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: IconButton.filledTonal(
              tooltip: AppStrings.sendRequestCta,
              onPressed: _openSendRequest,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openSendRequest,
        icon: const Icon(Icons.send_rounded),
        label: const Text(AppStrings.sendRequest),
      ),
      body: ResponsiveContainer(
        maxWidth: 680,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.sm,
            paddingH,
            100,
          ),
          children: [
            Row(
              children: [
                Expanded(
                  child: SummaryStatCard(
                    label: 'Pending',
                    value: '${pending.length}',
                    subtitle: CurrencyFormatter.format(pendingTotal, decimals: 0),
                    icon: Icons.hourglass_top_rounded,
                    accentColor: AppColors.accent,
                    onTap: () => setState(
                      () => _selectedStatus = ExpenseRequestStatus.pending,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SummaryStatCard(
                    label: 'Approved',
                    value: '${approved.length}',
                    subtitle: CurrencyFormatter.format(approvedTotal, decimals: 0),
                    icon: Icons.verified_rounded,
                    accentColor: AppColors.positiveFor(brightness),
                    onTap: () => setState(
                      () => _selectedStatus = ExpenseRequestStatus.accepted,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SummaryStatCard(
                    label: 'Rejected',
                    value: '${rejected.length}',
                    subtitle: 'Declined',
                    icon: Icons.cancel_rounded,
                    accentColor: AppColors.negativeFor(brightness),
                    onTap: () => setState(
                      () => _selectedStatus = ExpenseRequestStatus.declined,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  FilterChip(
                    selected: _selectedStatus == null,
                    label: const Text('All'),
                    onSelected: (_) => setState(() => _selectedStatus = null),
                  ),
                  for (final status in ExpenseRequestStatus.values) ...[
                    const SizedBox(width: AppSpacing.sm),
                    FilterChip(
                      selected: _selectedStatus == status,
                      label: Text(RequestStyle.statusLabel(status)),
                      onSelected: (_) =>
                          setState(() => _selectedStatus = status),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (filtered.isEmpty)
              EmptyStateView(
                icon: Icons.mark_email_read_outlined,
                title: AppStrings.noRequestsTitle,
                message: AppStrings.noRequestsMessage,
                actionLabel: _selectedStatus == null
                    ? AppStrings.sendRequestCta
                    : AppStrings.clearFilter,
                onAction: _selectedStatus == null
                    ? _openSendRequest
                    : () => setState(() => _selectedStatus = null),
              )
            else
              for (var i = 0; i < filtered.length; i++) ...[
                ExpenseRequestCard(
                  request: filtered[i],
                  onStatusChanged: (next) =>
                      _updateStatus(filtered[i].id, next),
                  onDelete: widget.onDeleteRequest != null
                      ? () => _deleteRequest(filtered[i].id)
                      : null,
                ),
                if (i < filtered.length - 1)
                  const SizedBox(height: AppSpacing.md),
              ],
          ],
        ),
      ),
    );
  }
}
