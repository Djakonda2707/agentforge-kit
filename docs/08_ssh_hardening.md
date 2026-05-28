# 08. Защита SSH после установки

Без этого шага сервер будет долбиться брутфорсами 24/7. С password-аутентификацией — это вопрос времени до взлома.

## Цель

После шагов ниже:
- Вход по SSH-ключу работает
- Вход по паролю отключён
- ufw разрешает только 22/tcp на вход
- Root-вход только по ключу

## Главное правило безопасности

**Не отключай пароль, пока не проверил вход по ключу вторым подключением.** Иначе можешь сам себя заблокировать.

## Шаг 1 — Сгенерировать SSH-ключ на своём компьютере

На своём ноуте (Windows / macOS / Linux), не на сервере:

```bash
ssh-keygen -t ed25519 -C "agentforge"
```

Жми Enter на всё (пароль на ключ опционально — рекомендуется).

Покажет:
```
Your public key has been saved in ~/.ssh/id_ed25519.pub
```

Скопируй содержимое публичного ключа:
```bash
cat ~/.ssh/id_ed25519.pub
```

Должно начинаться с `ssh-ed25519 AAAA...` и заканчиваться на твой комментарий.

## Шаг 2 — Положить ключ на сервер

В веб-консоли сервера (от root):

```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
cat >> ~/.ssh/authorized_keys <<'EOF'
ssh-ed25519 AAAA...твой_публичный_ключ... agentforge
EOF
chmod 600 ~/.ssh/authorized_keys
```

## Шаг 3 — Проверить вход по ключу (новое окно!)

На своём ноуте, **в новом терминале** (старая веб-консоль остаётся открытой):

```bash
ssh root@ВАШ_IP
```

Должен зайти без запроса пароля. Если просит пароль — что-то с ключом, не отключай пароль до починки!

## Шаг 4 — Отключить пароль и root-вход по паролю

Только когда шаг 3 успешен, в любой активной SSH-сессии:

```bash
sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/^#*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
sed -i 's/^#*ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config

# проверь синтаксис
sshd -t

# применить
systemctl reload sshd
```

## Шаг 5 — Проверить, что пароль больше не работает

В третьем терминале (старые сессии не закрывай!):

```bash
ssh -o PreferredAuthentications=password -o PubkeyAuthentication=no root@ВАШ_IP
```

Должно вылететь с `Permission denied (publickey)`. Это успех.

## Шаг 6 — Включить ufw

```bash
apt-get install -y ufw
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw --force enable
ufw status verbose
```

Должно показать:
```
Status: active
...
22/tcp                     ALLOW IN    Anywhere
```

## Шаг 7 — fail2ban (опционально, но рекомендуется)

```bash
apt-get install -y fail2ban
systemctl enable --now fail2ban
fail2ban-client status sshd
```

Будет банить IP после 5 неудачных попыток.

## Через AI-ассистента

Если не хочется делать руками — скопируй этот промпт в Claude Code / Codex:

```
Подключись к моему серверу и аккуратно настрой защиту SSH по docs/08_ssh_hardening.md из AgentForge Kit.

Важно: не заблокируй меня. Действуй безопасно:
1. Сначала проверь текущий SSH, ufw, sshd.
2. Оставь текущую сессию открытой.
3. Добавь мой публичный ключ (попроси у меня, я сейчас сгенерирую).
4. Проверь вторым новым подключением, что вход по ключу работает.
5. Только после успеха отключи пароль.
6. Включи ufw с deny incoming + allow 22/tcp.
7. После всех изменений проверь, что текущая сессия не оборвалась.

Данные сервера:
IP: ВАШ_IP
root пароль: ВАШ_ПАРОЛЬ
```

AI пройдёт по шагам безопасно.

## Если заблокировал себя

В DigitalOcean: **Console** в веб-панели всегда доступен через VNC, даже без SSH. Зайди через него, откати изменения:
```bash
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl reload sshd
```

В Aeza: то же через VNC-консоль в личном кабинете.

Веб-консоль не зависит от SSH-конфига — это спасательный круг.
