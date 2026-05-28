# Промпт для AI-ассистента (Claude Code / Codex / Cursor)

Скопируй текст ниже целиком и вставь в Claude Code / Codex / Cursor. Вставь реальные IP, пароль и токены вместо `ВАШ_*`.

---

```
Поставь мне Telegram ИИ-агента AgentForge на VPS. Сначала прочитай в этом репо:
1. 00_READ_FIRST_FOR_LLM.md
2. install.sh
3. docs/ по необходимости

Не предлагай альтернативную архитектуру. Не переписывай Hermes Agent. Не используй Codex CLI или Claude Code как runtime. Твоя задача — поставить Hermes Agent от Nous Research через официальный установщик и подключить выбранный профиль.

Данные сервера:
IP: ВАШ_IP
Пользователь: root
Пароль: ВАШ_ROOT_ПАРОЛЬ

Секреты:
Telegram Bot Token: ВАШ_TELEGRAM_TOKEN
OpenRouter API Key: ВАШ_OPENROUTER_КЛЮЧ
Профиль: ВАШ_ПРОФИЛЬ (один из: assistant, coach, copywriter, smm, consultant, sdr)

Порядок действий:
1. Подключись по SSH.
2. Проверь ОС: должна быть Ubuntu 22.04+ или Debian 12+.
3. Запусти install.sh с env-переменными, чтобы не было интерактивности:
   TG_TOKEN=... OR_KEY=... PROFILE=... bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)
4. Если install.sh упал — собери факты (systemctl status, journalctl, getMe через Telegram API, проверь config.env без вывода секретов), почини, проверь заново.
5. Убедись, что systemd-сервис hermes-agent активен и enabled.
6. Проверь Telegram getMe для бота — выведи username бота.
7. Скажи юзеру написать боту /start и подтверди, что ответ пришёл.
8. После успеха предложи пройти docs/08_ssh_hardening.md.

Ограничения:
- Не открывай входящие порты наружу.
- Не публикуй токены в логах/выводе.
- chmod 600 на config.env.
- Не запускай rm -rf, dd, mkfs без подтверждения.

В конце покажи:
- Какие команды были выполнены.
- Где лежат config.env, профиль, systemd-юнит.
- Как смотреть логи (journalctl -u hermes-agent -f).
- Как перезапустить (systemctl restart hermes-agent).
- Как сменить профиль (отредактировать config.env и перезапустить).
- Как сделать backup (что бэкапить: ~/.hermes/).
```

---

## Альтернативный промпт — для починки после неудачной установки

```
Подключись к моему серверу и почини установку AgentForge.

IP: ВАШ_IP
root пароль: ВАШ_ПАРОЛЬ

Сначала собери факты (не предлагай решения до сбора):
1. systemctl status hermes-agent
2. journalctl -u hermes-agent -n 200 --no-pager
3. cat /root/.hermes/config.env | sed 's/=.*/=REDACTED/' (показать только ключи без значений)
4. ls -la /root/.hermes/profiles/
5. hermes --version
6. curl -fsS "https://api.telegram.org/bot$(grep TELEGRAM_BOT_TOKEN /root/.hermes/config.env | cut -d= -f2)/getMe"

После этого:
- Объясни причину сбоя.
- Предложи минимальный фикс.
- Дождись моего «да» перед изменениями.
- Применяй фикс, проверяй заново.

Не делай:
- Не переустанавливай Hermes с нуля без необходимости.
- Не удаляй config.env или профили.
- Не открывай порты наружу.
```

---

## Альтернативный промпт — добавить второй профиль

```
Добавь мне второй профиль AgentForge на сервер.

IP: ВАШ_IP
root пароль: ВАШ_ПАРОЛЬ
Профиль: ВАШ_ВТОРОЙ_ПРОФИЛЬ (assistant/coach/copywriter/smm/consultant/sdr)

Что сделать:
1. Подключись по SSH.
2. Скачай profiles/<name>/SOUL.md из репо AgentForge.
3. Положи в /root/.hermes/profiles/<name>/SOUL.md.
4. Покажи мне, как переключаться между профилями (через config.env или CLI hermes profile use <name>).
5. Не трогай config.env существующего профиля без подтверждения.
```
