import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/error_message.dart';
import 'date_field.dart';
import 'trip.dart';
import 'trips_notifier.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.trip, this.country});

  final Trip? trip;
  final String? country;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _country = TextEditingController(
    text: widget.trip?.country ?? widget.country,
  );
  late final _budget = TextEditingController(
    text: widget.trip == null ? '' : '${widget.trip!.budget}',
  );
  late final _notes = TextEditingController(text: widget.trip?.notes);
  late DateTime? _start = widget.trip?.startDate;
  late DateTime? _end = widget.trip?.endDate;
  late int? _rating = widget.trip?.hasValidRating == true
      ? widget.trip!.rating
      : null;
  bool _dirty = false;
  bool _saving = false;

  @override
  void dispose() {
    _country.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() => setState(() => _dirty = true);

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notes = _notes.text.trim();
    final trip = Trip(
      id: widget.trip?.id ?? '',
      country: _country.text.trim(),
      startDate: _start!,
      endDate: _end!,
      budget: double.parse(_budget.text),
      notes: notes.isEmpty ? null : notes,
      rating: _rating!,
    );
    try {
      final saved = await context.read<TripsNotifier>().save(trip);
      if (!mounted) return;
      _dirty = false;
      Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(describeError(e))));
    }
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Trip>(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.trip == null ? 'New trip' : 'Edit trip'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [..._fields(), const SizedBox(height: 24), _saveButton()],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
    TextFormField(
      controller: _country,
      decoration: const InputDecoration(labelText: 'Country'),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Enter a country' : null,
    ),
    DateField(
      label: 'Start date',
      value: _start,
      onChanged: (date) => setState(() {
        _start = date;
        _dirty = true;
      }),
    ),
    DateField(
      label: 'End date',
      value: _end,
      onChanged: (date) => setState(() {
        _end = date;
        _dirty = true;
      }),
    ),
    TextFormField(
      controller: _budget,
      decoration: const InputDecoration(labelText: 'Budget'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      validator: (value) {
        final budget = double.tryParse(value ?? '');
        return budget == null || budget < 0
            ? 'Enter a budget of 0 or more'
            : null;
      },
    ),
    TextFormField(
      controller: _notes,
      decoration: const InputDecoration(labelText: 'Notes'),
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    DropdownButtonFormField<int>(
      initialValue: _rating,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        for (var i = 1; i <= 5; i++)
          DropdownMenuItem(value: i, child: Text('$i ★')),
      ],
      validator: (value) => value == null ? 'Pick a rating from 1 to 5' : null,
      onChanged: (value) => _rating = value,
    ),
  ];

  Widget _saveButton() => FilledButton(
    onPressed: _saving ? null : _save,
    child: _saving
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : const Text('Save'),
  );
}
