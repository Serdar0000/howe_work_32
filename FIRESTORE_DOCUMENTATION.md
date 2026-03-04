# 📝 FIRESTORE NOTES APP - ПОЛНАЯ ДОКУМЕНТАЦИЯ

## 🎯 Реализованные функции

### ✅ CRUD операции
- ✅ **CREATE**: Создание новых заметок
- ✅ **READ**: Чтение заметок в реальном времени (snapshots)
- ✅ **UPDATE**: Редактирование заметок
- ✅ **DELETE**: Удаление заметок

### ✅ Real-time обновления
- ✅ Использование `snapshots()` вместо `get()`
- ✅ Автоматическое обновление UI при изменениях в базе данных
- ✅ StreamBuilder для real-time отображения

### ✅ Пагинация
- ✅ Загрузка по 10 элементов за раз
- ✅ Кнопка "Загрузить еще"
- ✅ Автоматическая загрузка при скролле (80% страницы)
- ✅ Индикатор загрузки

### ✅ Поиск и фильтры
- ✅ Поиск по названию (`where` с диапазоном)
- ✅ Поиск по тегам (`array-contains`)
- ✅ Фильтр по статусу (active, completed, archived)
- ✅ Фильтр по категории (personal, work, shopping, ideas, other)
- ✅ Комбинированные фильтры

### ✅ Обработка состояний
- ✅ Индикатор загрузки
- ✅ Пустое состояние (нет заметок)
- ✅ Обработка ошибок с сообщениями
- ✅ Pull-to-refresh

### ✅ Security Rules
- ✅ Доступ только своему userId
- ✅ Валидация данных
- ✅ Защита от изменения userId
- ✅ Проверка типов и размеров полей

---

## 📁 Структура проекта

```
lib/
├── models/
│   └── note_model.dart          # Модель заметки с enum статусов и категорий
├── services/
│   └── firestore_service.dart   # CRUD операции + пагинация + поиск
├── providers/
│   └── notes_provider.dart      # Управление состоянием заметок
├── screens/
│   └── notes/
│       ├── notes_list_screen.dart      # Список заметок с фильтрами
│       └── add_edit_note_screen.dart   # Форма создания/редактирования
└── main.dart                    # Точка входа с MultiProvider

firestore.rules                  # Правила безопасности
firestore.indexes.json          # Индексы для составных запросов
```

---

## 🚀 ИНСТРУКЦИЯ ПО РАЗВЕРТЫВАНИЮ

### 1. Установка зависимостей

```bash
flutter pub get
```

### 2. Настройка Firebase Firestore

