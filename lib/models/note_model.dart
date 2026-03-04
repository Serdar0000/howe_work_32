import 'package:cloud_firestore/cloud_firestore.dart';

enum NoteStatus {
  active,
  completed,
  archived,
}

enum NoteCategory {
  personal,
  work,
  shopping,
  ideas,
  other,
}

class NoteModel {
  final String? id;
  final String title;
  final String description;
  final NoteStatus status;
  final NoteCategory category;
  final String userId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;

  NoteModel({
    this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.category,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  });

  // Преобразование в Map для Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'status': status.name,
      'category': category.name,
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'tags': tags,
    };
  }

  // Создание из Firestore DocumentSnapshot
  factory NoteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NoteModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: NoteStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => NoteStatus.active,
      ),
      category: NoteCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => NoteCategory.other,
      ),
      userId: data['userId'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      tags: List<String>.from(data['tags'] ?? []),
    );
  }

  // Создание из Map
  factory NoteModel.fromMap(Map<String, dynamic> map, String id) {
    return NoteModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      status: NoteStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => NoteStatus.active,
      ),
      category: NoteCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => NoteCategory.other,
      ),
      userId: map['userId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

  // Копирование с изменениями
  NoteModel copyWith({
    String? id,
    String? title,
    String? description,
    NoteStatus? status,
    NoteCategory? category,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      category: category ?? this.category,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
    );
  }

  @override
  String toString() {
    return 'NoteModel(id: $id, title: $title, status: ${status.name}, category: ${category.name})';
  }
}

// Расширения для удобного отображения
extension NoteStatusExtension on NoteStatus {
  String get displayName {
    switch (this) {
      case NoteStatus.active:
        return 'Активная';
      case NoteStatus.completed:
        return 'Завершена';
      case NoteStatus.archived:
        return 'Архив';
    }
  }
}

extension NoteCategoryExtension on NoteCategory {
  String get displayName {
    switch (this) {
      case NoteCategory.personal:
        return 'Личное';
      case NoteCategory.work:
        return 'Работа';
      case NoteCategory.shopping:
        return 'Покупки';
      case NoteCategory.ideas:
        return 'Идеи';
      case NoteCategory.other:
        return 'Другое';
    }
  }
}
