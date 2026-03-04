import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/note_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Имя коллекции
  static const String notesCollection = 'notes';

  // Получить текущего пользователя
  String? get currentUserId => _auth.currentUser?.uid;

  // ============== CREATE ==============
  
  /// Добавить новую заметку
  Future<String> addNote(NoteModel note) async {
    try {
      if (currentUserId == null) {
        throw Exception('Пользователь не авторизован');
      }

      final now = DateTime.now();
      final noteWithTimestamps = note.copyWith(
        userId: currentUserId,
        createdAt: now,
        updatedAt: now,
      );

      final docRef = await _firestore
          .collection(notesCollection)
          .add(noteWithTimestamps.toMap());

      return docRef.id;
    } catch (e) {
      throw Exception('Ошибка добавления заметки: $e');
    }
  }

  // ============== READ ==============

  /// Получить все заметки текущего пользователя (Real-time stream)
  Stream<List<NoteModel>> getNotesStream({
    NoteStatus? status,
    NoteCategory? category,
    int limit = 10,
  }) {
    try {
      if (currentUserId == null) {
        return Stream.value([]);
      }

      Query query = _firestore
          .collection(notesCollection)
          .where('userId', isEqualTo: currentUserId);

      // Фильтр по статусу (до orderBy!)
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      // Фильтр по категории (до orderBy!)
      if (category != null) {
        query = query.where('category', isEqualTo: category.name);
      }

      // Сортировка ПОСЛЕ всех where
      query = query.orderBy('createdAt', descending: true);

      // Лимит
      query = query.limit(limit);

      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => NoteModel.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw Exception('Ошибка получения заметок: $e');
    }
  }

  /// Получить заметку по ID
  Future<NoteModel?> getNoteById(String noteId) async {
    try {
      final doc = await _firestore
          .collection(notesCollection)
          .doc(noteId)
          .get();

      if (!doc.exists) return null;
      
      final note = NoteModel.fromFirestore(doc);
      
      // Проверка прав доступа
      if (note.userId != currentUserId) {
        throw Exception('Нет доступа к этой заметке');
      }

      return note;
    } catch (e) {
      throw Exception('Ошибка получения заметки: $e');
    }
  }

  // ============== UPDATE ==============

  /// Обновить заметку
  Future<void> updateNote(String noteId, Map<String, dynamic> updates) async {
    try {
      if (currentUserId == null) {
        throw Exception('Пользователь не авторизован');
      }

      // Проверяем права доступа
      final note = await getNoteById(noteId);
      if (note == null) {
        throw Exception('Заметка не найдена');
      }

      // Добавляем время обновления
      updates['updatedAt'] = Timestamp.now();

      await _firestore
          .collection(notesCollection)
          .doc(noteId)
          .update(updates);
    } catch (e) {
      throw Exception('Ошибка обновления заметки: $e');
    }
  }

  /// Обновить всю заметку
  Future<void> updateFullNote(NoteModel note) async {
    try {
      if (note.id == null) {
        throw Exception('ID заметки не указан');
      }

      final updatedNote = note.copyWith(updatedAt: DateTime.now());

      await updateNote(note.id!, updatedNote.toMap());
    } catch (e) {
      throw Exception('Ошибка обновления заметки: $e');
    }
  }

  // ============== DELETE ==============

  /// Удалить заметку
  Future<void> deleteNote(String noteId) async {
    try {
      if (currentUserId == null) {
        throw Exception('Пользователь не авторизован');
      }

      // Проверяем права доступа
      final note = await getNoteById(noteId);
      if (note == null) {
        throw Exception('Заметка не найдена');
      }

      await _firestore
          .collection(notesCollection)
          .doc(noteId)
          .delete();
    } catch (e) {
      throw Exception('Ошибка удаления заметки: $e');
    }
  }

  // ============== PAGINATION ==============

  /// Получить заметки с пагинацией
  Future<List<NoteModel>> getPaginatedNotes({
    DocumentSnapshot? lastDocument,
    int limit = 10,
    NoteStatus? status,
    NoteCategory? category,
  }) async {
    try {
      if (currentUserId == null) {
        return [];
      }

      Query query = _firestore
          .collection(notesCollection)
          .where('userId', isEqualTo: currentUserId);

      // Фильтры (до orderBy!)
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }
      if (category != null) {
        query = query.where('category', isEqualTo: category.name);
      }

      // Сортировка ПОСЛЕ всех where
      query = query.orderBy('createdAt', descending: true);

      // Пагинация - начинаем после последнего документа
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Ошибка загрузки заметок: $e');
    }
  }

  // ============== SEARCH ==============

  /// Поиск заметок по названию (простой поиск)
  Stream<List<NoteModel>> searchNotesByTitle(String searchQuery) {
    try {
      if (currentUserId == null || searchQuery.isEmpty) {
        return Stream.value([]);
      }

      // Firestore не поддерживает LIKE, используем where для точного совпадения
      // Для полнотекстового поиска рекомендуется использовать Algolia или ElasticSearch
      return _firestore
          .collection(notesCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('title', isGreaterThanOrEqualTo: searchQuery)
          .where('title', isLessThanOrEqualTo: '$searchQuery\uf8ff')
          .orderBy('title')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => NoteModel.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw Exception('Ошибка поиска: $e');
    }
  }

  /// Поиск заметок по тегу (array-contains)
  Stream<List<NoteModel>> searchNotesByTag(String tag) {
    try {
      if (currentUserId == null || tag.isEmpty) {
        return Stream.value([]);
      }

      return _firestore
          .collection(notesCollection)
          .where('userId', isEqualTo: currentUserId)
          .where('tags', arrayContains: tag)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => NoteModel.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw Exception('Ошибка поиска по тегу: $e');
    }
  }

  // ============== FILTERS ==============

  /// Получить заметки с множественными фильтрами
  Stream<List<NoteModel>> getFilteredNotes({
    NoteStatus? status,
    NoteCategory? category,
    String? tag,
    int limit = 50,
  }) {
    try {
      if (currentUserId == null) {
        return Stream.value([]);
      }

      Query query = _firestore
          .collection(notesCollection)
          .where('userId', isEqualTo: currentUserId);

      // Если есть тег, используем отдельный запрос (arrayContains несовместим с другими фильтрами)
      if (tag != null && tag.isNotEmpty) {
        query = query
            .where('tags', arrayContains: tag)
            .orderBy('createdAt', descending: true)
            .limit(limit);
        
        return query.snapshots().map((snapshot) {
          var notes = snapshot.docs
              .map((doc) => NoteModel.fromFirestore(doc))
              .toList();
          
          // Фильтруем на клиенте если нужно
          if (status != null) {
            notes = notes.where((note) => note.status == status).toList();
          }
          if (category != null) {
            notes = notes.where((note) => note.category == category).toList();
          }
          
          return notes;
        });
      }

      // Обычные фильтры (с составным индексом)
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }
      if (category != null) {
        query = query.where('category', isEqualTo: category.name);
      }
      
      // Сортировка после всех where
      query = query
          .orderBy('createdAt', descending: true)
          .limit(limit);

      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => NoteModel.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw Exception('Ошибка фильтрации: $e');
    }
  }

  // ============== STATISTICS ==============

  /// Получить количество заметок по статусу
  Future<Map<NoteStatus, int>> getNotesCountByStatus() async {
    try {
      if (currentUserId == null) {
        return {};
      }

      final Map<NoteStatus, int> counts = {};

      for (final status in NoteStatus.values) {
        final snapshot = await _firestore
            .collection(notesCollection)
            .where('userId', isEqualTo: currentUserId)
            .where('status', isEqualTo: status.name)
            .count()
            .get();

        counts[status] = snapshot.count ?? 0;
      }

      return counts;
    } catch (e) {
      throw Exception('Ошибка получения статистики: $e');
    }
  }
}
