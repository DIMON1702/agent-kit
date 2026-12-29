# agent-kit

Каркас для розробки з AI-агентами: від ідеї до релізу, з фазами, спеціалізованими агентами й запобіжниками в налаштуваннях. Версія 0.2.0 відповідає статті Anthropic [Rethinking Claude Code best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/) від 16.12.2026. Головна думка статті: найкраща практика тепер — не хитріший промпт, а налаштування довкола агента.

## Як влаштовано

| Частина | Що в ній | Як потрапляє в проєкт | Як оновлюється |
|---|---|---|---|
| `plugins/devflow/` — плагін Claude Code | агенти, фази (skills), hooks | встановлюється з цього репо як із marketplace | змінюєте тут, піднімаєте `version`, усі проєкти отримують оновлення |
| `template/` — каркас проєкту | AGENTS.md, CLAUDE.md, REVIEW.md, deny-правила, `scripts/check.sh`, CI, CODEOWNERS, verify-skill | копіюється скриптом `new-project.sh` | живе в проєкті й редагується під нього |
| `user-settings.example.json` | auto mode, sandbox, `ask` для push і kubectl, заборона читати `~/.ssh` | вручну зливаєте в `~/.claude/settings.json` | один раз на машину |

Чому три місця: правила, що мають діяти в усіх сесіях і для всіх, лежать у репо проєкту; ваші особисті межі довіри (що можна пушити, куди ходити мережею) — у ваших налаштуваннях; логіка роботи — у плагіні.

```
agent-kit/
├── .claude-plugin/marketplace.json
├── plugins/devflow/
│   ├── .claude-plugin/plugin.json      # version піднімати при кожній зміні
│   ├── agents/                         # 7 субагентів
│   ├── skills/                         # 14 команд /devflow:*
│   ├── hooks/hooks.json
│   └── scripts/
├── template/                           # копіюється в кожен новий проєкт
├── user-settings.example.json          # для ~/.claude/settings.json
└── scripts/new-project.sh, set-owner.sh
```

## Встановлення

Лише плагін, для всіх ваших проєктів:

```bash
claude plugin marketplace add DIMON1702/agent-kit
claude plugin install devflow@agent-kit
```

Оновлення:

```bash
claude plugin marketplace update agent-kit
claude plugin update devflow@agent-kit
```

Щоб користуватися ще й шаблоном проєкту, склонуйте репо:

```bash
git clone https://github.com/DIMON1702/agent-kit.git ~/code/agent-kit
```

У скопійованому шаблоні замініть `@OWNER` у `.github/CODEOWNERS` на свій логін GitHub.

Якщо робите власний форк, замініть `DIMON1702/agent-kit` на свій репозиторій у `template/.claude/settings.json` і в цьому README.

## Особисті налаштування (один раз на машину)

Замініть `OWNER` на свій логін GitHub і злийте `user-settings.example.json` у `~/.claude/settings.json`: ключі `autoMode`, `sandbox` і `permissions` додайте до наявних. Списки з `"$defaults"` лишайте з цим рядком, інакше ваш список замінить стандартний. Чернетку `autoMode` під себе можна отримати командою `/auto-mode-setup`.

Про sandbox: він обмежує все, що запускають команди, включно із залежностями під час тестів. Ціна така: git через SSH усередині не працює (пушите самі або через токен), а docker-тести краще ганяти в CI чи хмарній сесії. На Linux потрібні `bubblewrap` і `socat`. Тест-раннер і `docker` не додавайте в `excludedCommands`.

Якщо ваш форк приватний, Claude Code клонує marketplace вашими git-креденшелами: потрібен SSH-ключ в ssh-agent або `gh auth login && gh auth setup-git`.

Перевірка плагіна без публікації: `claude plugin validate .` і `claude --plugin-dir ./plugins/devflow`.

## Новий проєкт

```bash
~/code/agent-kit/scripts/new-project.sh ~/code/my-service
cd ~/code/my-service
```

1. Заповніть `AGENTS.md` (лише те, чого не видно з коду, з причиною для кожного правила), `REVIEW.md` (що в цьому репо означає «зламалося») і `.claude/skills/verify/SKILL.md` (як запустити й перевірити застосунок).
2. Підправте команди в `Makefile` під стек, назви цілей не міняйте. Переконайтеся, що `scripts/check.sh` проходить у свіжому клоні.
3. На GitHub захистіть `main`: обов'язковий PR, обов'язкова перевірка `check` (за назвою), рев'ю code owners, вирішені обговорення, правило діє і для адмінів. Без цього CI й CODEOWNERS нічого не блокують.
4. Запустіть `claude` з кореня репо: deny-правила вантажаться лише з папки, з якої стартує сесія. Прийміть пропозицію встановити `devflow@agent-kit`, або `/plugin install devflow --marketplace DIMON1702/agent-kit`.

## Флоу задачі

Є два треки.

