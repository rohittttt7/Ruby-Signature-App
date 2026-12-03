import 'package:material_ui/material_ui.dart';

import '../../core/customer_config.dart';
import 'request_data.dart';
import 'request_review.dart';

class CustomerRequestForm extends StatefulWidget {
  const CustomerRequestForm({
    required this.appointment,
    required this.preferences,
    required this.editPreferences,
    required this.openContactPage,
    this.initialCategory,
    this.designReference,
    this.clearDesignReference,
    super.key,
  });

  final bool appointment;
  final Map<String, String> preferences;
  final Future<Map<String, String>?> Function() editPreferences;
  final VoidCallback openContactPage;
  final String? initialCategory;
  final String? designReference;
  final VoidCallback? clearDesignReference;

  @override
  State<CustomerRequestForm> createState() => _CustomerRequestFormState();
}

class _CustomerRequestFormState extends State<CustomerRequestForm> {
  final _form = GlobalKey<FormState>();
  final _details = <String, String>{};
  Map<String, String>? _editedPreferences;
  String? _type;
  DateTime? _date;
  TimeOfDay? _time;
  bool _includePreferences = true;

  Map<String, String> get _preferences => widget.appointment
      ? widget.preferences
      : _editedPreferences ?? widget.preferences;

  void _review() {
    if (!_form.currentState!.validate()) return;
    _details.clear();
    _form.currentState!.save();
    final subject = widget.appointment
        ? 'Appointment request'
        : 'Customer enquiry';
    final summary = requestSummary(subject, {
      'Design reference': ?widget.designReference,
      ..._details,
      if (_includePreferences) ..._preferences,
    });
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => RequestReview(
          subject: subject,
          summary: summary,
          appointment: widget.appointment,
          openContactPage: widget.openContactPage,
        ),
      ),
    );
  }

  Widget _text(
    String label, {
    bool optional = false,
    String? Function(String?)? validator,
    TextInputType? keyboard,
    int lines = 1,
    int maxLength = 100,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      decoration: InputDecoration(
        labelText: label,
        helperText: optional ? 'Optional' : 'Required',
      ),
      keyboardType: keyboard,
      maxLines: lines,
      maxLength: maxLength,
      validator: validator ?? (optional ? null : requiredField),
      onSaved: (value) => _details[label] = value?.trim() ?? '',
    ),
  );

  Widget _choice(
    String label,
    List<String> choices, {
    ValueChanged<String?>? onChanged,
    String? initialValue,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: initialValue,
      decoration: InputDecoration(labelText: label, helperText: 'Required'),
      items: [
        for (final choice in choices)
          DropdownMenuItem(value: choice, child: Text(choice)),
      ],
      validator: requiredField,
      onChanged: onChanged ?? (_) {},
      onSaved: (value) => _details[label] = value ?? '',
    ),
  );

  Widget _picker<T>({
    required String label,
    required T? value,
    required String Function(T) display,
    required Future<T?> Function() pick,
    required ValueChanged<T> update,
    required FormFieldValidator<T> validator,
  }) => FormField<T>(
    initialValue: value,
    validator: validator,
    onSaved: (item) {
      if (item != null) _details[label] = display(item);
    },
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton(
          onPressed: () async {
            final selected = await pick();
            if (selected == null || !mounted || !field.mounted) return;
            field.didChange(selected);
            update(selected);
          },
          child: Text(
            field.value == null
                ? label
                : '$label · ${display(field.value as T)}',
          ),
        ),
        if (field.errorText != null)
          Text(
            field.errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 10),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final formats = MaterialLocalizations.of(context);
    final typography = Theme.of(context).textTheme;
    return SafeArea(
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.appointment
                    ? 'Request an appointment'
                    : 'Customer enquiry',
                style: typography.headlineSmall?.copyWith(fontFamily: 'serif'),
              ),
              const SizedBox(height: 8),
              Text(
                widget.appointment
                    ? 'Choose a preferred time, then send your request by WhatsApp or email.'
                    : 'Tell us what you’re looking for so the showroom can help.',
                style: typography.bodyMedium,
              ),
              if (widget.designReference case final reference?) ...[
                const SizedBox(height: 12),
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    title: const Text('Design reference'),
                    subtitle: Text(reference),
                    trailing: IconButton(
                      tooltip: 'Clear design reference',
                      onPressed: widget.clearDesignReference,
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text('Contact details', style: typography.titleMedium),
              const SizedBox(height: 10),
              _text('Full name'),
              _text(
                'Mobile number',
                validator: mobileField,
                keyboard: TextInputType.phone,
                maxLength: 24,
              ),
              _text(
                'Email address',
                optional: true,
                validator: emailField,
                keyboard: TextInputType.emailAddress,
                maxLength: 180,
              ),
              if (widget.appointment) ...[
                const SizedBox(height: 10),
                Text('Visit details', style: typography.titleMedium),
                const SizedBox(height: 10),
                _choice(
                  'Consultation type',
                  CustomerConfig.consultationTypes,
                  onChanged: (type) => setState(() => _type = type),
                ),
                _picker<DateTime>(
                  label: 'Preferred date',
                  value: _date,
                  display: formats.formatFullDate,
                  pick: () {
                    final today = DateUtils.dateOnly(DateTime.now());
                    return showDatePicker(
                      context: context,
                      initialDate: _date == null || isPastDate(_date!, today)
                          ? today
                          : _date!,
                      firstDate: today,
                      lastDate: DateTime(
                        today.year + 5,
                        today.month,
                        today.day,
                      ),
                    );
                  },
                  update: (value) => _date = value,
                  validator: (value) =>
                      appointmentDateError(value, DateTime.now()),
                ),
                _picker<TimeOfDay>(
                  label: 'Preferred time',
                  value: _time,
                  display: formats.formatTimeOfDay,
                  pick: () => showTimePicker(
                    context: context,
                    initialTime: _time ?? const TimeOfDay(hour: 10, minute: 30),
                  ),
                  update: (value) => _time = value,
                  validator: (value) =>
                      value == null ? 'Choose a preferred time.' : null,
                ),
                _choice(
                  'Showroom or service location',
                  CustomerConfig.locations,
                ),
                if (_type == CustomerConfig.siteVisit)
                  _text('Site address', lines: 2, maxLength: 240),
                _text(
                  'Product or service interests',
                  optional: true,
                  maxLength: 240,
                ),
                _text(
                  'Additional requirements',
                  optional: true,
                  lines: 3,
                  maxLength: 450,
                ),
              ] else ...[
                const SizedBox(height: 10),
                Text('Enquiry details', style: typography.titleMedium),
                const SizedBox(height: 10),
                _choice(
                  'Product category',
                  CustomerConfig.categories,
                  initialValue: widget.initialCategory,
                ),
                _text('Subject'),
                _text('Message', lines: 4, maxLength: 600),
                _choice('Preferred contact method', ['Phone', 'Email']),
              ],
              OutlinedButton(
                onPressed: () async {
                  final result = await widget.editPreferences();
                  if (mounted && result != null) {
                    setState(() => _editedPreferences = result);
                  }
                },
                child: Text(
                  _preferences.isEmpty
                      ? 'Add design preferences'
                      : 'Edit design preferences',
                ),
              ),
              if (_preferences.isNotEmpty)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include design preferences'),
                  value: _includePreferences,
                  onChanged: (value) =>
                      setState(() => _includePreferences = value ?? false),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _review,
                child: const Text('Review request'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
