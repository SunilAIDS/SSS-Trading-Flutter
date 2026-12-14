import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _products = [];
  List<String> _categories = [];
  String _category = '';
  String _search = '';
  bool _loading = true;
  String? _error;

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final cats = await ApiService.fetchCategories();
    if (mounted) setState(() => _categories = cats);
  }

  Future<void> _loadProducts() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final products = await ApiService.fetchProducts(category: _category, search: _search);
      if (mounted) setState(() => _products = products);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applySearch(String value) {
    _search = value.trim();
    _loadProducts();
  }

  void _selectCategory(String c) {
    setState(() => _category = c);
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        await Future.wait([_loadCategories(), _loadProducts()]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // ---------- Search ----------
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: _applySearch,
            decoration: InputDecoration(
              hintText: 'Search bridal sarees...',
              prefixIcon: const Icon(Icons.search, color: AppColors.inkVariant),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _applySearch('');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Hero ----------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primaryDeep, AppColors.primary],
              ),
              border: Border.all(color: AppColors.gold),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.goldLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Premium Fashion Store',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2C1700)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'SSS Trading\nPremium Fashion Collection',
                  style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, height: 1.2),
                ),
                const SizedBox(height: 8),
                Text(
                  'Elite Bridal Pick sarees with real 3D embossed body, Samuthrika/Vasthrakala '
                  'wedding style and copper jari weaving — at direct manufacturer prices.',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.goldLight, height: 1.5),
                ),
                const SizedBox(height: 16),
                Row(
                  children: const [
                    _Stat('60+', 'Designs'),
                    _Stat('4', 'Categories'),
                    _Stat('1000+', 'Customers'),
                    _Stat('₹1649', 'Starting'),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _Feature(Icons.auto_awesome, '3D Embossed Body'),
                    _Feature(Icons.local_shipping, 'Ready Stock'),
                    _Feature(Icons.verified, 'Direct Manufacturer'),
                    _Feature(Icons.redeem, 'Gift Packing ₹30'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Categories ----------
          if (_categories.isNotEmpty) ...[
            Text('Shop by Category', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _CategoryChip(
                    label: 'All',
                    selected: _category.isEmpty,
                    onTap: () => _selectCategory(''),
                  ),
                  ..._categories.map(
                    (c) => _CategoryChip(
                      label: c,
                      selected: _category == c,
                      onTap: () => _selectCategory(c),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // ---------- Product grid ----------
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Trending Bridal Picks', style: theme.textTheme.headlineSmall),
              if (!_loading && _error == null)
                Text('${_products.length} designs', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Manufacturer-direct bridal sarees with 3D embossed body & 110 Karizma copper jari',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),

          if (_loading)
            const _GridSkeleton()
          else if (_error != null)
            _ErrorBox(message: _error!, onRetry: _loadProducts)
          else if (_products.isEmpty)
            _EmptyBox(
              onClear: () {
                _searchController.clear();
                setState(() {
                  _search = '';
                  _category = '';
                });
                _loadProducts();
              },
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: _products.length,
              itemBuilder: (_, i) => ProductCard(product: _products[i]),
            ),
          const SizedBox(height: 24),

          // ---------- Trust strip ----------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.goldContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.goldLight),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                _Trust(Icons.local_shipping, 'Free\nShipping'),
                _Trust(Icons.keyboard_return, '7-Day\nReturns'),
                _Trust(Icons.lock, 'Secure\nPayment'),
                _Trust(Icons.payments, 'Cash on\nDelivery'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ---------- Testimonial ----------
          Text('Loved by 1000+ Customers', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          const _Testimonial(
            name: 'Priya S.',
            location: 'Chennai',
            text: 'Amazing quality bridal saree! The 3D embossed body is stunning and the copper zari '
                'work is beautiful. Everyone at the wedding loved it!',
          ),
          const SizedBox(height: 12),
          const _Testimonial(
            name: 'Lakshmi R.',
            location: 'Bangalore',
            text: 'Got the Elite Bridal Pick for my daughter\'s wedding. Authentic Samuthrika style and '
                'outstanding quality at direct manufacturer price!',
          ),
          const SizedBox(height: 24),

          // ---------- CTA ----------
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primaryDeep,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold),
            ),
            child: Column(
              children: [
                Text('Ready Stock — Order Now!',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                const SizedBox(height: 6),
                Text('Gift packing available (+₹30) • Ships within 24 hours',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.goldLight)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold),
                        onPressed: () => Ui.openWhatsApp(text: 'Hi SSS Trading! I want to place an order.'),
                        child: const Text('Order on WhatsApp', style: TextStyle(color: Color(0xFF2C1700))),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.gold),
                        ),
                        onPressed: () => Ui.callStore(),
                        child: const Text('Call Now'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          Text(label,
              style: const TextStyle(color: AppColors.goldLight, fontSize: 10),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Feature(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.goldLight),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontSize: 11, color: Colors.white)),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.card,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? AppColors.primary : AppColors.outline),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _Trust extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Trust(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 22),
        const SizedBox(height: 6),
        Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.ink)),
      ],
    );
  }
}

class _Testimonial extends StatelessWidget {
  final String name;
  final String location;
  final String text;
  const _Testimonial({required this.name, required this.location, required this.text});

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
                const Icon(Icons.star, size: 15, color: AppColors.gold),
                const Icon(Icons.star, size: 15, color: AppColors.gold),
                const Icon(Icons.star, size: 15, color: AppColors.gold),
                const Icon(Icons.star, size: 15, color: AppColors.gold),
                const Icon(Icons.star, size: 15, color: AppColors.gold),
                const Spacer(),
                CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.goldContainer,
                  child: Text(name[0],
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
            const SizedBox(height: 8),
            Text('$name • $location',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: 4,
      itemBuilder: (_, _) => Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Container(width: double.infinity, color: AppColors.surfaceContainerLow)),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 12, width: 80, color: AppColors.surfaceContainerLow),
                  const SizedBox(height: 8),
                  Container(height: 14, width: double.infinity, color: AppColors.surfaceContainerLow),
                  const SizedBox(height: 8),
                  Container(height: 16, width: 60, color: AppColors.surfaceContainerLow),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorBox({required this.message, required this.onRetry});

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
          const Icon(Icons.cloud_off, color: AppColors.danger, size: 36),
          const SizedBox(height: 10),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(minimumSize: const Size(160, 44)),
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final VoidCallback onClear;
  const _EmptyBox({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off, color: AppColors.inkVariant, size: 36),
          const SizedBox(height: 10),
          Text('No sarees match your search', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Text('Try a different style or clear the filters',
              style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
            onPressed: onClear,
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
