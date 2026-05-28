#!/usr/bin/env bash
# AgentForge — interactive installer for Hermes Agent Telegram bot
# Usage (in VPS web console):
#   bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)
#
# Or with env vars (non-interactive):
#   TG_TOKEN=... OR_KEY=... PROFILE=assistant bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)

set -euo pipefail

# ---------- styling ----------
B="\033[1m"; R="\033[0m"; G="\033[32m"; Y="\033[33m"; C="\033[36m"; X="\033[31m"
say()  { printf "${C}▸${R} %s\n" "$*"; }
ok()   { printf "${G}✓${R} %s\n" "$*"; }
warn() { printf "${Y}!${R} %s\n" "$*"; }
fail() { printf "${X}✗${R} %s\n" "$*" >&2; exit 1; }
hr()   { printf "${C}%s${R}\n" "────────────────────────────────────────"; }

clear || true
cat <<'BANNER'

    █████╗  ██████╗ ███████╗███╗   ██╗████████╗
   ██╔══██╗██╔════╝ ██╔════╝████╗  ██║╚══██╔══╝
   ███████║██║  ███╗█████╗  ██╔██╗ ██║   ██║
   ██╔══██║██║   ██║██╔══╝  ██║╚██╗██║   ██║
   ██║  ██║╚██████╔╝███████╗██║ ╚████║   ██║
   ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚═╝  ╚═══╝   ╚═╝
              F O R G E   ⚒
   Telegram-агент на базе Hermes за 5 минут
   Бесплатная модель + ~$5/мес за VPS = твой ИИ

BANNER
hr

# ---------- preflight ----------
[ "$(id -u)" -eq 0 ] || fail "Запусти от root (или sudo bash <(curl ...))"

if [ ! -f /etc/os-release ]; then fail "Не Ubuntu/Debian"; fi
. /etc/os-release
case "$ID" in
  ubuntu|debian) ok "ОС: $PRETTY_NAME" ;;
  *) warn "ОС $PRETTY_NAME не тестировалась. Продолжаем на свой страх и риск." ;;
esac

ARCH="$(uname -m)"
[ "$ARCH" = "x86_64" ] || [ "$ARCH" = "aarch64" ] || fail "Архитектура $ARCH не поддерживается"
ok "Архитектура: $ARCH"

command -v curl >/dev/null 2>&1 || apt-get install -y curl >/dev/null 2>&1 || fail "curl не установлен"
command -v jq >/dev/null 2>&1 || apt-get install -y jq >/dev/null 2>&1 || warn "jq не поставился — валидация будет короче"
ok "Базовые утилиты на месте"
hr

# ---------- inputs ----------
TG_TOKEN="${TG_TOKEN:-}"
OR_KEY="${OR_KEY:-}"
PROFILE="${PROFILE:-}"

ask_tg() {
  while [ -z "$TG_TOKEN" ]; do
    say "Шаг 1/3 — Telegram Bot Token"
    echo "Открой @BotFather в Telegram → /newbot → скопируй токен."
    printf "${B}Telegram Bot Token:${R} "
    read -r TG_TOKEN
    [ -z "$TG_TOKEN" ] && warn "Пусто, повтори"
  done
  say "Проверяю токен через Telegram API..."
  RESP="$(curl -fsS "https://api.telegram.org/bot${TG_TOKEN}/getMe" || true)"
  if echo "$RESP" | grep -q '"ok":true'; then
    BOT_NAME="$(echo "$RESP" | grep -o '"username":"[^"]*"' | head -1 | cut -d'"' -f4)"
    ok "Бот @${BOT_NAME} — токен валиден"
  else
    warn "Токен невалидный или API недоступен"
    TG_TOKEN=""
    ask_tg
  fi
}

ask_or() {
  while [ -z "$OR_KEY" ]; do
    say "Шаг 2/3 — OpenRouter API Key"
    echo "Получи на https://openrouter.ai/keys"
    echo ""
    echo "${B}Бесплатно:${R} модель ${G}Hermes 3 405B${R} доступна без оплаты"
    echo "  (лимит ~20 запросов/мин — хватает для личного бота)"
    echo "${B}Платно \$5:${R} тысячи сообщений на топ-моделях"
    echo ""
    echo "${B}Альтернатива:${R} Nous Portal Plus \$20/мес — все скиллы Hermes"
    echo "  (картинки, web-поиск, голос) включены. Подключается потом"
    echo "  по docs/04_openrouter.md."
    echo ""
    printf "${B}OpenRouter API Key:${R} "
    read -r OR_KEY
    [ -z "$OR_KEY" ] && warn "Пусто, повтори"
  done
  say "Проверяю ключ через OpenRouter API..."
  RESP="$(curl -fsS -H "Authorization: Bearer ${OR_KEY}" https://openrouter.ai/api/v1/auth/key || true)"
  if echo "$RESP" | grep -q '"data"'; then
    LIMIT="$(echo "$RESP" | grep -o '"limit":[^,}]*' | head -1 | cut -d':' -f2)"
    ok "OpenRouter ключ валиден (лимит: ${LIMIT:-free tier})"
  else
    warn "Ключ невалидный"
    OR_KEY=""
    ask_or
  fi
}

ask_profile() {
  if [ -n "$PROFILE" ]; then ok "Профиль: $PROFILE"; return; fi
  say "Шаг 3/3 — Какого бота делаем?"
  cat <<EOF

  ${B}1)${R} assistant   — Личный ассистент (память, расписание, веб-поиск)
  ${B}2)${R} coach       — Коуч-собеседник (дневник, рефлексия)
  ${B}3)${R} copywriter  — Копирайтер (статьи, посты, твой стиль)
  ${B}4)${R} smm         — SMM-менеджер (контент-план, картинки, расписание)
  ${B}5)${R} consultant  — Консультант для клиентов (база знаний, эскалация)
  ${B}6)${R} sdr         — Продажник / SDR (квалификация лидов)

