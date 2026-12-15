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
};
