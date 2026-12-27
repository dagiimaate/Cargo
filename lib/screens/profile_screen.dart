import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/shipment_provider.dart';
import '../models/shipment.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Гарах үйлдлийг баталгаажуулах
  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Гарах'),
        content: const Text('Та системээс гарахдаа итгэлтэй байна уу?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Цуцлах'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Гарах', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (!context.mounted || confirm != true) return;

    context.read<AuthProvider>().logout();
  }

  // Мэдээллийн мөр
  Widget infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff193B68), size: 23),

          const SizedBox(width: 14),

          Expanded(child: Text(title, style: const TextStyle(fontSize: 15))),

          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ShipmentProvider>();

    final items = auth.isAdmin ? provider.allShipments : provider.myShipments;

    final delivered = items
        .where((item) => item.stage == Stage.delivered)
        .length;

    final pending = items.length - delivered;

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Миний профайл',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const SizedBox(height: 20),

            // Профайл зураг
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: const Color(0xff193B68),
                child: Icon(
                  auth.isAdmin
                      ? Icons.admin_panel_settings_outlined
                      : Icons.person_outline_rounded,
                  color: Colors.white,
                  size: 52,
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Нэр
            Center(
              child: Text(
                auth.name ?? 'Хэрэглэгч',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff172B4D),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Утас
            Center(
              child: Text(
                auth.phone ?? '',
                style: const TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ),

            const SizedBox(height: 12),

            if (auth.isAdmin) ...[
              const SizedBox(height: 12),

              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xffD6E5FB),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Админ',
                    style: TextStyle(
                      color: Color(0xff193B68),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 35),

            // Ачааны статистик
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  infoRow(
                    Icons.inventory_2_outlined,
                    'Нийт ачаа',
                    '${items.length}',
                  ),

                  const Divider(height: 1),

                  infoRow(
                    Icons.local_shipping_outlined,
                    'Хүлээгдэж буй',
                    '$pending',
                  ),

                  const Divider(height: 1),

                  infoRow(Icons.check_circle_outline, 'Олгосон', '$delivered'),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.manage_accounts_outlined,
                      color: Color(0xff193B68),
                    ),
                    title: const Text(
                      'Хувийн мэдээлэл засах',
                      style: TextStyle(fontSize: 15),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.blueGrey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                  ),

                  const Divider(height: 1, indent: 55, endIndent: 18),

                  ListTile(
                    leading: const Icon(
                      Icons.lock_outline_rounded,
                      color: Color(0xff193B68),
                    ),
                    title: const Text(
                      'Нууц үг солих',
                      style: TextStyle(fontSize: 15),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.blueGrey,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const EditProfileScreen(changePassword: true),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Гарах товч
            OutlinedButton.icon(
              onPressed: () => logout(context),
              icon: const Icon(Icons.logout, size: 20),
              label: const Text(
                'Системээс гарах',
                style: TextStyle(fontSize: 16),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xffD64545),
                minimumSize: const Size.fromHeight(52),
                side: const BorderSide(color: Color(0xffE8BABA)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
