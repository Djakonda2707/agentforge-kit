# 01. Архитектура

## Схема

```
Telegram user
   ↓
Telegram Bot API (polling, без открытых портов)
   ↓
hermes-agent (systemd-сервис на VPS)
   ├─ профиль: ~/.hermes/profiles/<name>/SOUL.md
   ├─ память:  ~/.hermes/memory.db (нативная, long-term)
   ├─ скиллы:  web_search, cron, image_gen, vision, voice, ... (70+)
   └─ MCP:     ~/.hermes/mcp.json (опционально)
   ↓
OpenRouter API (мозг — LLM по выбору)
   ↓
ответ в Telegram
```

## Почему именно эта архитектура

Hermes Agent уже умеет:
- Telegram-шлюз
- Долговременную память между сессиями
- Скиллы (web, vision, image gen, voice, cron)
- MCP-интеграции
- Multi-profile через SOUL.md
- Personality customization

Поэтому AgentForge — **тонкий слой над Hermes**, не своя обвязка. Мы добавляем:
- Установщик (`install.sh`)
- 6 готовых отполированных профилей
- Документацию
- LLM-промпт для AI-ассистированной установки
- Лендинг и услугу «под ключ»

## Сравнение с другими подходами

| Подход | Runtime | Что приходится писать самим |
|---|---|---|
| **AgentForge (мы)** | Hermes Agent | Ничего — runtime готов |
| AI Room Club | Codex CLI | Python handler, SQLite память, Telegram polling, Docker, queue |
| n8n / Make | Workflow engine | Каждый сценарий руками, нет полноценной памяти |
| Свой бэкенд + LLM | Python/Node | Всё с нуля, недели работы |

## Что лежит где

```
/root/.hermes/                 # данные Hermes (НЕ удалять!)
├─ config.env                  # секреты, chmod 600
├─ memory.db                   # SQLite с долговременной памятью
├─ profiles/
│   └─ <name>/
│       ├─ SOUL.md            # характер бота
│       ├─ skills.yml         # опц. — настройки скиллов
│       └─ schedule.yml       # опц. — cron-задачи
└─ logs/                       # внутренние логи Hermes

/etc/systemd/system/
└─ hermes-agent.service        # systemd-юнит
```

## Что происходит при сообщении

1. Пользователь пишет в Telegram
2. Hermes через polling получает update
3. Проверяется allowlist (если задан `TELEGRAM_ALLOWED_USER_IDS`)
4. Сообщение → активный профиль
5. Hermes собирает контекст: история диалога + релевантная память + SOUL.md
6. Если задача требует скилла (поиск в вебе, генерация картинки) — вызывает скилл
7. Финальный промпт → OpenRouter → LLM
8. Ответ → Hermes сохраняет в память (auto-summarization) → шлёт в Telegram

## Почему polling, а не webhook

- Не нужен домен и TLS
- Не нужно открывать входящий порт
- Меньше поверхность атаки
- Проще ставить — нет nginx и certbot
- Лаг 50-200 мс, не критично для чата

Webhook нужен только при тысячах сообщений в секунду — для личных и SMB-ботов polling оптимален.

## Безопасность по умолчанию

- `TELEGRAM_ALLOWED_USER_IDS` (опционально, рекомендуется для личных профилей)
- `chmod 600 config.env`
- ufw + SSH-ключ (см. `docs/08_ssh_hardening.md`)
- Никаких открытых портов, никакого Docker socket, никаких external write скиллов без явного разрешения
- Hermes по умолчанию работает в режиме `workspace-write` (читает/пишет в свою песочницу, не трогает систему)
