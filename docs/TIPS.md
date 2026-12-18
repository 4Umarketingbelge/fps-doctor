# Tips explained · Подробнее о советах

Each section explains one finding from FPS Doctor. Каждый раздел объясняет один совет FPS Doctor.

<a id="bottleneck"></a>
## CPU ↔ GPU balance · Баланс процессора и видеокарты

**EN.** Every frame is prepared by the processor and then drawn by the graphics card. Whichever is slower sets your FPS. If the CPU is the slow one, a faster or overclocked GPU just waits, and lowering graphics settings barely helps. FPS Doctor compares rough performance classes of your CPU and GPU; it is a hint, not a benchmark. To confirm, watch GPU load in a game (e.g. with the AMD/NVIDIA overlay): below ~90% usually means a CPU limit.

**RU.** Каждый кадр сначала готовит процессор, потом рисует видеокарта. FPS определяет тот, кто медленнее. Если медленнее процессор, разгон видеокарты ничего не даёт — она просто ждёт. FPS Doctor сравнивает примерные классы процессора и видеокарты; это подсказка, а не бенчмарк. Проверить можно в игре: если загрузка видеокарты ниже ~90% — упор, скорее всего, в процессор.

<a id="refresh-rate"></a>
## Monitor refresh rate · Частота монитора

**EN.** A very common mistake: a 144/165 Hz monitor left at 60 Hz after connecting it or reinstalling Windows. You pay for smoothness you don't get. Change it in Settings > System > Display > Advanced display. Use a DisplayPort cable (or HDMI 2.0+) for high refresh rates.

**RU.** Очень частая ошибка: монитор на 144/165 Гц после подключения или переустановки Windows работает на 60 Гц. Поменять: Параметры > Система > Дисплей > Расширенные параметры дисплея. Для высоких частот нужен кабель DisplayPort (или HDMI 2.0+).

<a id="driver"></a>
## Graphics driver · Драйвер видеокарты

**EN.** New drivers include fixes and optimisations for recent games. Get them from the maker: nvidia.com/drivers, amd.com/support, intel.com/arc. Older cards (e.g. AMD RX 400/500, NVIDIA GTX 900) get fewer updates; an old date there is normal if it's the latest available.

**RU.** Новые драйверы содержат исправления и оптимизации для свежих игр. Качайте с сайта производителя: nvidia.com/drivers, amd.com/support, intel.com/arc. Старые карты (например, AMD RX 400/500, NVIDIA GTX 900) обновляются реже — старая дата нормальна, если это последний доступный драйвер.

<a id="vram"></a>
## Video memory · Видеопамять

**EN.** When a game needs more video memory than the card has, data spills to system RAM and you get sudden stutters, even if average FPS looks fine. Texture quality affects video memory most and GPU speed least, so lower textures first.

**RU.** Если игре не хватает видеопамяти, данные уходят в обычную память — появляются внезапные фризы, даже если средний FPS нормальный. Больше всего видеопамяти съедают текстуры, а на скорость они влияют мало — снижайте их в первую очередь.

<a id="ram"></a>
## RAM size · Объём памяти

**EN.** Many current games use 10–14 GB of RAM on their own, plus Windows and the browser. With 8 GB, Windows starts swapping to disk, causing stutters. Closing the browser and launchers helps; 16 GB is the comfortable minimum today.

**RU.** Многие современные игры сами занимают 10–14 ГБ, плюс Windows и браузер. С 8 ГБ Windows начинает сбрасывать данные на диск — отсюда фризы. Помогает закрыть браузер и лаунчеры; сегодня комфортный минимум — 16 ГБ.

<a id="dual-channel"></a>
## Dual-channel RAM · Двухканальная память

**EN.** With two sticks the processor reads memory over two channels at once, roughly doubling memory bandwidth. Ryzen CPUs and integrated graphics are especially sensitive: 10–20% more FPS is typical. Buy a second stick of the same size and speed, and put the pair into the slots marked in your motherboard manual (usually A2 and B2). Some laptops have one soldered module and still run dual-channel; check your model.

**RU.** С двумя планками процессор читает память сразу по двум каналам — пропускная способность примерно удваивается. Особенно чувствительны Ryzen и встроенная графика: +10–20% FPS — обычное дело. Купите вторую планку того же объёма и частоты и поставьте пару в слоты из инструкции к плате (обычно A2 и B2). У некоторых ноутбуков память распаяна и работает в двухканале и так — уточните по модели.

