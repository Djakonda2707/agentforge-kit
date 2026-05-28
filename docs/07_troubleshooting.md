# 07. Что делать если не работает

## Сначала собрать факты

Не правь наугад. Запусти эти 4 команды и прочитай вывод:

```bash
systemctl status hermes-agent --no-pager
journalctl -u hermes-agent -n 100 --no-pager
ls -la /root/.hermes/
hermes --version 2>/dev/null || echo "Hermes не установлен"
```

## Типовые проблемы

### Бот не отвечает на /start

**Проверь:**
1. Сервис активен: `systemctl is-active hermes-agent` → должно быть `active`
2. Логи: `journalctl -u hermes-agent -n 50` → ищи `ERROR` или `Unauthorized`
3. Токен валиден:
   ```bash
   source /root/.hermes/config.env
   curl -fsS "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getMe"
   ```
   Должен вернуть JSON с `"ok":true`.

**Чаще всего**: токен скопирован с пробелом или старый. Перепроверь в @BotFather, обнови в `config.env`, `systemctl restart hermes-agent`.

### Сервис падает (Restart loop)

```bash
journalctl -u hermes-agent -n 200 --no-pager | tail -50
```

Ищи строку с `Error:` или `Traceback`. Часто:
- `OpenRouter 401` → невалидный ключ
- `OpenRouter 402` → закончились кредиты, пополни на openrouter.ai
- `Profile not found` → проверь `ls /root/.hermes/profiles/`, что папка с твоим профилем существует и в ней есть `SOUL.md`
- `Address already in use` → есть второй процесс, убей: `pkill hermes && systemctl start hermes-agent`

### Hermes установлен но команды нет

```bash
which hermes
# если пусто:
ls /usr/local/bin/hermes /root/.local/bin/hermes 2>/dev/null
```

Если есть в `~/.local/bin` — добавь в PATH:
```bash
echo 'export PATH=$PATH:~/.local/bin' >> ~/.bashrc
source ~/.bashrc
```

Или укажи полный путь в systemd-юните (`ExecStart=/root/.local/bin/hermes ...`), `systemctl daemon-reload && systemctl restart hermes-agent`.

### Telegram отвечает с задержкой 10+ секунд

Это норма для первого сообщения после простоя — LLM поднимается. Если **каждое** сообщение тормозит:
- Смотри `htop` — может быть лимит CPU/RAM. На 2 GB сервере хватает, но если запустил тяжёлую модель типа `claude-opus` — смени на `hermes-3-70b`.
- Проверь скорость API: `time curl https://openrouter.ai/api/v1/models > /dev/null`

### Бот отвечает дважды

Скорее всего запущено два процесса. Проверка:
```bash
ps aux | grep hermes
```

Убей лишние: `pkill -f hermes && systemctl restart hermes-agent`.

Если повторяется — посмотри, нет ли активного `polling` из другой среды (Docker контейнер, screen-сессия): `docker ps`, `screen -ls`.

### Сервер ребутнулся, бот не поднялся

Сервис должен переживать ребут (`WantedBy=multi-user.target` + `Restart=on-failure`). Проверка:

```bash
systemctl is-enabled hermes-agent   # должно быть enabled
```

Если `disabled`:
```bash
systemctl enable hermes-agent
```

### `config.env` стёрся / сменил пароль OpenRouter

Восстанови вручную:
```bash
cat > /root/.hermes/config.env <<EOF
TELEGRAM_BOT_TOKEN=ВАШ_ТОКЕН
OPENROUTER_API_KEY=ВАШ_КЛЮЧ
HERMES_PROFILE=assistant
HERMES_LLM_MODEL=nousresearch/hermes-3-llama-3.1-70b
EOF
chmod 600 /root/.hermes/config.env
systemctl restart hermes-agent
```

## Если ничего не помогает

Открой `LLM_DEPLOY_PROMPT.md`, скопируй второй промпт («Альтернативный — для починки»), вставь свои IP и пароль в Claude Code / Codex / Cursor. AI зайдёт по SSH, соберёт факты, починит.

Или напиши в чат поддержки: https://t.me/agentforge_support — приложи **последние 50 строк** `journalctl -u hermes-agent`, **БЕЗ** содержимого `config.env` (там твои токены!).

## Что НЕ делать в попытке починить

- ❌ `rm -rf /root/.hermes` — потеряешь память бота
- ❌ Переустанавливать Hermes с нуля — обычно не нужно
- ❌ Открывать порты «чтобы заработало» — Hermes работает через polling, порты не нужны
- ❌ Запускать `hermes serve` вручную в SSH-сессии — она оборвётся при выходе. Только через systemd.
