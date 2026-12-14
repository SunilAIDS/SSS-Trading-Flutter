import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'order_tracking_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();

  String _payment = 'cod';
  bool _giftPacking = false;
  bool _placing = false;
  ({String orderId, double totalAmount})? _placed;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _placing = true);
    try {
      final result = await ApiService.placeOrder(
        customerName: _name.text.trim(),
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        address: _address.text.trim(),
        city: _city.text.trim(),
        state: _state.text.trim(),
        pincode: _pincode.text.trim(),
        items: cart.lines.map((l) => (productId: l.product.id, quantity: l.quantity)).toList(),
        giftPacking: _giftPacking,
        paymentMethod: _payment,
      );
      cart.clear();
      if (mounted) setState(() => _placed = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_placed != null) return _buildSuccess(theme);

    final cart = context.watch<CartProvider>();
    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Your bag is empty', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to Shopping'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final giftTotal = _giftPacking ? 30 : 0;
    final total = cart.subtotal + giftTotal;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            // ---------- Stepper ----------
            Row(
              children: const [
                _StepDot(label: 'Contact', active: true),
                _StepLine(),
                _StepDot(label: 'Address', active: true),
                _StepLine(),
                _StepDot(label: 'Payment', active: true),
              ],
            ),
            const SizedBox(height: 20),

            // ---------- Contact ----------
            _SectionCard(
              title: 'Contact Information',
              icon: Icons.person_outline,
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'Full name *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(labelText: 'Phone (10 digits) *', counterText: ''),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      if (digits.length != 10) return 'Enter a valid 10-digit phone number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email (optional)'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                      return ok ? null : 'Enter a valid email';
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Address ----------
            _SectionCard(
              title: 'Delivery Address',
              icon: Icons.location_on_outlined,
              child: Column(
                children: [
                  TextFormField(
                    controller: _address,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Street address *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Address is required' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _city,
                          decoration: const InputDecoration(labelText: 'City *'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _pincode,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          decoration: const InputDecoration(labelText: 'PIN code *', counterText: ''),
                          validator: (v) {
                            final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                            if (d.length != 6) return '6 digits';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _state,
                    decoration: const InputDecoration(labelText: 'State *'),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'State is required' : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Gift packing ----------
            Card(
              child: SwitchListTile(
                value: _giftPacking,
                onChanged: (v) => setState(() => _giftPacking = v),
                activeThumbColor: AppColors.primary,
                title: Text('Gift Packing (+₹30)', style: theme.textTheme.titleSmall),
                subtitle: Text('Premium wedding gift wrap', style: theme.textTheme.bodySmall),
                secondary: const Icon(Icons.redeem, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Payment ----------
            _SectionCard(
              title: 'Payment Method',
              icon: Icons.payment,
              child: Column(
                children: [
                  _PayOption(
                    value: 'upi',
                    group: _payment,
                    title: 'UPI / Google Pay',
                    subtitle: 'Pay instantly via any UPI app',
                    icon: Icons.phone_android,
                    onChanged: (v) => setState(() => _payment = v),
                  ),
                  _PayOption(
                    value: 'cod',
                    group: _payment,
                    title: 'Cash on Delivery',
                    subtitle: 'Pay when your order arrives',
                    icon: Icons.payments_outlined,
                    onChanged: (v) => setState(() => _payment = v),
                  ),
                  _PayOption(
                    value: 'card',
                    group: _payment,
                    title: 'Debit / Credit Card',
                    subtitle: 'Secure card payment',
                    icon: Icons.credit_card,
                    onChanged: (v) => setState(() => _payment = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Summary ----------
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Summary', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ...cart.lines.map(
                      (l) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${l.quantity} × ${l.product.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                            Text(Ui.rupees(l.product.price * l.quantity),
                                style: theme.textTheme.labelMedium),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 20),
                    _SummaryRow(label: 'Subtotal', value: Ui.rupees(cart.subtotal)),
                    if (_giftPacking)
                      const _SummaryRow(label: 'Gift packing', value: '₹30'),
                    const _SummaryRow(label: 'Shipping', value: 'FREE'),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Payable', style: theme.textTheme.titleMedium),
                        Text(Ui.rupees(total),
                            style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.primary)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _placing ? null : _placeOrder,
                      icon: _placing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.lock, size: 16),
                      label: Text(_placing ? 'Placing Order...' : 'Place Order • ${Ui.rupees(total)}'),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shield, size: 14, color: AppColors.success),
                        const SizedBox(width: 6),
                        Text('SSL secure • 100% buyer protection',
                            style: theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Ui.openWhatsApp(),
                        icon: const Icon(Icons.chat, size: 16),
                        label: const Text('Need help ordering?'),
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
  }

  Widget _buildSuccess(ThemeData theme) {
    final order = _placed!;
    return Scaffold(
      appBar: AppBar(title: const Text('Order Confirmed'), automaticallyImplyLeading: false),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(color: AppColors.successContainer, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle, size: 56, color: AppColors.success),
              ),
              const SizedBox(height: 18),
              Text('Thank you, ${_name.text.trim().split(' ').first}!', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text('Your order is confirmed and ready to be packed',
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Column(
                  children: [
                    Text('Order ID', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(order.orderId,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primary)),
                    const SizedBox(height: 12),
                    Text('Total: ${Ui.rupees(order.totalAmount)}',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      children: const [
                        _MiniBadge('Order Confirmed', AppColors.successContainer, AppColors.onSuccessContainer),
                        _MiniBadge('Ready Stock', AppColors.goldContainer, Color(0xFF472A03)),
                        _MiniBadge('Secure Order', AppColors.goldContainer, Color(0xFF472A03)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderTrackingScreen(initialQuery: order.orderId),
                  ),
                ),
                icon: const Icon(Icons.inventory_2_outlined, size: 18),
                label: const Text('Track This Order'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => Ui.openWhatsApp(
                  text: 'Hi! I placed order ${order.orderId}. Please confirm. Total: ${Ui.rupees(order.totalAmount)}',
                ),
                icon: const Icon(Icons.chat, size: 18),
                label: const Text('Confirm on WhatsApp'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Continue Shopping'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _SectionCard({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _PayOption extends StatelessWidget {
  final String value;
  final String group;
  final String title;
  final String subtitle;
  final IconData icon;
  final ValueChanged<String> onChanged;

  const _PayOption({
    required this.value,
    required this.group,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final selected = group == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFECF0) : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? AppColors.primary : AppColors.inkVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? AppColors.primary : AppColors.inkVariant,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool active;
  const _StepDot({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.outline,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 16, color: Colors.white),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18, left: 4, right: 4),
        color: AppColors.goldLight,
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(value, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const _MiniBadge(this.text, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}
