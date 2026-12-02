import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/status_badge.dart';
import 'dashboard/dashboard_screen.dart';
import 'kartu_keluarga/kartu_keluarga_list_screen.dart';
import 'warga/warga_list_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static const _titles = [
    'Dashboard',
    'Kartu Keluarga',
    'Data Warga',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DashboardProvider>().fetchSummary();
      context.read<KartuKeluargaProvider>().fetchList();
      context.read<WargaProvider>().fetchList();
    });
  }

  Future<void> _handleLogout() async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Keluar dari Aplikasi',
      message: 'Apakah Anda yakin ingin keluar dari sesi pengguna saat ini?',
      confirmLabel: 'Keluar',
      isDestructive: true,
    );

    if (!confirmed || !mounted) return;

    final auth = context.read<AuthProvider>();
    final dashboard = context.read<DashboardProvider>();
    final kk = context.read<KartuKeluargaProvider>();
    final warga = context.read<WargaProvider>();

    await auth.logout();
    dashboard.reset();
    kk.reset();
    warga.reset();
  }

  void _selectTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      context.read<DashboardProvider>().fetchSummary(silent: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_titles[_selectedIndex]),
            if (user != null)
              Text(
                user.name,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
              ),
          ],
        ),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(child: StatusBadge.role(user.role)),
            ),
          IconButton(
            onPressed: auth.isSubmitting ? null : _handleLogout,
            tooltip: 'Keluar',
            icon: const Icon(
              Icons.logout_outlined,
              size: 21,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardScreen(
            onNavigateToWarga: () => _selectTab(2),
          ),
          const KartuKeluargaListScreen(),
          const WargaListScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.home_work_outlined),
              selectedIcon: Icon(Icons.home_work),
              label: 'Kartu Keluarga',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'Warga',
            ),
          ],
        ),
      ),
    );
  }
}
