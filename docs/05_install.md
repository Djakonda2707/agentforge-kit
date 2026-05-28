# 05. Установка

## Главный путь — одна команда

В веб-консоли сервера от **root**:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)
```

Дальше:

1. Установщик спросит **Telegram Bot Token** — вставь (`Ctrl+Shift+V` в веб-консоли) → Enter. Дёрнет Telegram API для проверки, покажет username бота.
2. Установщик спросит **OpenRouter API Key** → вставь → Enter. Проверит баланс.
3. Установщик покажет 6 профилей (1-6), выбери цифру → Enter.
4. Дальше всё автоматом: установка зависимостей, Hermes Agent, профиль, systemd-юнит.

Через 1-3 минуты — `✓ Готово!` и инструкция, что делать дальше.

## Что делает установщик (под капотом)

```
1. apt-get install -y curl jq python3
2. curl ... install.sh от Nous Research | bash  ← официальный установщик Hermes
3. mkdir /root/.hermes/profiles/<profile>
4. curl <profile>/SOUL.md → /root/.hermes/profiles/<profile>/SOUL.md
5. echo TELEGRAM_BOT_TOKEN, OPENROUTER_API_KEY, ... > /root/.hermes/config.env
6. chmod 600 /root/.hermes/config.env
7. cat > /etc/systemd/system/hermes-agent.service
8. systemctl daemon-reload
9. systemctl enable --now hermes-agent
```

Прозрачно. Скрипт открытый: https://github.com/Djakonda2707/agentforge-kit/blob/main/install.sh — можешь читать перед запуском.

## Неинтерактивный режим

Для автоматизации (например, в облачном cloud-init):

```bash
TG_TOKEN="123:ABC..." \
OR_KEY="sk-or-v1-..." \
PROFILE="assistant" \
bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)
```

## Ручная установка (если установщик не сработал)

Иногда хочется контроля. Шаги вручную:

```bash
# 1. Установка Hermes Agent
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash

# 2. Профиль
PROFILE=assistant   # или coach, copywriter, smm, consultant, sdr
mkdir -p /root/.hermes/profiles/$PROFILE
curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/profiles/$PROFILE/SOUL.md \
  -o /root/.hermes/profiles/$PROFILE/SOUL.md

# 3. Секреты
cat > /root/.hermes/config.env <<EOF
TELEGRAM_BOT_TOKEN=ВАШ_ТОКЕН
OPENROUTER_API_KEY=ВАШ_КЛЮЧ
HERMES_PROFILE=$PROFILE
HERMES_LLM_MODEL=nousresearch/hermes-3-llama-3.1-70b
EOF
chmod 600 /root/.hermes/config.env

# 4. systemd
cat > /etc/systemd/system/hermes-agent.service <<EOF
[Unit]
Description=Hermes Agent (AgentForge)
After=network.target

[Service]
Type=simple
EnvironmentFile=/root/.hermes/config.env
ExecStart=/usr/local/bin/hermes serve --profile \${HERMES_PROFILE} --gateway telegram
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now hermes-agent

# 5. Проверка
systemctl status hermes-agent
journalctl -u hermes-agent -n 50
```

## Через AI-ассистента (Claude Code / Codex)

Если предпочитаешь чтобы ИИ-ассистент сам сделал — открой `LLM_DEPLOY_PROMPT.md`, скопируй промпт, вставь данные сервера. Удобно если хочется чтобы AI попутно настроил защиту SSH и проверил всё.

## Проверка успеха

После установки:

```bash
# сервис активен
systemctl is-active hermes-agent

# логи без ошибок
journalctl -u hermes-agent -n 30 --no-pager

# бот отвечает в Telegram на /start
```

Если /start не отвечает — `docs/07_troubleshooting.md`.
