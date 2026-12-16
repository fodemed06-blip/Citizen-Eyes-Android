import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLocaleStorageKey = '__locale_key__';

class FFLocalizations {
  FFLocalizations(this.locale);

  final Locale locale;

  static FFLocalizations of(BuildContext context) =>
      Localizations.of<FFLocalizations>(context, FFLocalizations)!;

  static List<String> languages() => ['fr', 'en', 'es', 'pt', 'ar'];

  static late SharedPreferences _prefs;
  static Future initialize() async =>
      _prefs = await SharedPreferences.getInstance();
  static Future storeLocale(String locale) =>
      _prefs.setString(_kLocaleStorageKey, locale);
  static Locale? getStoredLocale() {
    final locale = _prefs.getString(_kLocaleStorageKey);
    return locale != null && locale.isNotEmpty ? createLocale(locale) : null;
  }

  String get languageCode => locale.toString();
  String? get languageShortCode =>
      _languagesWithShortCode.contains(locale.toString())
          ? '${locale.toString()}_short'
          : null;
  int get languageIndex => languages().contains(languageCode)
      ? languages().indexOf(languageCode)
      : 0;

  String getText(String key) =>
      (kTranslationsMap[key] ?? {})[locale.toString()] ??
      (kTranslationsMap[key] ?? {})['fr'] ??
      '';

  String getVariableText({
    String? frText = '',
    String? enText = '',
    String? esText = '',
    String? ptText = '',
    String? arText = '',
  }) =>
      [frText, enText, esText, ptText, arText][languageIndex] ?? '';

  static const Set<String> _languagesWithShortCode = {
    'ar', 'az', 'ca', 'cs', 'da', 'de', 'dv', 'en', 'es', 'et',
    'fi', 'fr', 'gr', 'he', 'hi', 'hu', 'it', 'km', 'ku', 'mn',
    'ms', 'no', 'pt', 'ro', 'ru', 'rw', 'sv', 'th', 'uk', 'vi',
  };
}

class FallbackMaterialLocalizationDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => _isSupportedLocale(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) async =>
      SynchronousFuture<MaterialLocalizations>(
        const DefaultMaterialLocalizations(),
      );

  @override
  bool shouldReload(FallbackMaterialLocalizationDelegate old) => false;
}

class FallbackCupertinoLocalizationDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => _isSupportedLocale(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture<CupertinoLocalizations>(
        const DefaultCupertinoLocalizations(),
      );

  @override
  bool shouldReload(FallbackCupertinoLocalizationDelegate old) => false;
}

class FFLocalizationsDelegate extends LocalizationsDelegate<FFLocalizations> {
  const FFLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => _isSupportedLocale(locale);

  @override
  Future<FFLocalizations> load(Locale locale) =>
      SynchronousFuture<FFLocalizations>(FFLocalizations(locale));

  @override
  bool shouldReload(FFLocalizationsDelegate old) => false;
}

Locale createLocale(String language) => language.contains('_')
    ? Locale.fromSubtags(
        languageCode: language.split('_').first,
        scriptCode: language.split('_').last,
      )
    : Locale(language);

bool _isSupportedLocale(Locale locale) {
  final language = locale.toString();
  return FFLocalizations.languages().contains(
    language.endsWith('_')
        ? language.substring(0, language.length - 1)
        : language,
  );
}