EOF
  printf "${B}Выбери [1-6]:${R} "
  read -r CHOICE
  case "$CHOICE" in
    1) PROFILE="assistant" ;;
    2) PROFILE="coach" ;;
    3) PROFILE="copywriter" ;;
    4) PROFILE="smm" ;;
    5) PROFILE="consultant" ;;
    6) PROFILE="sdr" ;;
    *) warn "Не понял, ставлю assistant"; PROFILE="assistant" ;;
  esac
  ok "Выбран: $PROFILE"
}

ask_tg
hr
ask_or
hr
ask_profile
hr

# ---------- install ----------
say "Ставлю Hermes Agent (это займёт 1-3 минуты)..."
if command -v hermes >/dev/null 2>&1; then
  ok "Hermes уже установлен — пропускаю"
else
  # Официальный установщик от Nous Research
  curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
  ok "Hermes установлен"
fi

# ---------- profile ----------
HERMES_HOME="${HERMES_HOME:-/root/.hermes}"
mkdir -p "$HERMES_HOME/profiles/$PROFILE"

say "Загружаю профиль $PROFILE..."
curl -fsSL "https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/profiles/${PROFILE}/SOUL.md" \
  -o "$HERMES_HOME/profiles/$PROFILE/SOUL.md" \
  || fail "Не смог скачать профиль $PROFILE"
ok "Профиль $PROFILE загружен"

# ---------- config ----------
say "Сохраняю секреты..."
cat > "$HERMES_HOME/config.env" <<EOF
TELEGRAM_BOT_TOKEN=$TG_TOKEN
OPENROUTER_API_KEY=$OR_KEY
HERMES_PROFILE=$PROFILE
HERMES_LLM_MODEL=nousresearch/hermes-3-llama-3.1-405b:free
EOF
chmod 600 "$HERMES_HOME/config.env"
ok "Секреты записаны в $HERMES_HOME/config.env (chmod 600)"

# ---------- systemd ----------
say "Поднимаю systemd-сервис..."
cat > /etc/systemd/system/hermes-agent.service <<EOF
[Unit]
Description=Hermes Agent (AgentForge)
After=network.target

[Service]
Type=simple
EnvironmentFile=$HERMES_HOME/config.env
ExecStart=/usr/local/bin/hermes serve --profile \${HERMES_PROFILE} --gateway telegram
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now hermes-agent.service >/dev/null 2>&1
sleep 3

if systemctl is-active --quiet hermes-agent.service; then
  ok "hermes-agent.service запущен"
else
  warn "Сервис не стартовал — смотри: journalctl -u hermes-agent -n 50"
fi
hr

# ---------- success ----------
echo ""
ok "${B}Готово!${R}"
echo ""
echo "  Открой в Telegram: ${G}@${BOT_NAME:-твой_бот}${R}"
echo "  Напиши: /start"
echo ""
echo "  Логи:        ${C}journalctl -u hermes-agent -f${R}"
echo "  Перезапуск:  ${C}systemctl restart hermes-agent${R}"
echo "  Профиль:     ${C}$HERMES_HOME/profiles/$PROFILE/SOUL.md${R}"
echo ""
echo "  Что-то сломалось? Скопируй промпт для Claude Code / Codex:"
echo "  ${C}https://github.com/Djakonda2707/agentforge-kit/blob/main/LLM_DEPLOY_PROMPT.md${R}"
echo ""
hr
