import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/dialogs.dart';

/// Screen 5 - Add / edit expense form.
///
/// * Inline validation with specific, friendly error messages.
/// * Errors appear after the first save attempt, then update as you type.
/// * Logical focus order: Description -> Amount -> Category -> Date ->
///   Payment -> Note -> Save (keyboard "Next" moves between text fields).
/// * Unsaved-changes guard on back/close.
/// * Platform-aware date picker (Cupertino wheel on iOS, Material calendar
///   on Android).
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.expenseId});

  /// `null` when creating a new expense.
  final String? expenseId;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _dateController = TextEditingController();

  ExpenseCategory? _category;
  DateTime _date = dateOnly(DateTime.now());
  PaymentMethod _method = PaymentMethod.card;
  Expense? _original;

  bool _initialised = false;
  bool _dirty = false;
  bool _submitted = false;
  bool _saving = false;

  bool get _isEditing => _original != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;

    final id = widget.expenseId;
    final existing = id == null ? null : AppScope.read(context).findById(id);
    if (existing != null) {
      _original = existing;
      _titleController.text = existing.title;
      _amountController.text = existing.amount.toStringAsFixed(2);
      _noteController.text = existing.note ?? '';
      _category = existing.category;
      _date = dateOnly(existing.date);
      _method = existing.paymentMethod;
    }
    _dateController.text = formatLongDate(_date);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  // ---- Date picking (platform-aware) ----------------------------------------

  Future<void> _pickDate() async {
    final platform = Theme.of(context).platform;
    final now = DateTime.now();
    final first = DateTime(now.year - 5);
    DateTime? picked;

    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      var temp = _date;
      picked = await showCupertinoModalPopup<DateTime>(
        context: context,
        builder: (ctx) => Container(
          height: 320,
          color: CupertinoColors.systemBackground.resolveFrom(ctx),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    CupertinoButton(
                      onPressed: () => Navigator.pop(ctx, temp),
                      child: const Text('Done',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                Expanded(
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: _date,
                    minimumDate: first,
                    maximumDate: now,
                    onDateTimeChanged: (d) => temp = d,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      picked = await showDatePicker(
        context: context,
        initialDate: _date,
        firstDate: first,
        lastDate: now,
        helpText: 'Select expense date',
      );
    }

    final result = picked;
    if (result == null || !mounted) return;
    setState(() {
      _date = dateOnly(result);
      _dateController.text = formatLongDate(_date);
      _dirty = true;
    });
  }

  // ---- Save / cancel --------------------------------------------------------

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);

    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please fix the highlighted fields.')),
        );
      return;
    }

    final state = AppScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = _noteController.text.trim();

    final expense = Expense(
      id: _original?.id ?? state.generateId(),
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _category!,
      date: _date,
      paymentMethod: _method,
      note: note.isEmpty ? null : note,
    );

    setState(() => _saving = true);
    await state.upsertExpense(expense);
    if (!mounted) return;

    _dirty = false;
    navigator.pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Changes saved'
              : 'Added "${expense.title}" (${formatCurrency(expense.amount)})'),
        ),
      );
  }

  Future<void> _confirmDiscard() async {
    final discard = await showConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Your changes to this expense will not be saved.',
      confirmLabel: 'Discard',
      destructive: true,
    );
    if (discard && mounted) Navigator.of(context).pop();
  }

  // ---- UI -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= Breakpoints.medium;

    final saveButton = FilledButton.icon(
      onPressed: _saving ? null : _save,
      icon: _saving
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.check),
      label: Text(_isEditing ? 'Save changes' : 'Save expense'),
    );
    final cancelButton = OutlinedButton(
      onPressed: () => Navigator.of(context).maybePop(),
      child: const Text('Cancel'),
    );

    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit expense' : 'New expense'),
          actions: [
            TextButton(
              onPressed: _saving ? null : _save,
              child: const Text('Save'),
            ),
            const SizedBox(width: Insets.sm),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                autovalidateMode: _submitted
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: ListView(
                  padding: const EdgeInsets.all(Insets.lg),
                  children: [
                    TextFormField(
                      controller: _titleController,
                      autofocus: !_isEditing,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      maxLength: Validators.maxTitleLength,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'e.g. Weekly groceries',
                        prefixIcon: Icon(Icons.short_text),
                      ),
                      validator: Validators.title,
                      onChanged: (_) => _markDirty(),
                    ),
                    const SizedBox(height: Insets.sm),
                    TextFormField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        // Digits with at most two decimal places.
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}')),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Amount (AUD)',
                        hintText: '0.00',
                        prefixText: '\$ ',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                      validator: Validators.amount,
                      onChanged: (_) => _markDirty(),
                    ),
                    const SizedBox(height: Insets.lg),
                    _CategoryField(
                      initialValue: _category,
                      onChanged: (c) {
                        setState(() => _category = c);
                        _markDirty();
                      },
                    ),
                    const SizedBox(height: Insets.lg),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        helperText: 'Tap to change',
                        prefixIcon: Icon(Icons.event_outlined),
                        suffixIcon: Icon(Icons.arrow_drop_down),
                      ),
                      validator: (_) => Validators.expenseDate(_date),
                    ),
                    const SizedBox(height: Insets.lg),
                    Semantics(
                      header: true,
                      child: Text('Payment method',
                          style: theme.textTheme.titleSmall),
                    ),
                    const SizedBox(height: Insets.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<PaymentMethod>(
                        showSelectedIcon: false,
                        segments: [
                          for (final m in PaymentMethod.values)
                            ButtonSegment(
                              value: m,
                              label: Text(m.label),
                              icon: Icon(m.icon),
                            ),
                        ],
                        selected: {_method},
                        onSelectionChanged: (s) {
                          setState(() => _method = s.first);
                          _markDirty();
                        },
                      ),
                    ),
                    const SizedBox(height: Insets.lg),
                    TextFormField(
                      controller: _noteController,
                      minLines: 1,
                      maxLines: 3,
                      maxLength: Validators.maxNoteLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        helperText:
                            "Don't include card numbers or personal details.",
                        helperMaxLines: 2,
                        prefixIcon: Icon(Icons.notes),
                      ),
                      validator: Validators.note,
                      onChanged: (_) => _markDirty(),
                    ),
                    const SizedBox(height: Insets.lg),
                    if (isWide)
                      Row(
                        children: [
                          Expanded(child: cancelButton),
                          const SizedBox(width: Insets.md),
                          Expanded(flex: 2, child: saveButton),
                        ],
                      )
                    else ...[
                      saveButton,
                      const SizedBox(height: Insets.sm),
                      cancelButton,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Category picker as a [FormField] so it takes part in form validation.
/// Chips are large, labelled touch targets (icon + text).
class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.initialValue, required this.onChanged});

  final ExpenseCategory? initialValue;
  final ValueChanged<ExpenseCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FormField<ExpenseCategory>(
      initialValue: initialValue,
      validator: Validators.category,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Category', style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: Insets.sm),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final c in ExpenseCategory.values)
                ChoiceChip(
                  avatar: Icon(c.icon, size: 18),
                  label: Text(c.label),
                  selected: field.value == c,
                  onSelected: (_) {
                    field.didChange(c);
                    onChanged(c);
                  },
                ),
            ],
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm, left: Insets.md),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  field.errorText!,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.error),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
