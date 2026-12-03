import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../models/item_model.dart';

typedef NumericStockResult = ({double quantity, double? dailyUsage, int days});

/// A refill is an observation of remaining stock and total stock after refill.
/// The former is optional; without it we never assume a stockout.
class NumericStockDialog extends StatefulWidget {
  const NumericStockDialog({super.key, required this.item,
    required this.refill, required this.enteredUsage});

  final ItemModel item;
  final bool refill;
  final double? enteredUsage;

  @override
  State<NumericStockDialog> createState() => _NumericStockDialogState();
}

class _NumericStockDialogState extends State<NumericStockDialog> {
  final _form = GlobalKey<FormState>();
  final _before = TextEditingController();
  final _total = TextEditingController();
  final _manualDays = TextEditingController();
  late final DateTime _observationDate = DateTime.now();

  double? get _quantity => double.tryParse(_total.text.trim());
  double? get _remaining => double.tryParse(_before.text.trim());
  double? get _inferred => widget.refill && _remaining != null
      ? widget.item.inferDailyUsage(remaining: _remaining!, at: _observationDate)
      : null;
  double? get _rate {
    final rate = _inferred ?? widget.enteredUsage;
    return rate != null && rate.isFinite && rate > 0 ? rate : null;
  }
  int? get _forecast => ItemModel.forecastDays(_quantity, _rate);

  @override
  void dispose() {
    _before.dispose();
    _total.dispose();
    _manualDays.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? text, {bool optional = false}) {
    if (optional && (text ?? '').trim().isEmpty) return null;
    final value = double.tryParse(text?.trim() ?? '');
    if (value == null || !value.isFinite || value < 0) {
      return context.loc.quantityRequired;
    }
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final days = _forecast ?? int.tryParse(_manualDays.text.trim());
    if (days == null || _quantity == null) return;
    Navigator.pop(context, (quantity: _quantity!, dailyUsage: _rate, days: days));
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final number = NumberFormat('0.######', Localizations.localeOf(context).languageCode);
    return AlertDialog(
      title: Text(widget.refill ? loc.restockButtonLabel : loc.correctNowButtonLabel),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.refill) ...[
                Text(loc.refillInferenceHint),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _before,
                  decoration: InputDecoration(labelText: loc.preRefillQuantityLabel),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  validator: (value) => _validateQuantity(value, optional: true),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _total,
                decoration: InputDecoration(labelText: widget.refill
                    ? loc.newStockQuantityLabel : loc.currentStockQuantityLabel),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  final error = _validateQuantity(value);
                  if (error != null) return error;
                  final quantity = _quantity!;
                  if (widget.refill && (_remaining != null && quantity <= _remaining! || quantity == 0)) {
                    return loc.refillTotalTooSmall;
                  }
                  if (_rate != null && _forecast == null) return loc.forecastTooLong;
                  return null;
                },
              ),
              const SizedBox(height: 12),
              if (widget.refill)
                Text(_inferred == null ? loc.noInferenceLabel
                    : '${loc.inferredUsageLabel}: ${number.format(_inferred)}'),
              if (_forecast != null)
                Text('${loc.computedForecastLabel}: $_forecast ${loc.daysSuffix}')
              else if (_rate == null) ...[
                Text(loc.manualForecastHint),
                TextFormField(
                  controller: _manualDays,
                  decoration: InputDecoration(labelText: loc.expectedDaysLabel),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final days = int.tryParse(value?.trim() ?? '');
                    if (days == null || days < 0 || days > ItemModel.maxForecastDays) {
                      return loc.enterValidNumberError;
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.cancelLabel)),
        FilledButton(onPressed: _submit, child: Text(loc.saveUpdateButton)),
      ],
    );
  }
}
