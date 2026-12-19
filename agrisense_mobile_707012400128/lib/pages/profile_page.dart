import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/app_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppCubit>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text('${app.user?['name'] ?? '-'}'),
            subtitle: Text(
              '${app.user?['email'] ?? '-'}\nRole: ${app.user?['role'] ?? 'petani'}',
            ),
            isThreeLine: true,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.sync),
          title: const Text('Sinkronisasi sekarang'),
          subtitle: Text('Terakhir: ${app.lastSync}'),
          onTap: () => app.refresh(),
        ),
        ListTile(
          leading: Icon(app.darkMode ? Icons.light_mode : Icons.dark_mode),
          title: Text(app.darkMode ? 'Mode terang' : 'Mode gelap'),
          onTap: app.toggleTheme,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            await app.logout();
            if (context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Berhasil logout.')));
            }
          },
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
        ),
      ],
    );
  }
}
