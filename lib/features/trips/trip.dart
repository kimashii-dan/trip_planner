import '../../core/api/json_field.dart';

class Trip {
  const Trip({
    required this.id,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.budget,
    this.notes,
    required this.rating,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: field<String>(json, 'id'),
    country: field<String>(json, 'country'),
    startDate: DateTime.parse(field<String>(json, 'startDate')),
    endDate: DateTime.parse(field<String>(json, 'endDate')),
    budget: field<num>(json, 'budget').toDouble(),
    notes: field<String?>(json, 'notes'),
    rating: field<num>(json, 'rating').toInt(),
  );

  final String id;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String? notes;
  final int rating;

  int get durationDays => endDate.difference(startDate).inDays + 1;

  bool get hasValidRating => rating >= 1 && rating <= 5;

  Trip copyWith({
    String? id,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
  }) => Trip(
    id: id ?? this.id,
    country: country ?? this.country,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: budget ?? this.budget,
    notes: notes ?? this.notes,
    rating: rating ?? this.rating,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'country': country,
    'startDate': startDate.toUtc().toIso8601String(),
    'endDate': endDate.toUtc().toIso8601String(),
    'budget': budget,
    'notes': notes,
    'rating': rating,
  };
}