#### Создание базы данных:
1. Откройте [Firebase Console](https://console.firebase.google.com/)
2. Выберите ваш проект
3. В меню слева нажмите **Firestore Database**
4. Нажмите **Create database**
5. Выберите режим:
   - **Production mode** (рекомендуется) - с правилами безопасности
   - **Test mode** (только для разработки)
6. Выберите регион (желательно ближайший)

#### Развертывание Security Rules:

**Вариант 1: Через Firebase Console (вручную)**
1. В Firestore Database → Rules
2. Скопируйте содержимое файла `firestore.rules`
3. Вставьте в редактор правил
4. Нажмите **Publish**

**Вариант 2: Через Firebase CLI (автоматически)**

Установите Firebase CLI:
```bash
npm install -g firebase-tools
```

Войдите в аккаунт:
```bash
firebase login
```

Инициализируйте проект:
```bash
firebase init firestore
```

Разверните правила:
```bash
firebase deploy --only firestore:rules
```

#### Создание индексов:

Firestore автоматически создает простые индексы. Для составных запросов:

**Вариант 1: Автоматически через приложение**
- При первом использовании фильтров Firebase покажет ссылку для создания индекса
- Кликните по ссылке и индекс создастся автоматически

**Вариант 2: Через Firebase CLI**
```bash
firebase deploy --only firestore:indexes
```

**Вариант 3: Вручную через Console**
1. Firestore Database → Indexes
2. Создайте индексы для:
   - `userId (ASC) + status (ASC) + createdAt (DESC)`
   - `userId (ASC) + category (ASC) + createdAt (DESC)`
   - `userId (ASC) + title (ASC) + createdAt (DESC)`

### 3. Запуск приложения

```bash
flutter run
```

---

## 📖 КАК ИСПОЛЬЗОВАТЬ

### Создание заметки
1. Войдите в приложение
2. Перейдите в "Мои заметки"
3. Нажмите кнопку **+** (FAB)
4. Заполните форму:
   - Заголовок (обязательно, до 100 символов)
   - Описание (обязательно, до 500 символов)
   - Статус (Активная/Завершена/Архив)
   - Категория (Личное/Работа/Покупки/Идеи/Другое)
   - Теги (опционально, для поиска)
5. Нажмите **Создать заметку**

### Редактирование заметки
1. Нажмите на заметку из списка
2. ИЛИ нажмите меню (⋮) → Редактировать
3. Измените нужные поля
4. Нажмите **Сохранить изменения**

### Удаление заметки
1. Нажмите меню (⋮) → Удалить
2. Подтвердите удаление

### Завершение заметки
- Нажмите меню (⋮) → Завершить
- Статус изменится на "Завершена"

### Поиск заметок
1. Введите текст в поле поиска вверху экрана
2. Результаты обновятся автоматически
3. Поиск работает по началу названия

### Фильтрация заметок
1. Нажмите иконку фильтра (⋮⋮⋮) в AppBar
2. Выберите статус и/или категорию
3. Нажмите **Применить**
4. Активные фильтры отображаются в виде чипов
5. Для очистки нажмите **Очистить все**

### Пагинация
- **Автоматическая**: при прокрутке до 80% списка
- **Вручную**: кнопка "Загрузить еще" внизу списка

### Обновление списка
- Pull-to-refresh (потяните список вниз)
- ИЛИ нажмите кнопку обновления в AppBar

---

## 🔒 SECURITY RULES - ОБЪЯСНЕНИЕ

### Основные правила:

```javascript
// READ: только свои заметки
allow read: if isSignedIn() && isOwner();
```
- Пользователь может читать только заметки где `userId == auth.uid`

```javascript
// CREATE: только с своим userId
allow create: if isSignedIn() 
  && request.resource.data.userId == request.auth.uid
  && isValidNote();
```
- Создавать можно только с userId текущего пользователя
- Данные должны пройти валидацию

```javascript
// UPDATE: только свои заметки, userId нельзя менять
allow update: if isSignedIn() 
  && isOwner()
  && request.resource.data.userId == resource.data.userId
  && isValidNote();
```
- Изменять можно только свои заметки
- userId защищен от изменения

```javascript
// DELETE: только свои заметки
allow delete: if isSignedIn() && isOwner();
```

### Валидация данных:

```javascript
function isValidNote() {
  let data = request.resource.data;
  return data.title is string 
    && data.title.size() > 0 
    && data.title.size() <= 100
    && data.description.size() <= 500
    && data.status in ['active', 'completed', 'archived']
    && data.category in ['personal', 'work', 'shopping', 'ideas', 'other']
    && data.userId == request.auth.uid
    && data.tags is list;
}
```
- Проверка типов полей
- Ограничение размеров
- Проверка допустимых значений enum

---

## 🧪 ПРОВЕРКА SECURITY RULES

### В Firebase Console:

1. Firestore Database → Rules
2. Нажмите **Simulator**
3. Тесты для проверки:

**Тест 1: Чтение своей заметки (должно пройти)**
```
Operation: get
Location: /notes/test123
Auth: Authenticated (uid: user123)
Data: { userId: "user123", title: "Test" }
```

**Тест 2: Чтение чужой заметки (должно НЕ пройти)**
```
Operation: get
Location: /notes/test123
Auth: Authenticated (uid: user456)
Data: { userId: "user123", title: "Test" }
```

**Тест 3: Создание с чужим userId (должно НЕ пройти)**
```
Operation: create
Location: /notes/test123
Auth: Authenticated (uid: user123)
Data: { userId: "user456", ... }
```

### В приложении:

1. Создайте два аккаунта
2. Создайте заметку в первом аккаунте
3. Войдите во второй аккаунт
4. Проверьте, что заметки первого аккаунта **не видны**

---

## 📊 СТРУКТУРА КОЛЛЕКЦИИ FIRESTORE

### Collection: `notes`

```
notes/
  {noteId}/
    title: string (max 100)
    description: string (max 500)
    status: string (enum: active, completed, archived)
    category: string (enum: personal, work, shopping, ideas, other)
    userId: string (uid владельца)
    createdAt: timestamp
    updatedAt: timestamp
    tags: array<string>
```

### Пример документа:

```json
{
  "title": "Купить продукты",
  "description": "Молоко, хлеб, яйца",
  "status": "active",
  "category": "shopping",
  "userId": "abc123xyz789",
  "createdAt": "2026-03-04T10:00:00Z",
  "updatedAt": "2026-03-04T10:00:00Z",
  "tags": ["срочно", "продукты"]
}
```

---

## 🐛 TROUBLESHOOTING

### Ошибка: "Missing or insufficient permissions"
**Решение**: Проверьте, что Security Rules развернуты и userId совпадает

### Ошибка: "Requires an index"
**Решение**: Кликните по ссылке в ошибке или создайте индекс вручную

### Заметки не обновляются в реальном времени
**Решение**: 
- Проверьте интернет-соединение
- Убедитесь что используется `snapshots()` а не `get()`
- Перезапустите приложение

### Пагинация не работает
**Решение**:
- Создайте больше 10 заметок для тестирования
- Проверьте что `hasMore == true`

---

## 🎨 ВОЗМОЖНЫЕ УЛУЧШЕНИЯ

1. **Полнотекстовый поиск**: интеграция с Algolia или ElasticSearch
2. **Offline mode**: кэширование с `FirebaseFirestore.instance.enablePersistence()`
3. **Сортировка**: по дате, названию, приоритету
4. **Изображения**: загрузка в Firebase Storage
5. **Совместный доступ**: sharing заметок между пользователями
6. **Напоминания**: push-уведомления через FCM
7. **Темная тема**: поддержка dark mode
8. **Экспорт**: сохранение заметок в PDF/текст

---

## 📝 ЛИЦЕНЗИЯ

MIT License - свободное использование

---

## 👨‍💻 АВТОР

Разработано для практики Firebase Firestore + Flutter

**Дата создания**: 4 марта 2026

---

**Если есть вопросы - создайте Issue в репозитории!** 🚀
