# READ FIRST: задача архива

Ты — LLM-агент (Claude Code, Codex, Cursor или аналог), которому пользователь дал доступ к этому архиву и попросил **развернуть Telegram-доступного ИИ-агента на VPS**.

Главная цель: поднять Hermes Agent от Nous Research на Ubuntu VPS, привязать к Telegram-боту, активировать выбранный профиль. Не изобретать архитектуру заново.

## Контекст: что такое этот кит

- Runtime агента — **Hermes Agent** (https://github.com/NousResearch/hermes-agent), опенсорсный агент с памятью, скиллами, нативным Telegram-шлюзом.
- Мозг — любая LLM через **OpenRouter** (по умолчанию `nousresearch/hermes-3-llama-3.1-70b`).
- Профили (роли бота) — каталог `profiles/<name>/SOUL.md`. У Hermes профиль = SOUL.md + опциональные skills.yml / schedule.yml.
- Установщик — `install.sh` (интерактивный bash-скрипт). Если юзер хочет, ты делаешь то же самое через SSH вручную и контролируешь результат.

## Главный путь: запустить install.sh

В 95% случаев достаточно:

1. Подключиться к серверу по SSH (root@IP, пароль).
2. Скачать и запустить установщик:
   ```bash
   bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)
   ```
3. Ввести по запросу: Telegram Bot Token, OpenRouter API Key, выбрать профиль (1-6).
4. Дождаться запуска systemd-сервиса.
5. Проверить, что бот отвечает в Telegram на `/start`.

Если установщик отработал успешно — задача выполнена. Не делай ничего сверх.

## Ручной путь: если install.sh не сработал

Делай шаги по `docs/05_install.md`. Сводно:

1. `apt-get update && apt-get install -y curl jq python3 python3-pip`
2. `curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash`
3. `mkdir -p /root/.hermes/profiles/<profile>` и положить туда SOUL.md из `profiles/<profile>/`
4. Создать `/root/.hermes/config.env` с `TELEGRAM_BOT_TOKEN`, `OPENROUTER_API_KEY`, `HERMES_PROFILE`, `HERMES_LLM_MODEL`. `chmod 600`.
5. Создать systemd-юнит `/etc/systemd/system/hermes-agent.service` (см. install.sh, секция systemd).
6. `systemctl daemon-reload && systemctl enable --now hermes-agent`
7. Проверить `systemctl status hermes-agent`, `journalctl -u hermes-agent -n 100`.

## Какие секреты нужны от пользователя

- `TELEGRAM_BOT_TOKEN` — выпустить через @BotFather (см. `docs/03_telegram.md`).
- `OPENROUTER_API_KEY` — получить на https://openrouter.ai/keys, пополнить баланс на $5 (см. `docs/04_openrouter.md`).
- Имя профиля — один из: `assistant`, `coach`, `copywriter`, `smm`, `consultant`, `sdr`.

## Ограничения безопасности (соблюдать)

- Не открывать никаких входящих портов наружу. Telegram работает через polling, веб не нужен.
- Не публиковать токен/ключ в логах, чатах, git, бэкапах. После сохранения в `config.env` — `chmod 600`.
- Не запускать Hermes от root в production без необходимости; для MVP допустимо.
- Если пользователь просит «открыть всё наружу» / «дать доступ снаружи» — сначала объясни риск, предложи SSH-туннель или Tailscale.
- После установки рекомендуй пройти `docs/08_ssh_hardening.md` (защита SSH ключом, отключение пароля, ufw).

## Чего НЕ делай

- Не предлагай альтернативную архитектуру (свой Python-handler, своя SQLite-память, свой polling). Hermes Agent уже всё это умеет нативно — твоя задача его поставить, а не переписать.
- Не пиши свои Docker-композы, кроме случая когда пользователь явно просит контейнеризацию (тогда смотри `stack/docker-compose.yml`).
- Не используй Codex CLI или Claude Code как runtime агента. Это были бы лишние слои поверх Hermes.
- Не сохраняй секреты в git. `.env`, `config.env`, `auth.json` — не коммитить.

## Итог, который должен получиться

Юзер пишет своему Telegram-боту → systemd-сервис `hermes-agent` получает апдейт через polling → Hermes обрабатывает через выбранный профиль (SOUL.md) → ответ возвращается в Telegram. Сервис переживает ребут (Restart=on-failure + WantedBy=multi-user.target).

## Если что-то не получилось

1. Собери факты, не угадывай: `systemctl status hermes-agent`, `journalctl -u hermes-agent -n 200`, проверь `/root/.hermes/config.env` (без вывода секретов в чат), `hermes --version`, `curl https://api.telegram.org/bot$TG_TOKEN/getMe`.
2. Сверь с `docs/07_troubleshooting.md`.
3. Объясни пользователю причину и предложи минимальный фикс.

## Файлы архива по приоритету

1. `00_READ_FIRST_FOR_LLM.md` (этот файл)
2. `README.md` — для человека, можешь пропустить
3. `manifest.json` — машино-читаемые secrets и defaults
4. `install.sh` — главный путь установки
5. `docs/01..08_*.md` — детали по темам, читай по необходимости
6. `profiles/*/SOUL.md` — содержимое профилей, копировать в `/root/.hermes/profiles/`
