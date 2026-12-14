import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  List<Product> _related = [];
  bool _loading = true;
  String? _error;
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final product = await ApiService.fetchProduct(widget.productId);
      List<Product> related = [];
      try {
        final all = await ApiService.fetchProducts(category: product.category);
        related = all.where((p) => p.id != product.id).take(4).toList();
        if (related.isEmpty) {
          final allProducts = await ApiService.fetchProducts();
          related = allProducts.where((p) => p.id != product.id).take(4).toList();
        }
      } catch (_) {
        // Related products are a nice-to-have.
      }
      if (mounted) {
        setState(() {
          _product = product;
          _related = related;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _addToCart({bool goCheckout = false}) {
    final product = _product;
    if (product == null) return;
    context.read<CartProvider>().add(product, quantity: _qty);
    if (goCheckout) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutScreen()));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null || _product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 40, color: AppColors.danger),
                const SizedBox(height: 12),
                Text(_error ?? 'Product not found', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _load, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      );
    }

    final product = _product!;
    final discount = product.discountPercent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            tooltip: 'Enquire on WhatsApp',
            onPressed: () => Ui.openWhatsApp(
              text: "Hi SSS Trading! I'm interested in \"${product.name}\" (${Ui.rupees(product.price)}).",
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // ---------- Gallery ----------
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    ApiService.imageUrl(product.imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.goldContainer,
                      child: const Icon(Icons.image_outlined, size: 56, color: AppColors.gold),
                    ),
                  ),
                  if (discount > 0)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _Tag('$discount% OFF', AppColors.successContainer, AppColors.onSuccessContainer),
                    ),
                  if (product.isBridalPick)
                    Positioned(
                      top: discount > 0 ? 44 : 12,
                      left: 12,
                      child: const _Tag('Bridal Pick', AppColors.goldLight, Color(0xFF2C1700)),
                    ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: _Tag('Ready Stock', AppColors.card, AppColors.primary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Title & rating ----------
          Text(product.category, style: theme.textTheme.labelSmall?.copyWith(color: AppColors.primary)),
          const SizedBox(height: 4),
          Text(product.name, style: theme.textTheme.headlineMedium?.copyWith(fontSize: 24, height: 1.25)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star, size: 16, color: AppColors.gold),
              const SizedBox(width: 4),
              Text('4.9 (128 reviews) • 240+ sold',
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 14),

          // ---------- Price ----------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.goldLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Ui.rupees(product.price),
                        style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.primary, fontSize: 30)),
                    if (product.originalPrice != null) ...[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          Ui.rupees(product.originalPrice!),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: AppColors.inkVariant,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (discount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.successContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Save ${Ui.rupees(product.originalPrice! - product.price)}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onSuccessContainer),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.verified, size: 15, color: AppColors.gold),
                    const SizedBox(width: 6),
                    Text('Direct Manufacturer Price', style: theme.textTheme.labelSmall?.copyWith(color: AppColors.inkVariant)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Craft chips ----------
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (product.zariType != null && product.zariType!.isNotEmpty) _InfoChip(product.zariType!),
              const _InfoChip('3D Embossed Body'),
              const _InfoChip('Samuthrika / Vasthrakala'),
              if ((product.subcategory ?? '').isNotEmpty) _InfoChip(product.subcategory!),
            ],
          ),
          const SizedBox(height: 16),

          // ---------- Quantity + actions ----------
          Row(
            children: [
              Text('Quantity', style: theme.textTheme.titleSmall),
              const Spacer(),
              _QtyStepper(
                qty: _qty,
                onChanged: (v) => setState(() => _qty = v.clamp(1, 20)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _addToCart(),
            icon: const Icon(Icons.shopping_bag_outlined, size: 18),
            label: Text('Add to Cart  •  ${Ui.rupees(product.price * _qty)}'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _addToCart(goCheckout: true),
            icon: const Icon(Icons.flash_on, size: 18),
            label: const Text('Buy Now'),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.success,
                side: const BorderSide(color: AppColors.success),
              ),
              onPressed: () => Ui.openWhatsApp(
                text: "Hi SSS Trading! I'm interested in \"${product.name}\" (${Ui.rupees(product.price)}).",
              ),
              icon: const Icon(Icons.chat, size: 18),
              label: const Text('Chat to Enquire'),
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Trust row ----------
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.goldContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.goldLight),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                _MiniTrust(Icons.local_shipping, 'Ships in\n24 hrs'),
                _MiniTrust(Icons.keyboard_return, 'Easy 7-day\nreturns'),
                _MiniTrust(Icons.lock, 'Secure\npayment'),
                _MiniTrust(Icons.card_giftcard, 'Gift wrap\n+₹30'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Accordions ----------
          Card(
            child: Column(
              children: [
                ExpansionTile(
                  title: const Text('Description'),
                  initiallyExpanded: true,
                  iconColor: AppColors.primary,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        product.description.isNotEmpty
                            ? product.description
                            : 'Premium ${product.category} from the SSS Trading direct manufacturer collection.',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
                ExpansionTile(
                  title: const Text('Fabric & Care'),
                  iconColor: AppColors.primary,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Soft silk with copper jari weaving. Dry clean only. Store folded in muslin cloth, '
                        'away from direct sunlight.',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
                ExpansionTile(
                  title: const Text('Shipping & Returns'),
                  iconColor: AppColors.primary,
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Ready stock — dispatched within 24 hours. Free shipping across India. '
                        'Easy 7-day returns on unworn sarees with tags.',
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Related ----------
          if (_related.isNotEmpty) ...[
            Text('You may also like', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: _related.length,
              itemBuilder: (_, i) => ProductCard(product: _related[i]),
            ),
          ],
          const SizedBox(height: 90),
        ],
      ),

      // ---------- Sticky buy bar ----------
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.outline)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Total', style: theme.textTheme.bodySmall),
                    Text(
                      Ui.rupees(product.price * _qty),
                      style: theme.textTheme.titleLarge?.copyWith(color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => _addToCart(),
                  child: const Text('Add to Cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  const _Tag(this.text, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String text;
  const _InfoChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.goldLight),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.ink)),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  const _QtyStepper({required this.qty, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Btn(icon: Icons.remove, onTap: () => onChanged(qty - 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          _Btn(icon: Icons.add, onTap: () => onChanged(qty + 1)),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _Btn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, size: 16, color: AppColors.primary),
      ),
    );
  }
}

class _MiniTrust extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MiniTrust(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(height: 6),
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.ink)),
      ],
    );
  }
}
