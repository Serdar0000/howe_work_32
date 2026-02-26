# Firebase Authentication App

Flutter приложение с полной реализацией Firebase Authentication.

## Функционал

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
│   └── user_model.dart              # Модель пользователя
├── providers/
│   └── auth_provider.dart           # State management (Provider)
├── screens/
│   ├── auth/
│   │   ├── forgot_password_screen.dart
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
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
  google_sign_in: ^6.2.2
  provider: ^6.1.2
```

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

## Безопасность

⚠️ **Важно для production:**

1. Настройте Firebase Rules
2. Включите Email enumeration protection в Firebase Console
3. Добавьте rate limiting
4. Используйте Environment Variables для чувствительных данных
5. Включите App Check для защиты от злоупотреблений

## Дополнительные функции (можно расширить)

- [ ] Email verification (подтверждение email)
- [ ] Phone authentication
- [ ] Анонимный вход
- [ ] Удаление аккаунта
- [ ] Изменение email/пароля
- [ ] Multi-factor authentication (2FA)
- [ ] Social logins (Facebook, Apple, Twitter)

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