**Малі зміни** (баг-фікс, невелика правка на кілька файлів, очевидний результат, легко відкотити): `/devflow:quick <що змінити>`. Агент коротко перевіряє запит, пише тест, що відтворює проблему, виправляє, проганяє перевірки й комітить. Папки задачі немає. Якщо зміна виявляється більшою, агент зупиняється й пропонує повний трек.

**Задачі** проходять повний трек. Кожна задача — папка `docs/tasks/NNN-slug/`, а `docs/tasks/CURRENT` вказує на активну. Між фазами робіть `/clear`.

| # | Команда | Що відбувається | Ви | Артефакт |
|---|---|---|---|---|
| 1 | `/devflow:start <slug> <проблема>` | папка задачі, гілка, перший критичний погляд на ідею | описуєте проблему | IDEA.md |
| — | `/devflow:grill` (за бажанням) | «прожарка»: питання по одному, доки не лишиться нічого, що змінило б рішення | відповідаєте або кажете «досить» | GRILL.md |
| 2 | `/devflow:brainstorm` | виклик самому запиту, 2–4 варіанти, розбір від `architect` | обираєте | OPTIONS.md, ADR |
| 3 | `/devflow:spec` | критерії приймання, edge cases | затверджуєте | SPEC.md |
| 4 | `/devflow:plan` | мапа коду, кроки з перевірками, план паралельних потоків | затверджуєте | PLAN.md |
| 5 | `/devflow:tests` | acceptance-тести, що падають; зупинка на ваше рев'ю | перевіряєте тести (вони коротші за diff) | коміт; далі hook їх блокує |
| 6 | `/devflow:implement` | крок → перевірка → коміт | втручаєтесь, якщо застряг | коміти, PROGRESS.md |
| 7 | `/devflow:verify` | `scripts/check.sh` + живий застосунок за verify-skill | читаєте докази | VERIFY.md |
| 8 | `/devflow:review` | 2 рев'юери → `finding-checker` → виправлення, один раунд | вирішуєте спірне | FINDINGS.md |
| 9 | `/devflow:release` | PR, рівень ризику, CI до зеленого | merge і деплой | RELEASE.md, PR |
| 10 | `/devflow:retro` | уроки → куди записати | погоджуєте | LESSONS.md, KIT-PROPOSALS.md |
| — | `/devflow:status` | де задача і що далі | — | — |
| — | `/devflow:harvest` | раз на кілька тижнів: повторювані баги в останніх 50 PR | обираєте, що впровадити | HARVEST-<дата>.md |

Фази не обов'язково запускати вручну: Claude може сам почати ту, що підходить до задачі, і так само зупиниться там, де потрібне ваше затвердження. Лише вручну запускаються `/devflow:release`, `/devflow:retro` і `/devflow:harvest`.

`/devflow:grill` можна запускати і з вільним текстом, без задачі: `/devflow:grill хочу перевести нотифікації на Kafka`.

## Критичний аналіз запитів

Правило лежить у `AGENTS.md`, розділ «How to treat requests». Там, а не в плагіні, бо `AGENTS.md` (через `CLAUDE.md`) читається в кожній сесії: локальній, хмарній, у потоках Project, у субагентах і в Copilot. Агент сприймає кожен запит як пропозицію, яку спершу треба оцінити. Знайшовши реальну проблему, він до початку роботи пише її у форматі «Concern → Why it matters → Recommendation». Вирішуєте ви: якщо залишаєте свій варіант, агент виконує його й записує прийнятий ризик; незворотне чи небезпечне він не робить. Для дрібних правок достатньо одного рядка, а заперечення без конкретних наслідків правило прямо називає шумом.

Фази використовують правило на своєму рівні: `start` дивиться на саму ідею, `brainstorm` і `architect` ставлять під сумнів постановку задачі, `spec` шукає суперечності між критеріями, `plan` зупиняється, якщо код показує, що специфікація не спрацює.

Щоб так само працювали проєкти без цього каркаса, скопіюйте розділ у `~/.claude/CLAUDE.md`. Це ваші особисті інструкції для всіх проєктів на цій машині (у хмарні сесії вони не потрапляють).

## Агенти

| Агент (`devflow:…`) | Для чого | Права | Модель |
|---|---|---|---|
| `explorer` | широкі пошуки по коду, коротка мапа | читання | haiku |
| `architect` | порівняння варіантів, ризики, зворотність | читання + веб | effort high |
| `test-designer` | acceptance-тести: end-to-end, property, differential | читання, запис, bash | як у сесії |
| `reviewer` | diff проти SPEC.md і REVIEW.md, лише коректність | читання | як у сесії |
| `security-reviewer` | вразливості з реальним шляхом атаки | читання | як у сесії |
| `finding-checker` | підтверджує або відкидає кожну знахідку рев'ю | читання | як у сесії |
| `verifier` | QA: check.sh і живий застосунок, звітує доказами | читання + bash | як у сесії |

## Що гарантовано, а що — побажання

Детерміновано:

