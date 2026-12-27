import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/shipment_provider.dart';
import '../core/rules.dart';
import '../widgets/shipment_timeline.dart';
import '../widgets/shipment_info_card.dart';

class ShipmentDetailScreen extends StatelessWidget {
  final String id;

  const ShipmentDetailScreen({super.key, required this.id});

  Future<void> deleteShipment(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Ачаа устгах'),
        content: const Text('Та энэ ачааг устгахдаа итгэлтэй байна уу?'),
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
            child: const Text('Устгах', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (!context.mounted || confirm != true) return;

    final error = await context.read<ShipmentProvider>().deleteShipment(id);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Ачаа устгагдлаа'),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (error == null) {
      context.go('/');
    }
  }

  Widget buildCard(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 18),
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
      child: child,
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 15))),
          Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShipmentProvider>();

    final item = provider.getById(id);

    if (item == null) {
      return Scaffold(
        backgroundColor: const Color(0xffEAF2FF),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('Ачааны дэлгэрэнгүй'),
        ),
        body: Center(
          child: provider.loading
              ? const CircularProgressIndicator()
              : Text(provider.error ?? 'Ачаа олдсонгүй'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Ачааны дэлгэрэнгүй',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ShipmentInfoCard(item: item),

            buildCard(ShipmentTimeline(item: item)),

            buildCard(
              Column(
                children: [
                  infoRow(
                    'Ачааны жин',
                    item.weight == null ? 'Жинлээгүй' : '${item.weight} кг',
                  ),

                  infoRow('1 кг-ын үнэ', '$rate ₮'),

                  infoRow('Доод төлбөр', '3000 ₮'),

                  const Divider(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Төлөх дүн',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        item.weight == null ? '—' : '${price(item.weight!)} ₮',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff172B4D),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: item.canEdit
          ? Container(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            deleteShipment(context);
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text(
                            'Устгах',
                            style: TextStyle(fontSize: 15),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xffD64545),
                            minimumSize: const Size(0, 50),
                            side: const BorderSide(color: Color(0xffD64545)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 14),

                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            context.push('/edit-shipment/${item.id}');
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text(
                            'Засах',
                            style: TextStyle(fontSize: 15),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xff172B4D),
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
