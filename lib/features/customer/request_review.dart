import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/contact_launcher.dart';
import '../../core/customer_config.dart';

class RequestReview extends StatefulWidget {
  const RequestReview({
    required this.subject,
    required this.summary,
    required this.appointment,
    required this.openContactPage,
    super.key,
  });

  final String subject;
  final String summary;
  final bool appointment;
  final VoidCallback openContactPage;

  @override
  State<RequestReview> createState() => _RequestReviewState();
}

class _RequestReviewState extends State<RequestReview> {
  bool _opening = false;
  String? _feedback;

  Future<void> _openWhatsApp() async {
    setState(() => _opening = true);
    final opened = await openAppointmentWhatsApp(widget.summary);
    if (!mounted) return;
    setState(() {
      _opening = false;
      _feedback = opened
          ? 'Review and send the request in WhatsApp.'
          : 'Couldn’t open WhatsApp. You can use email instead.';
    });
  }

  Future<void> _openEmail() async {
    setState(() => _opening = true);
    final email = Uri(
      scheme: 'mailto',
      path: CustomerConfig.email,
      query:
          'subject=${Uri.encodeComponent(widget.subject)}'
          '&body=${Uri.encodeComponent(widget.summary)}',
    );
    final opened = await openContactLink(email);
    if (!mounted) return;
    setState(() {
      _opening = false;
      _feedback = opened
          ? 'Review and send the draft in your email app.'
          : widget.appointment
          ? 'Couldn’t open an email app. You can use WhatsApp instead.'
          : 'Couldn’t open an email app. You can copy the details and use the website form.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.appointment
                  ? 'Your preferred appointment details are ready. Ruby’s Signature will confirm availability after receiving your request.'
                  : 'Review your enquiry before sending it to Ruby’s Signature.',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(widget.summary),
              ),
            ),
            const SizedBox(height: 16),
            if (widget.appointment)
              FilledButton(
                onPressed: _opening ? null : _openWhatsApp,
                child: const Text('Open WhatsApp'),
              ),
            OutlinedButton(
              onPressed: _opening ? null : _openEmail,
              child: const Text('Open email draft'),
            ),
            if (!widget.appointment)
              OutlinedButton(
                onPressed: () async {
                  try {
                    await Clipboard.setData(
                      ClipboardData(text: widget.summary),
                    );
                    if (mounted) setState(() => _feedback = 'Details copied.');
                  } on PlatformException {
                    if (mounted) {
                      setState(
                        () => _feedback = 'Couldn’t copy details. You can select the text above.',
                      );
                    }
                  }
                },
                child: const Text('Copy details'),
              ),
            if (!widget.appointment)
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  widget.openContactPage();
                },
                child: const Text('Open website contact form'),
              ),
            if (_feedback != null)
              Semantics(liveRegion: true, child: Text(_feedback!)),
          ],
        ),
      ),
    );
  }
}
