import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/poppy_models.dart';
import '../state/poppy_store.dart';
import '../theme/poppy_theme.dart';
import '../widgets/poppy_widgets.dart';

enum HistoryFilter {
  all('All'),
  inFlow('In'),
  outFlow('Out');

  const HistoryFilter(this.label);
  final String label;
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final PoppyStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;
  bool _groupByItem = false;
  final Set<String> _expandedGroups = {};
  final Set<String> _selectedIds = {};

  bool get _isSelecting => _selectedIds.isNotEmpty;

  void _toggleSelect(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _groupSelected(BuildContext context) async {
    final selectedTxs = widget.store.transactions
        .where((t) => _selectedIds.contains(t.id))
        .toList();
    if (selectedTxs.isEmpty) return;

    final result = await showDialog<String>(
      context: context,
      builder: (_) => _GroupNameDialog(
        initialText: selectedTxs.first.group?.trim() ?? '',
      ),
    );

    if (result == null || result.isEmpty || !mounted) return;
    for (final tx in selectedTxs) {
      await widget.store.updateTransaction(
        id: tx.id,
        type: tx.type,
        amount: tx.amount,
        date: tx.date,
        note: tx.note,
        group: result,
      );
    }
    if (!mounted) return;
    setState(() {
      _selectedIds.clear();
      _groupByItem = true;
      _expandedGroups.add(result.toLowerCase());
    });
  }

  List<MoneyTransaction> get _filteredTransactions {
    final all = widget.store.transactions;
    switch (_filter) {
      case HistoryFilter.all:
        return all;
      case HistoryFilter.inFlow:
        return all.where((t) => t.type == TransactionType.payday).toList();
      case HistoryFilter.outFlow:
        return all.where((t) => t.type == TransactionType.spent).toList();
    }
  }

  String _groupLabelFor(MoneyTransaction tx) {
    final customGroup = tx.group?.trim() ?? '';
    if (customGroup.isNotEmpty) return customGroup;
    final trimmed = tx.note.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return tx.type == TransactionType.payday ? 'Payday' : 'Spent';
  }

  List<({String key, String label, List<MoneyTransaction> items, double net, double totalAbs, bool isPaydayOnly})>
      _buildGroups(List<MoneyTransaction> transactions) {
    final map = <String, List<MoneyTransaction>>{};
    final displayLabels = <String, String>{};
    for (final tx in transactions) {
      final label = _groupLabelFor(tx);
      final key = label.toLowerCase();
      displayLabels.putIfAbsent(key, () => label);
      map.putIfAbsent(key, () => []).add(tx);
    }

    final groups = map.entries.map((entry) {
      final items = entry.value;
      final net = items.fold<double>(
        0,
        (sum, t) =>
            sum + (t.type == TransactionType.payday ? t.amount : -t.amount),
      );
      final totalAbs = items.fold<double>(0, (sum, t) => sum + t.amount);
      final isPaydayOnly =
          items.every((t) => t.type == TransactionType.payday);
      return (
        key: entry.key,
        label: displayLabels[entry.key]!,
        items: items,
        net: net,
        totalAbs: totalAbs,
        isPaydayOnly: isPaydayOnly,
      );
    }).toList();

    groups.sort((a, b) => b.totalAbs.compareTo(a.totalAbs));
    return groups;
  }

  Future<bool> _confirmDeleteTransaction(
    BuildContext context,
    MoneyTransaction tx,
  ) {
    final isPayday = tx.type == TransactionType.payday;
    final title = tx.note.isNotEmpty
        ? tx.note
        : (isPayday ? 'Payday' : 'Spent');
    return showPoppyConfirmDialog(
      context,
      title: 'Delete entry?',
      message:
          'Remove "$title" (${formatPeso(tx.amount)}) from History? This will also update your balance.',
    );
  }

  Future<void> _openEditTransaction(MoneyTransaction tx) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditTransactionSheet(
        store: widget.store,
        transaction: tx,
      ),
    );
  }

  Widget _buildGroupedList(List<MoneyTransaction> filtered) {
    final groups = _buildGroups(filtered);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 22),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final group = groups[index];
        final isExpanded = _expandedGroups.contains(group.key);
        final isPositive = group.net >= 0;
        final amountText = isPositive
            ? '+${formatPeso(group.net.abs())}'
            : '-${formatPeso(group.net.abs())}';

        return Column(
          children: [
            PoppyCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 18,
              onTap: () => setState(() {
                if (isExpanded) {
                  _expandedGroups.remove(group.key);
                } else {
                  _expandedGroups.add(group.key);
                }
              }),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: group.isPaydayOnly
                          ? PoppyColors.softYellow
                          : PoppyColors.softPink,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      group.isPaydayOnly
                          ? Icons.south_west_rounded
                          : Icons.category_rounded,
                      size: 19,
                      color: group.isPaydayOnly
                          ? PoppyColors.ink
                          : PoppyColors.red,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: PoppyColors.ink,
                          ),
                        ),
                        Text(
                          '${group.items.length} ${group.items.length == 1 ? 'entry' : 'entries'}',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 12.5,
                            color: PoppyColors.ink.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    amountText,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isPositive ? PoppyColors.ink : PoppyColors.red,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: PoppyColors.ink.withValues(alpha: 0.65),
                  ),
                ],
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 16),
                child: Column(
                  children: group.items.map((tx) {
                    final isPayday = tx.type == TransactionType.payday;
                    final itemTitle = tx.note.trim().isNotEmpty
                        ? tx.note.trim()
                        : (isPayday ? 'Payday' : 'Spent');
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: PoppySwipeToDelete(
                        itemKey: ValueKey('grouped_tx_${tx.id}'),
                        onConfirmDelete: () =>
                            _confirmDeleteTransaction(context, tx),
                        onDelete: () => widget.store.deleteTransaction(tx.id),
                        child: PoppyCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          borderRadius: 14,
                          onTap: () => _openEditTransaction(tx),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      itemTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: PoppyColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      formatDateTime(tx.date),
                                      style: TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 12,
                                        color: PoppyColors.ink
                                            .withValues(alpha: 0.65),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${isPayday ? '+' : '-'}${formatPeso(tx.amount)}',
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isPayday
                                      ? PoppyColors.ink
                                      : PoppyColors.red,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredTransactions;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              children: [
                const PoppyMascotFrame(
                  assetPath: 'assets/cat-notes.png',
                  size: 84,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'History',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      Text(
                        'Money in & out',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: PoppyColors.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: HistoryFilter.values.map((filter) {
                final selected = _filter == filter;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: filter != HistoryFilter.outFlow ? 10 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _filter = filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? PoppyColors.white
                              : PoppyColors.frost,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color:
                                        PoppyColors.ink.withValues(alpha: 0.08),
                                    offset: const Offset(0, 3),
                                    blurRadius: 8,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          filter.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 15,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: PoppyColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          if (_isSelecting)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: PoppyColors.softYellow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PoppyColors.yellow, width: 1.2),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _selectedIds.clear()),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: PoppyColors.ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_selectedIds.length} selected · ${formatPeso(widget.store.transactions.where((t) => _selectedIds.contains(t.id)).fold<double>(0, (s, t) => s + t.amount))}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: PoppyColors.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _groupSelected(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PoppyColors.yellow,
                        foregroundColor: PoppyColors.ink,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.folder_copy_rounded, size: 15),
                      label: const Text(
                        'Group',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _groupByItem = !_groupByItem),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _groupByItem
                            ? PoppyColors.softYellow
                            : PoppyColors.frost,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _groupByItem
                              ? PoppyColors.yellow
                              : Colors.transparent,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.folder_copy_rounded,
                            size: 15,
                            color: PoppyColors.ink.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _groupByItem ? 'Grouped by item' : 'Group by item',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13,
                              fontWeight: _groupByItem
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: PoppyColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (filtered.isNotEmpty)
                    Text(
                      'Total: ${formatPeso(filtered.fold<double>(0, (sum, t) => sum + t.amount))}',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: PoppyColors.ink,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      child: PoppyCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PoppyMascotFrame(
                              assetPath: 'assets/cat-sleeping.png',
                              size: 170,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'No transactions yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Log a payday or check off an item to see it here.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : _groupByItem
                    ? _buildGroupedList(filtered)
                    : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 22),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final tx = filtered[index];
                      final isPayday = tx.type == TransactionType.payday;
                      final title = tx.note.isNotEmpty
                          ? tx.note
                          : (isPayday ? 'Payday' : 'Spent');
                      final isSelected = _selectedIds.contains(tx.id);

                      return PoppySwipeToDelete(
                        itemKey: ValueKey('tx_${tx.id}'),
                        onConfirmDelete: () =>
                            _confirmDeleteTransaction(context, tx),
                        onDelete: () => widget.store.deleteTransaction(tx.id),
                        child: GestureDetector(
                          onLongPress: () => _toggleSelect(tx.id),
                          child: Row(
                            children: [
                              PoppyCard(
                                padding: EdgeInsets.zero,
                                borderRadius: 16,
                                color: isSelected
                                    ? PoppyColors.yellow
                                    : PoppyColors.white,
                                onTap: () => _isSelecting
                                    ? _toggleSelect(tx.id)
                                    : _openEditTransaction(tx),
                                child: SizedBox(
                                  width: 52,
                                  height: 52,
                                  child: Center(
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            color: PoppyColors.ink,
                                            size: 24,
                                          )
                                        : Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: isPayday
                                                  ? PoppyColors.softYellow
                                                  : PoppyColors.softPink,
                                              borderRadius:
                                                  BorderRadius.circular(11),
                                            ),
                                            child: Icon(
                                              isPayday
                                                  ? Icons.south_west_rounded
                                                  : Icons.north_east_rounded,
                                              color: isPayday
                                                  ? PoppyColors.ink
                                                  : PoppyColors.red,
                                              size: 19,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: PoppyCard(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 11,
                                  ),
                                  borderRadius: 18,
                                  color: isSelected
                                      ? PoppyColors.softYellow
                                      : PoppyColors.white,
                                  onTap: () => _isSelecting
                                      ? _toggleSelect(tx.id)
                                      : _openEditTransaction(tx),
                                  child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            formatShortDate(tx.date),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(fontSize: 12.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      '${isPayday ? '+' : '-'}${formatPeso(tx.amount)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: isPayday
                                                ? PoppyColors.ink
                                                : PoppyColors.red,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EditTransactionSheet extends StatefulWidget {
  const _EditTransactionSheet({
    required this.store,
    required this.transaction,
  });

  final PoppyStore store;
  final MoneyTransaction transaction;

  @override
  State<_EditTransactionSheet> createState() => _EditTransactionSheetState();
}

class _EditTransactionSheetState extends State<_EditTransactionSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late TransactionType _type;
  late DateTime _date;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    final isWhole =
        (tx.amount - tx.amount.truncateToDouble()).abs() < 0.005;
    _amountController = TextEditingController(
      text: isWhole
          ? tx.amount.toStringAsFixed(0)
          : tx.amount.toStringAsFixed(2),
    );
    _noteController = TextEditingController(text: tx.note);
    _type = tx.type;
    _date = tx.date;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    final raw = _amountController.text.trim().replaceAll(',', '');
    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) {
      setState(() => _errorText = 'Please enter a valid amount.');
      return;
    }

    await widget.store.updateTransaction(
      id: widget.transaction.id,
      type: _type,
      amount: amount,
      date: _date,
      note: _noteController.text.trim(),
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final tx = widget.transaction;
    final isPayday = tx.type == TransactionType.payday;
    final title = tx.note.isNotEmpty
        ? tx.note
        : (isPayday ? 'Payday' : 'Spent');
    final confirmed = await showPoppyConfirmDialog(
      context,
      title: 'Delete entry?',
      message:
          'Remove "$title" (${formatPeso(tx.amount)}) from History? This will also update your balance.',
    );
    if (!confirmed || !mounted) return;
    await widget.store.deleteTransaction(tx.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 22 + bottomInset),
      decoration: const BoxDecoration(
        color: PoppyColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Edit entry',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                IconButton(
                  onPressed: _delete,
                  tooltip: 'Delete entry',
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: PoppyColors.softPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: PoppyColors.red,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: TransactionType.values.map((t) {
                final selected = _type == t;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: t == TransactionType.payday ? 10 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _type = t),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected
                              ? (t == TransactionType.payday
                                  ? PoppyColors.softYellow
                                  : PoppyColors.softPink)
                              : PoppyColors.inputBg,
                          borderRadius: BorderRadius.circular(16),
                          border: selected
                              ? Border.all(color: PoppyColors.ink, width: 1.5)
                              : null,
                        ),
                        child: Text(
                          t.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: PoppyColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              style: Theme.of(context).textTheme.titleLarge,
              decoration: InputDecoration(
                prefixText: '₱ ',
                labelText: 'Amount',
                filled: true,
                fillColor: PoppyColors.inputBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Note',
                filled: true,
                fillColor: PoppyColors.inputBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: PoppyColors.inputBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      formatShortDate(_date),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  color: PoppyColors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: PoppyButton(
                    label: 'Cancel',
                    color: PoppyColors.inputBg,
                    textColor: PoppyColors.ink,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PoppyButton(
                    label: 'Save',
                    color: PoppyColors.yellow,
                    textColor: PoppyColors.ink,
                    onPressed: _save,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupNameDialog extends StatefulWidget {
  const _GroupNameDialog({required this.initialText});
  final String initialText;

  @override
  State<_GroupNameDialog> createState() => _GroupNameDialogState();
}

class _GroupNameDialogState extends State<_GroupNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: PoppyColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Group selected items',
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontWeight: FontWeight.w700,
          color: PoppyColors.ink,
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: 'e.g. Groceries, Coffee, Bills',
          filled: true,
          fillColor: PoppyColors.frost,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isNotEmpty) {
              Navigator.pop(context, text);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: PoppyColors.yellow,
            foregroundColor: PoppyColors.ink,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text('Group'),
        ),
      ],
    );
  }
}
