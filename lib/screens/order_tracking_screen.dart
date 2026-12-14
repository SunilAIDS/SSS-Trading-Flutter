import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class OrderTrackingScreen extends StatefulWidget {
  /// When provided (e.g. right after checkout) the lookup runs automatically.
  final String? initialQuery;
  const OrderTrackingScreen({super.key, this.initialQuery});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late final TextEditingController _controller;
  bool _loading = false;
  String? _error;
  Order? _order;
  List<Order>? _orders;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _track();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _looksLikePhone(String v) {
    final digits = v.replaceAll(RegExp(r'\D'), '');
    return digits.length == 10;
  }

  Future<void> _track() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _order = null;
      _orders = null;
    });
    try {
      if (_looksLikePhone(query)) {
        final orders = await ApiService.trackByPhone(query.replaceAll(RegExp(r'\D'), ''));
        if (mounted) setState(() => _orders = orders);
      } else {
        final order = await ApiService.trackOrder(query);
        if (mounted) setState(() => _order = order);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _reset() {
    _controller.clear();
    setState(() {
      _order = null;
      _orders = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text('Track Your Order', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text('Enter your Order ID or the phone number used at checkout',
            style: theme.textTheme.bodySmall),
        const SizedBox(height: 16),

        // ---------- Search card ----------
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _track(),
                  decoration: const InputDecoration(
                    hintText: 'e.g. 3f9c... or 9942272799',
                    prefixIcon: Icon(Icons.search, color: AppColors.inkVariant),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : _track,
                        icon: _loading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.local_shipping, size: 18),
                        label: Text(_loading ? 'Tracking...' : 'Track Order'),
                      ),
                    ),
                    if (_order != null || _orders != null || _error != null) ...[
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size(90, 48)),
                        onPressed: _reset,
                        child: const Text('Reset'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text('Tip: 10-digit phone numbers show all your orders',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ---------- States ----------
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          _ErrorCard(message: _error!, onRetry: _track)
        else if (_orders != null)
          ..._orders!.map((o) => _OrderListCard(
                order: o,
                onTap: () => setState(() => _order = o),
              ))
        else if (_order != null)
          _buildOrderView(theme)
        else
          _IdleHint(onExample: () {
            _controller.text = '9942272799';
            _track();
          }),
      ],
    );
  }

  Widget _buildOrderView(ThemeData theme) {
    final order = _order!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Order header
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Order #${order.id}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall),
                  ),
                  _StatusPill(status: order.status),
                ],
              ),
              const SizedBox(height: 10),
              _InfoLine(icon: Icons.calendar_today, text: 'Placed ${_fmtDate(order.createdAt)}'),
              _InfoLine(icon: Icons.payment, text: order.paymentLabel),
              if (order.giftPacking == 1)
                _InfoLine(icon: Icons.redeem, text: 'Gift packing included (+₹30)'),
              _InfoLine(icon: Icons.person, text: '${order.customerName} • ${order.phone}'),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: theme.textTheme.titleSmall),
                  Text(Ui.rupees(order.totalAmount),
                      style: theme.textTheme.titleLarge?.copyWith(color: AppColors.primary)),
                ],
              ),
            ],
          ),
        ),
        ),
        const SizedBox(height: 16),

        // Items
        if (order.items.isNotEmpty) ...[
          Text('Items Ordered', style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          ...order.items.map(
            (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 44,
                    height: 56,
                    child: Image.network(
                      ApiService.imageUrl(item.imageUrl),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.goldContainer,
                        child: const Icon(Icons.image, size: 18, color: AppColors.gold),
                      ),
                    ),
                  ),
                ),
                title: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall),
                subtitle: Text('Qty ${item.quantity} • ${Ui.rupees(item.price)} each',
                    style: theme.textTheme.bodySmall),
                trailing: Text(Ui.rupees(item.lineTotal),
                    style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary)),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Timeline
        if (order.timeline.isNotEmpty) ...[
          Text('Shipping Timeline', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  for (var i = 0; i < order.timeline.length; i++)
                    _TimelineTile(
                      step: order.timeline[i],
                      isLast: i == order.timeline.length - 1,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Support
        Card(
          color: AppColors.goldContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text('Need help with this order?', style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.success,
                          side: const BorderSide(color: AppColors.success),
                        ),
                        onPressed: () => Ui.openWhatsApp(
                          text: 'Hi! I am following up on order ${order.id}.',
                        ),
                        icon: const Icon(Icons.chat, size: 16),
                        label: const Text('WhatsApp'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Ui.callStore(),
                        icon: const Icon(Icons.call, size: 16),
                        label: const Text('Call'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_orders != null)
          TextButton.icon(
            onPressed: () => setState(() => _order = null),
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('Back to all orders'),
          ),
      ],
    );
  }

  String _fmtDate(String? raw) {
    if (raw == null || raw.isEmpty) return '—';
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, ${two(dt.hour)}:${two(dt.minute)}';
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  Color get _bg => switch (status) {
        'delivered' => AppColors.successContainer,
        'shipped' || 'processing' => AppColors.goldContainer,
        _ => const Color(0xFFFFECF0),
      };

  Color get _fg => switch (status) {
        'delivered' => AppColors.onSuccessContainer,
        'shipped' || 'processing' => const Color(0xFF472A03),
        _ => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _fg, letterSpacing: 0.5),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.inkVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  final TimelineStep step;
  final bool isLast;
  const _TimelineTile({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = step.completed;
    final color = done ? AppColors.primary : AppColors.outline;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: done ? AppColors.primary : AppColors.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: step.current
                    ? const Icon(Icons.local_shipping, size: 13, color: Colors.white)
                    : done
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done ? AppColors.goldLight : AppColors.outline,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: done ? AppColors.ink : AppColors.inkVariant,
                    ),
                  ),
                  if (step.timestamp != null)
                    Text(_fmt(step.timestamp!), style: theme.textTheme.bodySmall),
                  if (step.note != null)
                    Text(step.note!, style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
                  if (step.current)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.goldContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('In progress',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF472A03))),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(String raw) {
    final dt = DateTime.tryParse(raw);
    if (dt == null) return raw;
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} • ${two(dt.hour)}:${two(dt.minute)}';
  }
}

class _OrderListCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  const _OrderListCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: AppColors.goldContainer,
          child: Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 20),
        ),
        title: Text('#${order.id}', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall),
        subtitle: Text('${order.items.length} item(s) • ${Ui.rupees(order.totalAmount)}',
            style: theme.textTheme.bodySmall),
        trailing: _StatusPill(status: order.status),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDEC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off, color: AppColors.danger, size: 36),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(minimumSize: const Size(160, 44)),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}

class _IdleHint extends StatelessWidget {
  final VoidCallback onExample;
  const _IdleHint({required this.onExample});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: AppColors.goldContainer, shape: BoxShape.circle),
            child: const Icon(Icons.inventory_2, size: 36, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text('Where is my order?', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('Track any SSS Trading order in real time — by Order ID or phone number',
              textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: onExample,
            icon: const Icon(Icons.bolt, size: 16),
            label: const Text('Try an example lookup'),
          ),
        ],
      ),
    );
  }
}
