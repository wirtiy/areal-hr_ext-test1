# areal-hr_ext-test — Система кадрового учёта

Веб-приложение для специалиста по кадрам: учёт сотрудников в нескольких организациях.

---

## 1. Схема базы данных

- Диаграмма Draw.io: [`docs/hr-database.drawio`](docs/hr-database.drawio)
- SQL-схема: [`database/schema.sql`](database/schema.sql)

### Основные сущности
- `organizations` — организации
- `departments` — отделы (вложенная структура)
- `positions` — должности
- `employees` — сотрудники (ФИО, паспорт с проверкой серии/номера, адрес)
- `employee_files` — файлы и сканы паспортов
- `personnel_operations` — кадровые операции (`HIRE`, `SALARY_CHANGE`, `DEPARTMENT_CHANGE`, `DISMISSAL`)
- `app_users` — пользователи системы (ФИО, login, password_hash, role)
- `change_history` — история изменений

Во **всех** таблицах есть поле `deleted_at` (мягкое удаление).

### Ограничения паспорта
- `passport_series` — ровно 4 цифры
- `passport_number` — ровно 6 цифр

---

## 2. Структура проекта

```
areal-hr_ext-test/
├── api/                          # Backend (NestJS 10 + Node.js 22)
│   ├── src/
│   │   ├── modules/
│   │   │   ├── organizations/
│   │   │   ├── departments/
│   │   │   ├── positions/
│   │   │   ├── employees/
│   │   │   ├── files/
│   │   │   ├── personnel-operations/
│   │   │   ├── change-history/
│   │   │   ├── auth/
│   │   │   └── users/
│   │   ├── common/
│   │   ├── config/
│   │   ├── app.module.ts
│   │   └── main.ts
│   ├── migrations/
│   ├── package.json
│   ├── nest-cli.json
│   └── tsconfig.json
│
├── web/                          # Frontend (Vue 3.5 + Quasar + Vite)
│   ├── src/
│   ├── package.json
│   ├── quasar.config.js
│   └── index.html
│
├── ci/                           # Docker, Nginx, Compose
│   ├── Dockerfile.backend
│   ├── Dockerfile.frontend
│   ├── docker-compose.yml
│   └── nginx.conf
│
├── database/
│   └── schema.sql
│
├── docs/
│   └── hr-database.drawio
│
├── .gitignore
└── README.md
```

---

## 3. Используемый инструментарий

### Операционная система
- **Рекомендуется:** Ubuntu Desktop 24.04 / Linux Mint 22 с установленным Docker
- Альтернативы:
  - Windows 10/11 + WSL2 + Docker Desktop
  - macOS + Docker Desktop

### IDE
- **Рекомендуется:** WebStorm / IntelliJ IDEA
- Альтернатива: Visual Studio Code + расширения (Volar, ESLint, Prettier, Docker)

### Backend
| Технология           | Версия     | Назначение                     |
|----------------------|------------|--------------------------------|
| Node.js              | 22         | Runtime                        |
| NestJS               | 10         | Framework                      |
| pg                   | latest     | Драйвер PostgreSQL             |
| node-pg-migrate      | latest     | Миграции                       |
| @nestjs/passport     | latest     | Аутентификация                 |
| joi                  | latest     | Валидация                      |

### Frontend
| Технология | Версия  | Назначение     |
|------------|---------|----------------|
| Vue.js     | 3.5     | UI-фреймворк   |
| Quasar     | latest  | UI-кит         |
| Vite       | latest  | Сборщик        |

### База данных и инфраструктура
- **PostgreSQL 17** (через Docker при разработке)
- Nginx — reverse proxy
- Docker / Docker Compose

### Как установить PostgreSQL

**Рекомендуемый способ (разработка) — через Docker:**
```bash
cd ci
docker compose up -d postgres
```

**Альтернатива — установка в ОС (Ubuntu/Linux Mint):**
```bash
sudo apt update
sudo apt install postgresql-17
```

---

## 4. Основные команды Git

### Настройка (один раз)
```bash
git config --global user.name "Ваше Имя"
git config --global user.email "your@email.com"
```

### Команды в консоли
```bash
git status                          # статус изменений
git add .                           # добавить все файлы
git add README.md                   # добавить конкретный файл
git commit -m "понятное сообщение"  # создать коммит
git push origin main                # отправить на GitHub
git pull origin main                # получить изменения
git log --oneline                   # история коммитов
git branch                          # список веток
git checkout -b feature/name        # создать и переключиться на ветку
git merge feature/name              # слить ветку
git restore <file>                  # отменить изменения в файле
git reset --soft HEAD~1             # отменить последний коммит (оставить изменения)
```

### Команды в IDE (WebStorm / VS Code)
- **Status** — вкладка Git / Source Control
- **Commit** — `Ctrl+K` (Win/Linux) / `Cmd+K` (macOS)
- **Push** — `Ctrl+Shift+K` / `Cmd+Shift+K`
- **Pull** — через меню Git → Pull
- Branches — через нижнюю строку статуса или Git → Branches

---

## Этапы

| Неделя | Задание                                      | Статус |
|--------|----------------------------------------------|--------|
| 1      | Схема БД + структура + README + Git          | ✅     |
| 2      | CRUD организации / отделы / должности        | ⏳     |
| 3+     | Остальные CRUD, auth, Docker                 | ⏳     |
