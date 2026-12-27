import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/shipment_provider.dart';
import '../core/rules.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShipmentProvider>();
    final shipments = provider.myShipments;

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,

        title: const Column(
          children: [
            Text(
              'КАРГО',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'Ачаа тээвэр',
              style: TextStyle(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              onPressed: () => context.push('/profile'),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xff172B4D),
              ),
              icon: const Icon(Icons.person_outline_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Нийт төлбөр
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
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
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Нийт төлбөр',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.blueGrey,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            '${provider.totalPayment} ₮',
                            style: const TextStyle(
                              fontSize: 29,
                              fontWeight: FontWeight.bold,
                              color: Color(0xff172B4D),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Нийт ${provider.pendingCount} ачаа хүлээгдэж байна',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.inventory_2_rounded,
                      size: 55,
                      color: Color(0xff1976D2),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              const Text(
                'Миний ачаа',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              // Ачааны жагсаалт
              Expanded(
                child: shipments.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 65,
                              color: Colors.blueGrey,
                            ),

                            SizedBox(height: 15),

                            Text(
                              'Бүртгэлтэй ачаа байхгүй байна',
                              style: TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: shipments.length,
                        itemBuilder: (context, index) {
                          final item = shipments[index];

                          return Card(
                            color: Colors.white,
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),

                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),

                              onTap: () {
                                context.push('/shipment/${item.id}');
                              },

                              title: Text(
                                item.code,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 5),

                                  Text(
                                    item.description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 8),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xffE1EBFA),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      item.stage.label,
                                      style: const TextStyle(
                                        color: Color(0xff193B68),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              trailing: Text(
                                item.weight == null
                                    ? '—'
                                    : '${price(item.weight!)} ₮',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Container(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: FilledButton.icon(
              onPressed: () {
                context.push('/add-shipment');
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'Ачаа нэмэх',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xff172B4D),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
