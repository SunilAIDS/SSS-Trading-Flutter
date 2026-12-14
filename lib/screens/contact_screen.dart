import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  String _subject = 'Order Enquiry';
  final _message = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Contact Us')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Quick contact cards
          Row(
            children: [
              Expanded(
                child: _ContactCard(
                  icon: Icons.call,
                  title: 'Call Us',
                  value: '+91 9942272799',
                  onTap: () => Ui.callStore(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ContactCard(
                  icon: Icons.chat,
                  title: 'WhatsApp',
                  value: 'Chat instantly',
                  color: AppColors.success,
                  onTap: () => Ui.openWhatsApp(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _ContactCard(
            icon: Icons.location_on,
            title: 'Store',
            value: 'Tamil Nadu, India',
            onTap: null,
          ),
          const SizedBox(height: 12),
          const _ContactCard(
            icon: Icons.schedule,
            title: 'Timings',
            value: 'Mon–Sat, 9 AM – 8 PM',
            onTap: null,
          ),
          const SizedBox(height: 20),

          // Form / success
          if (_sent)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: AppColors.successContainer, shape: BoxShape.circle),
                      child: const Icon(Icons.check_circle, size: 44, color: AppColors.success),
                    ),
                    const SizedBox(height: 14),
                    Text('Message Received!', style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      'Thanks $_subject.toLowerCase() — our team will reach out on '
                      '${_phone.text.trim()} within one working day.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Ui.openWhatsApp(),
                            icon: const Icon(Icons.chat, size: 16),
                            label: const Text('WhatsApp Now'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextButton(
                            onPressed: () => setState(() => _sent = false),
                            child: const Text('Send Another'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Send us a Message', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Your name *'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        decoration:
                            const InputDecoration(labelText: 'Phone (10 digits) *', counterText: ''),
                        validator: (v) {
                          final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                          return d.length == 10 ? null : 'Enter a valid 10-digit number';
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Email (optional)'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return null;
                          return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
                              ? null
                              : 'Enter a valid email';
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _subject,
                        decoration: const InputDecoration(labelText: 'Subject'),
                        items: const [
                          DropdownMenuItem(value: 'Order Enquiry', child: Text('Order Enquiry')),
                          DropdownMenuItem(value: 'Bulk & Wholesale', child: Text('Bulk & Wholesale')),
                          DropdownMenuItem(value: 'Gift Packing', child: Text('Gift Packing')),
                          DropdownMenuItem(value: 'Other', child: Text('Other')),
                        ],
                        onChanged: (v) => setState(() => _subject = v ?? 'Order Enquiry'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _message,
                        maxLines: 4,
                        decoration: const InputDecoration(labelText: 'Message *'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Please write a message' : null,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          icon: const Icon(Icons.send, size: 16),
                          label: const Text('Send Message'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),

          // FAQ
          Text('Frequently Asked Questions', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: const [
                _Faq(
                  q: 'How fast is delivery?',
                  a: 'All designs are ready stock and dispatch within 24 hours. Delivery takes '
                      '2–5 working days across India with free shipping.',
                ),
                _Faq(
                  q: 'What is your return policy?',
                  a: 'Easy 7-day returns on unworn sarees with tags attached. Contact us and we '
                      'will arrange a pickup.',
                ),
                _Faq(
                  q: 'Do you take bulk / wholesale orders?',
                  a: 'Yes! Select "Bulk & Wholesale" in the form or WhatsApp us for dealer pricing '
                      'on 10+ pieces.',
                ),
                _Faq(
                  q: 'Is gift packing available?',
                  a: 'Premium gift wrapping is available at checkout for just ₹30 per order.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text('© 2026 SSS Trading • Direct Manufacturer Store',
                style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;
  final Color color;
  const _ContactCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final card = Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.goldContainer,
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 10),
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              Text(value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontSize: 14)),
            ],
          ),
        ),
      ),
    );
    return card;
  }
}

class _Faq extends StatelessWidget {
  final String q;
  final String a;
  const _Faq({required this.q, required this.a});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: Text(q, style: Theme.of(context).textTheme.titleSmall),
      iconColor: AppColors.primary,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(a, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6)),
        ),
      ],
    );
  }
}