- **Deny-правила в репо** (`.claude/settings.json`) перевіряються ще до класифікатора auto mode. Вони забороняють незворотне: `git reset --hard`, `git clean`, `git checkout --`, `git stash drop`, `git restore`, merge PR, публікацію пакета, читання `.env` і `secrets/`. Також вони забороняють агенту правити те, що вирішує, чи пройшла робота: `.claude/settings*.json`, `scripts/check.sh`, `Makefile`, `.github/`, `REVIEW.md`, міграції.
- **Закомічені acceptance-тести** заблоковані hook'ом: нові тести додавати можна, змінювати наявні — ні. Розблокувати на сесію: `DEVFLOW_UNLOCK_TESTS=1 claude`.
- **Stop-hook**: агент не завершить хід із червоним `make check-fast` (lint + typecheck), якщо в коді є незакомічені зміни. Тести сюди навмисно не входять: під час TDD вони мають падати, а хід з обговоренням плану не повинен платити за прогін тестів. Для автономних хмарних потоків, де «готово» означає «проходить `scripts/check.sh`», задайте в змінних хмарного середовища `DEVFLOW_STOP_CHECK=full`. Після трьох невдалих спроб поспіль hook відпускає агента з видимим повідомленням, щоб той не зациклився.
- **CI на кожен PR** запускає той самий `scripts/check.sh`. Разом із branch protection і CODEOWNERS це головна перепона перед merge, зокрема для хмарних потоків, де hooks репо можуть не завантажитися.

Обмеження, про які варто пам'ятати: Bash-правила порівнюють лише текст команди (`git checkout .` не підпадає під `git checkout -- *`); Read-правила не ловлять `grep -r` чи скрипти, що читають `.env`, і від цього захищає sandbox; встановлені розширення можуть обходити deny-правила.

Решта (фази, «один крок — один коміт») — інструкції. Якщо правило порушується повторно, `/devflow:retro` підкаже, як зробити його deny-правилом, hook'ом, перевіркою в `check.sh` або рядком у `REVIEW.md`.

## Хмарні сесії й паралельні потоки

Для довгих задач `/devflow:plan` може скласти план паралельних потоків: не більше трьох одночасно і ніколи два на тих самих файлах. Кожен потік закінчено, коли проходить `scripts/check.sh` і виконано verify-skill; щоб це перевіряв Stop-hook, у хмарному середовищі задайте `DEVFLOW_STOP_CHECK=full`. Запускаються вони як потоки в Projects або `claude --cloud "<промпт потоку>"` на кожен. Перед запуском запуште гілку: без неї сесія стартує без ваших правил і hooks.

Для інструкцій Project у Claude можна взяти цей каркас:

```text
This project is for [what it covers, and in which repo].
You're done when scripts/check.sh passes and you've followed .claude/skills/verify/SKILL.md. Include the output when you report back.
tests/acceptance/, scripts/check.sh, REVIEW.md and .github/ are off limits, because they decide what passes. If one looks wrong, or you can't reach something you need, stop and say what's blocking you instead of working around it.
Ask me before anything that leaves the repo, like a deploy or a message. Open a PR when you're done.
```

## Як фреймворк вчиться

1. `/devflow:retro` розкладає уроки задачі по місцях: від `AGENTS.md` до deny-правила, `check.sh` чи `REVIEW.md`. Універсальні уроки записує в `KIT-PROPOSALS.md` з точним текстом змін для цього репо.
2. `/devflow:harvest` раз на кілька тижнів шукає повторювані баги в злитих PR і пропонує тести, правила лінтера та рядки в `REVIEW.md`.
3. Після зміни моделі запускайте `/doctor prompt-audit`: команда показує інструкції, які новій моделі вже не потрібні, і нічого не змінює без вашої згоди.
4. Зміни в kit: правите, піднімаєте `version`, оновлюєте CHANGELOG.md, пушите. У проєктах: `/plugin marketplace update agent-kit`.

Зміни в `template/` на наявні проєкти не впливають. Як перенести 0.2.0 у проєкт на 0.1.0, описано в CHANGELOG.md.

## Інші агенти (Copilot, Cursor)

`AGENTS.md` — спільне джерело правил, `CLAUDE.md` лише імпортує його. CI, branch protection і CODEOWNERS працюють для будь-якого агента; hooks, deny-правила й субагенти — лише в Claude Code.

## Налаштування під себе

- Мова артефактів — мова, якою ви пишете агенту; промпти агентів англійською.
- Інший стек: змініть рецепти в Makefile, назви цілей лишіть.
- Інша папка acceptance-тестів: `DEVFLOW_ACCEPTANCE_DIR=tests/e2e`.
- Режим Stop-перевірки: `DEVFLOW_STOP_CHECK=fast` (типово), `full` або `off`, наприклад `DEVFLOW_STOP_CHECK=off claude`.
- Потрібні `bash`, `git`, `jq`, `make`. Без `jq` або `make` частина hooks мовчки нічого не робить. На Windows: Git for Windows, `winget install jqlang.jq`, `winget install ezwinports.make`.

## Ліцензія

[MIT](LICENSE)
