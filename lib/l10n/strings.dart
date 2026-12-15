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

  'clan.errCreate': {'uz': 'Nom kamida 3 harf, teg 2–4 harf bo\'lsin', 'ru': 'Название — минимум 3 буквы, тег — 2–4 буквы', 'en': 'Name needs 3+ letters, tag 2–4 letters'},
  'clan.joinTitle': {'uz': 'Klanga qo\'shilish', 'ru': 'Вступить в клан', 'en': 'Join a clan'},
  'clan.codeLabel': {'uz': 'Do\'stingiz bergan kod', 'ru': 'Код от друга', 'en': 'Your friend\'s code'},
  'clan.joined': {'uz': 'Klanga qo\'shildingiz!', 'ru': 'Вы вступили в клан!', 'en': 'You joined the clan!'},
  'clan.join': {'uz': 'Qo\'shilish', 'ru': 'Вступить', 'en': 'Join'},
  'clan.hand': {'uz': 'birga kuchliroqmiz!', 'ru': 'вместе мы сильнее!', 'en': 'stronger together!'},
  'clan.intro': {'uz': 'Klan yarating, do\'stlaringizni chaqiring va boshqa klanlar bilan urushda jamoa km lari bilan g\'alaba qiling.', 'ru': 'Создайте клан, зовите друзей и побеждайте в войнах кланов общими километрами.', 'en': 'Create a clan, invite friends and win clan wars with your combined kilometres.'},
  'clan.nameLabel': {'uz': 'Klan nomi', 'ru': 'Название клана', 'en': 'Clan name'},
  'clan.nameHint': {'uz': 'Masalan, SHAMOL OYOQLAR', 'ru': 'Например, ВЕТРОНОГИЕ', 'en': 'For example, WIND FEET'},
  'clan.tagLabel': {'uz': 'Qisqa teg', 'ru': 'Короткий тег', 'en': 'Short tag'},
  'clan.create': {'uz': 'Klan yaratish', 'ru': 'Создать клан', 'en': 'Create clan'},
  'clan.joinByCode': {'uz': 'Kod bilan klanga qo\'shilish', 'ru': 'Вступить по коду', 'en': 'Join with a code'},
  'clan.open': {'uz': 'Ochiq klanlar', 'ru': 'Открытые кланы', 'en': 'Open clans'},
  'clan.refresh': {'uz': 'Yangilash', 'ru': 'Обновить', 'en': 'Refresh'},
  'clan.noneOpen': {'uz': 'Hozircha ochiq klanlar yo\'q. Birinchi bo\'lib o\'z klaningizni yarating!', 'ru': 'Открытых кланов пока нет. Создайте свой первым!', 'en': 'No open clans yet. Be the first to create one!'},
  'clan.members': {'uz': '{a}/{b} a\'zo · {km} km', 'ru': '{a}/{b} участников · {km} км', 'en': '{a}/{b} members · {km} km'},
  'clan.joinedNamed': {'uz': '{name} klaniga qo\'shildingiz!', 'ru': 'Вы вступили в клан {name}!', 'en': 'You joined {name}!'},
  'clan.warOver': {'uz': 'urush tugadi', 'ru': 'война окончена', 'en': 'war is over'},
  'clan.timeLeft': {'uz': '{d} kun {h} soat qoldi', 'ru': 'Осталось {d} дн. {h} ч.', 'en': '{d}d {h}h left'},
  'clan.settings': {'uz': 'Klan sozlamalari', 'ru': 'Настройки клана', 'en': 'Clan settings'},
  'clan.leave': {'uz': 'Klandan chiqish', 'ru': 'Выйти из клана', 'en': 'Leave clan'},
  'clan.ours': {'uz': 'bizning klan!', 'ru': 'наш клан!', 'en': 'our clan!'},
  'clan.war': {'uz': 'KLAN URUSHI', 'ru': 'ВОЙНА КЛАНОВ', 'en': 'CLAN WAR'},
  'clan.kmTeam': {'uz': 'km jamoa', 'ru': 'км команды', 'en': 'team km'},
  'clan.added': {'uz': 'Klanga +{km} km qo\'shildi!', 'ru': 'В клан добавлено {km} км!', 'en': '+{km} km added to the clan!'},
  'clan.pushBtn': {'uz': 'Klan bilan hujum (+{km} km)', 'ru': 'Атака с кланом (+{km} км)', 'en': 'Attack with clan (+{km} km)'},
  'clan.walkFirst': {'uz': 'Avval yuring', 'ru': 'Сначала пройдитесь', 'en': 'Walk first'},
  'clan.pushedToday': {'uz': 'Bugun hujum qildingiz', 'ru': 'Вы сегодня уже атаковали', 'en': 'You already attacked today'},
  'clan.topWeek': {'uz': 'Bu hafta eng faollar', 'ru': 'Самые активные за неделю', 'en': 'Most active this week'},
  'clan.membersCount': {'uz': '{n} a\'zo', 'ru': 'Участников: {n}', 'en': '{n} members'},
  'clan.addFriends': {'uz': 'Do\'stlarni qo\'shish / qidirish', 'ru': 'Добавить / найти друзей', 'en': 'Add / find friends'},
  'clan.addedUser': {'uz': '{name} klanga muvaffaqiyatli qo\'shildi!', 'ru': '{name} успешно добавлен в клан!', 'en': '{name} was added to the clan!'},
  'clan.addFriendsTitle': {'uz': 'Do\'stlarni qo\'shish', 'ru': 'Добавить друзей', 'en': 'Add friends'},
  'clan.searchHint': {'uz': 'Do\'stingizning username/ismini yozing...', 'ru': 'Введите имя друга...', 'en': 'Type your friend\'s name...'},
  'clan.notFound': {'uz': 'Bunday username topilmadi', 'ru': 'Пользователь не найден', 'en': 'No such user found'},
  'clan.tryOther': {'uz': 'Boshqa nom bilan qidirib ko\'ring', 'ru': 'Попробуйте другое имя', 'en': 'Try another name'},
  'clan.otherClan': {'uz': 'Boshqa klanda', 'ru': 'В другом клане', 'en': 'In another clan'},
  'clan.userInfo': {'uz': 'Qal\'a Lv {lv} · {km} km', 'ru': 'Крепость Lv {lv} · {km} км', 'en': 'Castle Lv {lv} · {km} km'},
  'clan.memberLabel': {'uz': 'A\'zo', 'ru': 'Участник', 'en': 'Member'},
  'clan.addPlus': {'uz': '+ Qo\'shish', 'ru': '+ Добавить', 'en': '+ Add'},
  'clan.alsoByCode': {'uz': 'Taklif kodi orqali ham kirish mumkin:', 'ru': 'Также можно войти по коду приглашения:', 'en': 'You can also join with an invite code:'},
  'clan.copyCode': {'uz': 'Kodni nusxalash', 'ru': 'Скопировать код', 'en': 'Copy code'},
  'clan.codeCopied': {'uz': 'Taklif kodi nusxalandi!', 'ru': 'Код приглашения скопирован!', 'en': 'Invite code copied!'},
};
