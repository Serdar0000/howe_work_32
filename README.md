# Firebase Authentication & Firestore Notes App

Flutter приложение с полной реализацией Firebase Authentication и Firestore CRUD операций.

## Функционал

### 🔐 **Аутентификация**

✅ **Регистрация и вход по email/password**
- Валидация полей формы
- Обработка всех ошибок Firebase
- Индикация загрузки

✅ **Google Sign-In**
- Быстрая авторизация через Google аккаунт

✅ **Восстановление пароля**
- Отправка email для сброса пароля
- Подтверждение пользователю

✅ **Управление профилем**
- Отображение displayName, email, photoURL
- Редактирование профиля

✅ **Автоматическая навигация**
- authStateChanges() для автосмены экранов
- Защита маршрутов (если не авторизован → экран логина)

✅ **Выход из аккаунта**
- Полный выход с очисткой состояния

### 📝 **Firestore Notes (НОВОЕ!)**

✅ **CRUD операции**
- Создание, чтение, обновление, удаление заметок
- Real-time обновления через `snapshots()`
- Обработка ошибок и пустых состояний

✅ **Пагинация**
- Загрузка по 10 элементов
- Автоматическая загрузка при скролле (80%)
- Кнопка "Загрузить еще"

✅ **Поиск и фильтры**
- Поиск по названию (`where`)
- Поиск по тегам (`array-contains`)
- Фильтрация по статусу (Активная/Завершена/Архив)
- Фильтрация по категории (Личное/Работа/Покупки/Идеи/Другое)

✅ **Security Rules**
- Доступ только к своим заметкам (userId)
- Валидация данных на уровне базы
- Защита от изменения userId

✅ **UI/UX**
- Pull-to-refresh
- StreamBuilder для real-time
- Обработка состояний (загрузка/ошибка/пусто)
- Адаптивный дизайн

## Архитектура

```
lib/
├── core/
│   ├── utils/
│   │   └── snackbar_utils.dart      # Утилиты для сообщений
│   └── widgets/
│       ├── custom_button.dart       # Кастомная кнопка
│       ├── custom_text_field.dart   # Кастомное поле ввода
│       └── loading_widget.dart      # Индикатор загрузки
├── models/
│   ├── user_model.dart              # Модель пользователя
│   └── note_model.dart              # Модель заметки (NEW!)
├── providers/
│   ├── auth_provider.dart           # State management (Provider)
│   └── notes_provider.dart          # Управление заметками (NEW!)
├── services/
│   ├── auth_service.dart            # Firebase Auth сервис
│   └── firestore_service.dart       # Firestore CRUD (NEW!)
├── screens/
│   ├── auth/
│   │   ├── forgot_password_screen.dart
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   └── notes/                       # Заметки (NEW!)
│       ├── notes_list_screen.dart   # Список заметок + фильтры
│       └── add_edit_note_screen.dart # Создание/редактирование
│   └── home/
│       └── home_screen.dart         # Главный экран после авторизации
├── services/
│   └── auth_service.dart            # Firebase Auth логика
└── main.dart                        # Точка входа + routing

```

## Настройка Firebase

### 1. Создать проект в Firebase Console

