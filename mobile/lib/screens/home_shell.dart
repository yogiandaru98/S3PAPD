import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/providers.dart';
import '../providers/providers_admin.dart';
import '../providers/providers_ringkasan.dart';
import '../providers/providers_server_permintaan.dart';
import 'admin_data_screen.dart';
import 'dashboard_screen.dart';
import 'list_screen.dart';
import 'settings_screen.dart';

/// Kerangka utama setelah login: ringkasan, permintaan, dan akun.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _bukaPermintaan(String status) {
    context.read<PermintaanProvider>().refresh(status: status);
    setState(() => _index = 1);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final admin = auth.user?.isAdmin ?? false;
    final tabs = <Widget>[
      DashboardScreen(onOpenPermintaan: _bukaPermintaan),
      const PermintaanListScreen(),
      if (admin) const AdminDataScreen(),
      const ServerSettingsScreen(embedded: true),
    ];
    final index = _index.clamp(0, tabs.length - 1);

    return Scaffold(
      body: IndexedStack(index: index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
          if (value == 0) {
            context.read<RingkasanProvider>().load();
          } else if (value == 1) {
            context.read<PermintaanProvider>().refresh();
          } else if (value == 2 && admin) {
            context.read<PenggunaProvider>().refresh();
            context.read<PerangkatDaerahProvider>().refresh();
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Ringkasan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inbox_outlined),
            selectedIcon: Icon(Icons.inbox_rounded),
            label: 'Permintaan',
          ),
          if (admin)
            const NavigationDestination(
              icon: Icon(Icons.folder_shared_outlined),
              selectedIcon: Icon(Icons.folder_shared_rounded),
              label: 'Data',
            ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
