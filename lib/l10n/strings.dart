/// Translations: key -> {uz, ru, en}. Uzbek is the source language and the
/// fallback. `{name}` style placeholders are filled by [AppLang.t].
const supportedLangs = ['uz', 'ru', 'en'];

const strings = <String, Map<String, String>>{
  // ---- navigation
  'nav.today': {'uz': 'Bugun', 'ru': 'Сегодня', 'en': 'Today'},
  'nav.map': {'uz': 'Xarita', 'ru': 'Карта', 'en': 'Map'},
  'nav.territory': {'uz': 'Hudud', 'ru': 'Земли', 'en': 'Land'},
  'nav.clan': {'uz': 'Klan', 'ru': 'Клан', 'en': 'Clan'},
  'nav.profile': {'uz': 'Profil', 'ru': 'Профиль', 'en': 'Profile'},

  // ---- calendar (| separated lists)
  'cal.weekdays': {
    'uz': 'Dushanba|Seshanba|Chorshanba|Payshanba|Juma|Shanba|Yakshanba',
    'ru': 'Понедельник|Вторник|Среда|Четверг|Пятница|Суббота|Воскресенье',
    'en': 'Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday',
  },
  'cal.weekdaysShort': {
    'uz': 'Du|Se|Ch|Pa|Ju|Sh|Ya',
    'ru': 'Пн|Вт|Ср|Чт|Пт|Сб|Вс',
    'en': 'Mo|Tu|We|Th|Fr|Sa|Su',
  },
  'cal.months': {
    'uz': 'yanvar|fevral|mart|aprel|may|iyun|iyul|avgust|sentabr|oktabr|noyabr|dekabr',
    'ru': 'января|февраля|марта|апреля|мая|июня|июля|августа|сентября|октября|ноября|декабря',
    'en': 'January|February|March|April|May|June|July|August|September|October|November|December',
  },
  'cal.date': {
    'uz': '{weekday}, {day}-{month}',
    'ru': '{weekday}, {day} {month}',
    'en': '{weekday}, {month} {day}',
  },

  // ---- home
  'home.hello': {
    'uz': 'Salom, {name}',
    'ru': 'Привет, {name}',
    'en': 'Hi, {name}',
  },
  'home.attacks': {
    'uz': 'Hujum {a}/{b}',
    'ru': 'Атаки {a}/{b}',
    'en': 'Attacks {a}/{b}',
  },
  'home.today': {
    'uz': 'BUGUN YURDINGIZ',
    'ru': 'СЕГОДНЯ ВЫ ПРОШЛИ',
    'en': 'YOU WALKED TODAY',
  },
  'home.goalDone': {
    'uz': 'maqsad\nbajarildi!',
    'ru': 'цель\nвыполнена!',
    'en': 'goal\nreached!',
  },
  'home.keepGoing': {
    'uz': "zo'r\nketyapsiz!",
    'ru': 'так\nдержать!',
    'en': 'keep\ngoing!',
  },
  'home.goal': {
    'uz': '{km} km maqsad',
    'ru': 'цель {km} км',
    'en': '{km} km goal',
  },
  'home.goalSemantics': {
    'uz': 'Kunlik maqsadning {p} foizi',
    'ru': '{p} процентов дневной цели',
    'en': '{p} percent of the daily goal',
  },
  'home.ribbon': {
    'uz': 'HAR QADAM · YANGI HUDUD',
    'ru': 'КАЖДЫЙ ШАГ · НОВАЯ ЗЕМЛЯ',
    'en': 'EVERY STEP · NEW LAND',
  },
  'home.steps': {'uz': 'Qadamlar', 'ru': 'Шаги', 'en': 'Steps'},
  'home.power': {'uz': 'Kuch', 'ru': 'Сила', 'en': 'Power'},
  'home.total': {'uz': 'Jami', 'ru': 'Всего', 'en': 'Total'},
  'home.infantry': {
    'uz': '{n} piyoda',
    'ru': '{n} пехоты',
    'en': '{n} infantry',
  },
  'home.cavalry': {'uz': '{n} otliq', 'ru': '{n} конницы', 'en': '{n} cavalry'},
  'home.archers': {
    'uz': '{n} kamonchi',
    'ru': '{n} лучников',
    'en': '{n} archers',
  },
  'home.castleGrowing': {
    'uz': "qal'ang o'smoqda",
    'ru': 'ваша крепость растёт',
    'en': 'your castle is growing',
  },
  'home.tilesReady': {
    'uz': '{n} ta yangi katak tayyor',
    'ru': '{n} новых клеток готово',
    'en': '{n} new tiles ready',
  },
  'home.tilesIdle': {
    'uz': 'Yuring — har km yangi katak',
    'ru': 'Идите — каждый км даёт клетку',
    'en': 'Walk — every km is a new tile',
  },
  'home.build': {
    'uz': 'Hududni qurish',
    'ru': 'Строить земли',
    'en': 'Build territory',
  },
  'home.scannerTitle': {
    'uz': 'AI Taom Skaneri',
    'ru': 'AI-сканер еды',
    'en': 'AI Food Scanner',
  },
  'home.scannerSub': {
    'uz': 'Suratga oling va kaloriya/makrolarni aniqlang',
    'ru': 'Сфотографируйте еду — узнайте калории и макро',
    'en': 'Snap a photo to get calories and macros',
  },
  'home.neighbors': {
    'uz': "Qo'shni qal'alar",
    'ru': 'Соседние крепости',
    'en': 'Neighbouring castles',
  },
  'home.yourPower': {
    'uz': 'Kuchingiz {n} km',
    'ru': 'Ваша сила {n} км',
    'en': 'Your power {n} km',
  },

  // ---- rivals
  'rival.none': {
    'uz':
        "Hozircha yaqin atrofda raqib yo'q. Yuring — qo'shnilar paydo bo'ladi.",
    'ru': 'Рядом пока нет соперников. Идите — появятся соседи.',
    'en': 'No rivals nearby yet. Keep walking — neighbours will show up.',
  },
  'rival.flagged': {
    'uz': "Bayrog'ingiz ostida",
    'ru': 'Под вашим флагом',
    'en': 'Under your flag',
  },
  'rival.stronger': {
    'uz': 'siz kuchliroqsiz',
    'ru': 'вы сильнее',
    'en': 'you are stronger',
  },
  'rival.weaker': {
    'uz': 'hozircha kuchliroq',
    'ru': 'пока сильнее',
    'en': 'stronger for now',
  },
  'rival.status': {
    'uz': 'Kuch {p} · {s}',
    'ru': 'Сила {p} · {s}',
    'en': 'Power {p} · {s}',
  },
  'rival.attack': {'uz': 'Hujum', 'ru': 'Атаковать', 'en': 'Attack'},
  'rival.more': {'uz': 'Yana {n} ta', 'ru': 'Ещё {n}', 'en': '{n} more'},
  'rival.less': {
    'uz': "Kamroq ko'rsatish",
    'ru': 'Показать меньше',
    'en': 'Show less',
  },

  // ---- streak, quests, rewards
  'streak.title': {
    'uz': '{n} kunlik seriya!',
    'ru': 'Серия {n} дн.!',
    'en': '{n}-day streak!',
  },
  'streak.ready': {
    'uz': "Sovg'a tayyor: {n} bomba",
    'ru': 'Награда готова: {n} бомб',
    'en': 'Reward ready: {n} bombs',
  },
  'streak.claim': {'uz': 'Olish', 'ru': 'Забрать', 'en': 'Claim'},
  'reward.bombs': {
    'uz': '+{n} bomba olindi!',
    'ru': '+{n} бомб получено!',
    'en': '+{n} bombs received!',
  },
  'quests.title': {
    'uz': 'Haftalik vazifalar',
    'ru': 'Задания недели',
    'en': 'Weekly quests',
  },
  'quests.resets': {
    'uz': 'Dushanba yangilanadi',
    'ru': 'Обновится в понедельник',
    'en': 'Resets on Monday',
  },
  'quest.active_days': {
    'uz': 'Haftada 5 kun yuring',
    'ru': 'Ходите 5 дней за неделю',
    'en': 'Walk on 5 days this week',
  },
  'quest.week_km': {
    'uz': 'Haftada 15 km yuring',
    'ru': 'Пройдите 15 км за неделю',
    'en': 'Walk 15 km this week',
  },
  'quest.week_wins': {
    'uz': "2 ta hujumda g'alaba qozoning",
    'ru': 'Выиграйте 2 атаки',
    'en': 'Win 2 attacks',
  },
  'quest.unit.active_days': {'uz': 'kun', 'ru': 'дн.', 'en': 'days'},
  'quest.unit.week_km': {'uz': 'km', 'ru': 'км', 'en': 'km'},
  'quest.unit.week_wins': {'uz': 'ta', 'ru': 'шт.', 'en': 'wins'},

  // ---- profile
  'profile.level': {
    'uz': "Qal'a Lv {lv} · {w} g'alaba",
    'ru': 'Крепость Lv {lv} · {w} побед',
    'en': 'Castle Lv {lv} · {w} wins',
  },
  'profile.season': {
    'uz': 'Mavsum reytingi',
    'ru': 'Рейтинг сезона',
    'en': 'Season rank',
  },
  'profile.totalWalked': {
    'uz': 'Jami yurilgan',
    'ru': 'Всего пройдено',
    'en': 'Total walked',
  },
  'profile.neverDrops': {
    'uz': 'Hech qachon kamaymaydi',
    'ru': 'Никогда не уменьшается',
    'en': 'Never goes down',
  },
  'profile.weekSemantics': {
    'uz': 'Haftalik masofa: {list} km',
    'ru': 'Дистанция за неделю: {list} км',
    'en': 'Weekly distance: {list} km',
  },
  'profile.ownLand': {
    'uz': "O'z yerim · doimiy",
    'ru': 'Моя земля · навсегда',
    'en': 'My land · permanent',
  },
  'profile.conquered': {
    'uz': 'Bosib olingan',
    'ru': 'Захвачено',
    'en': 'Conquered',
  },
  'profile.arsenal': {
    'uz': 'Qurolxona (Arsenal)',
    'ru': 'Арсенал',
    'en': 'Arsenal',
  },
  'profile.weaponsCount': {
    'uz': '{a} / {b} qurol',
    'ru': '{a} / {b} оружия',
    'en': '{a} / {b} weapons',
  },
  'profile.weaponBonus': {
    'uz': 'Qurollar bonusi: +{p} Kuch, +{d}% Mudofaa',
    'ru': 'Бонус оружия: +{p} к силе, +{d}% к защите',
    'en': 'Weapon bonus: +{p} power, +{d}% defence',
  },
  'profile.weaponHint': {
    'uz': "Duelda yutib qutidan qurollar yig'ing!",
    'ru': 'Побеждайте в дуэлях и собирайте оружие из ящиков!',
    'en': 'Win duels to collect weapons from loot boxes!',
  },
  'profile.language': {'uz': 'Til', 'ru': 'Язык', 'en': 'Language'},
  'profile.deleteTitle': {
    'uz': "Akkauntni o'chirish",
    'ru': 'Удалить аккаунт',
    'en': 'Delete account',
  },
  'profile.deleteBody': {
    'uz': "Hududingiz, km laringiz va sovg'alaringiz butunlay o'chadi. Buni qaytarib bo'lmaydi. Davom etasizmi?",
    'ru': 'Ваши земли, километры и награды будут удалены навсегда. Это нельзя отменить. Продолжить?',
    'en': 'Your land, kilometres and rewards will be erased for good. This cannot be undone. Continue?',
  },
  'common.cancel': {'uz': 'Bekor qilish', 'ru': 'Отмена', 'en': 'Cancel'},
  'common.delete': {'uz': "O'chirish", 'ru': 'Удалить', 'en': 'Delete'},
  'common.close': {'uz': 'Yopish', 'ru': 'Закрыть', 'en': 'Close'},

  // ---- invite
  'invite.title': {
    'uz': "Do'stni taklif qiling",
    'ru': 'Пригласите друга',
    'en': 'Invite a friend',
  },
  'invite.count': {
    'uz': "{n} ta do'st",
    'ru': 'Друзей: {n}',
    'en': '{n} friends',
  },
  'invite.body': {
    'uz': "Do'stingiz ro'yxatdan o'tayotganda kodingizni kiritsa, ikkalangiz 2 bombadan olasiz (10 tagacha).",
    'ru': 'Если друг введёт ваш код при регистрации, вы оба получите по 2 бомбы (до 10 друзей).',
    'en': 'When a friend enters your code at sign-up, you both get 2 bombs (up to 10 friends).',
  },
  'invite.getCode': {
    'uz': 'Kodimni olish',
    'ru': 'Получить мой код',
    'en': 'Get my code',
  },
  'invite.copy': {'uz': 'Nusxa olish', 'ru': 'Скопировать', 'en': 'Copy'},
  'invite.copied': {
    'uz': 'Taklif matni nusxalandi',
    'ru': 'Текст приглашения скопирован',
    'en': 'Invite text copied',
  },
  'invite.message': {
    'uz': "Harakatlan'da menga qo'shiling! Ro'yxatdan o'tishda kodni kiriting: {code}\nhttps://harakatlan.vercel.app",
    'ru': 'Присоединяйтесь ко мне в Harakatlan! Введите код при регистрации: {code}\nhttps://harakatlan.vercel.app',
    'en': 'Join me in Harakatlan! Enter this code when you sign up: {code}\nhttps://harakatlan.vercel.app',
  },

  // ---- attack result
  'attack.result': {'uz': 'NATIJA', 'ru': 'РЕЗУЛЬТАТ', 'en': 'RESULT'},
  'attack.chip': {
    'uz': 'Hujum · {time}',
    'ru': 'Атака · {time}',
    'en': 'Attack · {time}',
  },
  'attack.win': {'uz': "G'ALABA!", 'ru': 'ПОБЕДА!', 'en': 'VICTORY!'},
  'attack.lose': {
    'uz': "BU SAFAR YO'Q",
    'ru': 'НЕ В ЭТОТ РАЗ',
    'en': 'NOT THIS TIME',
  },
  'attack.tilesBadge': {
    'uz': '+{n} katak!',
    'ru': '+{n} клеток!',
    'en': '+{n} tiles!',
  },
  'attack.you': {'uz': 'Siz', 'ru': 'Вы', 'en': 'You'},
  'attack.share': {
    'uz': 'Kuch nisbati: siz {p} foiz',
    'ru': 'Соотношение сил: у вас {p} процентов',
    'en': 'Power ratio: you have {p} percent',
  },
  'attack.gotWin': {
    'uz': 'Siz oldingiz',
    'ru': 'Вы получили',
    'en': 'You gained',
  },
  'attack.gotLose': {
    'uz': "Siz yo'qotdingiz",
    'ru': 'Вы потеряли',
    'en': 'You lost',
  },
  'attack.bonusTiles': {
    'uz': 'bonus katak',
    'ru': 'бонусных клеток',
    'en': 'bonus tiles',
  },
  'attack.nothing': {'uz': 'hech narsa', 'ru': 'ничего', 'en': 'nothing'},
  'attack.rivalLost': {
    'uz': "{name} yo'qotdi",
    'ru': '{name} потерял',
    'en': '{name} lost',
  },
  'attack.fromOwn': {
    'uz': "o'z yeridan",
    'ru': 'своей земли',
    'en': 'of their land',
  },
  'attack.infoWin': {
    'uz': "{name}ning {n} katak o'z yeri va km lari joyida. Uning qal'asida 24 soat bayrog'ingiz turadi.",
    'ru': 'Земли {name} ({n} клеток) и километры остались при нём. Ваш флаг будет стоять на его крепости 24 часа.',
    'en': "{name}'s {n} tiles of land and kilometres are untouched. Your flag will stand on their castle for 24 hours.",
  },
  'attack.infoLose': {
    'uz': "Hech narsa yo'qotmadingiz: yeringiz va km laringiz joyida. Ko'proq yuring va qayta urining!",
    'ru': 'Вы ничего не потеряли: земли и километры на месте. Идите больше и попробуйте снова!',
    'en': 'You lost nothing: your land and kilometres are safe. Walk more and try again!',
  },
  'attack.back': {
    'uz': 'Xaritaga qaytish',
    'ru': 'Назад к карте',
    'en': 'Back to the map',
  },

  // ---- onboarding
  'ob.ribbon1': {
    'uz': 'HAR QADAM HISOBLANADI',
    'ru': 'КАЖДЫЙ ШАГ СЧИТАЕТСЯ',
    'en': 'EVERY STEP COUNTS',
  },
  'ob.ribbon2': {
    'uz': 'YUR / QUR / BOSIB OL',
    'ru': 'ИДИ / СТРОЙ / ЗАХВАТЫВАЙ',
    'en': 'WALK / BUILD / CONQUER',
  },
  'ob.hand': {
    'uz': "kechqurun qal'ang tayyor!",
    'ru': 'к вечеру крепость готова!',
    'en': 'your castle by tonight!',
  },
  'ob.word1': {'uz': 'YUR.', 'ru': 'ИДИ.', 'en': 'WALK.'},
  'ob.word2': {'uz': 'QUR.', 'ru': 'СТРОЙ.', 'en': 'BUILD.'},
  'ob.word3': {'uz': 'BOSIB OL.', 'ru': 'ЗАХВАТИ.', 'en': 'CONQUER.'},
  'ob.restoreTitle': {
    'uz': "QAL'ANGIZNI TIKLANG",
    'ru': 'ВОССТАНОВИТЕ КРЕПОСТЬ',
    'en': 'RESTORE YOUR CASTLE',
  },
  'ob.restoreSub': {
    'uz': "O'yindagi ismingizni kiriting:",
    'ru': 'Введите ваше игровое имя:',
    'en': 'Enter your in-game name:',
  },
  'ob.signUp': {
    'uz': "Ro'yxatdan o'tish",
    'ru': 'Регистрация',
    'en': 'Sign up',
  },
  'ob.logIn': {'uz': 'Kirish', 'ru': 'Вход', 'en': 'Log in'},
  'ob.nameLabel': {
    'uz': 'Login (Ismingiz)',
    'ru': 'Логин (ваше имя)',
    'en': 'Login (your name)',
  },
  'ob.nameHint': {
    'uz': 'Masalan, Jasur',
    'ru': 'Например, Жасур',
    'en': 'For example, Jasur',
  },
  'ob.passLabel': {'uz': 'Parol', 'ru': 'Пароль', 'en': 'Password'},
  'ob.passHint': {
    'uz': 'Kamida 4 ta belgi',
    'ru': 'Минимум 4 символа',
    'en': 'At least 4 characters',
  },
  'ob.inviteLabel': {
    'uz': 'Taklif kodi (ixtiyoriy)',
    'ru': 'Код приглашения (необязательно)',
    'en': 'Invite code (optional)',
  },
  'ob.inviteHint': {
    'uz': "Do'stingiz kodi: ikkalangizga 2 bomba",
    'ru': 'Код друга: по 2 бомбы вам обоим',
    'en': "Friend's code: 2 bombs for you both",
  },
  'ob.btnLogin': {
    'uz': 'Akkauntga kirish',
    'ru': 'Войти в аккаунт',
    'en': 'Log in to account',
  },
  'ob.btnContinue': {'uz': 'Davom etish', 'ru': 'Продолжить', 'en': 'Continue'},
  'ob.errName': {
    'uz': 'Ismingizni yozing (kamida 2 harf)',
    'ru': 'Введите имя (минимум 2 буквы)',
    'en': 'Enter your name (at least 2 letters)',
  },
  'ob.errPass': {
    'uz': "Parol kamida 4 ta belgidan iborat bo'lishi kerak",
    'ru': 'Пароль должен содержать минимум 4 символа',
    'en': 'The password must be at least 4 characters',
  },
  'ob.welcome': {
    'uz': 'Xush kelibsiz, {name}!',
    'ru': 'Добро пожаловать, {name}!',
    'en': 'Welcome, {name}!',
  },
  'ob.need3': {
    'uz': "O'yin uchun 3 ta muhim ruxsat zarur:",
    'ru': 'Для игры нужны 3 важных разрешения:',
    'en': 'The game needs 3 important permissions:',
  },
  'perm.gpsTitle': {
    'uz': 'GPS Joylashuv va Hudud',
    'ru': 'GPS-геолокация и регион',
    'en': 'GPS location and region',
  },
  'perm.gpsBody': {
    'uz': "Xaritada yurgan ko'chalaringizni chizish va o'z viloyatingiz (Surxondaryo, Toshkent...) ligasini avtomatik aniqlash uchun.",
    'ru': 'Чтобы рисовать на карте ваши маршруты и автоматически определять лигу вашей области (Сурхандарья, Ташкент...).',
    'en': 'To draw the streets you walk on the map and detect your region league (Surxondaryo, Tashkent...) automatically.',
  },
  'perm.stepsTitleAndroid': {
    'uz': 'Qadamlar va Harakat (Google Fit / Samsung)',
    'ru': 'Шаги и движение (Google Fit / Samsung)',
    'en': 'Steps and activity (Google Fit / Samsung)',
  },
  'perm.stepsTitleIos': {
    'uz': 'Qadamlar va Harakat (Apple Health)',
    'ru': 'Шаги и движение (Apple Health)',
    'en': 'Steps and activity (Apple Health)',
  },
  'perm.stepsBody': {
    'uz': "Telefon qulflangan holatda ham kunlik qadamlaringizni to'xtovsiz hisoblab, qal'angizni mustahkamlash uchun.",
    'ru': 'Чтобы считать ваши шаги без остановки, даже когда телефон заблокирован, и укреплять вашу крепость.',
    'en': 'To keep counting your daily steps even while the phone is locked, and strengthen your castle.',
  },
  'perm.notifTitle': {
    'uz': 'Hujum va Jang Bildirishnomalari',
    'ru': 'Уведомления об атаках и боях',
    'en': 'Attack and battle alerts',
  },
  'perm.notifBody': {
    'uz': "Qal'angiz dushman hujumiga uchraganda yoki kunlik duel boshlanganda ogohlantirish uchun.",
    'ru': 'Чтобы предупредить вас, когда крепость атакуют или начинается ежедневная дуэль.',
    'en': 'To warn you when your castle is attacked or the daily duel starts.',
  },
  'perm.statusLocation': {
    'uz': 'Joylashuv va hudud aniqlanmoqda...',
    'ru': 'Определяем местоположение и регион...',
    'en': 'Detecting location and region...',
  },
  'perm.statusMotion': {
    'uz': 'Harakat sensori ruxsatlari sozlanmoqda...',
    'ru': 'Настраиваем доступ к датчику движения...',
    'en': 'Setting up motion sensor access...',
  },
  'perm.statusNotif': {
    'uz': 'Bildirishnomalar sozlanmoqda...',
    'ru': 'Настраиваем уведомления...',
    'en': 'Setting up notifications...',
  },
  'perm.working': {
    'uz': 'Sozlanmoqda...',
    'ru': 'Настройка...',
    'en': 'Setting up...',
  },
  'perm.grantAll': {
    'uz': 'Barcha ruxsatlarni berish',
    'ru': 'Разрешить всё',
    'en': 'Allow everything',
  },
  'perm.later': {
    'uz': 'Keyinroq sozlash',
    'ru': 'Настроить позже',
    'en': 'Set up later',
  },

  'terr.title': {'uz': 'Mening hududim', 'ru': 'Мои земли', 'en': 'My land'},
  'terr.level': {'uz': '{n}-daraja', 'ru': 'Уровень {n}', 'en': 'Level {n}'},
  'terr.toLevel': {
    'uz': '{n}-darajaga o\'tish uchun',
    'ru': 'До уровня {n}',
    'en': 'To reach level {n}',
  },
  'terr.needMore': {
    'uz': 'Yana {n} ta yangi katak kerak',
    'ru': 'Нужно ещё клеток: {n}',
    'en': '{n} more tiles needed',
  },
  'terr.readyLevel': {
    'uz': 'Yangi darajaga tayyor!',
    'ru': 'Готово к новому уровню!',
    'en': 'Ready for the next level!',
  },
  'terr.tilesProgress': {
    'uz': '{a} / {b} katak',
    'ru': '{a} / {b} клеток',
    'en': '{a} / {b} tiles',
  },
  'terr.own': {
    'uz': 'O\'z hududingiz: {n} ta katak',
    'ru': 'Ваша земля: {n} клеток',
    'en': 'Your land: {n} tiles',
  },
  'terr.conqueredLegend': {
    'uz': 'Bosib olingan: {n} ta katak',
    'ru': 'Захвачено: {n} клеток',
    'en': 'Conquered: {n} tiles',
  },
  'terr.defense': {'uz': 'Mudofaa', 'ru': 'Защита', 'en': 'Defence'},
  'terr.wins': {'uz': 'G\'alabalar', 'ru': 'Победы', 'en': 'Wins'},
  'terr.pending': {'uz': 'Kutmoqda', 'ru': 'Ожидает', 'en': 'Pending'},
  'terr.place': {
    'uz': '{n} ta yangi katakni joylash',
    'ru': 'Разместить новых клеток: {n}',
    'en': 'Place {n} new tiles',
  },
  'terr.walkMore': {
    'uz': 'Yangi katak uchun yuring',
    'ru': 'Идите, чтобы получить клетки',
    'en': 'Walk to earn new tiles',
  },
  'terr.placed': {
    'uz': '{n} ta katak hududingizga qo\'shildi!',
    'ru': '{n} клеток добавлено на ваши земли!',
    'en': '{n} tiles added to your land!',
  },
  'terr.note': {
    'uz': 'O\'z yeringiz hech qachon yo\'qolmaydi. Hujumda faqat bosib olingan yer qo\'ldan qo\'lga o\'tadi.',
    'ru': 'Ваша земля никогда не пропадает. В атаке переходят из рук в руки только захваченные земли.',
    'en': 'Your own land is never lost. In attacks only conquered land changes hands.',
  },
  'inbox.title': {
    'uz': 'Bildirishnomalar',
    'ru': 'Уведомления',
    'en': 'Notifications',
  },
  'inbox.empty': {
    'uz': 'Hech qanday hujum bo\'lmagan',
    'ru': 'Атак не было',
    'en': 'No attacks yet',
  },
  'inbox.safe': {
    'uz': 'Qal\'angiz xavfsiz!',
    'ru': 'Ваша крепость в безопасности!',
    'en': 'Your castle is safe!',
  },
  'inbox.attacked': {
    'uz': 'Qal\'angizga hujum bo\'ldi!',
    'ru': 'Вашу крепость атаковали!',
    'en': 'Your castle was attacked!',
  },
  'inbox.repelled': {
    'uz': 'Hujum qaytarildi!',
    'ru': 'Атака отражена!',
    'en': 'Attack repelled!',
  },
  'inbox.bodyLost': {
    'uz': '{by} hujum qildi · mudofaa −{d} · {s} askar yo\'qoldi',
    'ru': '{by} атаковал · защита −{d} · потеряно солдат: {s}',
    'en': '{by} attacked · defence −{d} · {s} soldiers lost',
  },
  'inbox.bodyHeld': {
    'uz': '{by} hujum qildi, lekin qal\'angiz ushlab qoldi',
    'ru': '{by} атаковал, но ваша крепость устояла',
    'en': '{by} attacked, but your castle held',
  },
  'common.back': {'uz': 'Orqaga', 'ru': 'Назад', 'en': 'Back'},
  'season.title': {'uz': 'Mavsum {n}', 'ru': 'Сезон {n}', 'en': 'Season {n}'},
  'season.daysLeft': {
    'uz': '{n} kun qoldi',
    'ru': 'Осталось дней: {n}',
    'en': '{n} days left',
  },
  'season.almost': {
    'uz': '{rank}ga\noz qoldi!',
    'ru': 'почти\n{rank}!',
    'en': 'almost\n{rank}!',
  },
  'season.castleTop': {
    'uz': 'Qal\'a Lv {lv} · {rp} RP · eng yuqori rank!',
    'ru': 'Крепость Lv {lv} · {rp} RP · высший ранг!',
    'en': 'Castle Lv {lv} · {rp} RP · top rank!',
  },
  'season.castleNext': {
    'uz': 'Qal\'a Lv {lv} · {rp} / {max} RP',
    'ru': 'Крепость Lv {lv} · {rp} / {max} RP',
    'en': 'Castle Lv {lv} · {rp} / {max} RP',
  },
  'season.toNext': {
    'uz': 'Keyingi rankgacha',
    'ru': 'До следующего ранга',
    'en': 'To the next rank',
  },
  'season.rewards': {
    'uz': 'Mavsum sovg\'alari',
    'ru': 'Награды сезона',
    'en': 'Season rewards',
  },
  'season.rewardsFor': {
    'uz': 'qal\'a va profil uchun',
    'ru': 'для крепости и профиля',
    'en': 'for castle and profile',
  },
  'season.claimed': {'uz': 'Olingan', 'ru': 'Получено', 'en': 'Claimed'},
  'season.rewardGot': {
    'uz': '{title} olindi!',
    'ru': '{title} получено!',
    'en': '{title} claimed!',
  },
  'season.unlockAt': {
    'uz': '{tier}da',
    'ru': 'на ранге {tier}',
    'en': 'at {tier}',
  },
  'duel.now': {'uz': 'Hozir', 'ru': 'Сейчас', 'en': 'Now'},
  'duel.title': {
    'uz': 'KUNLIK DUEL · PUBG BATTLE',
    'ru': 'ЕЖЕДНЕВНАЯ ДУЭЛЬ · PUBG BATTLE',
    'en': 'DAILY DUEL · PUBG BATTLE',
  },
  'duel.open': {
    'uz': '19:00 OCHILDI',
    'ru': '19:00 ОТКРЫТО',
    'en': '19:00 OPEN',
  },
  'duel.opensAt': {
    'uz': '19:00 DA OCHILADI',
    'ru': 'ОТКРОЕТСЯ В 19:00',
    'en': 'OPENS AT 19:00',
  },
  'duel.power': {
    'uz': 'Dushman kuchi: {boss} · Siz: {me}',
    'ru': 'Сила врага: {boss} · Вы: {me}',
    'en': 'Enemy power: {boss} · You: {me}',
  },
  'duel.wait': {
    'uz': 'Jangga {t} qoldi. Ungacha ko\'proq yuring va qo\'shiningizni to\'ldiring!',
    'ru': 'До боя {t}. Идите больше и пополните армию!',
    'en': '{t} until the fight. Walk more and build your army!',
  },
  'duel.btnWait': {
    'uz': '19:00 da ochiladi ({t})',
    'ru': 'Откроется в 19:00 ({t})',
    'en': 'Opens at 19:00 ({t})',
  },
  'duel.debugOpen': {
    'uz': 'Sinov: 19:00 deb ochish',
    'ru': 'Тест: открыть как 19:00',
    'en': 'Test: open as 19:00',
  },
  'duel.attack': {
    'uz': 'Hujum qilish (Duelga kirishish)',
    'ru': 'Атаковать (войти в дуэль)',
    'en': 'Attack (enter the duel)',
  },
  'duel.won': {
    'uz': 'Bugungi dushman tor-mor etildi!',
    'ru': 'Сегодняшний враг разгромлен!',
    'en': 'Today\'s enemy is crushed!',
  },
  'duel.openBox': {
    'uz': 'Sovrinni tanlash / Qutini ochish',
    'ru': 'Выбрать приз / открыть ящик',
    'en': 'Pick a prize / open the box',
  },
  'duel.prizeDone': {
    'uz': '✓ Sovg\'a qabul qilindi',
    'ru': '✓ Награда получена',
    'en': '✓ Prize claimed',
  },
  'duel.lost': {
    'uz': 'Hujum qaytarildi. Qo\'shinni ko\'paytirib qayta urining!',
    'ru': 'Атака отражена. Усильте армию и попробуйте снова!',
    'en': 'Attack repelled. Grow your army and try again!',
  },
  'duel.retry': {'uz': 'Qayta urinish', 'ru': 'Повторить', 'en': 'Try again'},
  'battle.fight': {'uz': 'JANG!', 'ru': 'БОЙ!', 'en': 'FIGHT!'},
  'battle.taken': {
    'uz': 'QAL\'A OLINDI!',
    'ru': 'КРЕПОСТЬ ВЗЯТА!',
    'en': 'CASTLE TAKEN!',
  },
  'battle.repelled': {
    'uz': 'HUJUM QAYTARILDI',
    'ru': 'АТАКА ОТБИТА',
    'en': 'ATTACK REPELLED',
  },
  'battle.skip': {'uz': 'O\'tkazib yuborish', 'ru': 'Пропустить', 'en': 'Skip'},
  'battle.powerLabel': {'uz': '{n} kuch', 'ru': 'Сила {n}', 'en': '{n} power'},

  'clan.errCreate': {
    'uz': 'Nom kamida 3 harf, teg 2–4 harf bo\'lsin',
    'ru': 'Название — минимум 3 буквы, тег — 2–4 буквы',
    'en': 'Name needs 3+ letters, tag 2–4 letters',
  },
  'clan.joinTitle': {
    'uz': 'Klanga qo\'shilish',
    'ru': 'Вступить в клан',
    'en': 'Join a clan',
  },
  'clan.codeLabel': {
    'uz': 'Do\'stingiz bergan kod',
    'ru': 'Код от друга',
    'en': 'Your friend\'s code',
  },
  'clan.joined': {
    'uz': 'Klanga qo\'shildingiz!',
    'ru': 'Вы вступили в клан!',
    'en': 'You joined the clan!',
  },
  'clan.join': {'uz': 'Qo\'shilish', 'ru': 'Вступить', 'en': 'Join'},
  'clan.hand': {
    'uz': 'birga kuchliroqmiz!',
    'ru': 'вместе мы сильнее!',
    'en': 'stronger together!',
  },
  'clan.intro': {
    'uz': 'Klan yarating, do\'stlaringizni chaqiring va boshqa klanlar bilan urushda jamoa km lari bilan g\'alaba qiling.',
    'ru': 'Создайте клан, зовите друзей и побеждайте в войнах кланов общими километрами.',
    'en': 'Create a clan, invite friends and win clan wars with your combined kilometres.',
  },
  'clan.nameLabel': {
    'uz': 'Klan nomi',
    'ru': 'Название клана',
    'en': 'Clan name',
  },
  'clan.nameHint': {
    'uz': 'Masalan, SHAMOL OYOQLAR',
    'ru': 'Например, ВЕТРОНОГИЕ',
    'en': 'For example, WIND FEET',
  },
  'clan.tagLabel': {'uz': 'Qisqa teg', 'ru': 'Короткий тег', 'en': 'Short tag'},
  'clan.create': {
    'uz': 'Klan yaratish',
    'ru': 'Создать клан',
    'en': 'Create clan',
  },
  'clan.joinByCode': {
    'uz': 'Kod bilan klanga qo\'shilish',
    'ru': 'Вступить по коду',
    'en': 'Join with a code',
  },
  'clan.open': {
    'uz': 'Ochiq klanlar',
    'ru': 'Открытые кланы',
    'en': 'Open clans',
  },
  'clan.refresh': {'uz': 'Yangilash', 'ru': 'Обновить', 'en': 'Refresh'},
  'clan.noneOpen': {
    'uz': 'Hozircha ochiq klanlar yo\'q. Birinchi bo\'lib o\'z klaningizni yarating!',
    'ru': 'Открытых кланов пока нет. Создайте свой первым!',
    'en': 'No open clans yet. Be the first to create one!',
  },
  'clan.members': {
    'uz': '{a}/{b} a\'zo · {km} km',
    'ru': '{a}/{b} участников · {km} км',
    'en': '{a}/{b} members · {km} km',
  },
  'clan.joinedNamed': {
    'uz': '{name} klaniga qo\'shildingiz!',
    'ru': 'Вы вступили в клан {name}!',
    'en': 'You joined {name}!',
  },
  'clan.warOver': {
    'uz': 'urush tugadi',
    'ru': 'война окончена',
    'en': 'war is over',
  },
  'clan.timeLeft': {
    'uz': '{d} kun {h} soat qoldi',
    'ru': 'Осталось {d} дн. {h} ч.',
    'en': '{d}d {h}h left',
  },
  'clan.settings': {
    'uz': 'Klan sozlamalari',
    'ru': 'Настройки клана',
    'en': 'Clan settings',
  },
  'clan.leave': {
    'uz': 'Klandan chiqish',
    'ru': 'Выйти из клана',
    'en': 'Leave clan',
  },
  'clan.ours': {'uz': 'bizning klan!', 'ru': 'наш клан!', 'en': 'our clan!'},
  'clan.war': {'uz': 'KLAN URUSHI', 'ru': 'ВОЙНА КЛАНОВ', 'en': 'CLAN WAR'},
  'clan.kmTeam': {'uz': 'km jamoa', 'ru': 'км команды', 'en': 'team km'},
  'clan.added': {
    'uz': 'Klanga +{km} km qo\'shildi!',
    'ru': 'В клан добавлено {km} км!',
    'en': '+{km} km added to the clan!',
  },
  'clan.pushBtn': {
    'uz': 'Klan bilan hujum (+{km} km)',
    'ru': 'Атака с кланом (+{km} км)',
    'en': 'Attack with clan (+{km} km)',
  },
  'clan.walkFirst': {
    'uz': 'Avval yuring',
    'ru': 'Сначала пройдитесь',
    'en': 'Walk first',
  },
  'clan.pushedToday': {
    'uz': 'Bugun hujum qildingiz',
    'ru': 'Вы сегодня уже атаковали',
    'en': 'You already attacked today',
  },
  'clan.topWeek': {
    'uz': 'Bu hafta eng faollar',
    'ru': 'Самые активные за неделю',
    'en': 'Most active this week',
  },
  'clan.membersCount': {
    'uz': '{n} a\'zo',
    'ru': 'Участников: {n}',
    'en': '{n} members',
  },
  'clan.addFriends': {
    'uz': 'Do\'stlarni qo\'shish / qidirish',
    'ru': 'Добавить / найти друзей',
    'en': 'Add / find friends',
  },
  'clan.addedUser': {
    'uz': '{name} klanga muvaffaqiyatli qo\'shildi!',
    'ru': '{name} успешно добавлен в клан!',
    'en': '{name} was added to the clan!',
  },
  'clan.addFriendsTitle': {
    'uz': 'Do\'stlarni qo\'shish',
    'ru': 'Добавить друзей',
    'en': 'Add friends',
  },
  'clan.searchHint': {
    'uz': 'Do\'stingizning username/ismini yozing...',
    'ru': 'Введите имя друга...',
    'en': 'Type your friend\'s name...',
  },
  'clan.notFound': {
    'uz': 'Bunday username topilmadi',
    'ru': 'Пользователь не найден',
    'en': 'No such user found',
  },
  'clan.tryOther': {
    'uz': 'Boshqa nom bilan qidirib ko\'ring',
    'ru': 'Попробуйте другое имя',
    'en': 'Try another name',
  },
  'clan.otherClan': {
    'uz': 'Boshqa klanda',
    'ru': 'В другом клане',
    'en': 'In another clan',
  },
  'clan.userInfo': {
    'uz': 'Qal\'a Lv {lv} · {km} km',
    'ru': 'Крепость Lv {lv} · {km} км',
    'en': 'Castle Lv {lv} · {km} km',
  },
  'clan.memberLabel': {'uz': 'A\'zo', 'ru': 'Участник', 'en': 'Member'},
  'clan.addPlus': {'uz': '+ Qo\'shish', 'ru': '+ Добавить', 'en': '+ Add'},
  'clan.alsoByCode': {
    'uz': 'Taklif kodi orqali ham kirish mumkin:',
    'ru': 'Также можно войти по коду приглашения:',
    'en': 'You can also join with an invite code:',
  },
  'clan.copyCode': {
    'uz': 'Kodni nusxalash',
    'ru': 'Скопировать код',
    'en': 'Copy code',
  },
  'clan.codeCopied': {
    'uz': 'Taklif kodi nusxalandi!',
    'ru': 'Код приглашения скопирован!',
    'en': 'Invite code copied!',
  },

  'loot.archers': {
    'uz': '+30 Kamonchilar qo\'shiningizga qo\'shildi!',
    'ru': '+30 лучников добавлено в вашу армию!',
    'en': '+30 archers joined your army!',
  },
  'loot.cavalry': {
    'uz': '+15 Otliq askarlar qo\'shildi!',
    'ru': '+15 всадников добавлено!',
    'en': '+15 cavalry joined!',
  },
  'loot.infantry': {
    'uz': '+40 Piyoda askarlar qo\'shildi!',
    'ru': '+40 пехотинцев добавлено!',
    'en': '+40 infantry joined!',
  },
  'loot.title': {
    'uz': 'PUBG BATTLE G\'ALABASI!',
    'ru': 'ПОБЕДА В PUBG BATTLE!',
    'en': 'PUBG BATTLE VICTORY!',
  },
  'loot.pick': {
    'uz': 'Sovrinni tanlang',
    'ru': 'Выберите приз',
    'en': 'Pick your prize',
  },
  'loot.sub': {
    'uz': 'Kuchli dushmanni yengdingiz! Askarlar to\'plamini tanlang yoki sirli qutini oching:',
    'ru': 'Вы победили сильного врага! Выберите отряд или откройте таинственный ящик:',
    'en': 'You beat a strong enemy! Pick a troop pack or open the mystery box:',
  },
  'loot.opt1': {
    'uz': 'VARIANT 1: QO\'SHIN TANLASH',
    'ru': 'ВАРИАНТ 1: ВЫБРАТЬ ВОЙСКА',
    'en': 'OPTION 1: CHOOSE TROOPS',
  },
  'loot.opt2': {
    'uz': 'VARIANT 2: JANGOVAR QUTI (10 XIL QUROL)',
    'ru': 'ВАРИАНТ 2: БОЕВОЙ ЯЩИК (10 ВИДОВ ОРУЖИЯ)',
    'en': 'OPTION 2: BATTLE BOX (10 WEAPONS)',
  },
  'loot.archerTitle': {
    'uz': '+30 Kamonchi',
    'ru': '+30 лучников',
    'en': '+30 Archers',
  },
  'loot.cavTitle': {
    'uz': '+15 Otliq',
    'ru': '+15 всадников',
    'en': '+15 Cavalry',
  },
  'loot.infTitle': {
    'uz': '+40 Piyoda',
    'ru': '+40 пехоты',
    'en': '+40 Infantry',
  },
  'loot.boxTitle': {
    'uz': 'Sirli Jangovar Quti',
    'ru': 'Таинственный боевой ящик',
    'en': 'Mystery Battle Box',
  },
  'loot.boxSub': {
    'uz': '10 xil qurol-aslahadan 1 tasi kafolatlangan',
    'ru': 'Гарантирован 1 из 10 видов оружия',
    'en': '1 of 10 weapons guaranteed',
  },
  'loot.opening': {
    'uz': 'QUTI OCHILMOQDA...',
    'ru': 'ЯЩИК ОТКРЫВАЕТСЯ...',
    'en': 'OPENING THE BOX...',
  },
  'loot.picking': {
    'uz': 'Tasodifiy qurol tanlanmoqda',
    'ru': 'Выбирается случайное оружие',
    'en': 'Picking a random weapon',
  },
  'loot.newWeapon': {
    'uz': 'YANGI QUROL TUSHDI!',
    'ru': 'ВЫПАЛО НОВОЕ ОРУЖИЕ!',
    'en': 'NEW WEAPON DROPPED!',
  },
  'loot.accept': {'uz': 'Qabul qilish', 'ru': 'Принять', 'en': 'Accept'},
  'food.uploadErr': {
    'uz': 'Rasm yuklashda xatolik yuz berdi: {e}',
    'ru': 'Ошибка загрузки фото: {e}',
    'en': 'Could not load the photo: {e}',
  },
  'food.editTitle': {
    'uz': '{name} vaznini tahrirlash',
    'ru': 'Изменить вес: {name}',
    'en': 'Edit weight of {name}',
  },
  'food.editHint': {
    'uz': 'Vazn o\'zgarganda kaloriya va makrolar avtomatik qayta hisoblanadi:',
    'ru': 'При изменении веса калории и макро пересчитываются автоматически:',
    'en': 'Calories and macros are recalculated automatically when the weight changes:',
  },
  'food.weightLabel': {
    'uz': 'Vazni (gramm)',
    'ru': 'Вес (граммы)',
    'en': 'Weight (grams)',
  },
  'food.save': {'uz': 'Saqlash', 'ru': 'Сохранить', 'en': 'Save'},
  'food.removed': {
    'uz': 'Ingredient o\'chirildi',
    'ru': 'Ингредиент удалён',
    'en': 'Ingredient removed',
  },
  'food.nameLabel': {
    'uz': 'Nomi (masalan, Non)',
    'ru': 'Название (например, Хлеб)',
    'en': 'Name (for example, Bread)',
  },
  'food.kcalLabel': {
    'uz': 'Kaloriyasi (kcal)',
    'ru': 'Калории (ккал)',
    'en': 'Calories (kcal)',
  },
  'food.add': {'uz': 'Qo\'shish', 'ru': 'Добавить', 'en': 'Add'},
  'food.snap': {
    'uz': 'Taomingizni suratga oling',
    'ru': 'Сфотографируйте еду',
    'en': 'Snap your meal',
  },
  'food.snapBody': {
    'uz': 'AI taomni aniqlab, uning grammlari, kaloriyasi va makronutrientlarini hisoblab beradi.',
    'ru': 'ИИ распознает блюдо и рассчитает граммы, калории и макронутриенты.',
    'en': 'AI recognises the dish and works out its grams, calories and macronutrients.',
  },
  'food.camera': {
    'uz': 'Kamerada suratga olish',
    'ru': 'Снять на камеру',
    'en': 'Take a photo',
  },
  'food.gallery': {
    'uz': 'Galereyadan tanlash',
    'ru': 'Выбрать из галереи',
    'en': 'Choose from gallery',
  },
  'food.demo': {
    'uz': 'Namuna taom bilan sinab ko\'rish (Demo)',
    'ru': 'Попробовать на примере (демо)',
    'en': 'Try with a sample meal (demo)',
  },
  'food.analyzing': {
    'uz': 'AI tahlil qilmoqda...',
    'ru': 'ИИ анализирует...',
    'en': 'AI is analysing...',
  },
  'food.confidence': {
    'uz': '{p}% ishonch',
    'ru': '{p}% уверенности',
    'en': '{p}% confidence',
  },
  'food.totalCal': {
    'uz': 'UMUMIY KALORIYA',
    'ru': 'ВСЕГО КАЛОРИЙ',
    'en': 'TOTAL CALORIES',
  },
  'food.protein': {'uz': 'Oqsil (P)', 'ru': 'Белки (P)', 'en': 'Protein (P)'},
  'food.carbs': {'uz': 'Uglevod (C)', 'ru': 'Углеводы (C)', 'en': 'Carbs (C)'},
  'food.fat': {'uz': 'Yog\' (F)', 'ru': 'Жиры (F)', 'en': 'Fat (F)'},
  'food.ingredients': {
    'uz': 'Ingredientlar tarkibi',
    'ru': 'Состав',
    'en': 'Ingredients',
  },
  'food.kinds': {'uz': '{n} xil', 'ru': 'Видов: {n}', 'en': '{n} items'},
  'food.addIng': {
    'uz': 'Ingredient qo\'shish',
    'ru': 'Добавить ингредиент',
    'en': 'Add ingredient',
  },
  'food.editWeight': {
    'uz': 'Vaznni tahrirlash',
    'ru': 'Изменить вес',
    'en': 'Edit weight',
  },
  'food.remove': {'uz': 'O\'chirish', 'ru': 'Удалить', 'en': 'Remove'},
  'food.scanAnother': {
    'uz': 'Boshqa taomni skanerlash',
    'ru': 'Сканировать другое блюдо',
    'en': 'Scan another meal',
  },
  'food.failTitle': {
    'uz': 'Tahlil qilib bo\'lmadi',
    'ru': 'Не удалось проанализировать',
    'en': 'Could not analyse it',
  },
  'food.failBody': {
    'uz': 'Rasmda ovqat aniqlanmadi yoki server bilan bog\'lanishda xatolik yuz berdi.',
    'ru':
        'Еда на фото не распознана или произошла ошибка соединения с сервером.',
    'en': 'No food was recognised, or the server could not be reached.',
  },
  'food.retry': {'uz': 'Qayta urinish', 'ru': 'Повторить', 'en': 'Try again'},
  'region.gpsDenied': {
    'uz': 'GPS ruxsati berilmadi. Joylashuvni qo\'lda tanlashingiz mumkin.',
    'ru': 'Нет доступа к GPS. Вы можете выбрать регион вручную.',
    'en': 'GPS access was not granted. You can pick your region manually.',
  },
  'region.gpsError': {
    'uz': 'GPS aniqlashda xatolik yuz berdi: {e}',
    'ru': 'Ошибка определения GPS: {e}',
    'en': 'GPS detection failed: {e}',
  },
  'region.detecting': {
    'uz': 'Joylashuv aniqlanmoqda...',
    'ru': 'Определяем местоположение...',
    'en': 'Detecting location...',
  },
  'region.detect': {
    'uz': 'Joylashuvimni aniqlash (GPS)',
    'ru': 'Определить моё местоположение (GPS)',
    'en': 'Detect my location (GPS)',
  },
  'region.detectSub': {
    'uz': 'GPS orqali hozir turgan viloyatingiz avtomatik tanlanadi',
    'ru': 'Ваша область будет выбрана автоматически по GPS',
    'en': 'Your current region is picked automatically via GPS',
  },
  'region.search': {
    'uz': 'Viloyat yoki shahar (Termiz, Samarqand...)',
    'ru': 'Область или город (Термез, Самарканд...)',
    'en': 'Region or city (Termez, Samarkand...)',
  },
  'region.switched': {
    'uz': '{name} ligasiga o\'tdingiz!',
    'ru': 'Вы перешли в лигу: {name}!',
    'en': 'You moved to the {name} league!',
  },
  'region.center': {
    'uz': 'Markaz: {c} · {cities}...',
    'ru': 'Центр: {c} · {cities}...',
    'en': 'Centre: {c} · {cities}...',
  },
  'map.started': {
    'uz': 'Hudud egallash boshlandi! Ko\'chalar bo\'ylab yuring.',
    'ru': 'Захват земель начался! Идите по улицам.',
    'en': 'Land capture started! Walk along the streets.',
  },
  'map.captured': {
    'uz': 'Tabriklaymiz! Hudud egallandi (+{km} km)',
    'ru': 'Поздравляем! Земля захвачена (+{km} км)',
    'en': 'Congratulations! Land captured (+{km} km)',
  },
  'map.walkDone': {
    'uz': 'Yurish yakunlandi (+{m} m)',
    'ru': 'Прогулка завершена (+{m} м)',
    'en': 'Walk finished (+{m} m)',
  },
  'map.stopped': {
    'uz': 'Hudud egallash to\'xtatildi',
    'ru': 'Захват земель остановлен',
    'en': 'Land capture stopped',
  },
  'map.layer': {
    'uz': 'Xarita qatlami (Google / Sun\'iy yo\'ldosh / Tungi)',
    'ru': 'Слой карты (Google / Спутник / Ночной)',
    'en': 'Map layer (Google / Satellite / Night)',
  },
  'map.layerGoogle': {
    'uz': 'Google Maps (Aniq ko\'chalar)',
    'ru': 'Google Maps (чёткие улицы)',
    'en': 'Google Maps (clear streets)',
  },
  'map.layerSat': {
    'uz': 'Google Sun\'iy yo\'ldosh (Satellite)',
    'ru': 'Google Спутник (Satellite)',
    'en': 'Google Satellite',
  },
  'map.layerDark': {
    'uz': 'Tungi Dark xarita (CARTO)',
    'ru': 'Ночная тёмная карта (CARTO)',
    'en': 'Night dark map (CARTO)',
  },
  'map.typeSnack': {
    'uz': 'Xarita turi: {name}',
    'ru': 'Тип карты: {name}',
    'en': 'Map type: {name}',
  },
  'map.north': {
    'uz': 'Shimolga to\'g\'rilash (0°)',
    'ru': 'Повернуть на север (0°)',
    'en': 'Reset to north (0°)',
  },
  'map.northDone': {
    'uz': 'Xarita shimolga to\'g\'rilandi',
    'ru': 'Карта повёрнута на север',
    'en': 'Map reset to north',
  },
  'map.locate': {'uz': 'Meni topish', 'ru': 'Найти меня', 'en': 'Find me'},
  'map.session': {
    'uz': '{m} m · {n} nuqta',
    'ru': '{m} м · точек: {n}',
    'en': '{m} m · {n} points',
  },
  'map.stop': {'uz': 'To\'xtatish', 'ru': 'Остановить', 'en': 'Stop'},
  'map.start': {
    'uz': 'Egallashni boshlash',
    'ru': 'Начать захват',
    'en': 'Start capturing',
  },
  'map.info': {
    'uz': 'Hudud ma\'lumoti',
    'ru': 'О территории',
    'en': 'Territory info',
  },
  'map.protected': {
    'uz': '{n} katak · {km} km² himoyalangan',
    'ru': '{n} клеток · {km} км² под защитой',
    'en': '{n} tiles · {km} km² protected',
  },
  'map.walkHint': {
    'uz': 'Yuring — yurgan ko\'chalaringiz yashil chiziq bilan chiziladi va sizning hududingizga aylanadi!',
    'ru': 'Идите — ваши маршруты рисуются зелёной линией и становятся вашей землёй!',
    'en': 'Walk — your route is drawn as a green line and becomes your land!',
  },
  'map.clanClaim': {
    'uz': 'Klan bilan hududni bosib olish',
    'ru': 'Захватить землю с кланом',
    'en': 'Capture land with your clan',
  },
  'map.clanClaimed': {
    'uz': 'Klaningiz bilan ushbu sektorga da\'vogarlik qildingiz!',
    'ru': 'Вы заявили права на этот сектор вместе с кланом!',
    'en': 'You claimed this sector with your clan!',
  },
  'map.territoryOf': {
    'uz': '{name} hududi · Lv {lv}',
    'ru': 'Территория {name} · Lv {lv}',
    'en': '{name}\'s territory · Lv {lv}',
  },
  'map.castleOf': {
    'uz': '{name}ning qal\'asi · Lv {lv}',
    'ru': 'Крепость {name} · Lv {lv}',
    'en': '{name}\'s castle · Lv {lv}',
  },
  'map.area': {
    'uz': 'Maydoni: {km} km²',
    'ru': 'Площадь: {km} км²',
    'en': 'Area: {km} km²',
  },
  'map.powerCompare': {
    'uz': 'Siz {a} km · U {b} km',
    'ru': 'Вы {a} км · Он {b} км',
    'en': 'You {a} km · They {b} km',
  },
  'map.attackTerritory': {
    'uz': '{name} hududiga hujum',
    'ru': 'Атаковать территорию {name}',
    'en': 'Attack {name}',
  },

  'map.capturing': {
    'uz': 'Hudud egallanmoqda',
    'ru': 'Идёт захват земель',
    'en': 'Capturing land',
  },
  'map.yourCity': {
    'uz': 'Sizning shahar hududingiz',
    'ru': 'Ваша городская территория',
    'en': 'Your city territory',
  },

  'region.title': {
    'uz': 'Hududingizni tanlang',
    'ru': 'Выберите свой регион',
    'en': 'Choose your region',
  },
  'region.sub': {
    'uz': 'O\'z viloyatingiz ligasida g\'alaba qozoning',
    'ru': 'Побеждайте в лиге своего региона',
    'en': 'Win in your own region league',
  },
  'region.here': {
    'uz': 'Siz bu hududdasiz 📍',
    'ru': 'Вы в этом регионе 📍',
    'en': 'You are in this region 📍',
  },
  'region.away': {
    'uz': '~{n} km uzoqlikda',
    'ru': '~{n} км отсюда',
    'en': '~{n} km away',
  },
  'map.centerSector': {
    'uz': 'Markaziy klan sektori',
    'ru': 'Центральный клановый сектор',
    'en': 'Central clan sector',
  },
  'map.claimants': {
    'uz': 'Hozirda 4 ta klan da\'vogarlik qilmoqda',
    'ru': 'Сейчас на него претендуют 4 клана',
    'en': '4 clans are claiming it right now',
  },
  'food.addTitle': {
    'uz': 'Yangi ingredient qo\'shish',
    'ru': 'Добавить новый ингредиент',
    'en': 'Add a new ingredient',
  },
  'food.subtitle': {
    'uz': 'AI Vision · Kaloriyalar',
    'ru': 'AI Vision · Калории',
    'en': 'AI Vision · Calories',
  },
  'food.segmenting': {
    'uz': 'Ingredientlar va kaloriyalar segmentlanmoqda',
    'ru': 'Определяем ингредиенты и калории',
    'en': 'Detecting ingredients and calories',
  },
  'food.detected': {
    'uz': 'Aniqlangan taom',
    'ru': 'Распознанное блюдо',
    'en': 'Detected dish',
  },
  'food.macros': {
    'uz': 'Makronutrientlar',
    'ru': 'Макронутриенты',
    'en': 'Macronutrients',
  },
  'food.totalG': {'uz': 'Jami {n} g', 'ru': 'Всего {n} г', 'en': 'Total {n} g'},
  'food.pencilHint': {
    'uz': 'Vaznni (g) o\'zgartirish uchun qalamcha ustiga bosing:',
    'ru': 'Нажмите на карандаш, чтобы изменить вес (г):',
    'en': 'Tap the pencil to change the weight (g):',
  },

  'err.offline': {'uz': 'Internet aloqasi yo\'q yoki server javob bermadi', 'ru': 'Нет интернета или сервер не отвечает', 'en': 'No internet connection or the server is not responding'},
  'err.server': {'uz': 'Server xatosi', 'ru': 'Ошибка сервера', 'en': 'Server error'},
  'err.serverCode': {'uz': 'Server xatosi ({code})', 'ru': 'Ошибка сервера ({code})', 'en': 'Server error ({code})'},
  'err.connect': {'uz': 'Server bilan bog\'lanib bo\'lmadi. Internet aloqasini tekshiring.', 'ru': 'Не удалось связаться с сервером. Проверьте интернет.', 'en': 'Could not reach the server. Check your internet connection.'},
  'err.parse': {'uz': 'Server javobini o\'qib bo\'lmadi', 'ru': 'Не удалось прочитать ответ сервера', 'en': 'Could not read the server response'},
  'err.noFood': {'uz': 'Rasmda ovqat aniqlanmadi.', 'ru': 'Еда на фото не распознана.', 'en': 'No food was recognised in the photo.'},
  'err.noFoodHint': {'uz': 'Rasmda ovqat aniqlanmadi. Iltimos, taomning aniq rasmini yuklang.', 'ru': 'Еда на фото не распознана. Загрузите чёткое фото блюда.', 'en': 'No food was recognised. Please upload a clear photo of the dish.'},
  'err.tooBig': {'uz': 'Rasm hajmi juda katta (maksimal 10 MB).', 'ru': 'Фото слишком большое (максимум 10 МБ).', 'en': 'The photo is too large (10 MB max).'},
  'err.analysis': {'uz': 'Taom tahlilida xatolik yuz berdi ({code})', 'ru': 'Ошибка анализа блюда ({code})', 'en': 'Meal analysis failed ({code})'},

  'world.live': {'uz': 'Jonli', 'ru': 'В эфире', 'en': 'Live'},
  'world.walkingNow': {'uz': '{n} kishi yuribdi', 'ru': 'Идут сейчас: {n}', 'en': '{n} walking now'},
  'world.nobodyNear': {'uz': 'Yaqin atrofda hech kim yo\'q', 'ru': 'Рядом никого нет', 'en': 'Nobody nearby'},
  'world.playersNear': {'uz': '{n} o\'yinchi yaqin atrofda', 'ru': 'Игроков рядом: {n}', 'en': '{n} players nearby'},
  'world.session': {'uz': 'bu sessiyada', 'ru': 'за эту прогулку', 'en': 'this walk'},
  'world.total': {'uz': 'jami katak', 'ru': 'всего клеток', 'en': 'cells in total'},
  'world.area': {'uz': '≈ {km} km²', 'ru': '≈ {km} км²', 'en': '≈ {km} km²'},
  'world.hint': {'uz': 'Yuring: yurgan yo\'llaringiz avtomatik sizniki bo\'ladi', 'ru': 'Идите: пройденные пути автоматически становятся вашими', 'en': 'Just walk: every street you pass becomes yours'},
  'world.gain': {'uz': '+{n} katak', 'ru': '+{n} клеток', 'en': '+{n} cells'},
  'world.ghostTip': {'uz': 'Xaritada ko\'rinish', 'ru': 'Видимость на карте', 'en': 'Map visibility'},
  'world.noticeSpeed': {'uz': 'Tezlik juda yuqori: transportda katak olinmaydi', 'ru': 'Слишком высокая скорость: в транспорте клетки не берутся', 'en': 'Too fast: cells are not claimed in a vehicle'},
  'world.noticeDaily': {'uz': 'Bugungi katak chegarasi tugadi, ertaga davom eting', 'ru': 'Дневной лимит клеток исчерпан, продолжите завтра', 'en': 'Today\'s cell limit is reached, continue tomorrow'},
  'world.noticeBlocked': {'uz': 'Bu kataklar boshqa o\'yinchi himoyasida (30 daqiqa)', 'ru': 'Эти клетки под защитой другого игрока (30 минут)', 'en': 'These cells are protected by another player (30 min)'},
  'world.walking': {'uz': 'Hozir yuribdi', 'ru': 'Сейчас идёт', 'en': 'Walking now'},
  'world.standing': {'uz': 'Hozir to\'xtagan', 'ru': 'Сейчас стоит', 'en': 'Standing still'},
  'world.seenAgo': {'uz': '{m} daqiqa oldin ko\'rindi', 'ru': 'Был виден {m} мин. назад', 'en': 'Seen {m} min ago'},
  'world.away': {'uz': '{m} m uzoqlikda', 'ru': 'В {m} м от вас', 'en': '{m} m away'},
  'world.playerTitle': {'uz': '{name} · Lv {lv}', 'ru': '{name} · Lv {lv}', 'en': '{name} · Lv {lv}'},
  'world.offline': {'uz': 'Jonli xarita uchun internet kerak', 'ru': 'Для живой карты нужен интернет', 'en': 'The live map needs internet'},
  'world.you': {'uz': 'Siz', 'ru': 'Вы', 'en': 'You'},
  'world.follow': {'uz': 'Meni kuzatish', 'ru': 'Следовать за мной', 'en': 'Follow me'},

  'world.visAll': {'uz': 'Begonalar sizni ~100 m aniqlikda ko\'radi, klan a\'zolari aniq ko\'radi', 'ru': 'Посторонние видят вас с точностью ~100 м, соклановцы — точно', 'en': 'Strangers see you within ~100 m, clanmates see you exactly'},
  'world.visClan': {'uz': 'Faqat klan a\'zolari sizni ko\'radi', 'ru': 'Вас видят только соклановцы', 'en': 'Only your clanmates can see you'},
  'world.visHidden': {'uz': 'Siz hech kimga ko\'rinmaysiz', 'ru': 'Вас никто не видит', 'en': 'Nobody can see you'},
  'world.approx': {'uz': 'Taxminiy joylashuv (~100 m)', 'ru': 'Примерное местоположение (~100 м)', 'en': 'Approximate location (~100 m)'},

  'inbox.landLost': {'uz': 'Hududingiz egallandi', 'ru': 'Ваша земля захвачена', 'en': 'Your land was taken'},
  'inbox.landBody': {'uz': '{by} sizning {n} ta katagingizni egalladi. Qaytarib olish uchun o\'sha yerdan yuring.', 'ru': '{by} занял ваших клеток: {n}. Пройдите там, чтобы вернуть их.', 'en': '{by} took {n} of your cells. Walk there to take them back.'},
  'lb.title': {'uz': 'Reyting', 'ru': 'Рейтинг', 'en': 'Leaderboard'},
  'lb.sub': {'uz': 'Eng ko\'p katak egallaganlar', 'ru': 'Больше всех захваченных клеток', 'en': 'Most cells claimed'},
  'lb.cells': {'uz': '{n} katak', 'ru': '{n} клеток', 'en': '{n} cells'},
  'lb.you': {'uz': 'Siz', 'ru': 'Вы', 'en': 'You'},
  'lb.empty': {'uz': 'Hali hech kim katak olmadi. Birinchi bo\'ling!', 'ru': 'Пока никто не занял клеток. Будьте первым!', 'en': 'Nobody has claimed cells yet. Be the first!'},
  'lb.myRank': {'uz': 'Sizning o\'rningiz', 'ru': 'Ваше место', 'en': 'Your place'},
  'lb.error': {'uz': 'Reytingni yuklab bo\'lmadi', 'ru': 'Не удалось загрузить рейтинг', 'en': 'Could not load the leaderboard'},
  'lb.retry': {'uz': 'Qayta urinish', 'ru': 'Повторить', 'en': 'Try again'},

  'lb.tip': {'uz': 'Reyting', 'ru': 'Рейтинг', 'en': 'Leaderboard'},

  'goal.title': {'uz': 'Kunlik maqsad', 'ru': 'Цель дня', 'en': 'Daily goal'},
  'goal.progress': {'uz': '{n}/{t} katak', 'ru': '{n}/{t} клеток', 'en': '{n}/{t} cells'},
  'goal.claim': {'uz': 'Sovg\'ani olish: +{b} bomba', 'ru': 'Забрать награду: +{b} бомба', 'en': 'Claim reward: +{b} bomb'},
  'goal.claimed': {'uz': 'Bugungi sovg\'a olingan', 'ru': 'Награда за сегодня получена', 'en': 'Today\'s reward claimed'},
  'goal.won': {'uz': '+{b} bomba olindi!', 'ru': 'Получено бомб: {b}!', 'en': '{b} bomb received!'},
  'chest.found': {'uz': 'Xazina topildi!', 'ru': 'Найден клад!', 'en': 'Treasure found!'},
  'chest.infantry': {'uz': '+{n} piyoda', 'ru': '+{n} пехоты', 'en': '+{n} infantry'},
  'chest.cavalry': {'uz': '+{n} otliq', 'ru': '+{n} всадников', 'en': '+{n} cavalry'},
  'chest.bombs': {'uz': '+{n} bomba', 'ru': '+{n} бомб', 'en': '+{n} bombs'},
  'chest.tip': {'uz': 'Xazina: yurib boring', 'ru': 'Клад: дойдите до него', 'en': 'Treasure: walk to it'},
};
