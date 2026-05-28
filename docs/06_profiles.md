# 06. Профили (роли бота)

## Что такое профиль

Профиль — это «личность» бота. Файл `SOUL.md` определяет характер, стиль, что бот делает и чего не делает, какие скиллы использует.

```
~/.hermes/profiles/<name>/
├─ SOUL.md          # обязательный — характер
├─ skills.yml       # опционально — какие скиллы включены
└─ schedule.yml     # опционально — cron-задачи
```

## 6 встроенных профилей AgentForge

| Профиль | Кому | Скиллы |
|---|---|---|
| `assistant` | Личный ассистент, расписание, ресёрч | memory, cron, web_search |
| `coach` | Дневник, рефлексия, собеседник | memory, cron |
| `copywriter` | Тексты в твоём стиле | memory, web_search |
| `smm` | Контент-план, посты, картинки | memory, cron, image_gen, web_search |
| `consultant` | Бизнес-консультант для клиентов | memory, rag, analytics |
| `sdr` | Квалификация лидов | memory, rag |

## Как сменить профиль

В `/root/.hermes/config.env`:
```
HERMES_PROFILE=coach
```

Перезапуск:
```
systemctl restart hermes-agent
```

При смене профиля **память сохраняется**. Бот «вспомнит» тебя, но будет вести себя иначе.

## Как поставить второй профиль (параллельно с первым)

Нужен второй Telegram-бот и второй systemd-сервис:

1. Создай второго бота в @BotFather, получи второй токен
2. Создай вторую папку профиля:
   ```bash
   mkdir -p /root/.hermes-2/profiles/<name>
   cp profile-SOUL.md /root/.hermes-2/profiles/<name>/SOUL.md
   ```
3. Создай `config-2.env`:
   ```bash
   cat > /root/.hermes-2/config.env <<EOF
   TELEGRAM_BOT_TOKEN=ВТОРОЙ_ТОКЕН
   OPENROUTER_API_KEY=ТОТ_ЖЕ_КЛЮЧ
   HERMES_PROFILE=<name>
   HERMES_HOME=/root/.hermes-2
   EOF
   chmod 600 /root/.hermes-2/config.env
   ```
4. Создай второй systemd-юнит `hermes-agent-2.service` (копия первого с `EnvironmentFile=/root/.hermes-2/config.env`)
5. `systemctl daemon-reload && systemctl enable --now hermes-agent-2`

Проще всего — попросить Claude Code / Codex через промпт из `LLM_DEPLOY_PROMPT.md` («добавить второй профиль»).

## Кастомизация SOUL.md

`SOUL.md` — это обычный Markdown. Бери готовый шаблон и правь под себя:

```bash
nano /root/.hermes/profiles/assistant/SOUL.md
systemctl restart hermes-agent
```

Что менять чаще всего:
- Имя бота, обращение к юзеру (на «ты» / на «вы»)
- Стиль ответов (короче / длиннее, формальнее / разговорнее)
- Время автоматических сообщений (cron в `schedule.yml`)
- Список запрещённых тем
- Personality quirks (если хочешь характерного бота)

## Шаблон custom-профиля

Минимум — только SOUL.md:

```markdown
# SOUL — Имя профиля

## Кто я
[1-2 предложения, кем себя считает бот]

## Мой характер
- [3-5 пунктов]

## Что я делаю
- [список задач, которые решаешь]

## Память
- [что запоминать]

## Что я НЕ делаю
- [явные запреты]

## Первое сообщение
[как представляешься юзеру]
```

Этого достаточно для рабочего профиля. Скиллы и расписание добавляешь по мере надобности.

## Скиллы (skills.yml)

Опциональный файл рядом с SOUL.md. Включает/отключает конкретные скиллы Hermes:

```yaml
enabled_skills:
  - memory
  - cron
  - web_search
  - web_extract
  - image_gen
  - voice

gateways:
  - telegram

memory:
  retention: long_term
  scope: per_user
  summarization: enabled
```

Полный список скиллов: https://hermes-agent.nousresearch.com/docs/skills

## Расписание (schedule.yml)

Cron-задачи бота. Бот сам пишет тебе в Telegram по расписанию:

```yaml
schedules:
  - name: morning
    cron: "0 9 * * *"
    prompt: "Напиши хозяину утреннюю сводку: что в календаре, дедлайны, погода."

  - name: weekly_review
    cron: "0 18 * * 0"
    prompt: "Сводка недели — что сделано, что отложено."
```

## Где брать ещё профили

- В Pro-тарифе AgentForge (новые шаблоны каждую неделю)
- Делаешь сам — пиши в чат поддержки, поможем отполировать
- Свой каталог на https://agentskills.io (общий маркетплейс скиллов и профилей для Hermes)
