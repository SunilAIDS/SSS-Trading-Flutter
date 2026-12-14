import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';
import 'cart_screen.dart';
import 'contact_screen.dart';
import 'home_screen.dart';
import 'order_tracking_screen.dart';

/// App chrome: gold announcement strip + bottom navigation.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _index = 0;

  /// Jump to a tab (0 Home, 1 Track, 2 Cart, 3 More) from descendant screens.
  void goToTab(int index) {
    setState(() => _index = index);
  }

  static const _pages = [
    HomeScreen(),
    OrderTrackingScreen(),
    CartScreen(),
    MoreScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartProvider>().count;

    return Scaffold(
      body: Column(
        children: [
          const _AnnouncementBar(),
          Expanded(child: IndexedStack(index: _index, children: _pages)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Ui.openWhatsApp(),
        backgroundColor: AppColors.success,
        foregroundColor: Colors.black,
        tooltip: 'Chat on WhatsApp',
        child: const Icon(Icons.chat),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Track'),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    );
  }
}

class _AnnouncementBar extends StatelessWidget {
  const _AnnouncementBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.goldLight,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: const [
              Icon(Icons.verified, size: 14, color: AppColors.ink),
              SizedBox(width: 6),
              _Text('Direct Manufacturer Price ₹1,649+ | Market Price ₹6,000+'),
              SizedBox(width: 16),
              Icon(Icons.redeem, size: 14, color: AppColors.ink),
              SizedBox(width: 6),
              _Text('Gift Packing (+₹30)'),
              SizedBox(width: 16),
              Icon(Icons.call, size: 14, color: AppColors.ink),
              SizedBox(width: 6),
              _Text('9942272799'),
              SizedBox(width: 16),
              _Text('Ready Stock — Order Now!'),
            ],
          ),
        ),
      ),
    );
  }
}

class _Text extends StatelessWidget {
  final String text;
  const _Text(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        letterSpacing: 0.3,
      ),
    );
  }
}

/// "More" tab: About, Contact and quick actions.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SSS Trading', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'Direct-from-manufacturer Indian bridal sarees and couple combos. '
                  'Signature 3D embossed Samuthrika & Vasthrakala weaves with 110 Karizma copper jari.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text('+91 9942272799  •  Tamil Nadu, India',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _Tile(
          icon: Icons.info_outline,
          title: 'About Us',
          subtitle: 'Our manufacturer-direct story',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
        ),
        _Tile(
          icon: Icons.mail_outline,
          title: 'Contact & FAQ',
          subtitle: 'Enquiry form, WhatsApp and phone',
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContactScreen())),
        ),
        _Tile(
          icon: Icons.inventory_2_outlined,
          title: 'Track Order',
          subtitle: 'Live shipping timeline',
          onTap: () => setStatelessTrack(context),
        ),
        _Tile(
          icon: Icons.chat,
          title: 'WhatsApp Us',
          subtitle: 'Chat with the store on 9942272799',
          onTap: () => Ui.openWhatsApp(),
        ),
        _Tile(
          icon: Icons.call,
          title: 'Call the Store',
          subtitle: '+91 9942272799',
          onTap: () => Ui.callStore(),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            '© 2026 SSS Trading • Direct Manufacturer Store',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  // Switch to the Track tab when requested from the More screen.
  static void setStatelessTrack(BuildContext context) {
    final shell = context.findAncestorStateOfType<MainShellState>();
    shell?.goToTab(1);
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.goldContainer,
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        trailing: const Icon(Icons.chevron_right, color: AppColors.inkVariant),
      ),
    );
  }
}
