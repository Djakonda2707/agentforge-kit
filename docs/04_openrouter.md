# 04. Провайдер «мозгов» — OpenRouter или Nous Portal

AgentForge работает с двумя провайдерами. По умолчанию ставим **OpenRouter с бесплатной моделью** — ноль затрат. Если хочется все скиллы Hermes из коробки (картинки, web search, голос) — переключайся на Nous Portal.

## Сравнение

| | OpenRouter | Nous Portal |
|---|---|---|
| **Цена входа** | $0 (бесплатная Hermes 3 405B) | $20/мес (Plus) |
| **Скорость на бесплатной модели** | ~20 req/min лимит | без лимита |
| **Web search / картинки / TTS / browser** | ❌ нужно отдельно платить (Firecrawl, FAL) | ✅ всё включено в подписку |
| **300+ моделей** | ✅ | ✅ |
| **Кому подходит** | Личный бот, бюджет 0 | Бизнес-бот, нужны все скиллы |

**Дефолт AgentForge: OpenRouter + бесплатная Hermes 3 405B.** Этого хватит для 95% юзеров.

## Вариант A — OpenRouter (бесплатный, по умолчанию)

## Регистрация — ключ можно получить бесплатно

1. https://openrouter.ai/ → **Sign in**
2. Войти через Google или email
3. **Keys** → **Create Key** → дай имя, например `hermes-bot`
4. Скопируй ключ (начинается с `sk-or-v1-...`) — больше его показать не дадут
5. Сохрани в надёжном месте

**Пополнять баланс не обязательно** — по умолчанию AgentForge использует бесплатную модель.

## Бесплатная модель (по умолчанию)

`nousresearch/hermes-3-llama-3.1-405b:free`

- **Цена**: $0
- **Лимит**: ~20 запросов/минуту, ~200/час, ~1000/день (свободного тира OpenRouter)
- **Качество**: 405B Hermes — это та же модель, которую крутит сам Nous Research, очень мощная
- **Минусы**: иногда медленнее, может временно отвалиться при пиковой нагрузке OpenRouter

Для **личного бота с одним пользователем** этого хватит с большим запасом.

## Когда стоит пополнить (~$5)

- Делаешь бота для бизнеса (бизнес-консультант, SDR) — там качество ответа = деньги
- Несколько пользователей пишут одновременно
- Хочется topовых моделей: Claude Sonnet 4.5, GPT-4.1, Opus

$5 хватает на **месяцы** использования. Расход:
- ~$0.50 за 1M токенов на Hermes 70B (paid)
- ~$3 за 1M на Claude Sonnet 4.5
- Среднее сообщение туда-обратно: ~3000 токенов

## Смена модели

В `/root/.hermes/config.env`:
```
HERMES_LLM_MODEL=anthropic/claude-sonnet-4.5
```

Перезапуск:
```
systemctl restart hermes-agent
```

Список всех моделей и цен: https://openrouter.ai/models

**Рекомендации по моделям:**

| Профиль | Бесплатно (по умолчанию) | Платно (рекомендуем) | Почему платно лучше |
|---|---|---|---|
| `assistant`, `coach` | `nousresearch/hermes-3-llama-3.1-405b:free` | `nousresearch/hermes-3-llama-3.1-70b` | Быстрее, без лимита запросов |
| `copywriter` | `nousresearch/hermes-3-llama-3.1-405b:free` | `anthropic/claude-sonnet-4.5` | Лучше всех с текстами |
| `smm` | `nousresearch/hermes-3-llama-3.1-405b:free` | `anthropic/claude-sonnet-4.5` | Креатив + удержание стиля |
| `consultant`, `sdr` | `meta-llama/llama-3.3-70b-instruct:free` | `openai/gpt-4.1` или `claude-sonnet-4.5` | Бизнес = точность важнее цены |

## Другие бесплатные модели (если 405B Hermes медленный)

```
meta-llama/llama-3.3-70b-instruct:free
google/gemini-2.0-flash-exp:free
mistralai/mistral-small-24b-instruct:free
deepseek/deepseek-chat-v3:free
```

Все доступны через OpenRouter без баланса.

## Вариант B — Nous Portal (платный, со всеми скиллами)

[Nous Portal](https://portal.nousresearch.com/) — официальная подписка от Nous Research, авторов Hermes. В неё входят:

- 300+ моделей (Hermes 3/4, Claude, GPT, Llama и пр.)
- **Tool Gateway** — встроенные скиллы Hermes работают из коробки:
  - Web search через Firecrawl
  - Генерация картинок через FAL
  - TTS через OpenAI
  - Browser automation через Browser Use
- Без rate-лимитов

**Цена**: $20/мес (Plus). Окупается если используешь web-поиск / картинки / голос — отдельные подписки на это стоят $100+/мес.

### Когда переключаться на Nous Portal

- Делаешь SMM-бота (нужны картинки массово)
- Делаешь ресёрчера (массовый web search)
- Делаешь голосового ассистента (TTS)
- Бизнес-бот с трафиком — упёрся в лимиты бесплатного OpenRouter

### Как переключить

1. Зарегистрироваться на https://portal.nousresearch.com/
2. Купить Plus
3. Получить API-ключ Portal
4. В `/root/.hermes/config.env` заменить:
   ```
   # Было:
   OPENROUTER_API_KEY=sk-or-v1-...
   
   # Стало:
   NOUS_PORTAL_API_KEY=...
   HERMES_PROVIDER=nous-portal
   ```
5. `systemctl restart hermes-agent`

Память, профили, всё остальное — без изменений.

## Какой выбрать сейчас

Начни с **OpenRouter (бесплатно)**. Поработай неделю — поймёшь, упёрся ли в лимиты, нужны ли скиллы. Если да — переключайся на Nous Portal одним изменением в `config.env`. Не наоборот: платить за то, что может не понадобиться, плохая стратегия.

## Лимиты безопасности

В личном кабинете OpenRouter:
- **Settings** → **Limits** → ограничь дневной расход (`Daily limit: $1`) — спасёт от взлома или зацикленного бота
- **Keys** → можно сделать **отдельный ключ** для каждого бота и поставить ему свой `credit_limit`

## Альтернативы (если не зайдёт OpenRouter)

- **Anthropic API напрямую** (`anthropic/claude-...`) — но Hermes по умолчанию ходит через OpenRouter
- **Together AI** / **Fireworks** — дешевле для Hermes-моделей, но интеграция с Hermes сложнее
- **Локальный LLM** через Ollama (vLLM, llama.cpp) — но это требует GPU и совсем другой сетап

Для MVP — OpenRouter оптимально.

## Если бот не отвечает

Первое что проверить — баланс и валидность ключа:
```bash
source /root/.hermes/config.env
curl -fsS -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  https://openrouter.ai/api/v1/auth/key | jq
```

Должно вернуться JSON с твоим лимитом. Если ошибка 401 — ключ невалидный. Если `"usage": 5.0, "limit": 5.0` — кончились деньги.
