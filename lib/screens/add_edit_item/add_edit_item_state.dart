// lib/screens/add_edit_item/add_edit_item_state.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'add_edit_item_screen.dart';

/// Abstract base that owns every controller, field, and computed property.
/// Mixins and the concrete State class compose on top of this.
abstract class AddEditItemState extends ConsumerState<AddEditItemScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameCtrl;
  late TextEditingController descCtrl;
  late TextEditingController daysCtrl;
  late TextEditingController locationCtrl;
  late TextEditingController quantityCtrl;
  late TextEditingController usageCtrl;
  late TextEditingController warningCtrl;
  late TextEditingController urgentCtrl;
  late TextEditingController notesCtrl;
  late TextEditingController dateCtrl;

  late bool notificationsEnabled;
  late DateTime? lastRefreshedAt;
  bool isPickingDate = false;

  String? _nameErrorText;
  String? get nameErrorText => _nameErrorText;
  void setNameErrorText(String? v) {
    if (mounted) setState(() => _nameErrorText = v);
  }

  bool _saving = false;
  bool get saving => _saving;
  void setSaving(bool v) {
    if (mounted) setState(() => _saving = v);
  }

  // Original values for change detection
  late String _initialName;
  late String _initialDesc;
  late String _initialDays;
  late String _initialLocation;
  late String _initialQuantity;
  late String _initialUsage;
  late String _initialWarning;
  late String _initialUrgent;
  late String _initialNotes;
  late bool _initialNotificationsEnabled;
  late DateTime? _initialLastRefreshedAt;

  bool get isEditing => widget.item != null;

  bool get hasChanges =>
      nameCtrl.text != _initialName ||
      descCtrl.text != _initialDesc ||
      daysCtrl.text != _initialDays ||
      locationCtrl.text != _initialLocation ||
      quantityCtrl.text != _initialQuantity ||
      usageCtrl.text != _initialUsage ||
      warningCtrl.text != _initialWarning ||
      urgentCtrl.text != _initialUrgent ||
      notesCtrl.text != _initialNotes ||
      notificationsEnabled != _initialNotificationsEnabled ||
      lastRefreshedAt != _initialLastRefreshedAt;

  @override
  void initState() {
    super.initState();
    final i = widget.item;

    nameCtrl = TextEditingController(text: i?.name ?? '');
    descCtrl = TextEditingController(text: i?.quantityDescription ?? '');
    daysCtrl = TextEditingController(text: i?.expectedDays.toString() ?? '');
    locationCtrl = TextEditingController(text: i?.location ?? '');
    quantityCtrl = TextEditingController(text: i?.quantity?.toString() ?? '');
    usageCtrl = TextEditingController(text: i?.dailyUsage?.toString() ?? '');
    warningCtrl = TextEditingController(text: (i?.warningThresholdDays ?? 10).toString());
    urgentCtrl = TextEditingController(text: (i?.urgentThresholdDays ?? 3).toString());
    notesCtrl = TextEditingController(text: i?.notes ?? '');
    notificationsEnabled = i?.notificationsEnabled ?? true;
    lastRefreshedAt = i == null ? null : (i.lastRefreshedAt ?? i.createdAt);
    dateCtrl = TextEditingController(text: lastRefreshedAt == null
        ? '' : DateFormat('yyyy-MM-dd').format(lastRefreshedAt!));

    _initialName = nameCtrl.text;
    _initialDesc = descCtrl.text;
    _initialDays = daysCtrl.text;
    _initialLocation = locationCtrl.text;
    _initialQuantity = quantityCtrl.text;
    _initialUsage = usageCtrl.text;
    _initialWarning = warningCtrl.text;
    _initialUrgent = urgentCtrl.text;
    _initialNotes = notesCtrl.text;
    _initialNotificationsEnabled = notificationsEnabled;
    _initialLastRefreshedAt = lastRefreshedAt;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    daysCtrl.dispose();
    locationCtrl.dispose();
    quantityCtrl.dispose();
    usageCtrl.dispose();
    warningCtrl.dispose();
    urgentCtrl.dispose();
    notesCtrl.dispose();
    dateCtrl.dispose();
    super.dispose();
  }
}
