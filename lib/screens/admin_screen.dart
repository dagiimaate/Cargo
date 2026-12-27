import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/shipment.dart';
import '../providers/shipment_provider.dart';
import '../core/rules.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  String search = '';
  Stage? selectedStage;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShipmentProvider>();

    final all = provider.allShipments;

    final searched = all.where((item) {
      return item.code.contains(search.toUpperCase()) ||
          item.ownerPhone.contains(search);
    }).toList();

    final filtered = searched.where((item) {
      return selectedStage == null || item.stage == selectedStage;
    }).toList();

    final delivered = all.where((item) => item.stage == Stage.delivered).length;

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'КАРГО АДМИН',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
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
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                onChanged: (value) {
                  setState(() {
                    search = value.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Трак код, утасны дугаараар хайх',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: Colors.blueGrey,
                  ),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: Text('Бүгд (${searched.length})'),
                      selected: selectedStage == null,
                      showCheckmark: false,
                      selectedColor: const Color(0xff172B4D),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selectedStage == null
                            ? Colors.white
                            : const Color(0xff172B4D),
                      ),
                      onSelected: (_) {
                        setState(() {
                          selectedStage = null;
                        });
                      },
                    ),

                    const SizedBox(width: 8),

                    ...Stage.values.map((stage) {
                      final count = searched
                          .where((item) => item.stage == stage)
                          .length;

                      final selected = selectedStage == stage;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${stage.label} ($count)'),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: const Color(0xff172B4D),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : const Color(0xff172B4D),
                          ),
                          onSelected: (_) {
                            setState(() {
                              selectedStage = selected ? null : stage;
                            });
                          },
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Ачааны жагсаалт',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 14),

              Expanded(
                child: provider.loading
                    ? const Center(child: CircularProgressIndicator())
                    : provider.error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(provider.error!),
                            TextButton(
                              onPressed: provider.retry,
                              child: const Text('Дахин оролдох'),
                            ),
                          ],
                        ),
                      )
                    : filtered.isEmpty
                    ? Center(
                        child: Text(
                          all.isEmpty
                              ? 'Ачаа байхгүй байна'
                              : 'Хайлттай тохирох ачаа алга',
                        ),
                      )
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];

                          return GestureDetector(
                            onTap: () {
                              context.push('/admin/shipment/${item.id}');
                            },

                            child: Container(
                              margin: const EdgeInsets.only(bottom: 14),
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x10000000),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.code,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xff172B4D),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    '${item.ownerName} • ${item.ownerPhone}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.blueGrey,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  Text(
                                    item.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 12),

                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xffE1EBFA),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          item.stage.label,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xff193B68),
                                          ),
                                        ),
                                      ),

                                      Text(
                                        item.weight == null
                                            ? 'Жинлээгүй'
                                            : '${item.weight} кг',
                                      ),

                                      Text(
                                        item.weight == null
                                            ? '—'
                                            : '${price(item.weight!)} ₮',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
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
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Нийт ачаа: ${all.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Олгосон: $delivered',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
