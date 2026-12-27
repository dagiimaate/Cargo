import 'package:material_ui/material_ui.dart';
import 'package:timeline_tile/timeline_tile.dart';

import '../models/shipment.dart';

class ShipmentTimeline extends StatefulWidget {
  final Shipment item;

  const ShipmentTimeline({super.key, required this.item});

  @override
  State<ShipmentTimeline> createState() => _ShipmentTimelineState();
}

class _ShipmentTimelineState extends State<ShipmentTimeline> {
  bool expanded = false;

  String formatDate(DateTime date) {
    final local = date.toLocal();

    String two(int number) {
      return number.toString().padLeft(2, '0');
    }

    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    final stages = Stage.values.reversed
        .where(
          (stage) => item.history.containsKey(stage) || stage == item.stage,
        )
        .toList();

    final visibleStages = expanded ? stages : stages.take(1).toList();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: stages.length > 1
          ? () {
              setState(() {
                expanded = !expanded;
              });
            }
          : null,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: Column(
          children: List.generate(visibleStages.length, (index) {
            final stage = visibleStages[index];

            final date = item.history[stage] ?? item.createdAt;

            final isCurrent = stage == item.stage;

            return TimelineTile(
              alignment: TimelineAlign.start,

              isFirst: index == 0,

              isLast: index == visibleStages.length - 1,

              beforeLineStyle: const LineStyle(
                color: Color(0xffB8CDE8),
                thickness: 2,
              ),

              afterLineStyle: const LineStyle(
                color: Color(0xffB8CDE8),
                thickness: 2,
              ),

              indicatorStyle: IndicatorStyle(
                width: 20,
                height: 20,
                indicator: Center(
                  child: Container(
                    width: isCurrent ? 20 : 11,
                    height: isCurrent ? 20 : 11,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCurrent
                          ? const Color(0xffD6E9FF)
                          : const Color(0xff82AFE3),
                    ),
                    child: isCurrent
                        ? Center(
                            child: Container(
                              width: 11,
                              height: 11,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xff1976D2),
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),

              endChild: Padding(
                padding: const EdgeInsets.only(left: 16, top: 10, bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stage.label,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isCurrent
                                  ? const Color(0xff172B4D)
                                  : const Color(0xff52647A),
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            formatDate(date),
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (index == 0 && stages.length > 1)
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xff193B68),
                          size: 26,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
