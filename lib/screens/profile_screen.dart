import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/shop_data.dart';
import '../widgets/messages.dart';
import 'edit_profile_screen.dart';
import 'favorites_screen.dart';

class ProfileScreen extends StatelessWidget {
  final AppUser user;
  final ShopData shop;
  final VoidCallback onChanged;
  final void Function(AppUser) onUserUpdated;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.shop,
    required this.onChanged,
    required this.onUserUpdated,
  });

  Future<void> _openFavorites(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FavoritesScreen(shop: shop)),
    );
    onChanged();
  }

  Future<void> _editProfile(BuildContext context) async {
    final updated = await Navigator.push<AppUser>(
      context,
      MaterialPageRoute(builder: (context) => EditProfileScreen(user: user)),
    );
    if (updated != null) onUserUpdated(updated);
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await askToConfirm(
      context,
      title: 'Log out?',
      message: 'Your cart and orders stay saved on this phone.',
      confirmText: 'Log out',
    );
    if (!confirmed) return;
    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppTheme.primaryColor,
            child: Text(
              user.name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white, fontSize: 36),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            '${user.email}\n${user.phone}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.greyText, height: 1.5),
          ),
          const SizedBox(height: 24),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: const Text('My favorites'),
                  subtitle: Text('${shop.favorites.length} saved'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openFavorites(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit profile'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _editProfile(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About FreshCart'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'FreshCart',
                    applicationVersion: 'Version 1.0.0',
                    children: const [
                      Text(
                        'Online supermarket app by Team 3:2AM for the course '
                        'Prof. Training In Mobile App Programming (CIT3200).',
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppTheme.errorColor),
                  title: const Text(
                    'Log out',
                    style: TextStyle(color: AppTheme.errorColor),
                  ),
                  onTap: () => _logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
