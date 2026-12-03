import 'package:equatable/equatable.dart';

enum MovementType { income, expense }

class Movement extends Equatable {
  const Movement(
    this.id,
    this.description,
    this.category,
    this.date,
    this.cents,
    this.type, {
    this.deletedAt,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  final DateTime? deletedAt, createdAt, updatedAt;
  final String? createdBy;
  final String id;
  final String description;
  final String category;
  final DateTime date;
  final int cents;
  final MovementType type;

  Movement copyWith({
    String? description,
    String? category,
    DateTime? date,
    int? cents,
    MovementType? type,
    DateTime? deletedAt,
    bool restore = false,
  }) => Movement(
    id,
    description ?? this.description,
    category ?? this.category,
    date ?? this.date,
    cents ?? this.cents,
    type ?? this.type,
    deletedAt: restore ? null : deletedAt ?? this.deletedAt,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    description,
    category,
    date,
    cents,
    type,
    deletedAt,
    createdBy,
    createdAt,
    updatedAt,
  ];
}
