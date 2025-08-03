# Инструкция по импорту в GitHub

## Шаг 1: Подготовка локального репозитория

1. Откройте терминал в папке проекта:
   ```bash
   cd /d/rapid_response_new/rapid_response_app
   ```

2. Инициализируйте Git репозиторий:
   ```bash
   git init
   ```

3. Добавьте все файлы в индекс:
   ```bash
   git add .
   ```

4. Создайте первый коммит:
   ```bash
   git commit -m "Initial commit: Rapid Response App"
   ```

## Шаг 2: Создание репозитория на GitHub

1. Перейдите на [GitHub.com](https://github.com)
2. Нажмите кнопку "New" или "+" в правом верхнем углу
3. Выберите "New repository"
4. Заполните форму:
   - **Repository name**: `rapid_response_app`
   - **Description**: `Flutter app for rapid response with SMS-based coordinate sharing`
   - **Visibility**: Выберите Public или Private
   - **НЕ ставьте галочки** на "Add a README file", "Add .gitignore", "Choose a license" (мы уже создали эти файлы)
5. Нажмите "Create repository"

## Шаг 3: Связывание локального репозитория с GitHub

После создания репозитория GitHub покажет инструкции. Выполните следующие команды:

```bash
# Добавьте удаленный репозиторий (замените YOUR_USERNAME на ваше имя пользователя)
git remote add origin https://github.com/YOUR_USERNAME/rapid_response_app.git

# Переименуйте основную ветку в main (современный стандарт)
git branch -M main

# Отправьте код в GitHub
git push -u origin main
```

## Шаг 4: Настройка репозитория

### Добавление описания проекта

1. В репозитории на GitHub нажмите на файл `README.md`
2. Нажмите на карандаш (Edit) в правом верхнем углу
3. Обновите описание проекта при необходимости
4. Нажмите "Commit changes"

### Настройка тегов и релизов

1. Перейдите в раздел "Releases" в репозитории
2. Нажмите "Create a new release"
3. Создайте тег `v1.0.0`
4. Добавьте описание релиза
5. Нажмите "Publish release"

## Шаг 5: Настройка CI/CD (опционально)

### GitHub Actions для Flutter

Создайте файл `.github/workflows/flutter.yml`:

```yaml
name: Flutter CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.16.0'
        channel: 'stable'
    
    - name: Install dependencies
      run: flutter pub get
    
    - name: Analyze project source
      run: flutter analyze
    
    - name: Run tests
      run: flutter test
    
    - name: Build APK
      run: flutter build apk
```

## Шаг 6: Дополнительные настройки

### Защита ветки main

1. Перейдите в Settings → Branches
2. Нажмите "Add rule"
3. Введите `main` в поле "Branch name pattern"
4. Включите опции:
   - ✅ Require a pull request before merging
   - ✅ Require status checks to pass before merging
   - ✅ Require branches to be up to date before merging

### Настройка Issues и Projects

1. Включите Issues в Settings → Features
2. Создайте шаблоны для Issues и Pull Requests
3. Настройте Projects для управления задачами

## Проверка готовности

После выполнения всех шагов проверьте:

- ✅ Код загружен в GitHub
- ✅ README.md содержит описание проекта
- ✅ LICENSE файл присутствует
- ✅ .gitignore настроен правильно
- ✅ Все зависимости указаны в pubspec.yaml
- ✅ AndroidManifest.xml содержит необходимые разрешения

## Полезные команды для работы с репозиторием

```bash
# Проверка статуса
git status

# Просмотр изменений
git diff

# Создание новой ветки
git checkout -b feature/new-feature

# Слияние изменений
git merge feature/new-feature

# Обновление с удаленного репозитория
git pull origin main

# Просмотр истории коммитов
git log --oneline
```

## Поддержка

Если возникли проблемы:

1. Проверьте, что все файлы добавлены в Git: `git status`
2. Убедитесь, что зависимости установлены: `flutter pub get`
3. Проверьте анализ кода: `flutter analyze`
4. Убедитесь, что приложение собирается: `flutter build apk` 