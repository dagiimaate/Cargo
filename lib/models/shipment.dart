enum Role { customer, admin }

enum Stage {
  registered('Бүртгэсэн'),
  warehouse('Агуулахад ирсэн'),
  transit('Тээвэрлэж байна'),
  arrived('УБ-д ирсэн'),
  delivered('Олгосон');

  const Stage(this.label);

  final String label;
}

class Shipment {
  final String id;
  final String ownerUid;
  final String ownerName;
  final String ownerPhone;
  final String code;
  final String description;
  final Stage stage;
  final double? weight;
  final DateTime createdAt;
  final Map<Stage, DateTime> history;

  const Shipment({
    required this.id,
    required this.ownerPhone,
    required this.code,
    required this.description,
    required this.createdAt,
    this.ownerUid = '',
    this.ownerName = '',
    this.stage = Stage.registered,
    this.weight,
    this.history = const {},
  });

  bool get canEdit => stage == Stage.registered;

  Shipment copyWith({
    String? code,
    String? description,
    Stage? stage,
    double? weight,
  }) {
    return Shipment(
      id: id,
      ownerUid: ownerUid,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      code: code ?? this.code,
      description: description ?? this.description,
      stage: stage ?? this.stage,
      weight: weight ?? this.weight,
      createdAt: createdAt,
      history: history,
    );
  }
}
