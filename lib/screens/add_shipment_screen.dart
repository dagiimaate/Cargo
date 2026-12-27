import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../models/shipment.dart';
import '../providers/shipment_provider.dart';

class AddShipmentScreen extends StatefulWidget {
  final Shipment? shipment;

  const AddShipmentScreen({super.key, this.shipment});

  @override
  State<AddShipmentScreen> createState() => _AddShipmentScreenState();
}

class _AddShipmentScreenState extends State<AddShipmentScreen> {
  final code = TextEditingController();
  final description = TextEditingController();

  bool loading = false;
  bool get isEditing => widget.shipment != null;

  // Трак код үүсгэх
  String generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();

    final suffix = List.generate(
      6,
      (_) => chars[random.nextInt(chars.length)],
    ).join();

    return 'MN${DateTime.now().year}$suffix';
  }

  @override
  void initState() {
    super.initState();

    code.text = widget.shipment?.code ?? generateCode();
    description.text = widget.shipment?.description ?? '';
  }

  @override
  void dispose() {
    code.dispose();
    description.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // Нэмэх болон засах
  Future<void> save() async {
    if (loading) return;

    final provider = context.read<ShipmentProvider>();

    FocusScope.of(context).unfocus();

    setState(() => loading = true);

    String? error;

    if (isEditing) {
      error = await provider.updateShipment(
        widget.shipment!.id,
        code.text.trim(),
        description.text.trim(),
      );
    } else {
      error = await provider.addShipment(
        code.text.trim(),
        description.text.trim(),
      );
    }

    if (!mounted) return;

    setState(() => loading = false);

    if (error != null) {
      message(error);
      return;
    }

    message(
      isEditing ? 'Ачааны мэдээлэл шинэчлэгдлээ' : 'Ачаа амжилттай бүртгэгдлээ',
    );

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  } // Цагаан карт

  Widget buildCard(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.only(bottom: 18),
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
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffEAF2FF),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          isEditing ? 'Ачаа засах' : 'Ачаа бүртгүүлэх',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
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

        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Мэдээлэл'),
                  content: const Text(
                    'Трак код нь 8-20 тэмдэгттэй, латин үсэг '
                    'болон тооноос бүрдэнэ. Трак код давхардахгүй.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      child: const Text('Ойлголоо'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            // Трак код
            buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Трак код',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: code,
                    textCapitalization: TextCapitalization.characters,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xff172B4D),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Трак код оруулах',
                      border: InputBorder.none,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.copy_outlined),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: code.text),
                          );

                          if (!mounted) return;
                          message('Трак код хууллаа');
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Барааны тайлбар
            buildCard(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Барааны тайлбар',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: description,
                    maxLines: 5,
                    decoration: InputDecoration(
                      hintText: 'Жишээ: Өвлийн куртка, гутал',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xffD7DFEA)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Барааны нэр, агуулгыг тодорхой бичнэ үү',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ],
              ),
            ),

            // Ачааны төлөв
            buildCard(
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Эхлэх төлөв',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xffE1EBFA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      Stage.registered.label,
                      style: const TextStyle(
                        color: Color(0xff193B68),
                        fontSize: 13,
                      ),
                    ),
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
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/');
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                    ),
                    child: const Text('Цуцлах'),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: FilledButton(
                    onPressed: loading ? null : save,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xff172B4D),
                      minimumSize: const Size(0, 50),
                    ),
                    child: Text(loading ? 'Хадгалж байна...' : 'Хадгалах'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
