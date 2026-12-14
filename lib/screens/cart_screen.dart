import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'checkout_screen.dart';
import 'main_shell.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>();

    if (cart.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.goldContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shopping_bag_outlined, size: 44, color: AppColors.primary),
              ),
              const SizedBox(height: 18),
              Text('Your Bridal Bag is Empty', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Explore our Elite Bridal Pick sarees and add your favourites',
                  textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(minimumSize: const Size(220, 48)),
                onPressed: () => context.findAncestorStateOfType<MainShellState>()?.goToTab(0),
                child: const Text('Explore Bridal Sarees'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Your Bridal Bag', style: theme.textTheme.headlineSmall),
            Text('${cart.count} item${cart.count == 1 ? '' : 's'}',
                style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 16),

        ...cart.lines.map((line) => _CartLineCard(line: line)),
        const SizedBox(height: 16),

        // Gift packing note
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.goldContainer,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.goldLight),
          ),
          child: Row(
            children: [
              const Icon(Icons.redeem, color: AppColors.primary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gift Packing (+₹30)', style: theme.textTheme.titleSmall),
                    Text('Add premium gift wrapping at checkout',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _Row(label: 'Subtotal (${cart.count} items)', value: Ui.rupees(cart.subtotal)),
                const SizedBox(height: 8),
                const _Row(label: 'Shipping', value: 'FREE', highlight: true),
                const SizedBox(height: 8),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: theme.textTheme.titleMedium),
                    Text(Ui.rupees(cart.subtotal),
                        style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.primary)),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                  icon: const Icon(Icons.lock, size: 16),
                  label: const Text('Proceed to Checkout'),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => Ui.openWhatsApp(),
                  icon: const Icon(Icons.chat, size: 16),
                  label: const Text('Need help? Chat with us'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const [
            _TrustItem(Icons.lock, 'Secure checkout'),
            _TrustItem(Icons.keyboard_return, '7-day returns'),
            _TrustItem(Icons.payments, 'Cash on delivery'),
          ],
        ),
      ],
    );
  }
}

class _CartLineCard extends StatelessWidget {
  final CartLine line;
  const _CartLineCard({required this.line});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.read<CartProvider>();
    final product = line.product;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 76,
                height: 96,
                child: Image.network(
                  ApiService.imageUrl(product.imageUrl),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.goldContainer,
                    child: const Icon(Icons.image_outlined, color: AppColors.gold),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(product.subcategory ?? product.category, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(Ui.rupees(product.price),
                          style: theme.textTheme.titleMedium?.copyWith(color: AppColors.primary)),
                      if (product.originalPrice != null) ...[
                        const SizedBox(width: 6),
                        Text(Ui.rupees(product.originalPrice!),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(decoration: TextDecoration.lineThrough)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _QtyBtn(
                        icon: Icons.remove,
                        onTap: () => cart.updateQuantity(product.id, line.quantity - 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('${line.quantity}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      _QtyBtn(
                        icon: Icons.add,
                        onTap: () => cart.updateQuantity(product.id, line.quantity + 1),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                        onPressed: () => cart.remove(product.id),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outline),
        ),
        child: Icon(icon, size: 14, color: AppColors.primary),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _Row({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: highlight ? AppColors.success : AppColors.ink,
                )),
      ],
    );
  }
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String text;
  const _TrustItem(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
