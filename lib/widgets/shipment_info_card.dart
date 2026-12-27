import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/shipment.dart';

class ShipmentInfoCard extends StatefulWidget {
  final Shipment item;
  final bool isAdmin;

  const ShipmentInfoCard({super.key, required this.item, this.isAdmin = false});

  @override
  State<ShipmentInfoCard> createState() => _ShipmentInfoCardState();
}

class _ShipmentInfoCardState extends State<ShipmentInfoCard> {
  bool expanded = false;

  Future<void> copyCode() async {
    await Clipboard.setData(ClipboardData(text: widget.item.code));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Трак код хууллаа'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    const descriptionStyle = TextStyle(
      fontSize: 15,
      height: 1.5,
      color: Color(0xff52647A),
    );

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.code,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff172B4D),
                    letterSpacing: 0.5,
                  ),
                ),
              ),

              IconButton(
                onPressed: copyCode,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xffEAF2FF),
                  foregroundColor: const Color(0xff193B68),
                ),
                icon: const Icon(Icons.copy_rounded, size: 19),
                tooltip: 'Трак код хуулах',
              ),
            ],
          ),

          if (widget.isAdmin) ...[
            const SizedBox(height: 6),

            Text(
              '${item.ownerName} • ${item.ownerPhone}',
              style: const TextStyle(fontSize: 14, color: Colors.blueGrey),
            ),
          ],

          const Divider(height: 28, color: Color(0xffE4EAF2)),

          LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(text: item.description, style: descriptionStyle),
                maxLines: 2,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);

              final isLong = painter.didExceedMaxLines;

              painter.dispose();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    alignment: Alignment.topLeft,
                    child: Text(
                      item.description,
                      style: descriptionStyle,
                      maxLines: expanded ? null : 2,
                      overflow: expanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                    ),
                  ),

                  if (isLong)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          expanded = !expanded;
                        });
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        foregroundColor: const Color(0xff1976D2),
                      ),
                      child: Text(expanded ? 'Хураах' : 'Дэлгэрэнгүй'),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
