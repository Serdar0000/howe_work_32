import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/note_model.dart';
import '../../providers/notes_provider.dart';
import 'add_edit_note_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // StreamBuilder сам загрузит данные через getNotesStream()
    // Пагинация не используется, так как Stream загружает все данные с лимитом
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мои заметки'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<NotesProvider>().refresh(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Поиск по названию...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<NotesProvider>().setSearchQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                context.read<NotesProvider>().setSearchQuery(value);
              },
            ),
          ),
        ),
      ),
      body: Consumer<NotesProvider>(
        builder: (context, notesProvider, child) {
          // Показываем активные фильтры
          return Column(
            children: [
              if (notesProvider.hasActiveFilters) _buildActiveFilters(notesProvider),
              Expanded(
                child: _buildNotesList(notesProvider),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddNote(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActiveFilters(NotesProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Colors.blue.shade50,
      child: Wrap(
        spacing: 8,
        children: [
          if (provider.selectedStatus != null)
            Chip(
              label: Text(provider.selectedStatus!.displayName),
              onDeleted: () => provider.setStatusFilter(null),
            ),
          if (provider.selectedCategory != null)
            Chip(
              label: Text(provider.selectedCategory!.displayName),
              onDeleted: () => provider.setCategoryFilter(null),
            ),
          if (provider.hasActiveFilters)
            TextButton(
              onPressed: () => provider.clearFilters(),
              child: const Text('Очистить все'),
            ),
        ],
      ),
    );
  }

  Widget _buildNotesList(NotesProvider provider) {
    // Используем Stream для real-time обновлений
    return StreamBuilder<List<NoteModel>>(
      stream: provider.getNotesStream(),
      builder: (context, snapshot) {
        // Обработка состояния загрузки
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Обработка ошибки
        if (snapshot.hasError) {
          return _buildErrorWidget(snapshot.error.toString());
        }

        // Обработка пустого списка
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyWidget();
        }

        final notes = snapshot.data!;

        return RefreshIndicator(
          onRefresh: () async {
            // Просто обновляем Stream (он сам перезагрузится)
          },
          child: ListView.builder(
            controller: _scrollController,
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return _buildNoteCard(note);
            },
          ),
        );
      },
    );
  }

  Widget _buildNoteCard(NoteModel note) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getCategoryColor(note.category),
          child: Icon(
            _getCategoryIcon(note.category),
            color: Colors.white,
          ),
        ),
        title: Text(
          note.title,
          style: TextStyle(
            decoration: note.status == NoteStatus.completed
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildStatusChip(note.status),
                const SizedBox(width: 8),
                Text(
                  _formatDate(note.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleNoteAction(value, note),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit),
                  SizedBox(width: 8),
                  Text('Редактировать'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Удалить', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
            if (note.status != NoteStatus.completed)
              const PopupMenuItem(
                value: 'complete',
                child: Row(
                  children: [
                    Icon(Icons.check_circle),
                    SizedBox(width: 8),
                    Text('Завершить'),
                  ],
                ),
              ),
          ],
        ),
        onTap: () => _navigateToEditNote(context, note),
      ),
    );
  }

  Widget _buildStatusChip(NoteStatus status) {
    Color color;
    switch (status) {
      case NoteStatus.active:
        color = Colors.blue;
        break;
      case NoteStatus.completed:
        color = Colors.green;
        break;
      case NoteStatus.archived:
        color = Colors.grey;
        break;
    }

    return Chip(
      label: Text(
        status.displayName,
        style: const TextStyle(fontSize: 10, color: Colors.white),
      ),
      backgroundColor: color,
      padding: EdgeInsets.zero,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.note_add, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Нет заметок',
            style: TextStyle(fontSize: 20, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Нажмите + чтобы добавить первую заметку',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error) {
    // Проверка на ошибку индекса
    final isIndexError = error.contains('requires an index') || 
                         error.contains('FAILED_PRECONDITION');
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isIndexError ? Icons.hourglass_empty : Icons.error_outline,
            size: 100,
            color: isIndexError ? Colors.orange[300] : Colors.red[300],
          ),
          const SizedBox(height: 16),
          Text(
            isIndexError ? 'Индексы обновляются' : 'Ошибка загрузки',
            style: TextStyle(
              fontSize: 20,
              color: isIndexError ? Colors.orange[600] : Colors.red[600],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              isIndexError
                  ? 'Подождите 1-2 минуты, пока Firebase создаёт индексы базы данных.\n\nИли уберите фильтры и попробуйте снова.'
                  : error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (isIndexError)
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<NotesProvider>().clearFilters();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.filter_alt_off),
                  label: const Text('Убрать фильтры'),
                ),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {});
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Обновить'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Фильтры'),
        content: Consumer<NotesProvider>(
          builder: (context, provider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<NoteStatus?>(
                  value: provider.selectedStatus,
                  decoration: const InputDecoration(labelText: 'Статус'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Все')),
                    ...NoteStatus.values.map(
                      (status) => DropdownMenuItem(
                        value: status,
                        child: Text(status.displayName),
                      ),
                    ),
                  ],
                  onChanged: (value) => provider.setStatusFilter(value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<NoteCategory?>(
                  value: provider.selectedCategory,
                  decoration: const InputDecoration(labelText: 'Категория'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Все')),
                    ...NoteCategory.values.map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category.displayName),
                      ),
                    ),
                  ],
                  onChanged: (value) => provider.setCategoryFilter(value),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<NotesProvider>().clearFilters();
              Navigator.pop(context);
            },
            child: const Text('Очистить'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Применить'),
          ),
        ],
      ),
    );
  }

  void _handleNoteAction(String action, NoteModel note) async {
    final provider = context.read<NotesProvider>();

    switch (action) {
      case 'edit':
        _navigateToEditNote(context, note);
        break;
      case 'delete':
        final confirm = await _showDeleteConfirmation();
        if (confirm == true && note.id != null) {
          try {
            await provider.deleteNote(note.id!);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Заметка удалена')),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ошибка: $e')),
              );
            }
          }
        }
        break;
      case 'complete':
        if (note.id != null) {
          try {
            await provider.updateNote(note.id!, {
              'status': NoteStatus.completed.name,
            });
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ошибка: $e')),
              );
            }
          }
        }
        break;
    }
  }

  Future<bool?> _showDeleteConfirmation() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку?'),
        content: const Text('Это действие нельзя отменить'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  void _navigateToAddNote(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditNoteScreen(),
      ),
    );
  }

  void _navigateToEditNote(BuildContext context, NoteModel note) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditNoteScreen(note: note),
      ),
    );
  }

  Color _getCategoryColor(NoteCategory category) {
    switch (category) {
      case NoteCategory.personal:
        return Colors.purple;
      case NoteCategory.work:
        return Colors.blue;
      case NoteCategory.shopping:
        return Colors.green;
      case NoteCategory.ideas:
        return Colors.orange;
      case NoteCategory.other:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(NoteCategory category) {
    switch (category) {
      case NoteCategory.personal:
        return Icons.person;
      case NoteCategory.work:
        return Icons.work;
      case NoteCategory.shopping:
        return Icons.shopping_cart;
      case NoteCategory.ideas:
        return Icons.lightbulb;
      case NoteCategory.other:
        return Icons.more_horiz;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Сегодня ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} дн. назад';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }
}
