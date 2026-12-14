import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Hero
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
                  decoration: BoxDecoration(color: AppColors.goldLight, borderRadius: BorderRadius.circular(999)),
                  child: const Text('Since day one',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF2C1700))),
                ),
                const SizedBox(height: 12),
                Text('Direct from the Manufacturer',
                    style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white, height: 1.2)),
                const SizedBox(height: 8),
                Text(
                  'SSS Trading cuts out every middleman so elite bridal sarees reach you at '
                  '₹1,649 — while the market price is ₹6,000+.',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.goldLight, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Price comparison
          Row(
            children: [
              Expanded(
                child: _PriceCard(
                  label: 'Market Price',
                  value: '₹6,000+',
                  sub: 'via distributors',
                  bg: AppColors.surfaceContainerLow,
                  fg: AppColors.inkVariant,
                  strike: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PriceCard(
                  label: 'Our Price',
                  value: '₹1,649',
                  sub: 'direct manufacturer',
                  bg: AppColors.goldContainer,
                  fg: AppColors.primary,
                  strike: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Craft story
          Text('The Craft Behind Every Saree', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          const _CraftCard(
            icon: Icons.auto_awesome,
            title: 'Real 3D Embossed Body',
            text: 'A signature raised weave that gives every drape depth you can feel — '
                'not a printed imitation.',
          ),
          const SizedBox(height: 12),
          const _CraftCard(
            icon: Icons.auto_stories,
            title: 'Samuthrika / Vasthrakala Style',
            text: 'Authentic wedding-style weaving trusted by families across South India '
                'for generations.',
          ),
          const SizedBox(height: 12),
          const _CraftCard(
            icon: Icons.workspace_premium,
            title: 'Copper Jari • 110 Karizma',
            text: 'Rich copper zari wound with 110 Karizma precision for a lustre that '
                'holds through every celebration.',
          ),
          const SizedBox(height: 20),

          // Stats
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primaryDeep,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold),
            ),
            child: Row(
              children: const [
                _Stat('1000+', 'Happy\nCustomers'),
                _Stat('60+', 'Saree\nDesigns'),
                _Stat('4', 'Product\nCategories'),
                _Stat('7-Day', 'Easy\nReturns'),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Mission
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Our Promise', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(
                    'Every saree leaves our unit ready-stock, quality-checked and packed within '
                    '24 hours. What you see in the photos is exactly what arrives at your door — '
                    'or your money back within 7 days, no questions asked.',
                    style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Testimonials
          Text('Loved by Customers', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          const _Quote(
            name: 'Priya S. • Chennai',
            text: 'Amazing quality bridal saree! The 3D embossed body is stunning and the '
                'copper zari work is beautiful.',
          ),
          const SizedBox(height: 10),
          const _Quote(
            name: 'Anitha K. • Coimbatore',
            text: 'Best online saree shopping experience. The saree looked exactly like the '
                'photos — fast delivery at wholesale price.',
          ),
          const SizedBox(height: 20),

          // CTA
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Ui.openWhatsApp(),
                  icon: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp Us'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.storefront, size: 18),
                  label: const Text('Shop Now'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final Color bg;
  final Color fg;
  final bool strike;
  const _PriceCard({
    required this.label,
    required this.value,
    required this.sub,
    required this.bg,
    required this.fg,
    required this.strike,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: strike ? AppColors.outline : AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.inkVariant)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: fg,
              decoration: strike ? TextDecoration.lineThrough : null,
            ),
          ),
          Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.inkVariant)),
        ],
      ),
    );
  }
}

class _CraftCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _CraftCard({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: AppColors.goldContainer,
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
                ],
              ),
            ),
          ],
        ),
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
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.goldLight, fontSize: 10, height: 1.3)),
        ],
      ),
    );
  }
}

class _Quote extends StatelessWidget {
  final String name;
  final String text;
  const _Quote({required this.name, required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(
                5,
                (_) => const Icon(Icons.star, size: 15, color: AppColors.gold),
              ),
            ),
            const SizedBox(height: 10),
            Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
            const SizedBox(height: 8),
            Text(name,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }
}
