import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../models/shipment.dart';
import '../providers/shipment_provider.dart';
import '../core/rules.dart';
import '../widgets/shipment_timeline.dart';
import '../widgets/shipment_info_card.dart';

class AdminShipmentScreen extends StatefulWidget {
  final String id;

  const AdminShipmentScreen({super.key, required this.id});

  @override
  State<AdminShipmentScreen> createState() => _AdminShipmentScreenState();
}

class _AdminShipmentScreenState extends State<AdminShipmentScreen> {
  final weight = TextEditingController();

  bool loading = false;

  @override
  void dispose() {
    weight.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> saveWeight(Shipment item) async {
    if (loading) return;

    final kg = double.tryParse(weight.text.trim().replaceAll(',', '.'));

    if (kg == null || !validWeight(kg)) {
      message('Жин 0-ээс их, 1000 кг хүртэл байна');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => loading = true);

    final error = await context.read<ShipmentProvider>().change(item, kg: kg);

    if (!mounted) return;

    setState(() {
      loading = false;

      if (error == null) {
        weight.clear();
      }
    });

    message(error ?? 'Жин амжилттай хадгалагдлаа');
  }

  Future<void> nextStage(Shipment item) async {
    if (loading || item.stage == Stage.delivered) return;

    final next = Stage.values[item.stage.index + 1];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Төлөв өөрчлөх'),
        content: Text(
          '${item.stage.label} → ${next.label}\n\n'
          'Та төлөв шилжүүлэхдээ итгэлтэй байна уу?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Цуцлах'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xff172B4D),
            ),
            child: const Text('Шилжүүлэх'),
          ),
        ],
      ),
    );

    if (!mounted || confirm != true) return;

    setState(() => loading = true);

    final error = await context.read<ShipmentProvider>().change(item);

    if (!mounted) return;

    setState(() => loading = false);

    message(error ?? 'Төлөв амжилттай шинэчлэгдлээ');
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

    final item = provider.getById(widget.id);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ачааны мэдээлэл')),
        body: Center(
          child: provider.loading
              ? const CircularProgressIndicator()
              : Text(provider.error ?? 'Ачаа олдсонгүй'),
        ),
      );
    }

    final kg = double.tryParse(weight.text.trim().replaceAll(',', '.'));

    final canWeigh = item.stage == Stage.warehouse;

    final delivered = item.stage == Stage.delivered;

    final canAdvance =
        !delivered &&
        (!canWeigh || (item.weight != null && weight.text.trim().isEmpty));

    final next = delivered ? null : Stage.values[item.stage.index + 1];

    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          'Ачааны мэдээлэл',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/admin');
            }
          },
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            ShipmentInfoCard(item: item, isAdmin: true),

            buildCard(ShipmentTimeline(item: item)),

            if (canWeigh)
              if (canWeigh)
                buildCard(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: weight,
                        enabled: !loading,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {});
                        },
                        decoration: InputDecoration(
                          hintText: 'Ачааны жин оруулах',
                          hintStyle: const TextStyle(
                            fontSize: 14,
                            color: Colors.blueGrey,
                          ),
                          prefixIcon: const Icon(Icons.scale_outlined),
                          suffixText: 'кг',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xffD7DFEA),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      if (kg != null && validWeight(kg))
                        infoRow('Тооцоолсон үнэ', '${price(kg)} ₮'),

                      const SizedBox(height: 12),

                      FilledButton(
                        onPressed: loading ? null : () => saveWeight(item),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xff193B68),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Жин хадгалах',
                          style: TextStyle(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),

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

      bottomNavigationBar: Container(
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: delivered
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),

                      SizedBox(width: 10),

                      Text(
                        'Ачаа олгогдсон',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  )
                : FilledButton(
                    onPressed: loading || !canAdvance
                        ? null
                        : () => nextStage(item),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xff172B4D),
                      minimumSize: const Size.fromHeight(58),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : canAdvance
                        ? Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.stage.label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),

                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Icon(
                                  Icons.trending_flat_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),

                              Expanded(
                                child: Text(
                                  next!.label,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'Эхлээд жин хадгална уу',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
          ),
        ),
      ),
    );
  }
}