const kTranslationsMap = <String, Map<String, String>>{
  // ── Translate feature ────────────────────────────────────────────────────
  'translate_action':        {'fr': 'Traduire', 'en': 'Translate', 'es': 'Traducir', 'pt': 'Traduzir', 'ar': 'ترجمة'},
  'translate_show_original': {'fr': "Voir l'original", 'en': 'See original', 'es': 'Ver original', 'pt': 'Ver original', 'ar': 'عرض النص الأصلي'},

  // ── Navigation ──────────────────────────────────────────────────────────
  'nav_home':    {'fr': 'Accueil',    'en': 'Home',    'es': 'Inicio',    'pt': 'Início',   'ar': 'الرئيسية'},
  'nav_map':     {'fr': 'Carte',      'en': 'Map',     'es': 'Mapa',      'pt': 'Mapa',     'ar': 'الخريطة'},
  'nav_news':    {'fr': 'Actualités', 'en': 'News',    'es': 'Noticias',  'pt': 'Notícias', 'ar': 'الأخبار'},
  'citypicker_title': {'fr': 'Choisir ma commune', 'en': 'Choose my town', 'es': 'Elegir mi municipio', 'pt': 'Escolher meu município', 'ar': 'اختيار بلديتي'},
  'citypicker_hint': {'fr': 'Nom de la commune ou code postal', 'en': 'Town name or postcode', 'es': 'Nombre del municipio o código postal', 'pt': 'Nome do município ou código postal', 'ar': 'اسم البلدية أو الرمز البريدي'},
  'citypicker_locate': {'fr': 'Utiliser ma position', 'en': 'Use my location', 'es': 'Usar mi ubicación', 'pt': 'Usar minha localização', 'ar': 'استخدام موقعي'},
  'citypicker_locate_error': {'fr': 'Impossible de trouver votre commune. Vérifiez l\'accès à la localisation ou cherchez-la par son nom.', 'en': 'Could not find your town. Check location access or search by name.', 'es': 'No se encontró su municipio. Revise el acceso a la ubicación o búsquelo por nombre.', 'pt': 'Não foi possível encontrar seu município. Verifique o acesso à localização ou pesquise pelo nome.', 'ar': 'تعذر العثور على بلديتك. تحقق من إذن الموقع أو ابحث بالاسم.'},
  'citypicker_empty': {'fr': 'Aucune commune trouvée.', 'en': 'No town found.', 'es': 'No se encontró ningún municipio.', 'pt': 'Nenhum município encontrado.', 'ar': 'لم يتم العثور على أي بلدية.'},
  'citypicker_error': {'fr': 'Recherche indisponible. Vérifiez votre connexion.', 'en': 'Search unavailable. Check your connection.', 'es': 'Búsqueda no disponible. Revise su conexión.', 'pt': 'Pesquisa indisponível. Verifique sua conexão.', 'ar': 'البحث غير متاح. تحقق من اتصالك.'},
  'mairie_title': {'fr': 'Ma mairie', 'en': 'My town hall', 'es': 'Mi ayuntamiento', 'pt': 'Minha prefeitura', 'ar': 'بلديتي'},
  'mairie_open_until': {'fr': 'Ouvert jusqu\'à {time}', 'en': 'Open until {time}', 'es': 'Abierto hasta las {time}', 'pt': 'Aberto até {time}', 'ar': 'مفتوح حتى {time}'},
  'mairie_opens_at': {'fr': 'Fermé · ouvre à {time}', 'en': 'Closed · opens at {time}', 'es': 'Cerrado · abre a las {time}', 'pt': 'Fechado · abre às {time}', 'ar': 'مغلق · يفتح على {time}'},
  'mairie_closed_today': {'fr': 'Fermé pour aujourd\'hui', 'en': 'Closed for today', 'es': 'Cerrado por hoy', 'pt': 'Fechado por hoje', 'ar': 'مغلق اليوم'},
  'mairie_closed': {'fr': 'Fermé', 'en': 'Closed', 'es': 'Cerrado', 'pt': 'Fechado', 'ar': 'مغلق'},
  'mairie_call': {'fr': 'Appeler', 'en': 'Call', 'es': 'Llamar', 'pt': 'Ligar', 'ar': 'اتصال'},
  'mairie_route': {'fr': 'Itinéraire', 'en': 'Directions', 'es': 'Cómo llegar', 'pt': 'Rota', 'ar': 'الاتجاهات'},
  'mairie_site': {'fr': 'Site', 'en': 'Website', 'es': 'Web', 'pt': 'Site', 'ar': 'الموقع'},
  'mairie_hours': {'fr': 'Horaires d\'ouverture', 'en': 'Opening hours', 'es': 'Horario de apertura', 'pt': 'Horário de funcionamento', 'ar': 'ساعات العمل'},
  'mairie_source': {'fr': 'Source : annuaire de l\'administration (service-public.fr). Horaires susceptibles de changer pendant les vacances.', 'en': 'Source: French administration directory (service-public.fr). Hours may change during holidays.', 'es': 'Fuente: directorio de la administración francesa (service-public.fr). El horario puede cambiar en vacaciones.', 'pt': 'Fonte: diretório da administração francesa (service-public.fr). O horário pode mudar nas férias.', 'ar': 'المصدر: دليل الإدارة الفرنسية (service-public.fr). قد تتغير الساعات خلال العطل.'},
  'theme_soon': {'fr': 'Bientôt disponible pour {city} : cette rubrique arrive avec les données publiques de votre commune.', 'en': 'Coming soon for {city}: this section is on its way with your town\'s public data.', 'es': 'Próximamente para {city}: esta sección llegará con los datos públicos de su municipio.', 'pt': 'Em breve para {city}: esta seção chegará com os dados públicos do seu município.', 'ar': 'قريبًا في {city}: هذا القسم قادم مع البيانات العامة لبلديتك.'},
  'youth_portal_mairie_title': {'fr': 'Site de la mairie', 'en': 'Town hall website', 'es': 'Web del ayuntamiento', 'pt': 'Site da prefeitura', 'ar': 'موقع البلدية'},
  'youth_portal_mairie_text': {'fr': 'Inscriptions scolaires, périscolaire et cantine', 'en': 'School enrolment, after-school care and canteen', 'es': 'Inscripciones escolares, actividades extraescolares y comedor', 'pt': 'Matrículas escolares, atividades extracurriculares e cantina', 'ar': 'التسجيل المدرسي والأنشطة اللاصفية والمطعم المدرسي'},
  'youth_source_national': {'fr': 'Source : annuaire de l\'Éducation nationale (data.education.gouv.fr).', 'en': 'Source: French Ministry of Education directory (data.education.gouv.fr).', 'es': 'Fuente: directorio del Ministerio de Educación francés (data.education.gouv.fr).', 'pt': 'Fonte: diretório do Ministério da Educação francês (data.education.gouv.fr).', 'ar': 'المصدر: دليل وزارة التربية الفرنسية (data.education.gouv.fr).'},
  'youth_show_more': {'fr': 'Afficher plus ({n} restants)', 'en': 'Show more ({n} left)', 'es': 'Mostrar más (quedan {n})', 'pt': 'Mostrar mais ({n} restantes)', 'ar': 'عرض المزيد ({n} متبقية)'},
  'cityadmin_title': {'fr': 'Contenu des villes', 'en': 'Town content', 'es': 'Contenido de las ciudades', 'pt': 'Conteúdo das cidades', 'ar': 'محتوى المدن'},
  'nav_myspace': {'fr': 'Mon espace', 'en': 'My space', 'es': 'Mi espacio', 'pt': 'Meu espaço', 'ar': 'مساحتي'},
  'nav_profile': {'fr': 'Profil',     'en': 'Profile', 'es': 'Perfil',    'pt': 'Perfil',   'ar': 'الملف الشخصي'},
  'nav_city':    {'fr': 'Ma ville',   'en': 'My city', 'es': 'Mi ciudad', 'pt': 'Minha cidade', 'ar': 'مدينتي'},

  // ── Jeu « Ma ville » ────────────────────────────────────────────────────
  'city_coins':        {'fr': 'pièces',            'en': 'coins',            'es': 'monedas',            'pt': 'moedas',             'ar': 'عملات'},
  'city_finances':     {'fr': 'Finances',          'en': 'Finances',         'es': 'Finanzas',           'pt': 'Finanças',           'ar': 'المالية'},
  'city_wellbeing':    {'fr': 'Bien-être',         'en': 'Well-being',       'es': 'Bienestar',          'pt': 'Bem-estar',          'ar': 'الرفاهية'},
  'city_mobility':     {'fr': 'Déplacements',      'en': 'Getting around',   'es': 'Desplazamientos',    'pt': 'Deslocamentos',      'ar': 'التنقل'},
  'city_daily':        {'fr': 'Défi du jour',      'en': 'Daily challenge',  'es': 'Reto del día',       'pt': 'Desafio do dia',     'ar': 'تحدي اليوم'},
  'city_answer':       {'fr': 'Relever le défi',   'en': 'Take the challenge','es': 'Aceptar el reto',   'pt': 'Aceitar o desafio',  'ar': 'خض التحدي'},
  'city_your_choice':  {'fr': 'Ton choix',         'en': 'Your choice',      'es': 'Tu elección',        'pt': 'A tua escolha',      'ar': 'اختيارك'},
  'city_next_in':      {'fr': 'Prochain défi dans','en': 'Next challenge in','es': 'Próximo reto en',    'pt': 'Próximo desafio em', 'ar': 'التحدي التالي بعد'},
  'city_my_city':      {'fr': 'Ma ville',          'en': 'My city',          'es': 'Mi ciudad',          'pt': 'Minha cidade',       'ar': 'مدينتي'},
  'city_grow_hint':    {'fr': 'Tes chantiers avancent avec le temps. Relève le défi du jour pour les accélérer !', 'en': 'Your construction moves forward over time. Take the daily challenge to speed it up!', 'es': 'Tus obras avanzan con el tiempo. ¡Acepta el reto del día para acelerarlas!', 'pt': 'As tuas obras avançam com o tempo. Aceita o desafio do dia para as acelerar!', 'ar': 'تتقدم مشاريعك مع الوقت. خض تحدي اليوم لتسريعها!'},
  'city_next_stage_in': {'fr': 'Prochaine étape dans', 'en': 'Next stage in', 'es': 'Próxima etapa en', 'pt': 'Próxima etapa em', 'ar': 'المرحلة التالية بعد'},
  'city_build':        {'fr': 'Construire',        'en': 'Build',            'es': 'Construir',          'pt': 'Construir',          'ar': 'ابنِ'},
  'city_choose':       {'fr': 'Que veux-tu construire ?', 'en': 'What do you want to build?', 'es': '¿Qué quieres construir?', 'pt': 'O que queres construir?', 'ar': 'ماذا تريد أن تبني؟'},
  'city_not_enough':   {'fr': 'Pas assez de pièces','en': 'Not enough coins','es': 'Monedas insuficientes','pt': 'Moedas insuficientes','ar': 'عملات غير كافية'},
  'city_locked':       {'fr': 'Débloqué au niveau', 'en': 'Unlocked at level','es': 'Se desbloquea en el nivel','pt': 'Desbloqueado no nível','ar': 'يُفتح في مستوى'},
  'city_pros':         {'fr': 'Avantage',          'en': 'Pro',              'es': 'Ventaja',            'pt': 'Vantagem',           'ar': 'ميزة'},
  'city_cons':         {'fr': 'Inconvénient',      'en': 'Con',              'es': 'Inconveniente',      'pt': 'Desvantagem',        'ar': 'عيب'},
  'city_stage_0':      {'fr': 'Terrain',           'en': 'Plot',             'es': 'Terreno',            'pt': 'Terreno',            'ar': 'أرض'},
  'city_stage_1':      {'fr': 'Fondations',        'en': 'Foundations',      'es': 'Cimientos',          'pt': 'Fundações',          'ar': 'الأساسات'},
  'city_stage_2':      {'fr': 'Structure',         'en': 'Structure',        'es': 'Estructura',         'pt': 'Estrutura',          'ar': 'الهيكل'},
  'city_stage_3':      {'fr': 'Terminé',           'en': 'Finished',         'es': 'Terminado',          'pt': 'Concluído',          'ar': 'مكتمل'},
  'city_level_bonus':  {'fr': 'Bonus de niveau :', 'en': 'Level bonus:',     'es': 'Bonificación de nivel:', 'pt': 'Bónus de nível:', 'ar': 'مكافأة المستوى:'},
  'city_completed':    {'fr': 'Construction terminée :', 'en': 'Construction finished:', 'es': 'Construcción terminada:', 'pt': 'Construção concluída:', 'ar': 'اكتمل البناء:'},
  'city_retry':        {'fr': 'Réessayer',         'en': 'Retry',            'es': 'Reintentar',         'pt': 'Tentar novamente',   'ar': 'أعد المحاولة'},
  'city_items':        {'fr': 'éléments',          'en': 'items',            'es': 'elementos',          'pt': 'elementos',          'ar': 'عناصر'},
  'city_name_label':   {'fr': 'Nom de ta ville', 'en': 'Your city name', 'es': 'Nombre de tu ciudad', 'pt': 'Nome da tua cidade', 'ar': 'اسم مدينتك'},
  'city_name_hint':    {'fr': 'Ex. : Verteville', 'en': 'E.g. Greenville', 'es': 'Ej.: Villaverde', 'pt': 'Ex.: Vilaverde', 'ar': 'مثال: المدينة الخضراء'},
  'city_name_helper':  {'fr': "C'est le nom de la ville que tu construis dans « Ma ville ».", 'en': 'The name of the city you build in “My city”.', 'es': 'El nombre de la ciudad que construyes en «Mi ciudad».', 'pt': 'O nome da cidade que constróis em «Minha cidade».', 'ar': 'اسم المدينة التي تبنيها في «مدينتي».'},
  'city_name_required':{'fr': 'Choisis un nom pour ta ville', 'en': 'Choose a name for your city', 'es': 'Elige un nombre para tu ciudad', 'pt': 'Escolhe um nome para a tua cidade', 'ar': 'اختر اسمًا لمدينتك'},
  'city_name_save':    {'fr': 'Valider', 'en': 'Save', 'es': 'Guardar', 'pt': 'Guardar', 'ar': 'حفظ'},
  'city_later':        {'fr': 'Plus tard', 'en': 'Later', 'es': 'Más tarde', 'pt': 'Mais tarde', 'ar': 'لاحقًا'},
  'city_questions':    {'fr': 'questions', 'en': 'questions', 'es': 'preguntas', 'pt': 'perguntas', 'ar': 'أسئلة'},
  'city_question':     {'fr': 'Question', 'en': 'Question', 'es': 'Pregunta', 'pt': 'Pergunta', 'ar': 'سؤال'},
  'city_day_hint':     {'fr': "Réponds aux 3 questions pour faire avancer tous tes chantiers d'une étape !", 'en': 'Answer all 3 questions to move all your construction forward one stage!', 'es': '¡Responde las 3 preguntas para avanzar una etapa todas tus obras!', 'pt': 'Responde às 3 perguntas para avançar uma etapa em todas as obras!', 'ar': 'أجب عن الأسئلة الثلاثة لتتقدم جميع مشاريعك مرحلة واحدة!'},
  'city_day_complete': {'fr': "Défi du jour complet ! Tes chantiers avancent d'une étape.", 'en': 'Daily challenge complete! Your construction moves forward one stage.', 'es': '¡Reto del día completado! Tus obras avanzan una etapa.', 'pt': 'Desafio do dia concluído! As tuas obras avançam uma etapa.', 'ar': 'اكتمل تحدي اليوم! تتقدم مشاريعك مرحلة واحدة.'},
  'city_next_question':{'fr': 'Question suivante', 'en': 'Next question', 'es': 'Siguiente pregunta', 'pt': 'Próxima pergunta', 'ar': 'السؤال التالي'},
  'city_finish':       {'fr': 'Terminer', 'en': 'Finish', 'es': 'Terminar', 'pt': 'Terminar', 'ar': 'إنهاء'},
  'city_traffic_fluid': {'fr': "Fluide", 'en': "Smooth", 'es': "Fluido", 'pt': "Fluido", 'ar': "سلس"},
  'city_traffic_busy': {'fr': "Chargé", 'en': "Busy", 'es': "Denso", 'pt': "Intenso", 'ar': "مزدحم"},
  'city_traffic_jam': {'fr': "Embouteillages", 'en': "Traffic jams", 'es': "Atascos", 'pt': "Engarrafamentos", 'ar': "اختناقات"},
  'city_stat_residents': {'fr': "Habitants", 'en': "Residents", 'es': "Habitantes", 'pt': "Habitantes", 'ar': "السكان"},
  'city_stat_jobs': {'fr': "Emplois", 'en': "Jobs", 'es': "Empleos", 'pt': "Empregos", 'ar': "الوظائف"},
  'city_stat_traffic': {'fr': "Trafic", 'en': "Traffic", 'es': "Tráfico", 'pt': "Trânsito", 'ar': "حركة المرور"},
  'city_stat_pollution': {'fr': "Pollution", 'en': "Pollution", 'es': "Contaminación", 'pt': "Poluição", 'ar': "التلوث"},
  'city_stat_modes': {'fr': "COMMENT LES HABITANTS SE DÉPLACENT", 'en': "HOW RESIDENTS GET AROUND", 'es': "CÓMO SE DESPLAZAN", 'pt': "COMO SE DESLOCAM", 'ar': "كيف يتنقل السكان"},
  'city_alert_traffic': {'fr': "🚗 Embouteillages : trop de voitures pour tes routes. Essaie le bus, le tram ou le vélo.", 'en': "🚗 Traffic jams: too many cars for your roads. Try buses, trams or bikes.", 'es': "🚗 Atascos: demasiados coches. Prueba el bus, el tranvía o la bici.", 'pt': "🚗 Engarrafamentos: carros a mais. Experimenta o autocarro, o elétrico ou a bicicleta.", 'ar': "🚗 اختناقات: سيارات كثيرة. جرّب الحافلة أو الترام أو الدراجة."},
  'city_alert_pollution': {'fr': "🏭 L'air est pollué : plante des parcs, remplace des usines.", 'en': "🏭 The air is polluted: plant parks, replace factories.", 'es': "🏭 El aire está contaminado: planta parques, sustituye fábricas.", 'pt': "🏭 O ar está poluído: planta parques, substitui fábricas.", 'ar': "🏭 الهواء ملوث: ازرع حدائق واستبدل المصانع."},
  'city_alert_jobs': {'fr': "💼 Pas assez d'emplois : les habitants vont travailler ailleurs.", 'en': "💼 Not enough jobs: residents work elsewhere.", 'es': "💼 Faltan empleos: los habitantes trabajan fuera.", 'pt': "💼 Faltam empregos: os habitantes trabalham fora.", 'ar': "💼 وظائف قليلة: السكان يعملون في مكان آخر."},
  'city_alert_residents': {'fr': "👥 Beaucoup d'emplois mais peu d'habitants : les gens viennent de loin en voiture.", 'en': "👥 Many jobs but few residents: people drive in from far away.", 'es': "👥 Muchos empleos y pocos habitantes: la gente viene de lejos en coche.", 'pt': "👥 Muitos empregos e poucos habitantes: as pessoas vêm de longe de carro.", 'ar': "👥 وظائف كثيرة وسكان قليلون: الناس يأتون من بعيد بالسيارة."},
  'city_alert_none': {'fr': "✅ Tout va bien dans ta ville !", 'en': "✅ All is well in your city!", 'es': "✅ ¡Todo va bien en tu ciudad!", 'pt': "✅ Está tudo bem na tua cidade!", 'ar': "✅ كل شيء على ما يرام في مدينتك!"},
  'city_expand': {'fr': "Agrandir ta ville", 'en': "Expand your city", 'es': "Ampliar tu ciudad", 'pt': "Aumentar a tua cidade", 'ar': "وسّع مدينتك"},
  'city_expand_desc': {'fr': "Achète de nouveaux terrains pour continuer à construire.", 'en': "Buy new land to keep building.", 'es': "Compra terrenos nuevos para seguir construyendo.", 'pt': "Compra novos terrenos para continuar a construir.", 'ar': "اشترِ أراضي جديدة لمواصلة البناء."},
  'city_expand_buy': {'fr': "Acheter", 'en': "Buy", 'es': "Comprar", 'pt': "Comprar", 'ar': "شراء"},
  'city_expand_done': {'fr': "🎉 Nouveaux terrains achetés !", 'en': "🎉 New land bought!", 'es': "🎉 ¡Terrenos comprados!", 'pt': "🎉 Terrenos comprados!", 'ar': "🎉 تم شراء أراضٍ جديدة!"},
  'city_expand_max': {'fr': "Ta ville a atteint sa taille maximale.", 'en': "Your city has reached its maximum size.", 'es': "Tu ciudad alcanzó su tamaño máximo.", 'pt': "A tua cidade atingiu o tamanho máximo.", 'ar': "وصلت مدينتك إلى أقصى حجم."},
  'setting_child_safety': {'fr': 'Sécurité des enfants', 'en': 'Child safety', 'es': 'Seguridad infantil', 'pt': 'Segurança infantil', 'ar': 'سلامة الأطفال'},
  'setting_city_notifications': {'fr': 'Notifications du jeu', 'en': 'Game notifications', 'es': 'Notificaciones del juego', 'pt': 'Notificações do jogo', 'ar': 'إشعارات اللعبة'},
  'city_report_title': {'fr': "Bilan du jour", 'en': "Daily report", 'es': "Balance del día", 'pt': "Balanço do dia", 'ar': "حصيلة اليوم"},
  'city_report_title_days': {'fr': "Bilan des {n} derniers jours", 'en': "Report for the last {n} days", 'es': "Balance de los últimos {n} días", 'pt': "Balanço dos últimos {n} dias", 'ar': "حصيلة آخر {n} أيام"},
  'city_report_taxes': {'fr': "Les impôts ont rapporté {n} pièces.", 'en': "Taxes brought in {n} coins.", 'es': "Los impuestos aportaron {n} monedas.", 'pt': "Os impostos renderam {n} moedas.", 'ar': "جلبت الضرائب {n} عملة."},
  'city_report_pop_up': {'fr': "{n} nouveaux habitants se sont installés.", 'en': "{n} new residents moved in.", 'es': "Llegaron {n} nuevos habitantes.", 'pt': "Chegaram {n} novos habitantes.", 'ar': "انتقل {n} سكان جدد."},
  'city_report_pop_down': {'fr': "{n} habitants sont partis.", 'en': "{n} residents moved away.", 'es': "Se fueron {n} habitantes.", 'pt': "Partiram {n} habitantes.", 'ar': "غادر {n} سكان."},
  'city_reason_pollution_bad': {'fr': "La pollution est forte : les habitants sont moins bien et certains partent.", 'en': "Heavy pollution: residents feel worse and some leave.", 'es': "Mucha contaminación: los habitantes están peor y algunos se van.", 'pt': "Muita poluição: os habitantes sentem-se pior e alguns partem.", 'ar': "التلوث شديد: السكان أسوأ حالًا وبعضهم يغادر."},
  'city_reason_pollution_medium': {'fr': "L'air est un peu pollué : le bien-être baisse légèrement.", 'en': "The air is a bit polluted: well-being drops slightly.", 'es': "El aire está algo contaminado: el bienestar baja un poco.", 'pt': "O ar está um pouco poluído: o bem-estar baixa um pouco.", 'ar': "الهواء ملوث قليلًا: تنخفض الرفاهية قليلًا."},
  'city_reason_pollution_good': {'fr': "L'air est pur : les habitants se sentent bien.", 'en': "The air is clean: residents feel good.", 'es': "El aire es puro: los habitantes se sienten bien.", 'pt': "O ar é puro: os habitantes sentem-se bem.", 'ar': "الهواء نقي: السكان بخير."},
  'city_reason_traffic_bad': {'fr': "Les embouteillages font perdre du temps à tout le monde.", 'en': "Traffic jams waste everyone's time.", 'es': "Los atascos hacen perder tiempo a todos.", 'pt': "Os engarrafamentos fazem todos perder tempo.", 'ar': "الاختناقات تضيع وقت الجميع."},
  'city_reason_traffic_medium': {'fr': "Le trafic est chargé : les trajets sont un peu plus longs.", 'en': "Traffic is heavy: trips take a little longer.", 'es': "El tráfico es denso: los trayectos son algo más largos.", 'pt': "O trânsito está intenso: as viagens demoram mais.", 'ar': "حركة المرور كثيفة: الرحلات أطول قليلًا."},
  'city_reason_traffic_good': {'fr': "La circulation est fluide.", 'en': "Traffic flows smoothly.", 'es': "La circulación es fluida.", 'pt': "O trânsito flui bem.", 'ar': "حركة المرور سلسة."},
  'city_reason_jobs_low': {'fr': "Pas assez d'emplois : la ville perd de l'argent.", 'en': "Not enough jobs: the city loses money.", 'es': "Faltan empleos: la ciudad pierde dinero.", 'pt': "Faltam empregos: a cidade perde dinheiro.", 'ar': "وظائف قليلة: تخسر المدينة المال."},
  'city_reason_taxes': {'fr': "", 'en': "", 'es': "", 'pt': "", 'ar': ""},
  'city_reason_pop_up': {'fr': "", 'en': "", 'es': "", 'pt': "", 'ar': ""},
  'city_reason_pop_down': {'fr': "", 'en': "", 'es': "", 'pt': "", 'ar': ""},
  'city_event': {'fr': "Événement", 'en': "Event", 'es': "Evento", 'pt': "Evento", 'ar': "حدث"},
  'city_event_decide': {'fr': "Décider", 'en': "Decide", 'es': "Decidir", 'pt': "Decidir", 'ar': "قرّر"},
  // ── Crises (défi raté), mode vacances, historique ──
  'city_crisis': {'fr': "Crise", 'en': "Crisis", 'es': "Crisis", 'pt': "Crise", 'ar': "أزمة"},
  'city_crisis_per_day': {'fr': "chaque jour tant qu'elle dure", 'en': "every day until it is handled", 'es': "cada día mientras dure", 'pt': "todos os dias enquanto durar", 'ar': "كل يوم ما دامت مستمرة"},
  'city_crisis_hits': {'fr': "Bâtiment touché : {b} (hors service)", 'en': "Building hit: {b} (out of service)", 'es': "Edificio afectado: {b} (fuera de servicio)", 'pt': "Edifício atingido: {b} (fora de serviço)", 'ar': "المبنى المتضرر: {b} (خارج الخدمة)"},
  'city_crisis_citywide': {'fr': "Toute la ville est touchée.", 'en': "The whole city is affected.", 'es': "Toda la ciudad está afectada.", 'pt': "Toda a cidade é afetada.", 'ar': "المدينة كلها متضررة."},
  'city_crisis_cause': {'fr': "Défi du jour raté le {d}", 'en': "Daily challenge missed on {d}", 'es': "Reto del día fallado el {d}", 'pt': "Desafio do dia falhado a {d}", 'ar': "فات تحدي يوم {d}"},
  'city_crisis_pay': {'fr': "Payer {n} pièces", 'en': "Pay {n} coins", 'es': "Pagar {n} monedas", 'pt': "Pagar {n} moedas", 'ar': "ادفع {n} عملة"},
  'city_crisis_send': {'fr': "Envoyer : {b} (gratuit)", 'en': "Send: {b} (free)", 'es': "Enviar: {b} (gratis)", 'pt': "Enviar: {b} (grátis)", 'ar': "أرسل: {b} (مجانًا)"},
  'city_crisis_hint': {'fr': "Astuce : avec {b}, tu la règles gratuitement.", 'en': "Tip: with {b}, you can handle it for free.", 'es': "Consejo: con {b}, la resuelves gratis.", 'pt': "Dica: com {b}, resolves de graça.", 'ar': "نصيحة: مع {b} تحلّها مجانًا."},
  'city_crisis_resolved': {'fr': "Crise réglée !", 'en': "Crisis handled!", 'es': "¡Crisis resuelta!", 'pt': "Crise resolvida!", 'ar': "تم حل الأزمة!"},
  'city_crisis_tap': {'fr': "Régler", 'en': "Handle", 'es': "Resolver", 'pt': "Resolver", 'ar': "حلّ"},
  'city_daily_warning': {'fr': "Termine le défi aujourd'hui, sinon une crise frappera ta ville !", 'en': "Finish today's challenge, or a crisis will strike your city!", 'es': "Termina el reto de hoy o una crisis golpeará tu ciudad.", 'pt': "Termina o desafio de hoje, senão uma crise atinge a tua cidade!", 'ar': "أكمل تحدي اليوم وإلا ستضرب أزمة مدينتك!"},
  'city_report_missed': {'fr': "Défi du jour raté : {n} jour(s).", 'en': "Daily challenge missed: {n} day(s).", 'es': "Reto del día fallado: {n} día(s).", 'pt': "Desafio do dia falhado: {n} dia(s).", 'ar': "فاتك تحدي اليوم: {n} يوم."},
  'city_report_crisis_new': {'fr': "Une crise frappe ta ville : {t}.", 'en': "A crisis strikes your city: {t}.", 'es': "Una crisis golpea tu ciudad: {t}.", 'pt': "Uma crise atinge a tua cidade: {t}.", 'ar': "أزمة تضرب مدينتك: {t}."},
  'city_report_crisis_damage': {'fr': "Les crises en cours ont abîmé ta ville.", 'en': "Ongoing crises have damaged your city.", 'es': "Las crisis en curso han dañado tu ciudad.", 'pt': "As crises em curso danificaram a tua cidade.", 'ar': "الأزمات الجارية أضرت بمدينتك."},
  'city_report_vacation': {'fr': "{n} jour(s) de vacances : aucune conséquence.", 'en': "{n} vacation day(s): no consequences.", 'es': "{n} día(s) de vacaciones: sin consecuencias.", 'pt': "{n} dia(s) de férias: sem consequências.", 'ar': "{n} يوم عطلة: بلا عواقب."},
  'city_report_vacation_over': {'fr': "Ton mode vacances est terminé. Bon retour !", 'en': "Your vacation mode has ended. Welcome back!", 'es': "Tu modo vacaciones ha terminado. ¡Bienvenido!", 'pt': "O teu modo férias terminou. Bem-vindo de volta!", 'ar': "انتهى وضع العطلة. مرحبًا بعودتك!"},
  'city_vacation': {'fr': "Mode vacances", 'en': "Vacation mode", 'es': "Modo vacaciones", 'pt': "Modo férias", 'ar': "وضع العطلة"},
  'city_vacation_desc': {'fr': "Tu pars, ou tu ne pourras pas te connecter ? Active le mode vacances avant : pendant ce temps, rater le défi du jour n'a aucune conséquence et les crises en cours ne font pas de dégâts.", 'en': "Going away or unable to log in? Turn on vacation mode beforehand: while it's on, missing the daily challenge has no consequences and ongoing crises do no damage.", 'es': "¿Te vas o no podrás conectarte? Activa antes el modo vacaciones: mientras dure, fallar el reto del día no tiene consecuencias y las crisis en curso no causan daños.", 'pt': "Vais viajar ou não te vais poder ligar? Ativa antes o modo férias: enquanto durar, falhar o desafio do dia não tem consequências e as crises em curso não causam danos.", 'ar': "ستسافر أو لن تتمكن من الدخول؟ فعّل وضع العطلة مسبقًا: خلاله لا عواقب لتفويت تحدي اليوم ولا تضر الأزمات الجارية."},
  'city_vacation_rule': {'fr': "Il s'active à partir d'aujourd'hui : il n'efface pas les jours déjà ratés.", 'en': "It starts today: it doesn't erase days already missed.", 'es': "Empieza hoy: no borra los días ya fallados.", 'pt': "Começa hoje: não apaga os dias já falhados.", 'ar': "يبدأ من اليوم: لا يمحو الأيام الفائتة."},
  'city_vacation_left': {'fr': "{n} jour(s) de vacances restant(s) cette année", 'en': "{n} vacation day(s) left this year", 'es': "{n} día(s) de vacaciones restantes este año", 'pt': "{n} dia(s) de férias restante(s) este ano", 'ar': "تبقّى {n} يوم عطلة هذا العام"},
  'city_vacation_duration': {'fr': "Durée", 'en': "Length", 'es': "Duración", 'pt': "Duração", 'ar': "المدة"},
  'city_vacation_open': {'fr': "Sans date de retour", 'en': "No return date", 'es': "Sin fecha de regreso", 'pt': "Sem data de regresso", 'ar': "بلا تاريخ عودة"},
  'city_vacation_days': {'fr': "{n} jours", 'en': "{n} days", 'es': "{n} días", 'pt': "{n} dias", 'ar': "{n} أيام"},
  'city_vacation_start': {'fr': "Partir en vacances", 'en': "Start vacation", 'es': "Irme de vacaciones", 'pt': "Ir de férias", 'ar': "ابدأ العطلة"},
  'city_vacation_stop': {'fr': "Je suis de retour", 'en': "I'm back", 'es': "Ya he vuelto", 'pt': "Já voltei", 'ar': "لقد عدت"},
  'city_vacation_on': {'fr': "En vacances", 'en': "On vacation", 'es': "De vacaciones", 'pt': "De férias", 'ar': "في عطلة"},
  'city_vacation_until': {'fr': "jusqu'au {d} inclus", 'en': "until {d} included", 'es': "hasta el {d} incluido", 'pt': "até {d} inclusive", 'ar': "حتى {d} ضمنًا"},
  'city_vacation_none_left': {'fr': "Tu as utilisé tous tes jours de vacances cette année.", 'en': "You've used all your vacation days this year.", 'es': "Has usado todos tus días de vacaciones este año.", 'pt': "Usaste todos os teus dias de férias este ano.", 'ar': "استخدمت كل أيام عطلتك هذا العام."},
  'city_vacation_started': {'fr': "Bonnes vacances ! Ta ville t'attend 🏖️", 'en': "Enjoy your vacation! Your city will wait 🏖️", 'es': "¡Felices vacaciones! Tu ciudad te espera 🏖️", 'pt': "Boas férias! A tua cidade espera por ti 🏖️", 'ar': "عطلة سعيدة! مدينتك بانتظارك 🏖️"},
  'city_history': {'fr': "Historique", 'en': "History", 'es': "Historial", 'pt': "Histórico", 'ar': "السجل"},
  'city_history_title': {'fr': "Historique des défis", 'en': "Challenge history", 'es': "Historial de retos", 'pt': "Histórico de desafios", 'ar': "سجل التحديات"},
  'city_history_done': {'fr': "Réussi", 'en': "Done", 'es': "Hecho", 'pt': "Feito", 'ar': "منجز"},
  'city_history_partial': {'fr': "Pas terminé", 'en': "Not finished", 'es': "Sin terminar", 'pt': "Não terminado", 'ar': "غير مكتمل"},
  'city_history_missed': {'fr': "Raté", 'en': "Missed", 'es': "Fallado", 'pt': "Falhado", 'ar': "فائت"},
  'city_history_vacation': {'fr': "Vacances", 'en': "Vacation", 'es': "Vacaciones", 'pt': "Férias", 'ar': "عطلة"},
  'city_history_today': {'fr': "Aujourd'hui", 'en': "Today", 'es': "Hoy", 'pt': "Hoje", 'ar': "اليوم"},
  'city_history_empty': {'fr': "Rien d'enregistré ce jour-là.", 'en': "Nothing recorded that day.", 'es': "Nada registrado ese día.", 'pt': "Nada registado nesse dia.", 'ar': "لا شيء مسجل في ذلك اليوم."},
  'city_history_none': {'fr': "Ton historique commence aujourd'hui. Relève ton premier défi !", 'en': "Your history starts today. Take on your first challenge!", 'es': "Tu historial empieza hoy. ¡Haz tu primer reto!", 'pt': "O teu histórico começa hoje. Faz o teu primeiro desafio!", 'ar': "يبدأ سجلك اليوم. خض تحديك الأول!"},
  'city_history_more': {'fr': "Voir les mois précédents", 'en': "See earlier months", 'es': "Ver meses anteriores", 'pt': "Ver meses anteriores", 'ar': "عرض الأشهر السابقة"},
  'city_history_streak': {'fr': "🔥 {n} jour(s) réussi(s) d'affilée", 'en': "🔥 {n} day streak", 'es': "🔥 {n} día(s) seguidos", 'pt': "🔥 {n} dia(s) seguidos", 'ar': "🔥 {n} يوم متتالٍ"},
  'city_history_crisis_resolved': {'fr': "réglée", 'en': "handled", 'es': "resuelta", 'pt': "resolvida", 'ar': "تم حلها"},
  'city_history_crisis_active': {'fr': "en cours", 'en': "ongoing", 'es': "en curso", 'pt': "em curso", 'ar': "جارية"},
  'city_stat_housing': {'fr': "Logements occupés", 'en': "Housing occupied", 'es': "Viviendas ocupadas", 'pt': "Habitações ocupadas", 'ar': "المساكن المشغولة"},
  'city_stat_places': {'fr': "places", 'en': "places", 'es': "plazas", 'pt': "lugares", 'ar': "أماكن"},
  'city_stat_taxes': {'fr': "Impôts par jour", 'en': "Taxes per day", 'es': "Impuestos por día", 'pt': "Impostos por dia", 'ar': "الضرائب يوميًا"},
  'city_stat_taxes_hint': {'fr': "Moins si la ville est polluée ou bouchée", 'en': "Less if the city is polluted or jammed", 'es': "Menos si la ciudad está contaminada o atascada", 'pt': "Menos se a cidade estiver poluída ou engarrafada", 'ar': "أقل إذا كانت المدينة ملوثة أو مزدحمة"},
  'city_source':       {'fr': 'Source :',          'en': 'Source:',          'es': 'Fuente:',            'pt': 'Fonte:',             'ar': 'المصدر:'},

  // ── Profile tabs ─────────────────────────────────────────────────────────
  'tab_posts':    {'fr': 'Publications', 'en': 'Posts',    'es': 'Publicaciones', 'pt': 'Publicações', 'ar': 'المنشورات'},
  'tab_settings': {'fr': 'Paramètre', 'en': 'Settings', 'es': 'Configuración', 'pt': 'Configurações','ar': 'الإعدادات'},

  // ── Profile ───────────────────────────────────────────────────────────────
  'profile_no_posts': {'fr': 'Aucun signalement encore', 'en': 'No reports yet', 'es': 'Sin reportes todavía', 'pt': 'Sem relatórios ainda', 'ar': 'لا توجد بلاغات بعد'},
  'profile_user':     {'fr': 'Utilisateur', 'en': 'User', 'es': 'Usuario', 'pt': 'Usuário', 'ar': 'مستخدم'},

  // ── Settings ──────────────────────────────────────────────────────────────
  'setting_password':       {'fr': 'Changer de mot de passe', 'en': 'Change password',    'es': 'Cambiar contraseña',   'pt': 'Alterar senha',       'ar': 'تغيير كلمة المرور'},
  'setting_edit_profile':   {'fr': 'Éditer le profil',        'en': 'Edit profile',        'es': 'Editar perfil',        'pt': 'Editar perfil',       'ar': 'تعديل الملف الشخصي'},
  'setting_delete_account': {'fr': 'Supprimer le compte',     'en': 'Delete account',      'es': 'Eliminar cuenta',      'pt': 'Excluir conta',       'ar': 'حذف الحساب'},
  'setting_language':       {'fr': 'Langue',                  'en': 'Language',            'es': 'Idioma',               'pt': 'Idioma',              'ar': 'اللغة'},
  'setting_dark_mode':      {'fr': 'Passer au mode sombre',   'en': 'Switch to dark mode', 'es': 'Cambiar a modo oscuro','pt': 'Mudar para escuro',   'ar': 'الوضع الداكن'},
  'setting_light_mode':     {'fr': 'Passer au mode clair',    'en': 'Switch to light mode','es': 'Cambiar a modo claro', 'pt': 'Mudar para claro',    'ar': 'الوضع الفاتح'},
  'logout':                 {'fr': 'Se déconnecter',          'en': 'Sign out',            'es': 'Cerrar sesión',        'pt': 'Sair',                'ar': 'تسجيل الخروج'},

  // ── Language selector ────────────────────────────────────────────────────
  'lang_choose': {'fr': 'Choisir la langue', 'en': 'Choose language', 'es': 'Elegir idioma', 'pt': 'Escolher idioma', 'ar': 'اختر اللغة'},
  'lang_fr':     {'fr': 'Français',  'en': 'French',     'es': 'Francés',    'pt': 'Francês',    'ar': 'الفرنسية'},
  'lang_en':     {'fr': 'Anglais',   'en': 'English',    'es': 'Inglés',     'pt': 'Inglês',     'ar': 'الإنجليزية'},
  'lang_es':     {'fr': 'Espagnol',  'en': 'Spanish',    'es': 'Español',    'pt': 'Espanhol',   'ar': 'الإسبانية'},
  'lang_pt':     {'fr': 'Portugais', 'en': 'Portuguese', 'es': 'Portugués',  'pt': 'Português',  'ar': 'البرتغالية'},
  'lang_ar':     {'fr': 'Arabe',     'en': 'Arabic',     'es': 'Árabe',      'pt': 'Árabe',      'ar': 'العربية'},

  // ── Home page ────────────────────────────────────────────────────────────
  'home_welcome_title': {'fr': 'Bienvenue sur Citizen Eyes', 'en': 'Welcome to Citizen Eyes', 'es': 'Bienvenido a Citizen Eyes', 'pt': 'Bem-vindo ao Citizen Eyes', 'ar': 'مرحباً في Citizen Eyes'},
  'home_welcome_desc':  {
    'fr': 'Votre voix façonne notre quartier. Explorez les signalements récents ou appuyez sur le bouton pour alerter votre communauté.',
    'en': 'Your voice shapes our neighborhood. Explore recent reports or tap the button to alert your community about local issues.',
    'es': 'Tu voz da forma a nuestro barrio. Explora los reportes recientes o toca el botón para alertar a tu comunidad.',
    'pt': 'Sua voz molda nosso bairro. Explore relatórios recentes ou toque no botão para alertar sua comunidade.',
    'ar': 'صوتك يشكّل حيّنا. استعرض البلاغات الأخيرة أو اضغط الزر لتنبيه مجتمعك.',
  },
  'home_get_started':    {'fr': 'Commencer',           'en': 'Get Started',    'es': 'Empezar',      'pt': 'Começar',     'ar': 'ابدأ'},
  'home_latest_reports': {'fr': 'Derniers signalements','en': 'Latest Reports', 'es': 'Últimos reportes','pt': 'Últimos relatórios','ar': 'آخر البلاغات'},
  'home_see_all':        {'fr': 'Voir tout',            'en': 'See all',        'es': 'Ver todo',     'pt': 'Ver tudo',    'ar': 'عرض الكل'},
  'home_nearby':         {'fr': 'Activité proche',      'en': 'Nearby Activity','es': 'Actividad cercana','pt': 'Atividade próxima','ar': 'النشاط القريب'},
  'home_no_nearby':      {'fr': 'Aucune activité à proximité','en': 'No nearby activity','es': 'Sin actividad cercana','pt': 'Nenhuma atividade próxima','ar': 'لا يوجد نشاط قريب'},
  'home_weather_sub':    {'fr': 'Conditions optimales pour les balades.','en': 'Great conditions for outdoor activities.','es': 'Condiciones óptimas para salir.','pt': 'Condições ideais para sair.','ar': 'ظروف مثالية للتنزه.'},
  'home_following':      {'fr': 'citoyens suivent',     'en': 'citizens following','es': 'ciudadanos siguen','pt': 'cidadãos seguindo','ar': 'مواطنون يتابعون'},
  'home_report_tag':     {'fr': 'Signalement',          'en': 'Report',         'es': 'Reporte',      'pt': 'Relatório',   'ar': 'بلاغ'},

  // ── Accueil façon Neocity View ───────────────────────────────────────────
  'home_qa_report':        {'fr': 'Signaler',  'en': 'Report',  'es': 'Reportar', 'pt': 'Reportar', 'ar': 'إبلاغ'},
  'home_qa_map':           {'fr': 'Carte',     'en': 'Map',     'es': 'Mapa',     'pt': 'Mapa',     'ar': 'الخريطة'},
  'home_qa_announcements': {'fr': 'Sondages',  'en': 'Polls',   'es': 'Encuestas','pt': 'Enquetes', 'ar': 'استطلاعات'},
  'home_qa_agenda':        {'fr': 'Agenda',    'en': 'Events',  'es': 'Agenda',   'pt': 'Agenda',   'ar': 'الفعاليات'},
  'home_city_news':        {'fr': 'Actualités de la ville', 'en': 'City news', 'es': 'Noticias de la ciudad', 'pt': 'Notícias da cidade', 'ar': 'أخبار المدينة'},
  'home_agenda':           {'fr': 'Agenda',    'en': 'Upcoming events', 'es': 'Agenda', 'pt': 'Agenda', 'ar': 'الفعاليات القادمة'},
  'home_themes':           {'fr': 'Ma ville au quotidien', 'en': 'My city, day to day', 'es': 'Mi ciudad día a día', 'pt': 'Minha cidade no dia a dia', 'ar': 'مدينتي يوميًا'},
  'home_no_city':          {'fr': 'Renseignez votre ville dans votre profil pour voir son actualité.', 'en': 'Add your city to your profile to see its news.', 'es': 'Indica tu ciudad en tu perfil para ver sus novedades.', 'pt': 'Informe sua cidade no perfil para ver as novidades.', 'ar': 'أضف مدينتك في ملفك الشخصي لرؤية أخبارها.'},
  'home_no_news':          {'fr': 'Aucune actualité pour {city} pour le moment.', 'en': 'No news for {city} yet.', 'es': 'Aún no hay noticias para {city}.', 'pt': 'Ainda não há notícias para {city}.', 'ar': 'لا توجد أخبار لـ {city} حاليًا.'},
  'home_no_events':        {'fr': 'Aucun événement à venir à {city}.', 'en': 'No upcoming events in {city}.', 'es': 'No hay eventos próximos en {city}.', 'pt': 'Nenhum evento próximo em {city}.', 'ar': 'لا توجد فعاليات قادمة في {city}.'},
  'home_no_theme_content': {'fr': 'Aucune information publiée pour {city} dans cette rubrique.', 'en': 'Nothing published for {city} in this section yet.', 'es': 'Aún no hay información para {city} en esta sección.', 'pt': 'Ainda não há informações para {city} nesta seção.', 'ar': 'لا توجد معلومات منشورة لـ {city} في هذا القسم.'},
  'home_content_missing':  {'fr': 'Ce contenu n\'est plus disponible.', 'en': 'This content is no longer available.', 'es': 'Este contenido ya no está disponible.', 'pt': 'Este conteúdo não está mais disponível.', 'ar': 'هذا المحتوى لم يعد متاحًا.'},
  'agenda_count':          {'fr': '{n} évén.', 'en': '{n} events', 'es': '{n} eventos', 'pt': '{n} eventos', 'ar': '{n} فعاليات'},
  'agenda_all_month':      {'fr': 'Tout le mois', 'en': 'Whole month', 'es': 'Todo el mes', 'pt': 'Mês inteiro', 'ar': 'الشهر كله'},
  'agenda_none_month':     {'fr': 'Aucun événement prévu ce mois-ci.', 'en': 'No events planned this month.', 'es': 'No hay eventos este mes.', 'pt': 'Nenhum evento neste mês.', 'ar': 'لا توجد فعاليات هذا الشهر.'},
  'agenda_none_day':       {'fr': 'Aucun événement ce jour-là.', 'en': 'No events on this day.', 'es': 'No hay eventos este día.', 'pt': 'Nenhum evento neste dia.', 'ar': 'لا توجد فعاليات في هذا اليوم.'},
  'event_from':            {'fr': 'Du', 'en': 'From', 'es': 'Del', 'pt': 'De', 'ar': 'من'},
  'event_to':              {'fr': 'au', 'en': 'to', 'es': 'al', 'pt': 'a', 'ar': 'إلى'},
  'event_practical':       {'fr': 'Informations pratiques', 'en': 'Practical information', 'es': 'Información práctica', 'pt': 'Informações práticas', 'ar': 'معلومات عملية'},
  'event_book':            {'fr': 'Réserver mes places', 'en': 'Book tickets', 'es': 'Reservar entradas', 'pt': 'Reservar ingressos', 'ar': 'احجز تذاكرك'},
  'event_call':            {'fr': 'Appeler', 'en': 'Call', 'es': 'Llamar', 'pt': 'Ligar', 'ar': 'اتصال'},
  'event_email':           {'fr': 'E-mail', 'en': 'Email', 'es': 'Correo', 'pt': 'E-mail', 'ar': 'بريد'},
  'event_video':           {'fr': 'Vidéo', 'en': 'Video', 'es': 'Vídeo', 'pt': 'Vídeo', 'ar': 'فيديو'},
  'event_directions':      {'fr': 'Itinéraire', 'en': 'Directions', 'es': 'Cómo llegar', 'pt': 'Rota', 'ar': 'الاتجاهات'},
  'event_see_site':        {'fr': 'Voir sur le site de la ville', 'en': 'View on the city website', 'es': 'Ver en la web de la ciudad', 'pt': 'Ver no site da cidade', 'ar': 'عرض على موقع المدينة'},
  'event_open_error':      {'fr': 'Impossible d\'ouvrir ce lien.', 'en': 'Could not open this link.', 'es': 'No se pudo abrir el enlace.', 'pt': 'Não foi possível abrir o link.', 'ar': 'تعذر فتح الرابط.'},
  'home_until':          {'fr': 'jusqu\'au', 'en': 'until', 'es': 'hasta el', 'pt': 'até', 'ar': 'حتى'},
  'home_learn_more':      {'fr': 'En savoir plus', 'en': 'Learn more', 'es': 'Saber más', 'pt': 'Saiba mais', 'ar': 'اعرف المزيد'},
  'theme_demarches':       {'fr': 'Démarches',  'en': 'Procedures', 'es': 'Trámites',  'pt': 'Serviços',  'ar': 'الإجراءات'},
  'theme_decouvrir':       {'fr': 'Découvrir',  'en': 'Discover',   'es': 'Descubrir', 'pt': 'Descobrir', 'ar': 'اكتشف'},
  'theme_culture':         {'fr': 'Culture',    'en': 'Culture',    'es': 'Cultura',   'pt': 'Cultura',   'ar': 'الثقافة'},
  'theme_deplacer':        {'fr': 'Se déplacer','en': 'Getting around', 'es': 'Moverse', 'pt': 'Mobilidade', 'ar': 'التنقل'},
  'theme_jeunesse':        {'fr': 'Enfance & jeunesse', 'en': 'Children & youth', 'es': 'Infancia y juventud', 'pt': 'Infância e juventude', 'ar': 'الطفولة والشباب'},
  'theme_sport':           {'fr': 'Sport',      'en': 'Sports',     'es': 'Deporte',   'pt': 'Esporte',   'ar': 'الرياضة'},
  // ── Enfance & jeunesse ────────────────────────────────────────────────────
  'myspace_subtitle': {'fr': 'Vos rendez-vous, vos papiers et vos signalements, au même endroit.', 'en': 'Your appointments, papers and reports in one place.', 'es': 'Tus citas, documentos y reportes en un solo lugar.', 'pt': 'Seus compromissos, documentos e relatos num só lugar.', 'ar': 'مواعيدك ووثائقك وبلاغاتك في مكان واحد.'},
  'myspace_count_agenda': {'fr': 'rendez-vous à venir', 'en': 'upcoming appointments', 'es': 'citas próximas', 'pt': 'compromissos', 'ar': 'مواعيد قادمة'},
  'myspace_count_docs': {'fr': 'papiers à renouveler', 'en': 'papers to renew', 'es': 'documentos por renovar', 'pt': 'documentos a renovar', 'ar': 'وثائق للتجديد'},
  'myspace_count_reports': {'fr': 'signalements en attente', 'en': 'pending reports', 'es': 'reportes pendientes', 'pt': 'relatos pendentes', 'ar': 'بلاغات قيد الانتظار'},
  'myspace_agenda': {'fr': 'Mes rendez-vous', 'en': 'My appointments', 'es': 'Mis citas', 'pt': 'Meus compromissos', 'ar': 'مواعيدي'},
  'myspace_agenda_empty': {'fr': 'Aucun rendez-vous à venir. Gardez un événement de la ville, rejoignez un rendez-vous sport ou ajoutez le vôtre avec « + ».', 'en': 'No upcoming appointments. Save a city event, join a sport meetup or add your own with “+”.', 'es': 'No hay citas próximas. Guarda un evento, únete a un encuentro deportivo o añade la tuya con «+».', 'pt': 'Nenhum compromisso. Guarde um evento, participe de um encontro esportivo ou adicione o seu com «+».', 'ar': 'لا توجد مواعيد قادمة. احفظ فعالية أو انضم إلى لقاء رياضي أو أضف موعدك بزر «+».'},
  'myspace_kind_sport': {'fr': 'Rendez-vous sport', 'en': 'Sport meetup', 'es': 'Encuentro deportivo', 'pt': 'Encontro esportivo', 'ar': 'لقاء رياضي'},
  'myspace_kind_event': {'fr': 'Événement de la ville', 'en': 'City event', 'es': 'Evento de la ciudad', 'pt': 'Evento da cidade', 'ar': 'فعالية المدينة'},
  'myspace_kind_perso': {'fr': 'Rendez-vous perso', 'en': 'Personal appointment', 'es': 'Cita personal', 'pt': 'Compromisso pessoal', 'ar': 'موعد شخصي'},
  'myspace_today': {'fr': 'Aujourd\'hui', 'en': 'Today', 'es': 'Hoy', 'pt': 'Hoje', 'ar': 'اليوم'},
  'myspace_tomorrow': {'fr': 'Demain', 'en': 'Tomorrow', 'es': 'Mañana', 'pt': 'Amanhã', 'ar': 'غدًا'},
  'myspace_all_day': {'fr': 'Toute la journée', 'en': 'All day', 'es': 'Todo el día', 'pt': 'O dia todo', 'ar': 'طوال اليوم'},
  'myspace_add_calendar': {'fr': 'Ajouter à mon agenda', 'en': 'Add to my calendar', 'es': 'Añadir a mi calendario', 'pt': 'Adicionar à agenda', 'ar': 'أضف إلى تقويمي'},
  'myspace_calendar_error': {'fr': 'Impossible d\'ouvrir l\'agenda.', 'en': 'Could not open the calendar.', 'es': 'No se pudo abrir el calendario.', 'pt': 'Não foi possível abrir a agenda.', 'ar': 'تعذر فتح التقويم.'},
  'myspace_see_event': {'fr': 'Voir l\'événement', 'en': 'See the event', 'es': 'Ver el evento', 'pt': 'Ver o evento', 'ar': 'عرض الفعالية'},
  'myspace_see_sport': {'fr': 'Voir les rendez-vous sport', 'en': 'See sport meetups', 'es': 'Ver encuentros deportivos', 'pt': 'Ver encontros esportivos', 'ar': 'عرض اللقاءات الرياضية'},
  'myspace_edit': {'fr': 'Modifier', 'en': 'Edit', 'es': 'Editar', 'pt': 'Editar', 'ar': 'تعديل'},
  'myspace_delete': {'fr': 'Supprimer', 'en': 'Delete', 'es': 'Eliminar', 'pt': 'Excluir', 'ar': 'حذف'},
  'myspace_unsave': {'fr': 'Ne plus garder', 'en': 'Remove from my space', 'es': 'Quitar de mi espacio', 'pt': 'Remover do meu espaço', 'ar': 'إزالة من مساحتي'},
  'myspace_reminders': {'fr': 'Rappels', 'en': 'Reminders', 'es': 'Recordatorios', 'pt': 'Lembretes', 'ar': 'التذكيرات'},
  'myspace_reminders_hint': {'fr': 'La veille à 18 h et 1 h avant', 'en': 'The day before at 6 pm and 1 h before', 'es': 'La víspera a las 18 h y 1 h antes', 'pt': 'Na véspera às 18 h e 1 h antes', 'ar': 'في اليوم السابق الساعة 18 وقبل ساعة'},
  'myspace_reminders_doc_hint': {'fr': '3 mois et 1 mois avant l\'expiration, puis le jour même', 'en': '3 months and 1 month before expiry, then on the day', 'es': '3 meses y 1 mes antes del vencimiento, y el mismo día', 'pt': '3 meses e 1 mês antes do vencimento, e no dia', 'ar': 'قبل 3 أشهر وشهر من الانتهاء ثم في اليوم نفسه'},
  'myspace_reminders_web': {'fr': 'Les notifications de rappel fonctionnent sur l\'appli Android ou iPhone. Ici, utilisez « Ajouter à mon agenda ».', 'en': 'Reminder notifications work in the Android or iPhone app. Here, use “Add to my calendar”.', 'es': 'Las notificaciones funcionan en la app Android o iPhone. Aquí, usa «Añadir a mi calendario».', 'pt': 'As notificações funcionam no app Android ou iPhone. Aqui, use «Adicionar à agenda».', 'ar': 'تعمل الإشعارات في تطبيق أندرويد أو آيفون. هنا استخدم «أضف إلى تقويمي».'},
  'myspace_rem_tomorrow': {'fr': 'Demain :', 'en': 'Tomorrow:', 'es': 'Mañana:', 'pt': 'Amanhã:', 'ar': 'غدًا:'},
  'myspace_rem_in_1h': {'fr': 'Dans 1 h :', 'en': 'In 1 hour:', 'es': 'En 1 h:', 'pt': 'Em 1 h:', 'ar': 'بعد ساعة:'},
  'myspace_rem_today': {'fr': 'Aujourd\'hui :', 'en': 'Today:', 'es': 'Hoy:', 'pt': 'Hoje:', 'ar': 'اليوم:'},
  'myspace_rem_doc_3m': {'fr': '{doc} expire dans 3 mois', 'en': '{doc} expires in 3 months', 'es': '{doc} vence en 3 meses', 'pt': '{doc} vence em 3 meses', 'ar': '{doc} تنتهي بعد 3 أشهر'},
  'myspace_rem_doc_1m': {'fr': '{doc} expire dans 1 mois', 'en': '{doc} expires in 1 month', 'es': '{doc} vence en 1 mes', 'pt': '{doc} vence em 1 mês', 'ar': '{doc} تنتهي بعد شهر'},
  'myspace_rem_doc_today': {'fr': '{doc} expire aujourd\'hui', 'en': '{doc} expires today', 'es': '{doc} vence hoy', 'pt': '{doc} vence hoje', 'ar': '{doc} تنتهي اليوم'},
  'myspace_rem_doc_body': {'fr': 'Pensez à lancer le renouvellement depuis Mon espace.', 'en': 'Remember to start the renewal from My space.', 'es': 'Recuerda iniciar la renovación desde Mi espacio.', 'pt': 'Lembre-se de iniciar a renovação em Meu espaço.', 'ar': 'لا تنس بدء التجديد من مساحتي.'},
  'myspace_new_appt': {'fr': 'Nouveau rendez-vous', 'en': 'New appointment', 'es': 'Nueva cita', 'pt': 'Novo compromisso', 'ar': 'موعد جديد'},
  'myspace_edit_appt': {'fr': 'Modifier le rendez-vous', 'en': 'Edit appointment', 'es': 'Editar la cita', 'pt': 'Editar compromisso', 'ar': 'تعديل الموعد'},
  'myspace_appt_hint': {'fr': 'Mairie, médecin, démarche…', 'en': 'Town hall, doctor, procedure…', 'es': 'Ayuntamiento, médico, trámite…', 'pt': 'Prefeitura, médico, trâmite…', 'ar': 'البلدية، الطبيب، إجراء…'},
  'myspace_field_title': {'fr': 'Titre', 'en': 'Title', 'es': 'Título', 'pt': 'Título', 'ar': 'العنوان'},
  'myspace_field_place': {'fr': 'Lieu (facultatif)', 'en': 'Place (optional)', 'es': 'Lugar (opcional)', 'pt': 'Local (opcional)', 'ar': 'المكان (اختياري)'},
  'myspace_field_notes': {'fr': 'Note (facultatif)', 'en': 'Note (optional)', 'es': 'Nota (opcional)', 'pt': 'Nota (opcional)', 'ar': 'ملاحظة (اختياري)'},
  'myspace_save': {'fr': 'Enregistrer', 'en': 'Save', 'es': 'Guardar', 'pt': 'Salvar', 'ar': 'حفظ'},
  'myspace_save_error': {'fr': 'L\'enregistrement a échoué. Réessayez.', 'en': 'Saving failed. Please try again.', 'es': 'No se pudo guardar. Inténtalo de nuevo.', 'pt': 'Falha ao salvar. Tente novamente.', 'ar': 'فشل الحفظ. حاول مرة أخرى.'},
  'myspace_docs': {'fr': 'Mes documents', 'en': 'My documents', 'es': 'Mis documentos', 'pt': 'Meus documentos', 'ar': 'وثائقي'},
  'myspace_docs_privacy': {'fr': 'Vos documents restent uniquement sur ce téléphone : ils ne sont jamais envoyés sur nos serveurs. Vous pouvez les exporter quand vous voulez.', 'en': 'Your documents stay on this phone only: they are never sent to our servers.', 'es': 'Tus documentos se quedan solo en este teléfono: nunca se envían a nuestros servidores.', 'pt': 'Seus documentos ficam só neste telefone: nunca são enviados aos nossos servidores.', 'ar': 'تبقى وثائقك على هذا الهاتف فقط ولا تُرسل أبدًا إلى خوادمنا.'},
  'myspace_docs_privacy_web': {'fr': 'Vos fiches restent uniquement dans ce navigateur, jamais sur nos serveurs. Les photos se gardent dans l\'appli Android ou iPhone.', 'en': 'Your entries stay in this browser only, never on our servers. Photos can be kept in the Android or iPhone app.', 'es': 'Tus fichas se quedan solo en este navegador. Las fotos se guardan en la app Android o iPhone.', 'pt': 'Seus registros ficam só neste navegador. As fotos ficam no app Android ou iPhone.', 'ar': 'تبقى بطاقاتك في هذا المتصفح فقط. تُحفظ الصور في تطبيق أندرويد أو آيفون.'},
  'myspace_docs_empty': {'fr': 'Ajoutez vos papiers avec « + » pour être prévenu avant qu\'ils expirent.', 'en': 'Add your papers with “+” to be reminded before they expire.', 'es': 'Añade tus documentos con «+» para recibir un aviso antes de que venzan.', 'pt': 'Adicione seus documentos com «+» para ser avisado antes do vencimento.', 'ar': 'أضف وثائقك بزر «+» لتلقي تذكير قبل انتهائها.'},
  'myspace_doc_cni': {'fr': 'Carte d\'identité', 'en': 'ID card', 'es': 'Documento de identidad', 'pt': 'Carteira de identidade', 'ar': 'بطاقة الهوية'},
  'myspace_doc_passeport': {'fr': 'Passeport', 'en': 'Passport', 'es': 'Pasaporte', 'pt': 'Passaporte', 'ar': 'جواز السفر'},
  'myspace_doc_permis': {'fr': 'Permis de conduire', 'en': 'Driving licence', 'es': 'Permiso de conducir', 'pt': 'Carteira de motorista', 'ar': 'رخصة القيادة'},
  'myspace_doc_carte_grise': {'fr': 'Carte grise', 'en': 'Vehicle registration', 'es': 'Permiso de circulación', 'pt': 'Documento do veículo', 'ar': 'البطاقة الرمادية'},
  'myspace_doc_vitale': {'fr': 'Carte Vitale', 'en': 'Carte Vitale (health card)', 'es': 'Tarjeta Vitale', 'pt': 'Cartão Vitale', 'ar': 'بطاقة فيتال'},
  'myspace_doc_sejour': {'fr': 'Titre de séjour', 'en': 'Residence permit', 'es': 'Permiso de residencia', 'pt': 'Autorização de residência', 'ar': 'بطاقة الإقامة'},
  'myspace_doc_assurance': {'fr': 'Attestation d\'assurance', 'en': 'Insurance certificate', 'es': 'Certificado de seguro', 'pt': 'Certificado de seguro', 'ar': 'شهادة التأمين'},
  'myspace_doc_autre': {'fr': 'Autre document', 'en': 'Other document', 'es': 'Otro documento', 'pt': 'Outro documento', 'ar': 'وثيقة أخرى'},
  'myspace_doc_expires': {'fr': 'Expire le', 'en': 'Expires on', 'es': 'Vence el', 'pt': 'Vence em', 'ar': 'تنتهي في'},
  'myspace_doc_expired': {'fr': 'Expiré depuis le', 'en': 'Expired on', 'es': 'Vencido el', 'pt': 'Vencido em', 'ar': 'انتهت في'},
  'myspace_doc_no_expiry': {'fr': 'Sans date d\'expiration', 'en': 'No expiry date', 'es': 'Sin fecha de vencimiento', 'pt': 'Sem data de vencimento', 'ar': 'بدون تاريخ انتهاء'},
  'myspace_doc_renew': {'fr': 'Renouveler (démarche officielle)', 'en': 'Renew (official procedure)', 'es': 'Renovar (trámite oficial)', 'pt': 'Renovar (trâmite oficial)', 'ar': 'التجديد (الإجراء الرسمي)'},
  'myspace_new_doc': {'fr': 'Nouveau document', 'en': 'New document', 'es': 'Nuevo documento', 'pt': 'Novo documento', 'ar': 'وثيقة جديدة'},
  'myspace_edit_doc': {'fr': 'Modifier le document', 'en': 'Edit document', 'es': 'Editar documento', 'pt': 'Editar documento', 'ar': 'تعديل الوثيقة'},
  'myspace_doc_form_hint': {'fr': 'Gardé uniquement sur cet appareil', 'en': 'Kept on this device only', 'es': 'Guardado solo en este dispositivo', 'pt': 'Guardado só neste aparelho', 'ar': 'يُحفظ على هذا الجهاز فقط'},
  'myspace_field_type': {'fr': 'Type de papier', 'en': 'Document type', 'es': 'Tipo de documento', 'pt': 'Tipo de documento', 'ar': 'نوع الوثيقة'},
  'myspace_field_doc_label': {'fr': 'Nom (facultatif, ex. « Passeport de Léa »)', 'en': 'Name (optional, e.g. “Léa\'s passport”)', 'es': 'Nombre (opcional)', 'pt': 'Nome (opcional)', 'ar': 'الاسم (اختياري)'},
  'myspace_field_number': {'fr': 'Numéro (facultatif)', 'en': 'Number (optional)', 'es': 'Número (opcional)', 'pt': 'Número (opcional)', 'ar': 'الرقم (اختياري)'},
  'myspace_field_expiry': {'fr': 'Date d\'expiration', 'en': 'Expiry date', 'es': 'Fecha de vencimiento', 'pt': 'Data de vencimento', 'ar': 'تاريخ الانتهاء'},
  'myspace_photo_camera': {'fr': 'Photo', 'en': 'Photo', 'es': 'Foto', 'pt': 'Foto', 'ar': 'صورة'},
  'myspace_photo_gallery': {'fr': 'Galerie', 'en': 'Gallery', 'es': 'Galería', 'pt': 'Galeria', 'ar': 'المعرض'},
  'myspace_photo_added': {'fr': 'Photo ajoutée', 'en': 'Photo added', 'es': 'Foto añadida', 'pt': 'Foto adicionada', 'ar': 'تمت إضافة الصورة'},
  'myspace_photo_remove': {'fr': 'Retirer', 'en': 'Remove', 'es': 'Quitar', 'pt': 'Remover', 'ar': 'إزالة'},
  'myspace_photo_web': {'fr': 'Les fichiers (PDF, photos) ne sont disponibles que dans l\'appli Android ou iPhone.', 'en': 'Photos are not available on the web version.', 'es': 'Las fotos no están disponibles en la versión web.', 'pt': 'Fotos não estão disponíveis na versão web.', 'ar': 'الصور غير متاحة في نسخة الويب.'},
  'myspace_reports': {'fr': 'Mes signalements', 'en': 'My reports', 'es': 'Mis reportes', 'pt': 'Meus relatos', 'ar': 'بلاغاتي'},
  'myspace_report_pending': {'fr': 'En attente', 'en': 'Pending', 'es': 'Pendiente', 'pt': 'Pendente', 'ar': 'قيد الانتظار'},
  'myspace_report_approved': {'fr': 'Validé', 'en': 'Approved', 'es': 'Validado', 'pt': 'Aprovado', 'ar': 'مقبول'},
  'myspace_report_rejected': {'fr': 'Refusé', 'en': 'Rejected', 'es': 'Rechazado', 'pt': 'Recusado', 'ar': 'مرفوض'},
  'myspace_reports_empty': {'fr': 'Vous n\'avez encore fait aucun signalement.', 'en': 'You haven\'t made any reports yet.', 'es': 'Aún no has hecho ningún reporte.', 'pt': 'Você ainda não fez nenhum relato.', 'ar': 'لم تقدم أي بلاغ بعد.'},
  'myspace_reports_none_filter': {'fr': 'Aucun signalement avec ce statut.', 'en': 'No reports with this status.', 'es': 'Ningún reporte con este estado.', 'pt': 'Nenhum relato com este status.', 'ar': 'لا توجد بلاغات بهذه الحالة.'},
  'myspace_new_report': {'fr': 'Faire un signalement', 'en': 'Make a report', 'es': 'Hacer un reporte', 'pt': 'Fazer um relato', 'ar': 'تقديم بلاغ'},
  'myspace_save_event': {'fr': 'Garder dans Mon espace', 'en': 'Save to My space', 'es': 'Guardar en Mi espacio', 'pt': 'Guardar em Meu espaço', 'ar': 'احفظ في مساحتي'},
  'myspace_saved': {'fr': 'Gardé dans Mon espace', 'en': 'Saved in My space', 'es': 'Guardado en Mi espacio', 'pt': 'Guardado em Meu espaço', 'ar': 'محفوظ في مساحتي'},
  'myspace_saved_snack': {'fr': 'Ajouté à vos rendez-vous dans Mon espace.', 'en': 'Added to your appointments in My space.', 'es': 'Añadido a tus citas en Mi espacio.', 'pt': 'Adicionado aos seus compromissos em Meu espaço.', 'ar': 'أُضيف إلى مواعيدك في مساحتي.'},
  'myspace_files': {'fr': 'Fichiers (PDF, photos)', 'en': 'Files (PDF, photos)', 'es': 'Archivos (PDF, fotos)', 'pt': 'Arquivos (PDF, fotos)', 'ar': 'الملفات (PDF، صور)'},
  'myspace_files_count': {'fr': '{n} fichier(s)', 'en': '{n} file(s)', 'es': '{n} archivo(s)', 'pt': '{n} arquivo(s)', 'ar': '{n} ملف'},
  'myspace_import_file': {'fr': 'Importer un fichier', 'en': 'Import a file', 'es': 'Importar un archivo', 'pt': 'Importar um arquivo', 'ar': 'استيراد ملف'},
  'myspace_files_tap_hint': {'fr': 'Touchez un fichier pour l\'ouvrir.', 'en': 'Tap a file to open it.', 'es': 'Toca un archivo para abrirlo.', 'pt': 'Toque num arquivo para abri-lo.', 'ar': 'اضغط على ملف لفتحه.'},
  'myspace_open_error': {'fr': 'Aucune application pour ouvrir ce fichier.', 'en': 'No app can open this file.', 'es': 'Ninguna aplicación puede abrir este archivo.', 'pt': 'Nenhum app pode abrir este arquivo.', 'ar': 'لا يوجد تطبيق لفتح هذا الملف.'},
  'myspace_export': {'fr': 'Exporter / partager', 'en': 'Export / share', 'es': 'Exportar / compartir', 'pt': 'Exportar / compartilhar', 'ar': 'تصدير / مشاركة'},
  'myspace_export_all': {'fr': 'Exporter tous mes documents', 'en': 'Export all my documents', 'es': 'Exportar todos mis documentos', 'pt': 'Exportar todos os meus documentos', 'ar': 'تصدير كل وثائقي'},
  'myspace_export_error': {'fr': 'L\'export a échoué.', 'en': 'Export failed.', 'es': 'La exportación falló.', 'pt': 'A exportação falhou.', 'ar': 'فشل التصدير.'},
  'myspace_field_number_short': {'fr': 'N°', 'en': 'No.', 'es': 'N.º', 'pt': 'N.º', 'ar': 'رقم'},
  'profile_myspace_text': {'fr': 'Mes signalements, rendez-vous et documents', 'en': 'My reports, appointments and documents', 'es': 'Mis reportes, citas y documentos', 'pt': 'Meus relatos, compromissos e documentos', 'ar': 'بلاغاتي ومواعيدي ووثائقي'},
  'profile_no_city': {'fr': 'Aucune ville choisie', 'en': 'No city selected', 'es': 'Ninguna ciudad elegida', 'pt': 'Nenhuma cidade escolhida', 'ar': 'لم يتم اختيار مدينة'},
  'profile_change_city': {'fr': 'Changer', 'en': 'Change', 'es': 'Cambiar', 'pt': 'Alterar', 'ar': 'تغيير'},
  'profile_group_notifications': {'fr': 'Notifications', 'en': 'Notifications', 'es': 'Notificaciones', 'pt': 'Notificações', 'ar': 'الإشعارات'},
  'profile_reminders': {'fr': 'Rappels de Mon espace', 'en': 'My space reminders', 'es': 'Recordatorios de Mi espacio', 'pt': 'Lembretes do Meu espaço', 'ar': 'تذكيرات مساحتي'},
  'profile_reminders_hint': {'fr': 'Rendez-vous (la veille et 1 h avant) et papiers qui expirent. Vous pouvez aussi les régler un par un dans Mon espace.', 'en': 'Appointments (day before and 1 h before) and expiring papers. You can also set them one by one in My space.', 'es': 'Citas (la víspera y 1 h antes) y documentos que vencen. También puedes ajustarlos uno por uno en Mi espacio.', 'pt': 'Compromissos (véspera e 1 h antes) e documentos a vencer. Também pode ajustá-los um a um em Meu espaço.', 'ar': 'المواعيد (قبلها بيوم وقبلها بساعة) والوثائق المنتهية. يمكنك ضبطها واحدة واحدة في مساحتي.'},
  'profile_group_preferences': {'fr': 'Préférences', 'en': 'Preferences', 'es': 'Preferencias', 'pt': 'Preferências', 'ar': 'التفضيلات'},
  'profile_dark_mode': {'fr': 'Mode sombre', 'en': 'Dark mode', 'es': 'Modo oscuro', 'pt': 'Modo escuro', 'ar': 'الوضع الداكن'},
  'profile_group_account': {'fr': 'Mon compte', 'en': 'My account', 'es': 'Mi cuenta', 'pt': 'Minha conta', 'ar': 'حسابي'},
  'profile_announcements': {'fr': 'Annonces', 'en': 'Announcements', 'es': 'Anuncios', 'pt': 'Anúncios', 'ar': 'الإعلانات'},
  'profile_rewards': {'fr': 'Récompenses', 'en': 'Rewards', 'es': 'Recompensas', 'pt': 'Recompensas', 'ar': 'المكافآت'},
  'profile_group_help': {'fr': 'Confidentialité & aide', 'en': 'Privacy & help', 'es': 'Privacidad y ayuda', 'pt': 'Privacidade e ajuda', 'ar': 'الخصوصية والمساعدة'},
  'profile_my_data': {'fr': 'Vos données', 'en': 'Your data', 'es': 'Tus datos', 'pt': 'Seus dados', 'ar': 'بياناتك'},
  'profile_contact_mairie': {'fr': 'Contacter la mairie', 'en': 'Contact the town hall', 'es': 'Contactar al ayuntamiento', 'pt': 'Contatar a prefeitura', 'ar': 'الاتصال بالبلدية'},
  'profile_contact_team': {'fr': 'Contacter l\'équipe Citizen Eyes', 'en': 'Contact the Citizen Eyes team', 'es': 'Contactar al equipo Citizen Eyes', 'pt': 'Contatar a equipe Citizen Eyes', 'ar': 'الاتصال بفريق Citizen Eyes'},
  'profile_feedback': {'fr': 'Donner mon avis', 'en': 'Give feedback', 'es': 'Dar mi opinión', 'pt': 'Dar minha opinião', 'ar': 'أبدِ رأيك'},
  'profile_data_server': {'fr': 'Sur nos serveurs (Firebase) : votre compte (nom, e-mail, photo, ville), vos signalements, vos rendez-vous perso et les événements que vous gardez.', 'en': 'On our servers (Firebase): your account (name, e-mail, photo, city), your reports, your personal appointments and saved events.', 'es': 'En nuestros servidores (Firebase): tu cuenta (nombre, e-mail, foto, ciudad), tus reportes, tus citas personales y los eventos guardados.', 'pt': 'Nos nossos servidores (Firebase): sua conta (nome, e-mail, foto, cidade), seus relatos, seus compromissos pessoais e eventos guardados.', 'ar': 'على خوادمنا (Firebase): حسابك (الاسم، البريد، الصورة، المدينة)، بلاغاتك، مواعيدك الشخصية والفعاليات المحفوظة.'},
  'profile_data_device': {'fr': 'Uniquement sur votre téléphone : vos documents (fiches, photos, PDF) et vos réglages de rappels. Ils ne sont jamais envoyés sur nos serveurs.', 'en': 'Only on your phone: your documents (entries, photos, PDFs) and reminder settings. They are never sent to our servers.', 'es': 'Solo en tu teléfono: tus documentos (fichas, fotos, PDF) y tus ajustes de recordatorios. Nunca se envían a nuestros servidores.', 'pt': 'Só no seu telefone: seus documentos (registros, fotos, PDF) e ajustes de lembretes. Nunca são enviados aos nossos servidores.', 'ar': 'على هاتفك فقط: وثائقك (البطاقات، الصور، ملفات PDF) وإعدادات التذكير. لا تُرسل أبدًا إلى خوادمنا.'},
  'profile_data_export': {'fr': 'Vous pouvez exporter vos documents à tout moment depuis Mon espace. Pensez-y avant de changer de téléphone.', 'en': 'You can export your documents at any time from My space. Do it before changing phones.', 'es': 'Puedes exportar tus documentos en cualquier momento desde Mi espacio. Hazlo antes de cambiar de teléfono.', 'pt': 'Você pode exportar seus documentos a qualquer momento em Meu espaço. Faça isso antes de trocar de telefone.', 'ar': 'يمكنك تصدير وثائقك في أي وقت من مساحتي. افعل ذلك قبل تغيير هاتفك.'},
  'profile_data_delete': {'fr': 'Pour supprimer vos données, utilisez « Supprimer mon compte » en bas de cette page, ou écrivez-nous.', 'en': 'To delete your data, use “Delete my account” at the bottom of this page, or write to us.', 'es': 'Para eliminar tus datos, usa «Eliminar mi cuenta» al final de esta página o escríbenos.', 'pt': 'Para excluir seus dados, use «Excluir minha conta» no fim desta página ou escreva-nos.', 'ar': 'لحذف بياناتك استخدم «حذف حسابي» في أسفل هذه الصفحة أو راسلنا.'},
  'theme_culture_discover': {'fr': 'Culture & découverte', 'en': 'Culture & discovery', 'es': 'Cultura y descubrimiento', 'pt': 'Cultura e descoberta', 'ar': 'الثقافة والاكتشاف'},
  'culture_ticket_title': {'fr': 'Billetterie de la saison culturelle', 'en': 'Cultural season tickets', 'es': 'Entradas de la temporada cultural', 'pt': 'Bilheteria da temporada cultural', 'ar': 'تذاكر الموسم الثقافي'},
  'culture_ticket_text': {'fr': 'Spectacles et concerts : réservez en ligne', 'en': 'Shows and concerts: book online', 'es': 'Espectáculos y conciertos: reserva en línea', 'pt': 'Espetáculos e concertos: reserve online', 'ar': 'العروض والحفلات: احجز عبر الإنترنت'},
  'culture_quick_venues': {'fr': 'Lieux culturels', 'en': 'Cultural venues', 'es': 'Lugares culturales', 'pt': 'Locais culturais', 'ar': 'الأماكن الثقافية'},
  'culture_agenda': {'fr': 'Prochains événements', 'en': 'Upcoming events', 'es': 'Próximos eventos', 'pt': 'Próximos eventos', 'ar': 'الفعاليات القادمة'},
  'culture_map': {'fr': 'Carte', 'en': 'Map', 'es': 'Mapa', 'pt': 'Mapa', 'ar': 'الخريطة'},
  'culture_venues': {'fr': 'Lieux culturels', 'en': 'Cultural venues', 'es': 'Lugares culturales', 'pt': 'Locais culturais', 'ar': 'الأماكن الثقافية'},
  'culture_discover': {'fr': 'Découvrir la ville', 'en': 'Discover the town', 'es': 'Descubrir la ciudad', 'pt': 'Descobrir a cidade', 'ar': 'اكتشف المدينة'},
  'culture_living': {'fr': 'Vivre ici', 'en': 'Living here', 'es': 'Vivir aquí', 'pt': 'Viver aqui', 'ar': 'العيش هنا'},
  'culture_news': {'fr': 'Actus culture', 'en': 'Culture news', 'es': 'Noticias culturales', 'pt': 'Notícias culturais', 'ar': 'أخبار ثقافية'},
  'culture_no_news': {'fr': 'Pas d\'actu culturelle en ce moment.', 'en': 'No culture news right now.', 'es': 'No hay noticias culturales ahora.', 'pt': 'Sem notícias culturais no momento.', 'ar': 'لا توجد أخبار ثقافية حاليًا.'},
  'culture_type_culture': {'fr': 'Culture', 'en': 'Culture', 'es': 'Cultura', 'pt': 'Cultura', 'ar': 'الثقافة'},
  'culture_type_patrimoine': {'fr': 'Patrimoine', 'en': 'Heritage', 'es': 'Patrimonio', 'pt': 'Patrimônio', 'ar': 'التراث'},
  'culture_type_nature': {'fr': 'Parcs & nature', 'en': 'Parks & nature', 'es': 'Parques y naturaleza', 'pt': 'Parques e natureza', 'ar': 'الحدائق والطبيعة'},
  'culture_type_pratique': {'fr': 'Pratique', 'en': 'Practical', 'es': 'Práctico', 'pt': 'Prático', 'ar': 'معلومات عملية'},
  'culture_newcomers_title': {'fr': 'Visite des nouveaux habitants', 'en': 'Newcomers\' tour', 'es': 'Visita para nuevos vecinos', 'pt': 'Visita para novos moradores', 'ar': 'جولة السكان الجدد'},
  'culture_newcomers_text': {'fr': 'Une matinée pour découvrir la ville en car', 'en': 'A morning coach tour of the town', 'es': 'Una mañana para descubrir la ciudad en autocar', 'pt': 'Uma manhã para conhecer a cidade de ônibus', 'ar': 'صباح لاكتشاف المدينة بالحافلة'},
  'culture_newcomers_signup': {'fr': 'S\'inscrire (Espace Citoyens)', 'en': 'Sign up (citizens portal)', 'es': 'Inscribirse (portal ciudadano)', 'pt': 'Inscrever-se (portal do cidadão)', 'ar': 'التسجيل (بوابة المواطنين)'},
  'youth_portal_title': {'fr': 'Espace Citoyens', 'en': 'Citizens portal', 'es': 'Espacio ciudadano', 'pt': 'Espaço do cidadão', 'ar': 'بوابة المواطنين'},
  'youth_portal_text': {'fr': 'Inscriptions, réservations et paiements en ligne', 'en': 'Online registrations, bookings and payments', 'es': 'Inscripciones, reservas y pagos en línea', 'pt': 'Inscrições, reservas e pagamentos online', 'ar': 'التسجيل والحجز والدفع عبر الإنترنت'},
  'youth_portal_button': {'fr': 'Ouvrir l\'Espace Citoyens', 'en': 'Open the citizens portal', 'es': 'Abrir el espacio ciudadano', 'pt': 'Abrir o espaço do cidadão', 'ar': 'فتح بوابة المواطنين'},
  'youth_quick_schools': {'fr': 'Écoles', 'en': 'Schools', 'es': 'Escuelas', 'pt': 'Escolas', 'ar': 'المدارس'},
  'youth_quick_petite': {'fr': 'Petite enfance', 'en': 'Early years', 'es': 'Primera infancia', 'pt': 'Primeira infância', 'ar': 'الطفولة المبكرة'},
  'youth_quick_jeunes': {'fr': 'Jeunes', 'en': 'Youth', 'es': 'Jóvenes', 'pt': 'Jovens', 'ar': 'الشباب'},
  'youth_quick_demarches': {'fr': 'Démarches', 'en': 'Procedures', 'es': 'Trámites', 'pt': 'Serviços', 'ar': 'الإجراءات'},
  'youth_map': {'fr': 'Carte enfance & jeunesse', 'en': 'Children & youth map', 'es': 'Mapa infancia y juventud', 'pt': 'Mapa infância e juventude', 'ar': 'خريطة الطفولة والشباب'},
  'youth_schools': {'fr': 'Écoles, collèges et lycées', 'en': 'Schools', 'es': 'Escuelas, institutos', 'pt': 'Escolas', 'ar': 'المدارس والإعداديات والثانويات'},
  'youth_petite': {'fr': 'Petite enfance & loisirs', 'en': 'Early years & leisure', 'es': 'Primera infancia y ocio', 'pt': 'Primeira infância e lazer', 'ar': 'الطفولة المبكرة والترفيه'},
  'youth_jeunes': {'fr': 'Espace jeunes', 'en': 'Youth space', 'es': 'Espacio joven', 'pt': 'Espaço jovem', 'ar': 'فضاء الشباب'},
  'youth_orientation': {'fr': 'Orientation, formation, emploi', 'en': 'Guidance, training, jobs', 'es': 'Orientación, formación, empleo', 'pt': 'Orientação, formação, emprego', 'ar': 'التوجيه والتكوين والتشغيل'},
  'youth_demarches': {'fr': 'Démarches des familles', 'en': 'Family procedures', 'es': 'Trámites para familias', 'pt': 'Serviços para famílias', 'ar': 'إجراءات العائلات'},
  'youth_news': {'fr': 'Actus enfance & jeunesse', 'en': 'Children & youth news', 'es': 'Noticias infancia y juventud', 'pt': 'Notícias infância e juventude', 'ar': 'أخبار الطفولة والشباب'},
  'youth_no_news': {'fr': 'Pas d\'actu enfance ou jeunesse en ce moment.', 'en': 'No children or youth news right now.', 'es': 'No hay noticias de infancia o juventud ahora.', 'pt': 'Sem notícias de infância ou juventude no momento.', 'ar': 'لا توجد أخبار حاليًا.'},
  'youth_canteen': {'fr': 'Cantine : menus', 'en': 'Canteen menus', 'es': 'Comedor: menús', 'pt': 'Cantina: cardápios', 'ar': 'المطعم المدرسي: القوائم'},
  'youth_type_ecole': {'fr': 'Écoles', 'en': 'Schools', 'es': 'Escuelas', 'pt': 'Escolas', 'ar': 'مدارس'},
  'youth_type_college': {'fr': 'Collège', 'en': 'Middle school', 'es': 'Colegio', 'pt': 'Colégio', 'ar': 'إعدادية'},
  'youth_type_lycee': {'fr': 'Lycée', 'en': 'High school', 'es': 'Instituto', 'pt': 'Liceu', 'ar': 'ثانوية'},
  'youth_filter_secondaire': {'fr': 'Collèges & lycées', 'en': 'Secondary schools', 'es': 'Secundaria', 'pt': 'Secundário', 'ar': 'الإعداديات والثانويات'},
  'youth_type_petite': {'fr': 'Petite enfance', 'en': 'Early years', 'es': 'Primera infancia', 'pt': 'Primeira infância', 'ar': 'الطفولة المبكرة'},
  'youth_type_loisirs': {'fr': 'Loisirs', 'en': 'Leisure centres', 'es': 'Ocio', 'pt': 'Lazer', 'ar': 'الترفيه'},
  'youth_type_jeunes': {'fr': 'Jeunes', 'en': 'Youth', 'es': 'Jóvenes', 'pt': 'Jovens', 'ar': 'الشباب'},
  'youth_type_aire': {'fr': 'Aires de jeux', 'en': 'Playgrounds', 'es': 'Parques infantiles', 'pt': 'Parquinhos', 'ar': 'ملاعب الأطفال'},
  'youth_school_maternelle': {'fr': 'Maternelle', 'en': 'Nursery', 'es': 'Infantil', 'pt': 'Educação infantil', 'ar': 'روضة'},
  'youth_school_elementaire': {'fr': 'Élémentaire', 'en': 'Primary', 'es': 'Primaria', 'pt': 'Ensino fundamental', 'ar': 'ابتدائي'},
  'youth_school_prive': {'fr': 'Privé', 'en': 'Private', 'es': 'Privado', 'pt': 'Privado', 'ar': 'خاص'},
  // ── Sport ─────────────────────────────────────────────────────────────────
  'sport_meetups': {'fr': 'Rendez-vous sportifs', 'en': 'Sports meetups', 'es': 'Quedadas deportivas', 'pt': 'Encontros esportivos', 'ar': 'لقاءات رياضية'},
  'sport_map': {'fr': 'Carte des lieux', 'en': 'Places map', 'es': 'Mapa de lugares', 'pt': 'Mapa dos locais', 'ar': 'خريطة الأماكن'},
  'sport_free': {'fr': 'En accès libre', 'en': 'Free access', 'es': 'Acceso libre', 'pt': 'Acesso livre', 'ar': 'دخول حر'},
  'sport_facilities': {'fr': 'Équipements sportifs', 'en': 'Sports facilities', 'es': 'Instalaciones deportivas', 'pt': 'Instalações esportivas', 'ar': 'المنشآت الرياضية'},
  'sport_clubs': {'fr': 'Clubs et associations', 'en': 'Clubs & associations', 'es': 'Clubes y asociaciones', 'pt': 'Clubes e associações', 'ar': 'الأندية والجمعيات'},
  'sport_news': {'fr': 'Actus sport', 'en': 'Sports news', 'es': 'Noticias deportivas', 'pt': 'Notícias esportivas', 'ar': 'أخبار رياضية'},
  'sport_quick_meetups': {'fr': 'Rendez-vous', 'en': 'Meetups', 'es': 'Quedadas', 'pt': 'Encontros', 'ar': 'لقاءات'},
  'sport_quick_free': {'fr': 'Accès libre', 'en': 'Free access', 'es': 'Libre', 'pt': 'Livre', 'ar': 'حر'},
  'sport_quick_clubs': {'fr': 'Clubs', 'en': 'Clubs', 'es': 'Clubes', 'pt': 'Clubes', 'ar': 'أندية'},
  'sport_propose': {'fr': 'Proposer une session', 'en': 'Propose a session', 'es': 'Proponer una sesión', 'pt': 'Propor uma sessão', 'ar': 'اقترح حصة'},
  'sport_propose_here': {'fr': 'Proposer une session ici', 'en': 'Propose a session here', 'es': 'Proponer una sesión aquí', 'pt': 'Propor uma sessão aqui', 'ar': 'اقترح حصة هنا'},
  'sport_meetups_empty': {'fr': 'Aucune session prévue pour le moment. Proposez la première : un foot au city stade, un footing, une séance de street workout…', 'en': 'No sessions planned yet. Propose the first one: football, a run, a street workout session…', 'es': 'Aún no hay sesiones. Propón la primera: fútbol, carrera, street workout…', 'pt': 'Nenhuma sessão prevista. Proponha a primeira: futebol, corrida, street workout…', 'ar': 'لا توجد حصص بعد. اقترح الأولى: كرة قدم، جري، تمارين…'},
  'sport_meetups_error': {'fr': 'Les rendez-vous ne sont pas encore disponibles.', 'en': 'Meetups are not available yet.', 'es': 'Las quedadas aún no están disponibles.', 'pt': 'Os encontros ainda não estão disponíveis.', 'ar': 'اللقاءات غير متاحة بعد.'},
  'sport_meetup_join': {'fr': 'Je viens', 'en': 'I\'m in', 'es': 'Me apunto', 'pt': 'Eu vou', 'ar': 'سأحضر'},
  'sport_meetup_leave': {'fr': 'Me désinscrire', 'en': 'Leave', 'es': 'Darme de baja', 'pt': 'Sair', 'ar': 'إلغاء'},
  'sport_meetup_full': {'fr': 'Cette session est complète.', 'en': 'This session is full.', 'es': 'Esta sesión está completa.', 'pt': 'Esta sessão está cheia.', 'ar': 'هذه الحصة ممتلئة.'},
  'sport_meetup_full_short': {'fr': 'Complet', 'en': 'Full', 'es': 'Completo', 'pt': 'Cheio', 'ar': 'ممتلئ'},
  'sport_meetup_mine': {'fr': 'Votre session', 'en': 'Your session', 'es': 'Tu sesión', 'pt': 'Sua sessão', 'ar': 'حصتك'},
  'sport_meetup_by': {'fr': 'Par', 'en': 'By', 'es': 'Por', 'pt': 'Por', 'ar': 'بواسطة'},
  'sport_meetup_delete': {'fr': 'Supprimer', 'en': 'Delete', 'es': 'Eliminar', 'pt': 'Excluir', 'ar': 'حذف'},
  'sport_meetup_delete_confirm': {'fr': 'Supprimer cette session ?', 'en': 'Delete this session?', 'es': '¿Eliminar esta sesión?', 'pt': 'Excluir esta sessão?', 'ar': 'حذف هذه الحصة؟'},
  'sport_cancel': {'fr': 'Annuler', 'en': 'Cancel', 'es': 'Cancelar', 'pt': 'Cancelar', 'ar': 'إلغاء'},
  'sport_free_badge': {'fr': 'Accès libre', 'en': 'Free access', 'es': 'Acceso libre', 'pt': 'Acesso livre', 'ar': 'دخول حر'},
  'sport_type_libre': {'fr': 'Accès libre', 'en': 'Free access', 'es': 'Acceso libre', 'pt': 'Acesso livre', 'ar': 'دخول حر'},
  'sport_type_stade': {'fr': 'Stades', 'en': 'Stadiums', 'es': 'Estadios', 'pt': 'Estádios', 'ar': 'ملاعب'},
  'sport_type_gymnase': {'fr': 'Gymnases', 'en': 'Sports halls', 'es': 'Pabellones', 'pt': 'Ginásios', 'ar': 'قاعات رياضية'},
  'sport_type_tennis': {'fr': 'Tennis', 'en': 'Tennis', 'es': 'Tenis', 'pt': 'Tênis', 'ar': 'تنس'},
  'sport_type_piscine': {'fr': 'Piscine', 'en': 'Pool', 'es': 'Piscina', 'pt': 'Piscina', 'ar': 'مسبح'},
  'sport_fam_all': {'fr': 'Tous', 'en': 'All', 'es': 'Todos', 'pt': 'Todos', 'ar': 'الكل'},
  'sport_fam_ballon': {'fr': 'Ballon', 'en': 'Ball sports', 'es': 'Balón', 'pt': 'Bola', 'ar': 'كرة'},
  'sport_fam_raquette': {'fr': 'Raquette', 'en': 'Racket', 'es': 'Raqueta', 'pt': 'Raquete', 'ar': 'مضرب'},
  'sport_fam_athle': {'fr': 'Athlé & gym', 'en': 'Athletics & gym', 'es': 'Atletismo y gimnasia', 'pt': 'Atletismo e ginástica', 'ar': 'ألعاب القوى والجمباز'},
  'sport_fam_combat': {'fr': 'Combat', 'en': 'Combat', 'es': 'Combate', 'pt': 'Combate', 'ar': 'قتال'},
  'sport_fam_danse': {'fr': 'Danse', 'en': 'Dance', 'es': 'Danza', 'pt': 'Dança', 'ar': 'رقص'},
  'sport_fam_forme': {'fr': 'Forme & bien-être', 'en': 'Fitness & wellbeing', 'es': 'Forma y bienestar', 'pt': 'Forma e bem-estar', 'ar': 'لياقة وعافية'},
  'sport_fam_nature': {'fr': 'Plein air', 'en': 'Outdoor', 'es': 'Aire libre', 'pt': 'Ar livre', 'ar': 'في الهواء الطلق'},
  'sport_fam_scolaire': {'fr': 'Scolaire', 'en': 'School', 'es': 'Escolar', 'pt': 'Escolar', 'ar': 'مدرسي'},
  'sport_clubs_search': {'fr': 'Rechercher un club, un sport…', 'en': 'Search a club or sport…', 'es': 'Buscar un club, un deporte…', 'pt': 'Pesquisar clube ou esporte…', 'ar': 'ابحث عن نادٍ أو رياضة…'},
  'sport_clubs_none': {'fr': 'Aucun club ne correspond.', 'en': 'No club matches.', 'es': 'Ningún club coincide.', 'pt': 'Nenhum clube corresponde.', 'ar': 'لا يوجد نادٍ مطابق.'},
  'sport_club_site': {'fr': 'Site du club', 'en': 'Club website', 'es': 'Web del club', 'pt': 'Site do clube', 'ar': 'موقع النادي'},
  'sport_directory': {'fr': 'Annuaire complet des associations', 'en': 'Full associations directory', 'es': 'Directorio completo de asociaciones', 'pt': 'Diretório completo das associações', 'ar': 'دليل الجمعيات الكامل'},
  'sport_no_news': {'fr': 'Pas d\'actu sport en ce moment.', 'en': 'No sports news right now.', 'es': 'No hay noticias deportivas ahora.', 'pt': 'Sem notícias esportivas no momento.', 'ar': 'لا توجد أخبار رياضية حاليًا.'},
  'sport_form_hint': {'fr': 'Votre session sera visible par les habitants de la ville.', 'en': 'Your session will be visible to residents of the city.', 'es': 'Tu sesión será visible para los vecinos.', 'pt': 'Sua sessão ficará visível para os moradores.', 'ar': 'ستكون حصتك مرئية لسكان المدينة.'},
  'sport_form_place': {'fr': 'Lieu', 'en': 'Place', 'es': 'Lugar', 'pt': 'Local', 'ar': 'المكان'},
  'sport_form_sport': {'fr': 'Sport', 'en': 'Sport', 'es': 'Deporte', 'pt': 'Esporte', 'ar': 'الرياضة'},
  'sport_form_date': {'fr': 'Date', 'en': 'Date', 'es': 'Fecha', 'pt': 'Data', 'ar': 'التاريخ'},
  'sport_form_time': {'fr': 'Heure', 'en': 'Time', 'es': 'Hora', 'pt': 'Hora', 'ar': 'الوقت'},
  'sport_form_max': {'fr': 'Nombre de places', 'en': 'Number of spots', 'es': 'Número de plazas', 'pt': 'Número de vagas', 'ar': 'عدد الأماكن'},
  'sport_form_title': {'fr': 'Titre (facultatif)', 'en': 'Title (optional)', 'es': 'Título (opcional)', 'pt': 'Título (opcional)', 'ar': 'العنوان (اختياري)'},
  'sport_form_notes': {'fr': 'Message (niveau, matériel…)', 'en': 'Message (level, gear…)', 'es': 'Mensaje (nivel, material…)', 'pt': 'Mensagem (nível, material…)', 'ar': 'رسالة (المستوى، المعدات…)'},
  'sport_form_publish': {'fr': 'Publier la session', 'en': 'Publish session', 'es': 'Publicar la sesión', 'pt': 'Publicar sessão', 'ar': 'نشر الحصة'},
  'sport_form_need_date': {'fr': 'Choisissez une date et une heure.', 'en': 'Pick a date and time.', 'es': 'Elige fecha y hora.', 'pt': 'Escolha data e hora.', 'ar': 'اختر التاريخ والوقت.'},
  'sport_form_past': {'fr': 'La date doit être dans le futur.', 'en': 'The date must be in the future.', 'es': 'La fecha debe ser futura.', 'pt': 'A data deve ser futura.', 'ar': 'يجب أن يكون التاريخ في المستقبل.'},
  'sport_form_error': {'fr': 'Une erreur est survenue. Réessayez.', 'en': 'Something went wrong. Try again.', 'es': 'Se produjo un error. Inténtalo de nuevo.', 'pt': 'Ocorreu um erro. Tente novamente.', 'ar': 'حدث خطأ. حاول مرة أخرى.'},
  // ── Se déplacer ───────────────────────────────────────────────────────────
  'mobility_bus':           {'fr': 'Lignes de bus', 'en': 'Bus lines', 'es': 'Líneas de autobús', 'pt': 'Linhas de ônibus', 'ar': 'خطوط الحافلات'},
  'mobility_map':           {'fr': 'Carte mobilité', 'en': 'Mobility map', 'es': 'Mapa de movilidad', 'pt': 'Mapa de mobilidade', 'ar': 'خريطة التنقل'},
  'mobility_parkings':      {'fr': 'Parkings', 'en': 'Car parks', 'es': 'Aparcamientos', 'pt': 'Estacionamentos', 'ar': 'مواقف السيارات'},
  'mobility_traffic':       {'fr': 'Infos trafic & travaux', 'en': 'Traffic & roadworks', 'es': 'Tráfico y obras', 'pt': 'Trânsito e obras', 'ar': 'حركة المرور والأشغال'},
  'mobility_practical':     {'fr': 'Fiches pratiques', 'en': 'Practical guides', 'es': 'Fichas prácticas', 'pt': 'Guias práticos', 'ar': 'معلومات عملية'},
  'mobility_quick_bus':     {'fr': 'Bus', 'en': 'Bus', 'es': 'Autobús', 'pt': 'Ônibus', 'ar': 'حافلة'},
  'mobility_quick_map':     {'fr': 'Carte', 'en': 'Map', 'es': 'Mapa', 'pt': 'Mapa', 'ar': 'خريطة'},
  'mobility_quick_parking': {'fr': 'Parkings', 'en': 'Parking', 'es': 'Aparcar', 'pt': 'Estacionar', 'ar': 'مواقف'},
  'mobility_quick_traffic': {'fr': 'Trafic', 'en': 'Traffic', 'es': 'Tráfico', 'pt': 'Trânsito', 'ar': 'المرور'},
  'mobility_realtime_soon': {'fr': 'Prochains passages en temps réel bientôt disponibles. Touchez une ligne pour voir ses horaires.', 'en': 'Real-time departures coming soon. Tap a line to see its timetable.', 'es': 'Próximas salidas en tiempo real muy pronto. Toque una línea para ver sus horarios.', 'pt': 'Próximas partidas em tempo real em breve. Toque numa linha para ver os horários.', 'ar': 'المواعيد الفورية قريبًا. اضغط على خط لرؤية مواعيده.'},
  'mobility_line':          {'fr': 'Ligne', 'en': 'Line', 'es': 'Línea', 'pt': 'Linha', 'ar': 'خط'},
  'mobility_all_lines':     {'fr': 'Voir les {n} lignes', 'en': 'See all {n} lines', 'es': 'Ver las {n} líneas', 'pt': 'Ver as {n} linhas', 'ar': 'عرض {n} خطوط'},
  'mobility_less_lines':    {'fr': 'Voir moins', 'en': 'See less', 'es': 'Ver menos', 'pt': 'Ver menos', 'ar': 'عرض أقل'},
  'mobility_type_parking':  {'fr': 'Parkings', 'en': 'Car parks', 'es': 'Aparcamientos', 'pt': 'Estacionamentos', 'ar': 'مواقف'},
  'mobility_type_borne':    {'fr': 'Bornes électriques', 'en': 'EV charging', 'es': 'Puntos de recarga', 'pt': 'Carregadores', 'ar': 'شحن كهربائي'},
  'mobility_type_velo':     {'fr': 'Vélo', 'en': 'Bike', 'es': 'Bici', 'pt': 'Bicicleta', 'ar': 'دراجة'},
  'mobility_type_gare':     {'fr': 'Gare', 'en': 'Station', 'es': 'Estación', 'pt': 'Estação', 'ar': 'محطة'},
  'mobility_no_traffic':    {'fr': 'Aucune info trafic ou travaux en ce moment.', 'en': 'No traffic or roadworks news right now.', 'es': 'No hay información de tráfico u obras por ahora.', 'pt': 'Sem informações de trânsito ou obras no momento.', 'ar': 'لا توجد أخبار عن المرور أو الأشغال حاليًا.'},

  // ── News page ─────────────────────────────────────────────────────────────
  'news_search_hint':  {'fr': 'Rechercher des actualités ou signalements...','en': 'Search local news or reports...','es': 'Buscar noticias o reportes...','pt': 'Pesquisar notícias ou relatórios...','ar': 'البحث في الأخبار أو البلاغات...'},
  'cat_Toutes':        {'fr': 'Toutes',       'en': 'All',          'es': 'Todas',       'pt': 'Todas',     'ar': 'الكل'},
  'cat_Politique':     {'fr': 'Politique',    'en': 'Politics',     'es': 'Política',    'pt': 'Política',  'ar': 'السياسة'},
  'cat_Climat':        {'fr': 'Climat',       'en': 'Climate',      'es': 'Clima',       'pt': 'Clima',     'ar': 'المناخ'},
  'cat_Crime':         {'fr': 'Crime',        'en': 'Crime',        'es': 'Crimen',      'pt': 'Crime',     'ar': 'الجريمة'},
  'cat_Environnement': {'fr': 'Environnement','en': 'Environment',  'es': 'Medio Ambiente','pt': 'Ambiente','ar': 'البيئة'},
  'cat_Urbanisme':     {'fr': 'Urbanisme',    'en': 'Urban Planning','es': 'Urbanismo',   'pt': 'Urbanismo', 'ar': 'التخطيط'},
  'cat_Sport':         {'fr': 'Sport',        'en': 'Sport',        'es': 'Deporte',     'pt': 'Esporte',   'ar': 'الرياضة'},
  'cat_Social':        {'fr': 'Social',       'en': 'Social',       'es': 'Social',      'pt': 'Social',    'ar': 'الاجتماعي'},
  'cat_Innovation':    {'fr': 'Innovation',   'en': 'Innovation',   'es': 'Innovación',  'pt': 'Inovação',  'ar': 'الابتكار'},
  'cat_Événement':     {'fr': 'Événement',    'en': 'Event',        'es': 'Evento',      'pt': 'Evento',    'ar': 'الحدث'},
  'news_min_read':     {'fr': 'min de lecture','en': 'min read',    'es': 'min de lectura','pt': 'min de leitura','ar': 'دقيقة قراءة'},
  'news_just_now':     {'fr': 'À l\'instant', 'en': 'Just now',     'es': 'Ahora',       'pt': 'Agora',     'ar': 'الآن'},
  'news_min_ago':      {'fr': 'Il y a {n} min','en': '{n} min ago', 'es': 'Hace {n} min','pt': 'Há {n} min','ar': 'منذ {n} دقيقة'},
  'news_hour_ago':     {'fr': 'Il y a {n}h',  'en': '{n}h ago',    'es': 'Hace {n}h',   'pt': 'Há {n}h',   'ar': 'منذ {n} ساعة'},
  'news_yesterday':    {'fr': 'Hier',          'en': 'Yesterday',   'es': 'Ayer',         'pt': 'Ontem',     'ar': 'أمس'},
  'news_days_ago':     {'fr': 'Il y a {n}j',   'en': '{n}d ago',    'es': 'Hace {n}d',    'pt': 'Há {n}d',   'ar': 'منذ {n}ي'},

  // ── Force update ─────────────────────────────────────────────────────────
  'force_update_title': {'fr': 'Mise à jour requise', 'en': 'Update required', 'es': 'Actualización requerida', 'pt': 'Atualização necessária', 'ar': 'التحديث مطلوب'},
  'force_update_message': {
    'fr': 'Une nouvelle version de Citizen Eyes est disponible. Vous devez la mettre à jour pour continuer à utiliser l\'application.',
    'en': 'A new version of Citizen Eyes is available. You must update to keep using the app.',
    'es': 'Hay una nueva versión de Citizen Eyes disponible. Debes actualizarla para seguir usando la aplicación.',
    'pt': 'Uma nova versão do Citizen Eyes está disponível. Você deve atualizá-la para continuar usando o aplicativo.',
    'ar': 'يتوفر إصدار جديد من Citizen Eyes. يجب عليك التحديث لمواصلة استخدام التطبيق.',
  },
  'force_update_button': {'fr': 'Mettre à jour', 'en': 'Update now', 'es': 'Actualizar', 'pt': 'Atualizar', 'ar': 'تحديث الآن'},

  // ── Ranking page ──────────────────────────────────────────────────────────
  'ranking_title':   {'fr': 'Classement',          'en': 'Ranking',             'es': 'Clasificación',        'pt': 'Classificação',       'ar': 'الترتيب'},
  'ranking_top3':    {'fr': 'Top 3 Contributeurs', 'en': 'Top 3 Contributors',  'es': 'Top 3 Colaboradores',  'pt': 'Top 3 Colaboradores', 'ar': 'أفضل 3 مساهمين'},
  'ranking_general': {'fr': 'Classement Général',  'en': 'General Ranking',     'es': 'Clasificación General','pt': 'Classificação Geral',  'ar': 'الترتيب العام'},
  'ranking_you':     {'fr': 'Vous',                'en': 'You',                 'es': 'Tú',                   'pt': 'Você',                 'ar': 'أنت'},
  'ranking_pts':     {'fr': 'pts',                 'en': 'pts',                 'es': 'pts',                  'pt': 'pts',                  'ar': 'نقطة'},

  // ── Update reporting ──────────────────────────────────────────────────────
  'update_page_title':  {'fr': 'Mon signalement',               'en': 'My report',             'es': 'Mi reporte',           'pt': 'Meu relatório',        'ar': 'بلاغي'},
  'update_field_title': {'fr': 'Titre',                         'en': 'Title',                 'es': 'Título',               'pt': 'Título',               'ar': 'العنوان'},
  'update_field_desc':  {'fr': 'Description',                   'en': 'Description',           'es': 'Descripción',          'pt': 'Descrição',            'ar': 'الوصف'},
  'update_save':        {'fr': 'Enregistrer les modifications', 'en': 'Save changes',          'es': 'Guardar cambios',      'pt': 'Salvar alterações',    'ar': 'حفظ التغييرات'},
  'update_del_title':   {'fr': 'Supprimer le signalement',      'en': 'Delete report',         'es': 'Eliminar reporte',     'pt': 'Excluir relatório',    'ar': 'حذف البلاغ'},
  'update_del_msg':     {'fr': 'Cette action est irréversible.','en': 'This action cannot be undone.','es': 'Esta acción es irreversible.','pt': 'Esta ação é irreversível.','ar': 'لا يمكن التراجع عن هذا الإجراء.'},
  'update_cancel':      {'fr': 'Annuler',                       'en': 'Cancel',                'es': 'Cancelar',             'pt': 'Cancelar',             'ar': 'إلغاء'},
  'update_delete_btn':  {'fr': 'Supprimer',                     'en': 'Delete',                'es': 'Eliminar',             'pt': 'Excluir',              'ar': 'حذف'},
  'update_likes':       {'fr': 'j\'aime',                       'en': 'likes',                 'es': 'me gusta',             'pt': 'curtidas',             'ar': 'إعجاب'},

  // ── Reporting details ─────────────────────────────────────────────────────
  'detail_title':         {'fr': 'Détail du signalement',      'en': 'Report details',         'es': 'Detalles del reporte', 'pt': 'Detalhes do relatório','ar': 'تفاصيل البلاغ'},
  'detail_likes':         {'fr': 'j\'aime',                    'en': 'likes',                  'es': 'me gusta',             'pt': 'curtidas',             'ar': 'إعجاب'},
  'detail_add_comment':   {'fr': 'Ajouter un commentaire...',  'en': 'Add a comment...',       'es': 'Añadir comentario...', 'pt': 'Adicionar comentário...','ar': 'أضف تعليقاً...'},
  'detail_post_btn':      {'fr': 'Poster',                     'en': 'Post',                   'es': 'Publicar',             'pt': 'Publicar',             'ar': 'نشر'},
  'detail_comments_title':{'fr': 'Commentaires',               'en': 'Comments',               'es': 'Comentarios',          'pt': 'Comentários',          'ar': 'التعليقات'},
  'detail_no_comments':   {'fr': 'Aucun commentaire pour l\'instant.','en': 'No comments yet.','es': 'Sin comentarios por ahora.','pt': 'Nenhum comentário ainda.','ar': 'لا توجد تعليقات بعد.'},

  // ── Rank titles (display) ─────────────────────────────────────────────────
  'rank_citizen':   {'fr': 'Citoyen',         'en': 'Citizen',        'es': 'Ciudadano',       'pt': 'Cidadão',            'ar': 'مواطن'},
  'rank_observer':  {'fr': 'Observateur',     'en': 'Observer',       'es': 'Observador',      'pt': 'Observador',         'ar': 'مراقب'},
  'rank_sentinel':  {'fr': 'Sentinelle',      'en': 'Sentinel',       'es': 'Centinela',       'pt': 'Sentinela',          'ar': 'حارس'},
  'rank_guardian':  {'fr': 'Gardien Civique', 'en': 'Civic Guardian', 'es': 'Guardián Cívico', 'pt': 'Guardião Cívico',    'ar': 'الحارس المدني'},
  'rank_expert':    {'fr': 'Expert Local',    'en': 'Local Expert',   'es': 'Experto Local',   'pt': 'Especialista Local', 'ar': 'خبير محلي'},
  'rank_ambassador':{'fr': 'Ambassadeur',     'en': 'Ambassador',     'es': 'Embajador',       'pt': 'Embaixador',         'ar': 'سفير'},
  'rank_legend':    {'fr': 'Légende Citoyenne','en': 'Civic Legend',  'es': 'Leyenda Cívica',  'pt': 'Lenda Cívica',       'ar': 'الأسطورة المدنية'},

  // ── Map page ──────────────────────────────────────────────────────────────
  'map_filter_all':       {'fr': 'Toutes zones',         'en': 'All areas',          'es': 'Todas las zonas',      'pt': 'Todas as áreas',       'ar': 'جميع المناطق'},
  'map_filter_buildings': {'fr': 'Bâtiments publics',    'en': 'Public buildings',   'es': 'Edificios públicos',   'pt': 'Edifícios públicos',   'ar': 'المباني العامة'},
  'map_filter_networks':  {'fr': 'Réseaux & inondations','en': 'Networks & floods',  'es': 'Redes e inundaciones', 'pt': 'Redes e inundações',   'ar': 'الشبكات والفيضانات'},
  'map_filter_roads':     {'fr': 'Voirie & mobilité',    'en': 'Roads & mobility',   'es': 'Carreteras y movilidad','pt': 'Estradas e mobilidade','ar': 'الطرق والتنقل'},
  'map_filter_lighting':  {'fr': 'Éclairage public',     'en': 'Public lighting',    'es': 'Iluminación pública',  'pt': 'Iluminação pública',   'ar': 'الإنارة العامة'},
  'map_filter_waste':     {'fr': 'Déchets & propreté',   'en': 'Waste & cleanliness','es': 'Residuos y limpieza',  'pt': 'Resíduos e limpeza',   'ar': 'النفايات والنظافة'},
  'map_filter_parks':     {'fr': 'Espaces verts',        'en': 'Green spaces',       'es': 'Espacios verdes',      'pt': 'Espaços verdes',       'ar': 'المساحات الخضراء'},
  'map_filter_transport': {'fr': 'Transports',           'en': 'Transport',          'es': 'Transporte',           'pt': 'Transporte',           'ar': 'النقل'},
  'map_filter_security':  {'fr': 'Sécurité publique',    'en': 'Public safety',      'es': 'Seguridad pública',    'pt': 'Segurança pública',    'ar': 'الأمن العام'},
  'map_filter_works':     {'fr': 'Chantiers',            'en': 'Construction',       'es': 'Obras',                'pt': 'Obras',                'ar': 'الأشغال'},

  // ── Article page ──────────────────────────────────────────────────────────
  'article_news_badge': {'fr': 'Actualités',                 'en': 'News',               'es': 'Noticias',              'pt': 'Notícias',             'ar': 'الأخبار'},
  'article_summary':    {'fr': 'Résumé',                     'en': 'Summary',            'es': 'Resumen',               'pt': 'Resumo',               'ar': 'الملخص'},
  'article_coverage':   {'fr': 'Couverture médiatique',      'en': 'Media coverage',     'es': 'Cobertura mediática',   'pt': 'Cobertura mediática',  'ar': 'التغطية الإعلامية'},
  'article_read_full':  {'fr': 'Accéder à l\'article complet','en': 'Read full article', 'es': 'Leer artículo completo','pt': 'Ler artigo completo',  'ar': 'قراءة المقالة كاملة'},

  // ── News page subscribe section ───────────────────────────────────────────
  'news_read_article':     {'fr': 'Lire l\'article',                 'en': 'Read article',     'es': 'Leer artículo',       'pt': 'Ler artigo',           'ar': 'قراءة المقالة'},
  'news_subscribe_title':  {'fr': 'Abonnez-vous aux actualités locales','en': 'Get Daily Local Briefings','es': 'Recibe noticias locales','pt': 'Receba notícias locais','ar': 'احصل على أخبار يومية'},
  'news_subscribe_desc':   {
    'fr': 'Restez informé des changements de votre quartier avec notre résumé matinal, livré chaque jour à 7h.',
    'en': 'Stay ahead of your neighborhood changes with our curated morning digest, delivered every day at 7 AM.',
    'es': 'Mantente al tanto de los cambios en tu barrio con nuestro resumen matutino, entregado cada día a las 7 AM.',
    'pt': 'Fique por dentro das mudanças do seu bairro com nosso resumo matutino, entregue todos os dias às 7h.',
    'ar': 'ابقَ على اطلاع بتغييرات حيّك مع ملخصنا الصباحي اليومي الذي يُرسل كل يوم في الساعة 7 صباحاً.',
  },
  'news_subscribe_hint':   {'fr': 'email@exemple.com',  'en': 'email@example.com',  'es': 'email@ejemplo.com',    'pt': 'email@exemplo.com',    'ar': 'email@example.com'},
  'news_subscribe_btn':    {'fr': 'S\'abonner',          'en': 'Subscribe',          'es': 'Suscribirse',           'pt': 'Inscrever-se',          'ar': 'اشترك'},

  // ── Auth page ─────────────────────────────────────────────────────────────
  'auth_subtitle':          {'fr': 'Votre quartier, vos yeux',    'en': 'Your neighborhood, your eyes','es': 'Tu barrio, tus ojos',     'pt': 'Seu bairro, seus olhos',  'ar': 'حيّك، عيونك'},
  'auth_tab_login':         {'fr': 'Connexion',                   'en': 'Sign In',                     'es': 'Iniciar sesión',           'pt': 'Entrar',                  'ar': 'تسجيل الدخول'},
  'auth_tab_register':      {'fr': 'Inscription',                 'en': 'Sign Up',                     'es': 'Registrarse',              'pt': 'Cadastrar-se',            'ar': 'إنشاء حساب'},
  'auth_email':             {'fr': 'Adresse e-mail',              'en': 'Email address',               'es': 'Correo electrónico',       'pt': 'Endereço de e-mail',      'ar': 'البريد الإلكتروني'},
  'auth_password':          {'fr': 'Mot de passe',                'en': 'Password',                    'es': 'Contraseña',               'pt': 'Senha',                   'ar': 'كلمة المرور'},
  'auth_confirm_password':  {'fr': 'Confirmer le mot de passe',   'en': 'Confirm password',            'es': 'Confirmar contraseña',     'pt': 'Confirmar senha',         'ar': 'تأكيد كلمة المرور'},
  'auth_forgot_password':   {'fr': 'Mot de passe oublié ?',       'en': 'Forgot password?',            'es': '¿Olvidaste tu contraseña?','pt': 'Esqueceu a senha?',       'ar': 'نسيت كلمة المرور؟'},
  'auth_login_btn':         {'fr': 'Se connecter',                'en': 'Sign In',                     'es': 'Iniciar sesión',           'pt': 'Entrar',                  'ar': 'تسجيل الدخول'},
  'auth_register_btn':      {'fr': 'Créer un compte',             'en': 'Create account',              'es': 'Crear cuenta',             'pt': 'Criar conta',             'ar': 'إنشاء حساب'},
  'auth_or_with':           {'fr': 'Ou continuer avec',           'en': 'Or continue with',            'es': 'O continuar con',          'pt': 'Ou continuar com',        'ar': 'أو التابع مع'},
  'auth_or_register':       {'fr': 'Ou s\'inscrire avec',         'en': 'Or sign up with',             'es': 'O registrarse con',        'pt': 'Ou cadastrar-se com',     'ar': 'أو التسجيل بـ'},
  'auth_google':            {'fr': 'Continuer avec Google',       'en': 'Continue with Google',        'es': 'Continuar con Google',     'pt': 'Continuar com o Google',  'ar': 'المتابعة بـ Google'},
  'auth_apple':             {'fr': 'Continuer avec Apple',        'en': 'Continue with Apple',         'es': 'Continuar con Apple',      'pt': 'Continuar com a Apple',   'ar': 'المتابعة بـ Apple'},
  'auth_passwords_mismatch':{'fr': 'Les mots de passe ne correspondent pas.','en': 'Passwords do not match.','es': 'Las contraseñas no coinciden.','pt': 'As senhas não coincidem.','ar': 'كلمتا المرور غير متطابقتين.'},

  // ── Information profil page ───────────────────────────────────────────────
  'info_profil_title':      {'fr': 'Créer votre profil',              'en': 'Create your profile',    'es': 'Crear tu perfil',          'pt': 'Criar seu perfil',         'ar': 'إنشاء ملفك الشخصي'},
  'info_profil_name':       {'fr': 'Nom',                             'en': 'Name',                   'es': 'Nombre',                   'pt': 'Nome',                     'ar': 'الاسم'},
  'info_profil_pseudo':     {'fr': 'Pseudo',                          'en': 'Username',               'es': 'Nombre de usuario',        'pt': 'Usuário',                  'ar': 'اسم المستخدم'},
  'info_profil_city':       {'fr': 'Ville',                           'en': 'City',                   'es': 'Ciudad',                   'pt': 'Cidade',                   'ar': 'المدينة'},
  'info_profil_bio':        {'fr': 'Votre biographie',                'en': 'Your biography',         'es': 'Tu biografía',             'pt': 'Sua biografia',            'ar': 'سيرتك الذاتية'},
  'info_profil_gps_denied': {'fr': 'Permission de localisation refusée','en': 'Location permission denied','es': 'Permiso de ubicación denegado','pt': 'Permissão de localização negada','ar': 'تم رفض إذن الموقع'},
  'info_profil_gps_error':  {'fr': 'Impossible de détecter la position','en': 'Unable to detect location','es': 'No se puede detectar la ubicación','pt': 'Não foi possível detectar a localização','ar': 'تعذّر تحديد الموقع'},
  'info_profil_validate':   {'fr': 'Valider',                         'en': 'Validate',               'es': 'Validar',                  'pt': 'Validar',                  'ar': 'تأكيد'},

  // ── Create reporting page ─────────────────────────────────────────────────
  'creat_title':            {'fr': 'Crée un nouveau signalement',     'en': 'Create a new report',    'es': 'Crear un nuevo reporte',   'pt': 'Criar um novo relatório',  'ar': 'إنشاء بلاغ جديد'},
  'creat_section_media':    {'fr': 'Média',                           'en': 'Media',                  'es': 'Medios',                   'pt': 'Mídia',                    'ar': 'الوسائط'},
  'creat_upload_instruction':{'fr': 'Ajouter une photo ou une vidéo de l\'incident','en': 'Add a photo or video of the incident','es': 'Agregar una foto o video del incidente','pt': 'Adicionar uma foto ou vídeo do incidente','ar': 'أضف صورة أو فيديو للحادثة'},
  'creat_upload_sub':       {'fr': 'Glisser-déposer ou cliquer pour parcourir','en': 'Drag & drop or click to browse','es': 'Arrastrar o hacer clic para explorar','pt': 'Arraste ou clique para navegar','ar': 'اسحب أو انقر للتصفح'},
  'creat_section_location': {'fr': 'Localisation',                   'en': 'Location',               'es': 'Ubicación',                'pt': 'Localização',              'ar': 'الموقع'},
  'creat_location_hint':    {'fr': 'Rechercher une ville ou une adresse...','en': 'Search a city or address...','es': 'Buscar una ciudad o dirección...','pt': 'Pesquisar uma cidade ou endereço...','ar': 'ابحث عن مدينة أو عنوان...'},
  'creat_section_title_lbl':{'fr': 'Titre',                          'en': 'Title',                  'es': 'Título',                   'pt': 'Título',                   'ar': 'العنوان'},
  'creat_title_hint':       {'fr': 'Titre du signalement',           'en': 'Report title',           'es': 'Título del reporte',       'pt': 'Título do relatório',      'ar': 'عنوان البلاغ'},
  'creat_section_desc':     {'fr': 'Description',                    'en': 'Description',            'es': 'Descripción',              'pt': 'Descrição',                'ar': 'الوصف'},
  'creat_desc_hint':        {'fr': 'Décrivez l\'incident...',        'en': 'Describe the incident...','es': 'Describe el incidente...', 'pt': 'Descreva o incidente...',  'ar': 'صف الحادثة...'},
  'creat_section_category': {'fr': 'Catégorie',                      'en': 'Category',               'es': 'Categoría',                'pt': 'Categoria',                'ar': 'الفئة'},
  'creat_category_hint':    {'fr': 'Catégorie du signalement',       'en': 'Report category',        'es': 'Categoría del reporte',    'pt': 'Categoria do relatório',   'ar': 'فئة البلاغ'},
  'creat_publish':          {'fr': 'Publier le signalement',         'en': 'Publish report',         'es': 'Publicar reporte',         'pt': 'Publicar relatório',       'ar': 'نشر البلاغ'},
  'creat_terms':            {
    'fr': 'En publiant, vous acceptez nos conditions d\'utilisation et aidez à améliorer la vie de votre communauté.',
    'en': 'By publishing, you agree to our terms of use and help improve life in your community.',
    'es': 'Al publicar, acepta nuestros términos de uso y ayuda a mejorar la vida en su comunidad.',
    'pt': 'Ao publicar, você concorda com nossos termos de uso e ajuda a melhorar a vida na sua comunidade.',
    'ar': 'بالنشر، أنت توافق على شروط الاستخدام وتساعد في تحسين حياة مجتمعك.',
  },
  'creat_no_location':      {'fr': 'Aucune localisation sélectionnée','en': 'No location selected', 'es': 'Sin ubicación seleccionada','pt': 'Nenhuma localização selecionada','ar': 'لم يتم تحديد الموقع'},
  'creat_current_pos':      {'fr': 'Position actuelle',              'en': 'Current location',       'es': 'Ubicación actual',         'pt': 'Localização atual',        'ar': 'الموقع الحالي'},
  'creat_cat_voirie':       {'fr': 'Voirie et mobilité',             'en': 'Roads & mobility',       'es': 'Carreteras y movilidad',   'pt': 'Estradas e mobilidade',    'ar': 'الطرق والتنقل'},
  'creat_cat_eclairage':    {'fr': 'Éclairage public',               'en': 'Public lighting',        'es': 'Iluminación pública',      'pt': 'Iluminação pública',       'ar': 'الإنارة العامة'},
  'creat_cat_dechets':      {'fr': 'Déchets et propreté',            'en': 'Waste & cleanliness',    'es': 'Residuos y limpieza',      'pt': 'Resíduos e limpeza',       'ar': 'النفايات والنظافة'},
  'creat_cat_espaces':      {'fr': 'Espaces verts',                  'en': 'Green spaces',           'es': 'Espacios verdes',          'pt': 'Espaços verdes',           'ar': 'المساحات الخضراء'},
  'creat_cat_securite':     {'fr': 'Sécurité publique',              'en': 'Public safety',          'es': 'Seguridad pública',        'pt': 'Segurança pública',        'ar': 'الأمن العام'},
  'creat_cat_batiments':    {'fr': 'Bâtiments publics',              'en': 'Public buildings',       'es': 'Edificios públicos',       'pt': 'Edifícios públicos',       'ar': 'المباني العامة'},
  'creat_cat_transports':   {'fr': 'Transports en commun',           'en': 'Public transport',       'es': 'Transporte público',       'pt': 'Transporte público',       'ar': 'وسائل النقل العام'},
  'creat_cat_nuisances':    {'fr': 'Nuisances sonores',              'en': 'Noise nuisances',        'es': 'Ruidos molestos',          'pt': 'Ruídos incômodos',         'ar': 'الضوضاء والإزعاج'},
  'creat_cat_chantiers':    {'fr': 'Chantiers',                      'en': 'Construction',           'es': 'Obras',                    'pt': 'Obras',                    'ar': 'الأشغال'},
};
