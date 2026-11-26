import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _copyToken(BuildContext context) async {
    const secureStore = SecureStore();
    final token = await secureStore.readToken();

    if (!context.mounted) return;

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Token not found')));
      return;
    }

    await Clipboard.setData(ClipboardData(text: token));

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Token copied')));
  }

  Future<void> _openLink(BuildContext context, Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!context.mounted) return;

    if (!launched) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open this link')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final phoneDigits = user.phone.replaceAll(RegExp(r'[^0-9+]'), '');

    final website = user.website;
    final websiteUri = website == null
        ? null
        : Uri.tryParse(
            website.startsWith('http://') || website.startsWith('https://')
                ? website
                : 'https://$website',
          );

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ID: ${user.id}'),
          Text('Name: ${user.name}'),
          Text('Username: ${user.username}'),

          ListTile(
            title: const Text('Email'),
            subtitle: Text(user.email),
            onTap: () =>
                _openLink(context, Uri(scheme: 'mailto', path: user.email)),
          ),

          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Copy Token'),
              onTap: () => _copyToken(context),
            ),

          ListTile(
            title: const Text('Phone'),
            subtitle: Text(user.phone),
            onTap: phoneDigits.isEmpty
                ? null
                : () =>
                      _openLink(context, Uri(scheme: 'tel', path: phoneDigits)),
          ),

          ListTile(
            title: const Text('Website'),
            subtitle: Text(website ?? 'No website'),
            onTap: websiteUri == null
                ? null
                : () => _openLink(context, websiteUri),
          ),

          const Divider(),
          const Text('Address', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(user.address.street),
          Text(user.address.suite),
          Text(user.address.city),
          Text(user.address.zipcode),
          Text('Latitude: ${user.address.geo.lat}'),
          Text('Longitude: ${user.address.geo.lng}'),

          const Divider(),
          const Text('Company', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(user.company.name),
          Text(user.company.catchPhrase),
          Text(user.company.bs),
        ],
      ),
    );
  }
}
