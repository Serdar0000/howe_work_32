import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/utils/snackbar_utils.dart';
import '../notes/notes_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _displayNameController = TextEditingController();

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _handleSignOut() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.signOut();
  }

  Future<void> _handleUpdateProfile() async {
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.updateProfile(
      displayName: _displayNameController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      showSuccessSnackBar(context, 'Профиль обновлен');
    } else if (authProvider.errorMessage != null) {
      showErrorSnackBar(context, authProvider.errorMessage!);
    }
  }

  void _showEditProfileDialog(BuildContext context, String? currentName) {
    _displayNameController.text = currentName ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Редактировать профиль'),
        content: TextField(
          controller: _displayNameController,
          decoration: const InputDecoration(
            labelText: 'Имя',
            hintText: 'Введите новое имя',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleUpdateProfile();
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleSignOut,
            tooltip: 'Выйти',
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.user;

          if (user == null) {
            return const Center(
              child: Text('Пользователь не авторизован'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Профиль пользователя Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Аватар
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Theme.of(context)
                              .primaryColor
                              .withOpacity(0.1),
                          backgroundImage: user.photoURL != null
                              ? NetworkImage(user.photoURL!)
                              : null,
                          child: user.photoURL == null
                              ? Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Theme.of(context).primaryColor,
                                )
                              : null,
                        ),
                        const SizedBox(height: 16),

                        // Имя пользователя
                        Text(
                          user.displayName ?? 'Пользователь',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),

                        // Email
                        Text(
                          user.email ?? 'Нет email',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Colors.grey,
                                  ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),

                        // ID пользователя
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.fingerprint, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'ID: ${user.uid.substring(0, 8)}...',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Кнопка редактирования профиля
                        CustomButton(
                          text: 'Редактировать профиль',
                          onPressed: () {
                            _showEditProfileDialog(context, user.displayName);
                          },
                          isOutlined: true,
                          icon: const Icon(Icons.edit, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Информационные карточки
                _buildInfoCard(
                  context,
                  icon: Icons.verified_user,
                  title: 'Аккаунт подтвержден',
                  subtitle: 'Ваш аккаунт активен',
                  color: Colors.green,
                ),
                const SizedBox(height: 16),

                _buildInfoCard(
                  context,
                  icon: Icons.security,
                  title: 'Безопасность',
                  subtitle: 'Ваши данные защищены Firebase',
                  color: Colors.blue,
                ),
                const SizedBox(height: 32),

                // Кнопка перехода к заметкам
                CustomButton(
                  text: 'Мои заметки',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotesListScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.note, size: 20),
                ),
                const SizedBox(height: 16),

                // Кнопка выхода
                CustomButton(
                  text: 'Выйти из аккаунта',
                  onPressed: _handleSignOut,
                  isLoading: authProvider.isLoading,
                  color: Colors.red,
                  icon: const Icon(Icons.logout, size: 20),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }
}
