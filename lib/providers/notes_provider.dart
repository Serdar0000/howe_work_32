import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/note_model.dart';
import '../services/firestore_service.dart';

class NotesProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // Состояние
  List<NoteModel> _notes = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  // Фильтры
  NoteStatus? _selectedStatus;
  NoteCategory? _selectedCategory;
  String? _selectedTag;
  String _searchQuery = '';

  // Пагинация
  DocumentSnapshot? _lastDocument;
  static const int _pageSize = 10;

  // Getters
  List<NoteModel> get notes => _notes;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  NoteStatus? get selectedStatus => _selectedStatus;
  NoteCategory? get selectedCategory => _selectedCategory;
  String? get selectedTag => _selectedTag;
  String get searchQuery => _searchQuery;

  bool get hasActiveFilters =>
      _selectedStatus != null ||
      _selectedCategory != null ||
      _selectedTag != null ||
      _searchQuery.isNotEmpty;

  // ============== CRUD ОПЕРАЦИИ ==============

  /// Добавить заметку
  Future<void> addNote(NoteModel note) async {
    try {
      _error = null;
      await _firestoreService.addNote(note);
      // Stream автоматически обновит список
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Обновить заметку
  Future<void> updateNote(String noteId, Map<String, dynamic> updates) async {
    try {
      _error = null;
      await _firestoreService.updateNote(noteId, updates);
      // Stream автоматически обновит список
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Обновить полную заметку
  Future<void> updateFullNote(NoteModel note) async {
    try {
      _error = null;
      await _firestoreService.updateFullNote(note);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Удалить заметку
  Future<void> deleteNote(String noteId) async {
    try {
      _error = null;
      await _firestoreService.deleteNote(noteId);
      // Stream автоматически обновит список
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  /// Получить заметку по ID
  Future<NoteModel?> getNoteById(String noteId) async {
    try {
      return await _firestoreService.getNoteById(noteId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  // ============== REAL-TIME STREAM ==============

  /// Получить stream заметок с учетом фильтров
  Stream<List<NoteModel>> getNotesStream() {
    if (_searchQuery.isNotEmpty) {
      // Поиск по названию
      return _firestoreService.searchNotesByTitle(_searchQuery);
    } else if (_selectedTag != null && _selectedTag!.isNotEmpty) {
      // Поиск по тегу
      return _firestoreService.searchNotesByTag(_selectedTag!);
    } else {
      // Обычный список с фильтрами
      return _firestoreService.getFilteredNotes(
        status: _selectedStatus,
        category: _selectedCategory,
        limit: 50,
      );
    }
  }

  // ============== PAGINATION ==============

  /// Загрузить первую страницу
  Future<void> loadInitialNotes() async {
    try {
      _isLoading = true;
      _error = null;
      _lastDocument = null;
      _hasMore = true;
      notifyListeners();

      // При начальной загрузке НЕ используем фильтры (чтобы не требовать индексы)
      // Фильтры работают через Stream в getNotesStream()
      final notes = await _firestoreService.getPaginatedNotes(
        limit: _pageSize,
        status: null, // Без фильтров при первой загрузке
        category: null, // Без фильтров при первой загрузке
      );

      _notes = notes;
      _hasMore = notes.length >= _pageSize;

      if (notes.isNotEmpty) {
        // Получаем последний документ для пагинации
        final lastNoteId = notes.last.id;
        if (lastNoteId != null) {
          final doc = await FirebaseFirestore.instance
              .collection(FirestoreService.notesCollection)
              .doc(lastNoteId)
              .get();
          _lastDocument = doc;
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Загрузить следующую страницу
  Future<void> loadMoreNotes() async {
    if (_isLoadingMore || !_hasMore) return;

    try {
      _isLoadingMore = true;
      _error = null;
      notifyListeners();

      final newNotes = await _firestoreService.getPaginatedNotes(
        lastDocument: _lastDocument,
        limit: _pageSize,
        status: _selectedStatus,
        category: _selectedCategory,
      );

      if (newNotes.isNotEmpty) {
        _notes.addAll(newNotes);
        _hasMore = newNotes.length >= _pageSize;

        // Обновляем последний документ
        final lastNoteId = newNotes.last.id;
        if (lastNoteId != null) {
          final doc = await FirebaseFirestore.instance
              .collection(FirestoreService.notesCollection)
              .doc(lastNoteId)
              .get();
          _lastDocument = doc;
        }
      } else {
        _hasMore = false;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ============== ФИЛЬТРЫ ==============

  /// Установить фильтр по статусу
  void setStatusFilter(NoteStatus? status) {
    if (_selectedStatus != status) {
      _selectedStatus = status;
      loadInitialNotes();
    }
  }

  /// Установить фильтр по категории
  void setCategoryFilter(NoteCategory? category) {
    if (_selectedCategory != category) {
      _selectedCategory = category;
      loadInitialNotes();
    }
  }

  /// Установить фильтр по тегу
  void setTagFilter(String? tag) {
    if (_selectedTag != tag) {
      _selectedTag = tag;
      notifyListeners();
    }
  }

  /// Установить поисковый запрос
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Очистить все фильтры
  void clearFilters() {
    _selectedStatus = null;
    _selectedCategory = null;
    _selectedTag = null;
    _searchQuery = '';
    loadInitialNotes();
  }

  /// Применить фильтры
  void applyFilters({
    NoteStatus? status,
    NoteCategory? category,
    String? tag,
  }) {
    _selectedStatus = status;
    _selectedCategory = category;
    _selectedTag = tag;
    loadInitialNotes();
  }

  // ============== STATISTICS ==============

  Future<Map<NoteStatus, int>> getStatistics() async {
    try {
      return await _firestoreService.getNotesCountByStatus();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // ============== UTILITY ==============

  /// Очистить ошибку
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Обновить данные
  Future<void> refresh() async {
    await loadInitialNotes();
  }
}
