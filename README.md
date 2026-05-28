# AgentForge Kit

Кит для запуска Telegram-доступного ИИ-агента на VPS за ~5 минут.

Под капотом: [Hermes Agent](https://github.com/NousResearch/hermes-agent) от Nous Research + OpenRouter как мозг. Юзер платит только за VPS (~400-600 ₽/мес) и OpenRouter ($5 разово).

## Два пути установки

### Простой — одна команда (рекомендуем)

В веб-консоли твоего VPS (DigitalOcean или Aeza) от root:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Djakonda2707/agentforge-kit/main/install.sh)
```

Установщик спросит:
1. Telegram Bot Token (создаётся через @BotFather)
2. OpenRouter API Key (получить на openrouter.ai)
3. Какого бота делаешь (1-6, стрелочками)

Через ~2 минуты бот живой.

### Через AI-ассистента — если у тебя есть Claude Code / Codex / Cursor

Открой [LLM_DEPLOY_PROMPT.md](./LLM_DEPLOY_PROMPT.md), скопируй промпт, вставь данные сервера. AI всё сделает сам, обработает ошибки, предложит защиту SSH.

## Где взять VPS

- **DigitalOcean** — международная карта, $200 кредитов бонус: https://m.do.co/c/32644aab5fe6
- **Aeza** — оплата картой МИР, от 400 ₽/мес: https://aeza.ru/?ref=476105

Минимальная конфигурация: Ubuntu 22.04+, 2 GB RAM, 20 GB SSD.

## Шаблоны ботов (профили)

| Профиль | Кто это |
|---|---|
| `assistant` | Личный ассистент с памятью и расписанием |
| `coach` | Коуч-собеседник, ведёт дневник |
| `copywriter` | Копирайтер в твоём стиле |
| `smm` | SMM с генерацией постов, картинок, расписанием |
| `consultant` | Бизнес-консультант для клиентов компании (RAG по базе знаний) |
| `sdr` | Продажник, квалифицирует лиды |

Каждый профиль = `profiles/<name>/SOUL.md` + опциональные `skills.yml` / `schedule.yml`.

## Структура

```
agentforge-kit/
├─ 00_READ_FIRST_FOR_LLM.md   # брифинг для AI-ассистента
├─ LLM_DEPLOY_PROMPT.md       # готовый промпт для копипаста в Claude Code / Codex
├─ install.sh                 # интерактивный установщик
├─ manifest.json              # машино-читаемые метаданные
├─ docs/
│   ├─ 01_architecture.md
│   ├─ 02_vps_setup.md
│   ├─ 03_telegram.md
│   ├─ 04_openrouter.md
│   ├─ 05_install.md
│   ├─ 06_profiles.md
│   ├─ 07_troubleshooting.md
│   └─ 08_ssh_hardening.md
├─ profiles/                  # SOUL.md шаблоны
│   ├─ assistant/
│   ├─ coach/
│   ├─ copywriter/
│   ├─ smm/
│   ├─ consultant/
│   └─ sdr/
└─ stack/                     # опциональный Docker-вариант
    └─ docker-compose.yml
```

## Безопасность

По умолчанию:
- Telegram через polling, **никаких открытых портов** наружу
- Hermes не имеет Docker socket доступа
- `config.env` с токенами — `chmod 600`
- Рекомендуется пройти `docs/08_ssh_hardening.md` сразу после установки

## Если что-то сломалось

1. Открой `docs/07_troubleshooting.md`
2. Или скопируй второй промпт из `LLM_DEPLOY_PROMPT.md` («Альтернативный промпт — для починки») в свой AI-ассистент

## Лицензия и атрибуция

AgentForge Kit — это обёртка-конфигурация для опенсорсного Hermes Agent. Hermes Agent — © Nous Research, лицензия MIT. Профили и SOUL.md — © AgentForge, лицензия MIT (свободно используйте).

## Купить установку под ключ

Не хочется разбираться? Можем поставить за тебя по AnyDesk за 5 000 ₽: https://agentforge-beta-pied.vercel.app#pricing

## Поддержка

Telegram: https://t.me/agentforge_support
