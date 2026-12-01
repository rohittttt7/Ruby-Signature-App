import 'package:material_ui/material_ui.dart';

import '../../core/customer_config.dart';

class DesignPreferencesScreen extends StatefulWidget {
  const DesignPreferencesScreen({required this.initial, super.key});

  final Map<String, String> initial;

  @override
  State<DesignPreferencesScreen> createState() =>
      _DesignPreferencesScreenState();
}

class _DesignPreferencesScreenState extends State<DesignPreferencesScreen> {
  final _form = GlobalKey<FormState>();
  late final _interests = {...?widget.initial['Design interests']?.split(', ')};
  late final _details = Map<String, String>.of(widget.initial);
  static const _fields = [
    'Room type',
    'Preferred style',
    'Colour preferences',
    'Budget range',
    'Design notes',
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Design preferences')),
    body: SafeArea(
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What are you interested in?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final category in CustomerConfig.categories)
                    FilterChip(
                      label: Text(category),
                      selected: _interests.contains(category),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          _interests.add(category);
                        } else {
                          _interests.remove(category);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              for (final field in _fields)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    decoration: InputDecoration(
                      labelText: field,
                      helperText: 'Optional',
                    ),
                    initialValue: _details[field],
                    maxLength: field == 'Design notes' ? 300 : 80,
                    onSaved: (value) => _details[field] = value?.trim() ?? '',
                  ),
                ),
              FilledButton(
                onPressed: () {
                  _form.currentState!.save();
                  _details['Design interests'] = _interests.join(', ');
                  _details.removeWhere((_, value) => value.isEmpty);
                  Navigator.pop(context, _details);
                },
                child: const Text('Use these preferences'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