<a id="upscaling"></a>
## Upscaling: DLSS / FSR / XeSS · Апскейлинг

**EN.** The game renders at a lower resolution and upscales the image smartly. "Quality" mode usually looks almost the same and gives 30–50% more FPS. DLSS needs an NVIDIA RTX card; FSR works on any card; XeSS works best on Intel Arc. AMD users can also turn on Radeon Super Resolution in Adrenalin for games without built-in FSR.

**RU.** Игра рисует картинку в меньшем разрешении и умно растягивает её. Режим «Качество» обычно выглядит почти так же и даёт +30–50% FPS. DLSS — только для NVIDIA RTX, FSR работает на любой карте, XeSS лучше всего на Intel Arc. На AMD для игр без FSR можно включить Radeon Super Resolution в Adrenalin.

<a id="integrated"></a>
## Integrated graphics · Встроенная графика

**EN.** Integrated graphics share system RAM and power with the CPU. Play at 720p with low settings and FSR, use dual-channel RAM, and keep the laptop plugged in. A discrete graphics card is the single biggest upgrade.

**RU.** Встроенная графика делит с процессором память и питание. Играйте в 720p на низких с FSR, используйте двухканальную память, держите ноутбук на зарядке. Главный апгрейд — дискретная видеокарта.

<a id="power"></a>
## Power plan · Схема питания

**EN.** "Power saver" limits CPU speed and can cut FPS a lot. "Balanced" is fine on most modern PCs; "High performance" may give slightly steadier frame times on a desktop. On laptops, plug in the charger; the battery mode matters more than the plan.

**RU.** «Экономия энергии» ограничивает частоту процессора и может сильно снизить FPS. «Сбалансированная» нормальна на большинстве современных ПК; «Высокая производительность» на настольном ПК может дать чуть более ровный FPS. На ноутбуке важнее подключить зарядку.

<a id="gamemode"></a>
## Game Mode · Игровой режим

**EN.** Game Mode stops Windows Update from installing drivers and showing restart notifications during play, and gives the game priority. It is on by default; there is rarely a reason to turn it off.

**RU.** Игровой режим не даёт Windows Update ставить драйверы и показывать уведомления о перезагрузке во время игры и отдаёт игре приоритет. По умолчанию он включён; выключать его почти никогда не нужно.

<a id="hags"></a>
## Hardware-accelerated GPU scheduling · Аппаратное планирование GPU

**EN.** Lets the graphics card manage its own memory queue. It's required for DLSS Frame Generation; otherwise results vary by game. Try both and keep what feels better. Needs a restart after changing.

**RU.** Видеокарта сама управляет своей очередью задач. Нужно для DLSS Frame Generation; в остальном эффект зависит от игры. Попробуйте оба варианта. После переключения нужна перезагрузка.

<a id="disk-space"></a>
## Disk space · Место на диске

**EN.** Windows needs free space for the page file, updates and shader caches. A nearly full system drive causes stutters and failed updates. Keep at least 15–20% free.

**RU.** Windows нужно свободное место для файла подкачки, обновлений и кэша шейдеров. Почти полный системный диск вызывает фризы и сбои обновлений. Держите свободными хотя бы 15–20%.

<a id="ssd"></a>
## HDD vs SSD

**EN.** A hard drive barely changes average FPS, but open-world games stream data while you play, and an HDD can't keep up, causing hitches and long loads. Even a budget SATA SSD for Windows and your main games is a huge upgrade.

**RU.** Жёсткий диск почти не влияет на средний FPS, но игры с открытым миром подгружают данные на ходу, и HDD не успевает — появляются подвисания и долгие загрузки. Даже недорогой SATA SSD под Windows и основные игры — огромный апгрейд.

<a id="startup"></a>
## Startup apps · Автозагрузка

**EN.** Launchers, updaters, chat apps and RGB tools start with Windows and keep running. Each takes a little RAM and CPU; together they add up. Disable what you don't need in Task Manager > Startup apps. Nothing is deleted; you can turn them back on any time.

**RU.** Лаунчеры, обновлялки, мессенджеры и программы для подсветки запускаются вместе с Windows и работают в фоне. По отдельности мелочь, вместе — заметно. Отключите лишнее в Диспетчере задач > Автозагрузка. Ничего не удаляется, включить обратно можно в любой момент.