1. Перейдите на [Firebase Console](https://console.firebase.google.com/)
2. Создайте новый проект или используйте существующий
3. В разделе "Authentication" включите методы входа:
   - Email/Password
   - Google Sign-In

### 2. Установить Firebase CLI

```powershell
# Установка Firebase CLI
npm install -g firebase-tools

# Или через scoop/chocolatey на Windows
scoop install firebase
```

### 3. Настроить Flutter Firebase

```powershell
# Установить FlutterFire CLI
dart pub global activate flutterfire_cli

# Войти в Firebase
firebase login

# Настроить проект (запустить из корня проекта)
flutterfire configure
```

Эта команда:
- Создаст `firebase_options.dart`
- Настроит Android и iOS конфигурации автоматически

### 4. Обновить main.dart (если используете flutterfire configure)

После генерации `firebase_options.dart` обновите инициализацию:

```dart
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MainApp());
}
```

### 5. Настройка Google Sign-In (опционально)

#### Android:
1. В Firebase Console скачайте `google-services.json`
2. Поместите в `android/app/google-services.json`
3. SHA-1 отпечаток добавьте в Firebase Console:
   ```powershell
   cd android
   ./gradlew signingReport
   ```

#### iOS:
1. Скачайте `GoogleService-Info.plist` из Firebase Console
2. Добавьте в Xcode проект (папка Runner)
3. В `Info.plist` добавьте URL Scheme из `GoogleService-Info.plist`

## Запуск проекта

```powershell
# Установить зависимости
flutter pub get

# Запустить на Android/iOS
flutter run

# Запустить на Web (Google Sign-In требует дополнительной настройки)
flutter run -d chrome
```

## Зависимости

```yaml
dependencies:
  firebase_core: ^3.10.0
  firebase_auth: ^5.3.3
  cloud_firestore: ^5.6.0      # NEW!
  google_sign_in: ^6.2.2
  provider: ^6.1.2
```

## Настройка Firestore

### 1. Создать базу данных Firestore

1. В Firebase Console → **Firestore Database**
2. Нажмите **Create database**
3. Выберите режим: **Production mode** (с правилами безопасности)
4. Выберите регион (ближайший к вашим пользователям)

### 2. Развернуть Security Rules

**Вариант А: Через Firebase Console (быстро)**
1. Firestore Database → **Rules**
2. Скопируйте содержимое файла `firestore.rules`
3. Вставьте в редактор
4. Нажмите **Publish**

**Вариант Б: Через Firebase CLI (автоматизация)**
```powershell
# Разверните правила безопасности
firebase deploy --only firestore:rules

# Разверните индексы
firebase deploy --only firestore:indexes
```

### 3. Создать необходимые индексы

При первом использовании фильтров Firestore покажет ссылку для создания индекса автоматически. Либо разверните через CLI (см. выше).

**Необходимые индексы:**
- `userId (ASC) + status (ASC) + createdAt (DESC)`
- `userId (ASC) + category (ASC) + createdAt (DESC)`
- `userId (ASC) + title (ASC) + createdAt (DESC)`

### 4. Структура коллекции

```
notes/
  {noteId}/
    title: string
    description: string
    status: string (active, completed, archived)
    category: string (personal, work, shopping, ideas, other)
    userId: string
    createdAt: timestamp
    updatedAt: timestamp
    tags: array<string>
```

**📖 Полная документация:** См. файл [FIRESTORE_DOCUMENTATION.md](FIRESTORE_DOCUMENTATION.md)

## Обработка ошибок

Все ошибки Firebase обрабатываются в `AuthService._handleAuthException()`:

- `weak-password` - Пароль слишком слабый
- `email-already-in-use` - Email уже используется
- `invalid-email` - Неверный формат email
- `user-not-found` - Пользователь не найден
- `wrong-password` - Неверный пароль
- И другие...

## State Management

Использован **Provider** для управления состоянием:

- `AuthProvider` - управление авторизацией
  - `authStateChanges()` - автоматическое отслеживание изменений
  - Loading states для всех асинхронных операций

- `NotesProvider` - управление заметками (NEW!)
  - Real-time stream заметок
  - Пагинация с `loadMoreNotes()`
  - Фильтры по статусу/категории
  - Поиск по названию/тегам

**MultiProvider** в `main.dart` предоставляет доступ к обоим провайдерам во всем приложении.

## Безопасность

⚠️ **Важно для production:**

### Authentication:
1. Настройте Firebase Rules
2. Включите Email enumeration protection в Firebase Console
3. Добавьте rate limiting
4. Используйте Environment Variables для чувствительных данных
5. Включите App Check для защиты от злоупотреблений

### Firestore (NEW!):
✅ **Security Rules развернуты** в `firestore.rules`:
- Доступ только к своим заметкам (userId проверка)
- Валидация всех полей (типы, размеры, значения enum)
- Защита от изменения userId
- Запрет доступа ко всем остальным коллекциям

**Тестирование правил:**
```powershell
# Запустить эмулятор (опционально)
firebase emulators:start

# Тестировать в Firebase Console → Rules → Simulator
```

## Дополнительные функции (можно расширить)

### Authentication:
- [ ] Email verification (подтверждение email)
- [ ] Phone authentication
- [ ] Анонимный вход
- [ ] Удаление аккаунта
- [ ] Изменение email/пароля
- [ ] Multi-factor authentication (2FA)
- [ ] Social logins (Facebook, Apple, Twitter)

### Firestore Notes:
- [ ] Offline persistence
- [ ] Полнотекстовый поиск (Algolia)
- [ ] Изображения в заметках (Storage)
- [ ] Совместный доступ к заметкам
- [ ] Push-уведомления (FCM)
- [ ] Экспорт в PDF/текст

## Troubleshooting

### Ошибка "Firebase app not initialized"
Убедитесь что `Firebase.initializeApp()` вызывается до `runApp()`

### Google Sign-In не работает на Android
1. Проверьте SHA-1 в Firebase Console
2. Проверьте `google-services.json` в `android/app/`
3. Пересоберите приложение: `flutter clean && flutter pub get`

### Ошибки на iOS
1. Убедитесь что `GoogleService-Info.plist` добавлен через Xcode
2. Проверьте URL Schemes в `Info.plist`
3. Запустите `cd ios && pod install`

## Контакты

Если возникнут вопросы по реализации - обращайтесь!

