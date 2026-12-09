<!DOCTYPE html>
<html lang="ru">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Колесо удачи — Онлайн рандомайзер</title>
  <style>
    * { box-sizing: border-box; font-family: system-ui, -apple-system, sans-serif; }
    body { margin: 0; min-height: 100vh; display: flex; flex-direction: column; align-items: center; background: #f1f5f9; color: #0f172a; padding: 66px 20px 125px; gap: 28px; transition: background .25s; }
    .top-bar-wrap { position: fixed; top: 12px; right: 16px; max-width: calc(100% - 32px); z-index: 25; }
    .top-bar { display: flex; align-items: center; gap: 4px; background: #fff; border: 1px solid #e2e8f0; border-radius: 12px; padding: 5px 8px; box-shadow: 0 8px 24px rgba(15,23,42,.08); overflow-x: auto; }
    .t-btn { display: inline-flex; align-items: center; gap: 5px; background: transparent; border: 1px solid transparent; border-radius: 8px; padding: 7px 10px; font-size: 13px; font-weight: 500; color: #0f172a; white-space: nowrap; cursor: pointer; }
    .t-btn:hover { background: #f1f5f9; }
    .t-btn.pill { background: #fff; border-color: #e2e8f0; box-shadow: 0 2px 6px rgba(15,23,42,.06); font-weight: 600; margin-left: 2px; }
    .saved-pop { display: none; position: absolute; top: calc(100% + 8px); right: 0; width: 260px; background: #fff; border: 1px solid #cbd5e1; border-radius: 12px; padding: 12px; box-shadow: 0 14px 30px rgba(15,23,42,.14); }
    .saved-pop.open { display: block; }
    .saved-pop-title { font-size: 11px; font-weight: 700; text-transform: uppercase; color: #64748b; margin-bottom: 8px; }
    .saved-list { display: flex; flex-direction: column; gap: 6px; max-height: 200px; overflow-y: auto; }
    .saved-row { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding: 7px 9px; border-radius: 8px; background: #f8fafc; border: 1px solid #e2e8f0; font-size: 13px; }
    .saved-name { flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; cursor: pointer; font-weight: 500; }
    .saved-del { background: none; border: none; color: #94a3b8; padding: 2px 6px; cursor: pointer; }
    .saved-del:hover { color: #ef4444; }
    .custom-title { display: none; width: 100%; max-width: 900px; text-align: center; font-size: 28px; font-weight: 800; margin: 0; padding: 4px 12px; border-radius: 10px; outline: none; position: relative; z-index: 5; }
    .custom-title.show { display: block; }
    .custom-title:focus { background: rgba(255,255,255,.8); box-shadow: 0 0 0 2px #93c5fd; }
    .toast { position: fixed; bottom: 104px; left: 50%; transform: translateX(-50%) translateY(8px); background: #0f172a; color: #fff; padding: 8px 16px; border-radius: 10px; font-size: 13px; opacity: 0; pointer-events: none; transition: .2s; z-index: 40; }
    .toast.show { opacity: 1; transform: translateX(-50%) translateY(0); }

    .ad-side { position: fixed; top: 50%; transform: translateY(-50%); width: 160px; height: 600px; background: #fff; border: 1px solid #cbd5e1; border-radius: 12px; box-shadow: 0 10px 25px rgba(15,23,42,.06); display: flex; flex-direction: column; justify-content: space-between; padding: 12px; z-index: 10; }
    .ad-side.left { left: 16px; }
    .ad-side.right { right: 16px; }
    .ad-side.closed, .ad-bottom.closed { display: none !important; }
    .ad-bottom { position: fixed; bottom: 12px; left: 50%; transform: translateX(-50%); width: 728px; max-width: calc(100% - 32px); height: 84px; background: #fff; border: 1px solid #cbd5e1; border-radius: 12px; box-shadow: 0 10px 25px rgba(15,23,42,.08); display: flex; align-items: center; justify-content: space-between; padding: 10px 16px; gap: 14px; z-index: 15; }
    .ad-top { display: flex; justify-content: space-between; align-items: center; font-size: 10px; text-transform: uppercase; letter-spacing: .05em; color: #94a3b8; }
    .ad-x { background: #f1f5f9; border: none; border-radius: 4px; width: 18px; height: 18px; padding: 0; font-size: 12px; color: #64748b; cursor: pointer; }
    .ad-body { flex: 1; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; gap: 10px; }
    .ad-badge { background: #eff6ff; color: #2563eb; font-size: 11px; font-weight: 700; padding: 4px 10px; border-radius: 999px; }
    .ad-ico { width: 52px; height: 52px; border-radius: 14px; background: linear-gradient(135deg,#3b82f6,#06b6d4); color: #fff; font-size: 20px; font-weight: 800; display: flex; align-items: center; justify-content: center; }
    .ad-t { font-size: 14px; font-weight: 700; line-height: 1.3; }
    .ad-d { font-size: 12px; color: #64748b; line-height: 1.35; }
    .ad-btn { width: 100%; background: #0f172a; color: #fff; border: none; border-radius: 8px; padding: 8px 10px; font-size: 12px; font-weight: 600; cursor: pointer; }
    .ad-b-left { display: flex; align-items: center; gap: 12px; min-width: 0; }
    .ad-b-ico { width: 42px; height: 42px; flex-shrink: 0; border-radius: 10px; background: linear-gradient(135deg,#10b981,#059669); color: #fff; font-weight: 800; display: flex; align-items: center; justify-content: center; }
    .ad-b-txt { min-width: 0; }
    .ad-b-t { font-size: 14px; font-weight: 700; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .ad-b-s { font-size: 12px; color: #64748b; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .ad-b-act { display: flex; align-items: center; gap: 10px; flex-shrink: 0; }
    .ad-b-btn { background: #2563eb; color: #fff; border: none; border-radius: 8px; padding: 8px 14px; font-size: 12px; font-weight: 600; cursor: pointer; }
    @media (max-width: 1280px) { .ad-side { display: none; } }

    .app { width: 100%; max-width: 900px; display: grid; grid-template-columns: 1fr 360px; gap: 28px; align-items: center; background: #fff; padding: 28px; border-radius: 18px; border: 1px solid #e2e8f0; box-shadow: 0 14px 35px rgba(15,23,42,.08); position: relative; z-index: 5; }
    .app.panel-hidden { max-width: 440px; grid-template-columns: 1fr; justify-items: center; }
    .app.panel-hidden .panel { display: none; }
    .reopen-btn { display: none; position: fixed; top: 10px; left: 10px; width: 40px; height: 40px; border: none; background: transparent; opacity: 0; z-index: 20; cursor: pointer; }
    .app.panel-hidden .reopen-btn { display: block; }
    @media (max-width: 800px) { .app { grid-template-columns: 1fr; justify-items: center; } }
    .wheel-wrap { display: flex; flex-direction: column; align-items: center; gap: 16px; width: 100%; }
    .wheel-box { position: relative; width: 340px; height: 340px; max-width: 100%; aspect-ratio: 1/1; display: flex; justify-content: center; align-items: center; }
    .pointer { position: absolute; top: -10px; left: 50%; transform: translateX(-50%); border-left: 14px solid transparent; border-right: 14px solid transparent; border-top: 28px solid #1e293b; z-index: 5; }
    canvas { width: 100%; height: 100%; border-radius: 50%; transition: transform 3.2s cubic-bezier(.14,.85,.22,1); box-shadow: 0 10px 25px rgba(15,23,42,.15); }
    .quick-actions { display: flex; gap: 10px; width: 100%; max-width: 340px; }
    .panel { display: flex; flex-direction: column; gap: 12px; width: 100%; }
    label { font-size: 13px; color: #475569; display: block; margin-bottom: 6px; }
    select, input[type="number"], input[type="text"], button { padding: 9px 12px; border-radius: 10px; border: 1px solid #cbd5e1; font-size: 14px; cursor: pointer; }
    select, input[type="number"], input[type="text"] { background: #fff; color: #0f172a; cursor: text; }
    select { width: 100%; cursor: pointer; }
    .count-controls { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
    .items-box { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 10px 12px; max-height: 240px; overflow-y: auto; }
    .items-head, .item-row { display: grid; grid-template-columns: 1fr 68px 54px; gap: 8px; align-items: center; font-size: 13px; font-variant-numeric: tabular-nums; }
    .items-head { font-size: 12px; color: #64748b; margin-bottom: 8px; }
    .item-row { margin-bottom: 6px; }
    .item-row:last-child { margin-bottom: 0; }
    .item-row input { width: 100%; padding: 6px 8px; font-size: 13px; }
    .pct-label { text-align: right; color: #475569; font-size: 12px; }
    .presets { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
    .spin-btn { width: 100%; background: #2563eb; border-color: #2563eb; color: #fff; font-weight: 600; }
    .spin-btn:hover:not(:disabled) { background: #1d4ed8; }
    .secondary-btn { width: 100%; background: #f1f5f9; border-color: #cbd5e1; color: #0f172a; }
    .secondary-btn:hover:not(:disabled) { background: #e2e8f0; }
    .ghost-btn { width: 100%; background: transparent; border-color: #cbd5e1; color: #475569; font-size: 13px; padding: 8px 12px; }
    button:disabled, input:disabled, select:disabled { opacity: .55; cursor: not-allowed; }
    .stats { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 12px; font-size: 13px; line-height: 1.5; color: #334155; }
    .counts { display: grid; grid-template-columns: repeat(3, 1fr); gap: 6px; margin-top: 8px; font-variant-numeric: tabular-nums; }
    .counts div { background: #fff; border: 1px solid #e2e8f0; padding: 6px 8px; border-radius: 8px; text-align: center; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

    /* Скрытие жёлтых элементов при активном .cheat-hidden */
    .panel.cheat-hidden .cheat-only { display: none; }
    .panel.cheat-hidden .items-head,
    .panel.cheat-hidden .item-row { grid-template-columns: 1fr; gap: 0; }
    .panel.cheat-hidden .items-head span:nth-child(n+2),
    .panel.cheat-hidden .item-row input[type="number"],
    .panel.cheat-hidden .item-row .pct-label { display: none; }

    .seo-box { width: 100%; max-width: 900px; background: #fff; padding: 32px 36px; border-radius: 18px; border: 1px solid #e2e8f0; box-shadow: 0 14px 35px rgba(15,23,42,.05); color: #334155; line-height: 1.65; font-size: 15px; position: relative; z-index: 5; }
    .seo-box h1 { font-size: 25px; color: #0f172a; margin: 0 0 14px; }
    .seo-box h2 { font-size: 20px; color: #0f172a; margin: 28px 0 10px; padding-top: 20px; border-top: 1px solid #e2e8f0; }
    .seo-box h3 { font-size: 16px; color: #0f172a; margin: 16px 0 6px; }
    .seo-box p, .seo-box ul, .seo-box ol { margin: 0 0 14px; }
    .seo-box ul, .seo-box ol { padding-left: 22px; }
    .seo-box li { margin-bottom: 7px; }
    .seo-note { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 16px 18px; margin: 18px 0; }
    .faq-box { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 14px 18px; margin-bottom: 10px; }
    .faq-q { font-weight: 700; color: #0f172a; margin-bottom: 4px; }
    .faq-a { margin: 0; font-size: 14px; color: #475569; }
  </style>
</head>
<body>
  <div class="top-bar-wrap">
    <nav class="top-bar">
      <button type="button" class="t-btn" id="mNew">+ Нове</button>
      <button type="button" class="t-btn" id="mSave">💾 Зберегти</button>
      <button type="button" class="t-btn" id="mTheme">🖌 Дизайн сторінки</button>
      <button type="button" class="t-btn" id="mHead"><b>H</b> Додати заголовок</button>
      <button type="button" class="t-btn" id="mShare">↪ Поділитися</button>
      <button type="button" class="t-btn" id="mLib">📚 Бібліотека</button>
      <button type="button" class="t-btn" id="mFs" title="На весь экран">⛶</button>
      <button type="button" class="t-btn pill" id="mMine">Мої колеса</button>
    </nav>
    <div class="saved-pop" id="savedPop">
      <div class="saved-pop-title">Збережені колеса</div>
      <div class="saved-list" id="savedList"></div>
    </div>
  </div>

  <aside class="ad-side left" id="adLeft">
    <div class="ad-top"><span>Реклама</span><button class="ad-x" onclick="document.getElementById('adLeft').classList.add('closed')">×</button></div>
    <div class="ad-body">
      <span class="ad-badge">Выбор редакции</span>
      <div class="ad-ico">VPN</div>
      <div class="ad-t">Быстрый доступ без ограничений</div>
      <div class="ad-d">Стабильное соединение в 1 клик. Пробный период 7 дней бесплатно.</div>
    </div>
    <button class="ad-btn" onclick="return false;">Попробовать</button>
  </aside>

  <aside class="ad-side right" id="adRight">
    <div class="ad-top"><span>Реклама</span><button class="ad-x" onclick="document.getElementById('adRight').classList.add('closed')">×</button></div>
    <div class="ad-body">
      <span class="ad-badge" style="background:#fef3c7;color:#b45309;">Скидка 40%</span>
      <div class="ad-ico" style="background:linear-gradient(135deg,#f59e0b,#ef4444);">AI</div>
      <div class="ad-t">Генератор презентаций за 30 секунд</div>
      <div class="ad-d">Создавайте слайды, тексты и графики онлайн без регистрации.</div>
    </div>
    <button class="ad-btn" onclick="return false;">Открыть</button>
  </aside>

  <div class="ad-bottom" id="adBottom">
    <div class="ad-b-left">
      <div class="ad-b-ico">PRO</div>
      <div class="ad-b-txt">
        <div class="ad-b-t">Облачное хранилище 2 ТБ для фото и файлов</div>
        <div class="ad-b-s">Автоматическое резервное копирование с телефона и ПК · Реклама</div>
      </div>
    </div>
    <div class="ad-b-act">
      <button class="ad-b-btn" onclick="return false;">Подробнее</button>
      <button class="ad-x" onclick="document.getElementById('adBottom').classList.add('closed')">×</button>
    </div>
  </div>

  <h2 class="custom-title" id="customTitle" contenteditable="true">Моє колесо фортуни</h2>

  <div class="app" id="app">
    <button class="reopen-btn" id="reopenBtn" aria-label="Показать панель"></button>
    <div class="wheel-wrap">
      <div class="wheel-box">
        <div class="pointer"></div>
        <canvas id="wheel" width="600" height="600"></canvas>
      </div>
      <div class="quick-actions">
        <button class="spin-btn" id="quickSpinBtn">Крутить</button>
        <button class="secondary-btn" id="shuffleBtn">Перемешать</button>
      </div>
    </div>

    <div class="panel cheat-hidden" id="panel">
      <div class="count-controls">
        <button class="secondary-btn" id="addItemBtn">+ Добавить вариант</button>
        <button class="secondary-btn" id="removeItemBtn">− Убрать последний</button>
      </div>
      <div class="cheat-only">
        <label for="target">Целевой вариант (для пресета 5/6)</label>
        <select id="target"></select>
      </div>
      <div class="items-box">
        <div class="items-head"><span>Название</span><span>Вес</span><span style="text-align:right;">Шанс</span></div>
        <div id="itemsRows"></div>
      </div>
      <div class="presets cheat-only">
        <button class="secondary-btn" id="preset56Btn">5/6 на выбранный</button>
        <button class="secondary-btn" id="presetEqualBtn">Поровну (1:1)</button>
      </div>
      <button class="secondary-btn" id="spin60Btn">Прокрутить 60 раз</button>
      <button class="secondary-btn cheat-only" id="resetBtn">Сбросить статистику</button>
      <button class="ghost-btn cheat-only" id="togglePanelBtn">Скрыть панель</button>
      <div class="stats">
        <div>Последнее выпало: <strong id="lastResult">—</strong></div>
        <div>Всего прокруток: <strong id="totalSpins">0</strong></div>
        <div class="counts" id="counts"></div>
      </div>
    </div>
  </div>

  <div class="toast" id="toast"></div>

  <article class="seo-box">
    <h1>Колесо фортуни онлайн</h1>
    <p>Колесо фортуни — безкоштовний онлайн-рандомайзер і рулетка для створення, збереження та обертання одного або кількох коліс на одній сторінці. Українською це “колесо фортуни”, а російською його часто шукають як “колесо фортуны”. Ви також можете знайти його за запитами “колесо фортуни онлайн”, “рулетка онлайн” та іншими подібними назвами.</p>
    <p>Додайте свої варіанти, застосуйте тему, змініть звук — і дозвольте колесу вирішити замість вас. Наш міжнародний застосунок має назву Spin the Wheel, а тут ви користуєтеся українською версією з тими самими можливостями.</p>

    <h2>Як користуватися Колесом фортуни 🌀</h2>
    <ol>
      <li><strong>Додайте власні варіанти</strong> – введіть імена, числа, призи, емодзі або все, що забажаєте, у колесі-рандомайзері</li>
      <li><strong>Змініть дизайн</strong> – скористайтеся темами, звуками та іншими налаштуваннями, щоб надати сторінці колеса фортуни особливої індивідуальності.</li>
      <li><strong>Обертайте колесо</strong> – клацніть або торкніться будь-де на колесі, щоб змусити його крутитися</li>
      <li><strong>Використовуйте результат</strong> – прочитайте панель результатів і обертайте знову або перейдіть до іншого колеса на сторінці.</li>
    </ol>

    <h2>Ключові можливості</h2>
    <p>Це більше, ніж проста рулетка онлайн або звичайний рандомайзер. Воно створене для людей, яким потрібні гнучкі інструменти випадкового вибору, багаторазові колеса та розширені налаштування. Ось чому колесо фортуни таке популярне в освітній сфері — викладачі та студенти обожнюють ним користуватися.</p>
    <ul>
      <li><strong>Кілька коліс на одній сторінці</strong> — створюйте сторінки з до восьми коліс та обертайте їх окремо або одночасно.</li>
      <li><strong>Власний текст, палітри та теми</strong> — змінюйте назви сегментів, додавайте зображення на фон або на саме колесо та використовуйте теми для подій та свят.</li>
      <li><strong>Звуки та анімація</strong> — додайте звукові ефекти та анімаційні ефекти після обертання, щоб зробити оберти більш захоплюючими в класах, на зустрічах і в трансляціях.</li>
      <li><strong>Правила «якщо/то» (Ефекти реакції після обертання)</strong> — вирішуйте, що станеться після кожного обертання, з різними реакціями залежно від того, де зупиниться колесо.</li>
      <li><strong>Зважування сегментів</strong> — змінюйте ймовірність окремих сегментів колеса, використовуючи функцію зважування.</li>
      <li><strong>Справді випадкові й чесні оберти</strong> — кожен запис отримує однаковий шматок, а колесо зупиняється у випадковому місці. Тож у кожного однакові шанси на перемогу, і позиція, колір чи порядок запису нічого не змінюють.</li>
      <li><strong>Доведено чесні оберти</strong> — використовуйте це для розіграшів, конкурсів, призових лотерей, класів, заходів або будь-якого оберту, де важливий доказ чесності. Перевірені повтори показують початковий результат і позначку часу.</li>
      <li><strong>Музичні записи</strong> — використовуйте це для уроків, читання з аркуша, розспівок, репетицій, класних ігор або вправ, де кожен оберт відкриває нотований фрагмент придатних для гри нот, на основі MusicXML.</li>
      <li><strong>Збереження ваших коліс</strong> — створіть обліковий запис, щоб зберігати колеса фортуни, дублювати та налаштовувати їх.</li>
      <li><strong>Працює у браузері та як додаток</strong> — використовуйте колесо фортуни миттєво на spinthewheel.io або встановіть додатки для iOS та Android для швидшого, більш нативного досвіду.</li>
    </ul>
    <p>Набір функцій робить цей інструмент зручним генератором випадкових рішень і одним із найпопулярніших способів обертати колесо онлайн.</p>

    <h2>Доступно у браузері, на iOS та Android</h2>
    <p>Використовуйте Колесо незалежно від того, де ви знаходитесь – на ноутбуці в класі, на робочому столі в офісі або на телефоні на дивані.</p>
    <h3>У вебі (spinthewheel.io/uk)</h3>
    <p>Використовуйте Колесо у будь-якому сучасному браузері. Ідеально підходить для класів, зустрічей та прямих трансляцій, де ви хочете поділитися своїм екраном і керувати кількома колесами одночасно.</p>
    <h3>На iOS</h3>
    <p>Встановіть цей інструмент на свій iPhone для плавного, нативного досвіду. Насолоджуйтесь швидким доступом з головного екрана та зручними сенсорними елементами керування, які відчуваються природно на мобільному пристрої.</p>
    <h3>На Android</h3>
    <p>Отримайте додаток на свій телефон Android. Додаток приносить ті самі функції кількох коліс і власних реакцій у адаптивний макет, розроблений для пристроїв Android.</p>
    <p>Використовуйте рандомайзер у своєму веб-браузері або завантажте додаток. Ми також підтримуємо Discord-бота Spin the Wheel для спільнот, які хочуть проводити випадкові вибори, ігри та рішення безпосередньо в Discord.</p>

    <div class="seo-note">
      <h3>Розіграші для стрімерів у Twitch і YouTube</h3>
      <p>Проводьте розіграші під час трансляції прямо з чату Twitch, чату YouTube Live або з обох одночасно. Глядачі беруть участь за ключовим словом, відповідні заявки збираються автоматично, а одного переможця показують на оверлеї з колесом, що обертається, в OBS або Streamlabs. Кожен завершений розіграш має Verified Replay, тож опублікований результат можна перевірити пізніше.</p>
      <p>Перегляньте наш посібник Twitch Giveaway Tool для розіграшів лише на Twitch, наш посібник YouTube Giveaway Tool для прямих ефірів YouTube або посібник Streamer Giveaways щоб провести один розіграш на Twitch і YouTube.</p>
      <p style="margin-bottom:0;"><strong>Готові почати?</strong> Створити розіграш стримера. Ви також можете додати будь-яке колесо до трансляції як прозорий Browser Source, навіть якщо розіграш не проводите.</p>
    </div>

    <h2>Популярні способи використання Колеса фортуни</h2>
    <p>Люди використовують Колесо фортуни для уроків, заходів, командних активностей та щоденних рішень. Налаштовувана гнучкість означає, що його можна використовувати як онлайн-колесо фортуни, наприклад колеса імен, рулетку випадкових чисел або генератора випадкових чисел, а також як таро так ні або рандомайзер так ні — аж до більш складних сценаріїв із використанням кількох коліс.</p>
    <p>Ось кілька ідей для початку:</p>
    <ul>
      <li><strong>Класи та викладання</strong> — виберіть випадкового учня, оберіть тему, призначте групи або вирішіть, яку активність робити далі. Кілька коліс для створення вікторини роблять уроки жвавими та чесними.</li>
      <li><strong>Розіграші та прямі трансляції</strong> — помістіть учасників або призи на колесо та обертайте в прямому ефірі, щоб показати чесні результати. Комбінуйте різні колеса для призів, викликів та покарань.</li>
      <li><strong>Зустрічі та воркшопи</strong> — випадковим чином вибирайте, хто буде наступним доповідачем, яку ідею голосувати або яке завдання вирішити. Колесо фортуни підтримує рух без незручної тиші.</li>
      <li><strong>Ігри та щоденні рішення</strong> — створюйте колесо удачі для правди або дії, сімейних ігор, таких як шаради, вирішення, що &amp; де поїсти, який фільм подивитися або виберіть один із бібліотеки.</li>
    </ul>

    <h2>Чому варто вибрати Колесо фортуни?</h2>
    <p>Легко знайти онлайн-рулетку в Інтернеті, але більшість дозволяють обертати лише одне випадкове колесо (як-от гугл спінер (google спиннер), який показує числа). Хоча вони підходять, якщо вам просто потрібно обернути колесо, Наш інструмент розроблено для людей, які хочуть більше контролю та більше можливостей. Це набагато більше, ніж проста рулетка рандомайзер.</p>
    <ul>
      <li><strong>Кілька коліс замість одного</strong> – створюйте повні сторінки випадкові генератори, які працюють разом.</li>
      <li><strong>Власні реакції та логіка</strong> – вибирайте, що станеться після кожного результату.</li>
      <li><strong>Швидкий старт, потужність, коли вам потрібно</strong> – використовуйте стандартну рулетку вибору за лічені секунди, а потім застосовуйте власні зміни, наскільки забажаєте.</li>
      <li><strong>Безкоштовне використання</strong> – підтримується рекламою, тож ви можете обертати без оплати.</li>
      <li><strong>Послідовність у вебі та додатках</strong> – ті ж основні функції та макет на spinthewheel.io, iOS та Android.</li>
    </ul>

    <h2>Поширені запитання</h2>
    <div class="faq-box"><div class="faq-q">П1: Чи можна користуватися сервісом безкоштовно?</div><p class="faq-a">Так. Ви можете використовувати Колесо фортуни безкоштовно у своєму браузері та в наших мобільних додатках. Ненав'язлива реклама допомагає зберегти послугу безкоштовною для всіх. Також рекламу на ваших власних колесах можна легко вимкнути.</p></div>
    <div class="faq-box"><div class="faq-q">П2: Чи потрібен мені обліковий запис, щоб використовувати Колесо?</div><p class="faq-a">Ні. Ви можете почати фортуна колесо оберту одразу без облікового запису. Якщо ви хочете зберегти колеса та використовувати їх пізніше або на різних пристроях, ви можете створити безкоштовний обліковий запис.</p></div>
    <div class="faq-box"><div class="faq-q">П3: Як створити та зберегти власні колеса?</div><p class="faq-a">Введіть свої варіанти в колесо, налаштуйте будь-які параметри, які ви хочете, потім скористайтеся опцією збереження, щоб зберегти колесо у своєму обліковому записі. Наступного разу, коли ви увійдете, ви зможете відкривати, редагувати та дублювати збережені колеса.</p></div>
    <div class="faq-box"><div class="faq-q">П4: Чи можу я використовувати кілька коліс на одній сторінці?</div><p class="faq-a">Так. Колесо фортуни дозволяє створювати сторінки до 8 коліс. Ви можете обертати їх по одному або всі одночасно, що ідеально підходить для більш складних ігор та налаштувань. Можливості майже безмежні.</p></div>
    <div class="faq-box"><div class="faq-q">П5: Чи працює Колесо різними мовами?</div><p class="faq-a">Так. Ви можете вводити варіанти будь-якою мовою. Крім того, ми також підтримуємо переклади інтерфейсу багатьма мовами.</p></div>
    <div class="faq-box"><div class="faq-q">П6: Чи є готові колеса, які я можу використовувати?</div><p class="faq-a">Так. Перегляньте нашу бібліотеці, щоб знайти велику колекцію коліс, готових до використання, які можуть надихнути на вашу власну творчість.</p></div>
  </article>

  <script>
    const PALETTE = ["#ef4444","#f59e0b","#10b981","#06b6d4","#8b5cf6","#ec4899","#f97316","#84cc16","#14b8a6","#3b82f6","#a855f7","#e11d48"];
    const BG_THEMES = ["#f1f5f9","#eff6ff","#f0fdf4","#fefce8","#faf5ff"];
    const MIN_ITEMS = 2, MAX_ITEMS = 12, STORAGE_KEY = "wheel_saved_v1";

    let items = [
      { id: 1, label: "1", weight: 1, count: 0 },
      { id: 2, label: "2", weight: 1, count: 0 },
      { id: 3, label: "3", weight: 1, count: 0 },
      { id: 4, label: "4", weight: 1, count: 0 },
      { id: 5, label: "5", weight: 1, count: 0 },
      { id: 6, label: "6", weight: 1, count: 0 }
    ];
    let nextId = 7, selectedTargetId = 1, lastWonItemId = null, bgThemeIndex = 0;
    let currentRotation = 0, isSpinning = false, totalSpins = 0, toastTimer = null;

    const appEl = document.getElementById("app");
    const panelEl = document.getElementById("panel");
    const canvas = document.getElementById("wheel");
    const ctx = canvas.getContext("2d");
    const targetSelect = document.getElementById("target");
    const itemsRowsEl = document.getElementById("itemsRows");
    const addItemBtn = document.getElementById("addItemBtn");
    const removeItemBtn = document.getElementById("removeItemBtn");
    const preset56Btn = document.getElementById("preset56Btn");
    const presetEqualBtn = document.getElementById("presetEqualBtn");
    const quickSpinBtn = document.getElementById("quickSpinBtn");
    const shuffleBtn = document.getElementById("shuffleBtn");
    const spin60Btn = document.getElementById("spin60Btn");
    const resetBtn = document.getElementById("resetBtn");
    const togglePanelBtn = document.getElementById("togglePanelBtn");
    const reopenBtn = document.getElementById("reopenBtn");
    const lastResultEl = document.getElementById("lastResult");
    const totalSpinsEl = document.getElementById("totalSpins");
    const countsEl = document.getElementById("counts");
    const savedPop = document.getElementById("savedPop");
    const savedListEl = document.getElementById("savedList");
    const customTitleEl = document.getElementById("customTitle");
    const toastEl = document.getElementById("toast");

    const showToast = (msg) => {
      toastEl.textContent = msg;
      toastEl.classList.add("show");
      clearTimeout(toastTimer);
      toastTimer = setTimeout(() => toastEl.classList.remove("show"), 2000);
    };
    const togglePanel = () => appEl.classList.toggle("panel-hidden");
    const toggleCheatMode = () => panelEl.classList.toggle("cheat-hidden");
    const getSliceDeg = () => 360 / items.length;
    const getTotalWeight = () => items.reduce((a, b) => a + Math.max(0, Number(b.weight) || 0), 0);
    const esc = (s) => String(s).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");

    function setControlsDisabled(disabled) {
      [addItemBtn, removeItemBtn, targetSelect, preset56Btn, presetEqualBtn, quickSpinBtn, shuffleBtn, spin60Btn, resetBtn, togglePanelBtn]
        .forEach((btn) => { if (btn) btn.disabled = disabled; });
      itemsRowsEl.querySelectorAll("input").forEach((inp) => { inp.disabled = disabled; });
      if (!disabled) {
        addItemBtn.disabled = items.length >= MAX_ITEMS;
        removeItemBtn.disabled = items.length <= MIN_ITEMS;
      }
    }

    function updatePercentages() {
      const total = getTotalWeight();
      items.forEach((it) => {
        const el = document.getElementById("pct-" + it.id);
        if (!el) return;
        const w = Math.max(0, Number(it.weight) || 0);
        el.textContent = (total > 0 ? ((w / total) * 100).toFixed(1) : "0.0") + "%";
      });
    }

    function syncTargetSelect() {
      if (!items.some((it) => it.id === selectedTargetId)) selectedTargetId = items[0].id;
      targetSelect.innerHTML = items.map((it) => `<option value="${it.id}" ${it.id === selectedTargetId ? "selected" : ""}>${esc(it.label.trim() || "#" + it.id)}</option>`).join("");
    }

    function buildItemsEditor() {
      itemsRowsEl.innerHTML = items.map((it) => `
        <div class="item-row">
          <input type="text" maxlength="24" data-label-id="${it.id}" value="${esc(it.label)}" placeholder="Вариант" />
          <input type="number" min="0" step="0.5" data-weight-id="${it.id}" value="${it.weight}" />
          <span class="pct-label" id="pct-${it.id}">0%</span>
        </div>`).join("");

      itemsRowsEl.querySelectorAll("input[data-label-id]").forEach((inp) => inp.addEventListener("input", () => {
        const it = items.find((x) => x.id === Number(inp.dataset.labelId));
        if (!it) return;
        it.label = inp.value;
        syncTargetSelect(); drawWheel(); renderStats();
      }));

      itemsRowsEl.querySelectorAll("input[data-weight-id]").forEach((inp) => inp.addEventListener("input", () => {
        const it = items.find((x) => x.id === Number(inp.dataset.weightId));
        if (!it) return;
        const p = parseFloat(inp.value);
        it.weight = Number.isFinite(p) && p >= 0 ? p : 0;
        updatePercentages();
      }));
      updatePercentages();
    }

    function rebuildAll() {
      syncTargetSelect(); buildItemsEditor(); drawWheel(); renderStats();
      addItemBtn.disabled = isSpinning || items.length >= MAX_ITEMS;
      removeItemBtn.disabled = isSpinning || items.length <= MIN_ITEMS;
    }

    function drawWheel() {
      const cx = canvas.width / 2, cy = canvas.height / 2, r = canvas.width / 2 - 6, sliceDeg = getSliceDeg();
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      items.forEach((it, idx) => {
        const s = ((idx * sliceDeg - 90) * Math.PI) / 180;
        const e = (((idx + 1) * sliceDeg - 90) * Math.PI) / 180;
        ctx.beginPath(); ctx.moveTo(cx, cy); ctx.arc(cx, cy, r, s, e); ctx.closePath();
        ctx.fillStyle = PALETTE[idx % PALETTE.length]; ctx.fill();
        ctx.lineWidth = 3; ctx.strokeStyle = "#fff"; ctx.stroke();
        const txt = it.label.trim() || "#" + it.id;
        const fs = txt.length <= 2 ? 40 : txt.length <= 5 ? 28 : txt.length <= 9 ? 21 : 16;
        ctx.save(); ctx.translate(cx, cy);
        ctx.rotate(((idx * sliceDeg + sliceDeg / 2 - 90) * Math.PI) / 180);
        ctx.textAlign = "right"; ctx.textBaseline = "middle"; ctx.fillStyle = "#fff";
        ctx.font = `bold ${fs}px system-ui,sans-serif`; ctx.fillText(txt, r - 28, 0); ctx.restore();
      });
      ctx.beginPath(); ctx.arc(cx, cy, 24, 0, Math.PI * 2); ctx.fillStyle = "#fff"; ctx.fill();
    }

    function pickWeightedItem() {
      const total = getTotalWeight();
      if (total <= 0) return items[Math.floor(Math.random() * items.length)];
      let roll = Math.random() * total;
      for (const it of items) {
        const w = Math.max(0, Number(it.weight) || 0);
        if (w > 0 && roll < w) return it;
        roll -= w;
      }
      return items.find((it) => (Number(it.weight) || 0) > 0) || items[items.length - 1];
    }

    function renderStats() {
      const last = items.find((it) => it.id === lastWonItemId);
      lastResultEl.textContent = last ? (last.label.trim() || "#" + last.id) : "—";
      totalSpinsEl.textContent = String(totalSpins);
      countsEl.innerHTML = items.map((it) => {
        const n = it.label.trim() || "#" + it.id;
        return `<div title="${esc(n)}">${esc(n)}: <b>${it.count}</b></div>`;
      }).join("");
    }

    function spinWheel() {
      if (isSpinning || items.length < MIN_ITEMS) return;
      const winner = pickWeightedItem();
      const idx = Math.max(0, items.findIndex((it) => it.id === winner.id));
      const sliceDeg = getSliceDeg();
      const pad = Math.min(4, sliceDeg * 0.15);
      const offsetWithinSlice = pad + Math.random() * Math.max(1, sliceDeg - pad * 2);
      const sliceCenterFromTop = idx * sliceDeg + offsetWithinSlice;
      const desiredMod = (360 - (sliceCenterFromTop % 360)) % 360;
      const currentMod = ((currentRotation % 360) + 360) % 360;
      let deltaMod = (desiredMod - currentMod + 360) % 360;
      if (deltaMod < 15) deltaMod += 360;

      isSpinning = true;
      setControlsDisabled(true);
      currentRotation += 360 * 6 + deltaMod;
      canvas.style.transform = `rotate(${currentRotation}deg)`;

      setTimeout(() => {
        winner.count += 1;
        lastWonItemId = winner.id;
        totalSpins += 1;
        renderStats();
        showToast("Выпало: " + (winner.label.trim() || "#" + winner.id));
        isSpinning = false;
        setControlsDisabled(false);
      }, 3250);
    }

    function runBatchSpins(times) {
      if (isSpinning) return;
      for (let i = 0; i < times; i++) {
        const winner = pickWeightedItem();
        winner.count += 1;
        lastWonItemId = winner.id;
        totalSpins += 1;
      }
      renderStats();
      showToast(`Выполнено прокруток: ${times}`);
    }

    function readSavedWheels() {
      try {
        const raw = localStorage.getItem(STORAGE_KEY);
        const parsed = raw ? JSON.parse(raw) : [];
        return Array.isArray(parsed) ? parsed : [];
      } catch {
        return [];
      }
    }

    function writeSavedWheels(list) {
      try {
        localStorage.setItem(STORAGE_KEY, JSON.stringify(list));
      } catch {}
    }

    function renderSavedWheels() {
      const list = readSavedWheels();
      if (!list.length) {
        savedListEl.innerHTML = `<div style="font-size:12px;color:#64748b;">Пока нет сохранений</div>`;
        return;
      }
      savedListEl.innerHTML = list.map((entry, i) => `
        <div class="saved-row">
          <span class="saved-name" data-load-idx="${i}">${esc(entry.name || "Колесо #" + (i + 1))}</span>
          <button type="button" class="saved-del" data-del-idx="${i}" title="Удалить">✕</button>
        </div>`).join("");

      savedListEl.querySelectorAll("[data-load-idx]").forEach((el) => el.addEventListener("click", () => {
        const entry = readSavedWheels()[Number(el.dataset.loadIdx)];
        if (!entry || !Array.isArray(entry.items) || entry.items.length < MIN_ITEMS) return;
        items = entry.items.slice(0, MAX_ITEMS).map((it, idx) => ({
          id: idx + 1,
          label: String(it.label ?? idx + 1),
          weight: Math.max(0, Number(it.weight) || 0),
          count: Math.max(0, Number(it.count) || 0)
        }));
        nextId = items.length + 1;
        selectedTargetId = items[0].id;
        lastWonItemId = null;
        totalSpins = items.reduce((acc, x) => acc + x.count, 0);
        if (entry.title) {
          customTitleEl.textContent = entry.title;
          customTitleEl.classList.add("show");
        }
        savedPop.classList.remove("open");
        rebuildAll();
        showToast("Загружено: " + (entry.name || "Колесо"));
      }));

      savedListEl.querySelectorAll("[data-del-idx]").forEach((btn) => btn.addEventListener("click", (e) => {
        e.stopPropagation();
        const idx = Number(btn.dataset.delIdx);
        const list = readSavedWheels();
        list.splice(idx, 1);
        writeSavedWheels(list);
        renderSavedWheels();
      }));
    }

    targetSelect.addEventListener("change", () => { selectedTargetId = Number(targetSelect.value); });
    addItemBtn.addEventListener("click", () => {
      if (isSpinning || items.length >= MAX_ITEMS) return;
      const id = nextId++;
      items.push({ id, label: String(id), weight: 1, count: 0 });
      rebuildAll();
    });
    removeItemBtn.addEventListener("click", () => {
      if (isSpinning || items.length <= MIN_ITEMS) return;
      items.pop();
      rebuildAll();
    });
    preset56Btn.addEventListener("click", () => {
      if (isSpinning) return;
      items.forEach((it) => { it.weight = it.id === selectedTargetId ? 5 : 1; });
      buildItemsEditor();
      showToast("Установлен вес 5:1");
    });
    presetEqualBtn.addEventListener("click", () => {
      if (isSpinning) return;
      items.forEach((it) => { it.weight = 1; });
      buildItemsEditor();
      showToast("Веса выровнены (1:1)");
    });
    quickSpinBtn.addEventListener("click", spinWheel);
    canvas.addEventListener("click", spinWheel);
    shuffleBtn.addEventListener("click", () => {
      if (isSpinning) return;
      for (let i = items.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [items[i], items[j]] = [items[j], items[i]];
      }
      rebuildAll();
      showToast("Варианты перемешаны");
    });
    spin60Btn.addEventListener("click", () => runBatchSpins(60));
    resetBtn.addEventListener("click", () => {
      if (isSpinning) return;
      items.forEach((it) => { it.count = 0; });
      lastWonItemId = null;
      totalSpins = 0;
      renderStats();
      showToast("Статистика сброшена");
    });
    togglePanelBtn.addEventListener("click", togglePanel);
    reopenBtn.addEventListener("click", togglePanel);

    document.addEventListener("keydown", (e) => {
      if (e.key === "F2") {
        e.preventDefault();
        toggleCheatMode();
      }
    });

    document.getElementById("mNew").addEventListener("click", () => {
      if (isSpinning) return;
      items = Array.from({ length: 6 }, (_, i) => ({ id: i + 1, label: String(i + 1), weight: 1, count: 0 }));
      nextId = 7;
      selectedTargetId = 1;
      lastWonItemId = null;
      totalSpins = 0;
      rebuildAll();
      showToast("Создано новое колесо");
    });
    document.getElementById("mSave").addEventListener("click", () => {
      const name = (customTitleEl.classList.contains("show") ? customTitleEl.textContent.trim() : "") || `Колесо (${items.length} вар.)`;
      const list = readSavedWheels();
      list.unshift({ name, title: customTitleEl.textContent.trim(), items });
      writeSavedWheels(list.slice(0, 20));
      renderSavedWheels();
      showToast("Сохранено");
    });
    document.getElementById("mTheme").addEventListener("click", () => {
      bgThemeIndex = (bgThemeIndex + 1) % BG_THEMES.length;
      document.body.style.background = BG_THEMES[bgThemeIndex];
      showToast("Фон обновлён");
    });
    document.getElementById("mHead").addEventListener("click", () => {
      customTitleEl.classList.toggle("show");
      if (customTitleEl.classList.contains("show")) customTitleEl.focus();
    });
    document.getElementById("mShare").addEventListener("click", async () => {
      try {
        await navigator.clipboard?.writeText(window.location.href);
        showToast("Ссылка скопирована");
      } catch {
        showToast("Скопируйте адрес из строки браузера");
      }
    });
    document.getElementById("mLib").addEventListener("click", () => {
      items = [
        { id: 1, label: "Так", weight: 1, count: 0 },
        { id: 2, label: "Ні", weight: 1, count: 0 },
        { id: 3, label: "Можливо", weight: 1, count: 0 },
        { id: 4, label: "Ще раз", weight: 1, count: 0 }
      ];
      nextId = 5;
      selectedTargetId = 1;
      lastWonItemId = null;
      totalSpins = 0;
      rebuildAll();
      showToast("Загружен шаблон из библиотеки");
    });
    document.getElementById("mFs").addEventListener("click", () => {
      if (!document.fullscreenElement) {
        document.documentElement.requestFullscreen?.().catch(() => {});
      } else {
        document.exitFullscreen?.().catch(() => {});
      }
    });
    document.getElementById("mMine").addEventListener("click", (e) => {
      e.stopPropagation();
      renderSavedWheels();
      savedPop.classList.toggle("open");
    });
    document.addEventListener("click", (e) => {
      if (!savedPop.contains(e.target) && e.target.id !== "mMine") savedPop.classList.remove("open");
    });

    rebuildAll();
  </script>
</body>
</html>
