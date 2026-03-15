class AppTexts {
  final String language;

  AppTexts(this.language);

  bool get isEnglish => language == 'English';

  String get appName => 'MicroLearn+';

  String get home => isEnglish ? 'Home' : 'Inicio';
  String get learn => isEnglish ? 'Learn' : 'Aprender';
  String get progress => isEnglish ? 'Progress' : 'Progreso';
  String get profile => isEnglish ? 'Profile' : 'Perfil';
  String get settings => isEnglish ? 'Settings' : 'Configuración';

  String greetingByHour(int hour) {
    if (isEnglish) {
      if (hour < 12) return 'Good morning';
      if (hour < 18) return 'Good afternoon';
      return 'Good evening';
    } else {
      if (hour < 12) return 'Buenos días';
      if (hour < 18) return 'Buenas tardes';
      return 'Buenas noches';
    }
  }

  String get personalizedLessons => isEnglish
      ? 'Your lessons today were generated according to your interests and preferred level.'
      : 'Tus lecciones de hoy fueron generadas según tus intereses y tu nivel preferido.';

  String get continueLearning =>
      isEnglish ? 'Continue learning' : 'Continuar aprendiendo';

  String get savedForLater =>
      isEnglish ? 'Saved for later' : 'Guardadas para después';

  String get recommendedForYou =>
      isEnglish ? 'Recommended for you' : 'Recomendadas para ti';

  String get dailyGoal => isEnglish ? 'Daily goal' : 'Objetivo diario';

  String get complete3Lessons => isEnglish
      ? 'Complete 3 micro-lessons today'
      : 'Completa 3 micro-lecciones hoy';

  String basedOn(String interests, String level) => isEnglish
      ? 'Based on $interests and your $level level.'
      : 'Basadas en $interests y en tu nivel $level.';

  String get favorites => isEnglish ? 'Favorites' : 'Favoritos';

  String get level => isEnglish ? 'Level' : 'Nivel';
  String get xp => 'XP';

  String get open => isEnglish ? 'Open' : 'Abrir';
  String get continueText => isEnglish ? 'Continue' : 'Continuar';
  String get view => isEnglish ? 'View' : 'Ver';
  String get completed => isEnglish ? 'Completed' : 'Completada';
  String get inProgress => isEnglish ? 'In progress' : 'En progreso';
  String get pending => isEnglish ? 'Pending' : 'Pendiente';
  String get saved => isEnglish ? 'Saved' : 'Guardada';

  String get learnScreenTitle => isEnglish ? 'Learn' : 'Aprender';
  String get recommendedLessons => isEnglish
      ? 'Recommended lessons for you'
      : 'Lecciones recomendadas para ti';

  String todayLabel(String date) => isEnglish ? 'Today: $date' : 'Hoy: $date';

  String generatedFromInterests(String interests) => isEnglish
      ? 'Generated according to your interests: $interests'
      : 'Se generaron según tus intereses: $interests';

  String preferredLevel(String level) =>
      isEnglish ? 'Preferred level: $level' : 'Nivel preferido: $level';

  String savedCount(int count) =>
      isEnglish ? 'Saved: $count' : 'Guardadas: $count';

  String get searchLessons => isEnglish
      ? 'Search lessons by topic or title'
      : 'Buscar lecciones por tema o título';

  String get showOnlySaved =>
      isEnglish ? 'Show saved only' : 'Mostrar solo guardadas';

  String get showOnlySavedSubtitle => isEnglish
      ? 'Filter only your favorite lessons'
      : 'Filtra únicamente tus favoritas';

  String get filterByTopic =>
      isEnglish ? 'Filter by topic' : 'Filtrar por tema';

  String get filterByLevel =>
      isEnglish ? 'Filter by level' : 'Filtrar por nivel';

  String get lessonsOfDay =>
      isEnglish ? 'Lessons of the day' : 'Lecciones del día';

  String get noLessonsFound => isEnglish
      ? 'There are no lessons matching your search or filters.'
      : 'No hay lecciones que coincidan con tu búsqueda o filtros.';

  String get openLesson => isEnglish ? 'Open lesson' : 'Abrir lección';
  String get continueLesson =>
      isEnglish ? 'Continue lesson' : 'Continuar lección';
  String get lessonCompleted =>
      isEnglish ? 'Lesson completed' : 'Lección completada';

  String get viewDetail => isEnglish ? 'View detail' : 'Ver detalle';

  String get profileTitle => isEnglish ? 'Profile' : 'Perfil';
  String get editProfile => isEnglish ? 'Edit profile' : 'Editar perfil';
  String get personalInfo =>
      isEnglish ? 'Personal information' : 'Información personal';
  String get learningPreferences =>
      isEnglish ? 'Learning preferences' : 'Preferencias de aprendizaje';
  String get security => isEnglish ? 'Security' : 'Seguridad';
  String get helpSupport => isEnglish ? 'Help & support' : 'Ayuda y soporte';
  String get logout => isEnglish ? 'Log out' : 'Cerrar sesión';

  String get settingsTitle => isEnglish ? 'Settings' : 'Configuración';

  String get appPreferences =>
      isEnglish ? 'App preferences' : 'Preferencias de la app';

  String get appPreferencesSubtitle => isEnglish
      ? 'Here you can enable real notifications and change dark mode.'
      : 'Aquí puedes activar notificaciones reales y cambiar el modo oscuro.';

  String get general => isEnglish ? 'General' : 'General';
  String get notifications => isEnglish ? 'Notifications' : 'Notificaciones';
  String get darkMode => isEnglish ? 'Dark mode' : 'Modo oscuro';
  String get sendTestNotification =>
      isEnglish ? 'Send test notification' : 'Enviar notificación de prueba';

  String get preferencesLearningSubtitle => isEnglish
      ? 'Edit interests, level and daily time'
      : 'Editar intereses, nivel y tiempo diario';

  String get languageText => isEnglish ? 'Language' : 'Idioma';
  String get appVersion => isEnglish ? 'App version' : 'Versión de la app';
  String get project => isEnglish ? 'Project' : 'Proyecto';
  String get technologies => isEnglish ? 'Technologies' : 'Tecnologías';

  String get progressTitle => isEnglish ? 'Progress' : 'Progreso';
  String get generalProgress =>
      isEnglish ? 'Your general progress' : 'Tu progreso general';
  String get generalProgressSubtitle => isEnglish
      ? 'Keep completing micro-lessons to earn XP, level up and unlock achievements.'
      : 'Sigue completando micro-lecciones para ganar XP, subir de nivel y desbloquear logros.';

  String get streak => isEnglish ? 'Streak' : 'Racha';
  String get progressToNextLevel => isEnglish
      ? 'Progress to the next level'
      : 'Progreso hacia el siguiente nivel';

  String progressCompletedText(int percent, int remainingXp) => isEnglish
      ? '$percent% completed • $remainingXp XP to the next level'
      : '$percent% completado • $remainingXp XP para el siguiente nivel';

  String get learningSummary =>
      isEnglish ? 'Learning summary' : 'Resumen de aprendizaje';

  String get completedLessons =>
      isEnglish ? 'Completed lessons' : 'Lecciones completadas';

  String get planToday => isEnglish ? 'Today plan' : 'Plan de hoy';
  String get achievements => isEnglish ? 'Achievements' : 'Logros';

  String get unlockedAchievements =>
      isEnglish ? 'Unlocked achievements' : 'Logros desbloqueados';

  String get noAchievementsYet => isEnglish
      ? 'You have not unlocked achievements yet. Complete lessons to start.'
      : 'Todavía no has desbloqueado logros. Completa lecciones para empezar.';

  String get splashSubtitle => isEnglish
      ? 'Learn with dynamic micro-lessons'
      : 'Aprende con micro-lecciones dinámicas';

  String onboardingWelcome(String name) =>
      isEnglish ? 'Welcome, $name' : 'Bienvenido, $name';

  String get onboardingSubtitle => isEnglish
      ? 'Let’s personalize MicroLearn+ to recommend better lessons from day one.'
      : 'Vamos a personalizar MicroLearn+ para recomendarte mejores lecciones desde el primer día.';

  String get interestsQuestion => isEnglish
      ? '1. What topics interest you?'
      : '1. ¿Qué temas te interesan?';

  String get levelQuestion =>
      isEnglish ? '2. Which level do you prefer?' : '2. ¿Qué nivel prefieres?';

  String get goalQuestion => isEnglish
      ? '3. What is your main goal?'
      : '3. ¿Cuál es tu objetivo principal?';

  String get minutesQuestion => isEnglish
      ? '4. How much time do you want to learn per day?'
      : '4. ¿Cuánto tiempo quieres aprender al día?';

  String get savePreferencesContinue => isEnglish
      ? 'Save preferences and continue'
      : 'Guardar preferencias y continuar';

  String get personalizeLearning =>
      isEnglish ? 'Personalize your learning' : 'Personaliza tu aprendizaje';

  String get personalizeLearningSubtitle => isEnglish
      ? 'Change your favorite topics, level, goal and daily time.'
      : 'Cambia tus temas favoritos, nivel, objetivo y tiempo diario.';

  String get interestTopics =>
      isEnglish ? 'Topics of interest' : 'Temas de interés';

  String get preferredLevelTitle =>
      isEnglish ? 'Preferred level' : 'Nivel preferido';

  String get mainGoal => isEnglish ? 'Main goal' : 'Objetivo principal';

  String get dailyTime => isEnglish ? 'Daily time' : 'Tiempo diario';

  String get savePreferences =>
      isEnglish ? 'Save preferences' : 'Guardar preferencias';

  String get editBasicInfo =>
      isEnglish ? 'Edit your basic information' : 'Edita tu información básica';

  String get editBasicInfoSubtitle => isEnglish
      ? 'You can change your name and email.'
      : 'Puedes cambiar tu nombre y correo electrónico.';

  String get fullName => isEnglish ? 'Full name' : 'Nombre completo';
  String get email => isEnglish ? 'Email' : 'Correo electrónico';
  String get saveChanges => isEnglish ? 'Save changes' : 'Guardar cambios';

  String get miniQuiz => isEnglish ? 'Mini quiz' : 'Mini reto';
  String get lessonDetail => isEnglish ? 'Lesson Detail' : 'Detalle de lección';
  String get lessonNotFound =>
      isEnglish ? 'Lesson not found' : 'Lección no encontrada';
  String get lessonContent => isEnglish ? 'Content' : 'Contenido';
  String get startQuiz => isEnglish ? 'Start quiz' : 'Comenzar quiz';

  String get miniQuizInstruction => isEnglish
      ? 'You must pass this mini challenge to complete the lesson.'
      : 'Debes aprobar este mini reto para completar la lección.';

  String questionLabel(int number) =>
      isEnglish ? 'Question $number' : 'Pregunta $number';

  String get submitAnswers =>
      isEnglish ? 'Submit answers' : 'Enviar respuestas';

  String get quizNotFound =>
      isEnglish ? 'Quiz not found' : 'Quiz no encontrado';

  String get challengePassed =>
      isEnglish ? 'Challenge passed!' : '¡Reto aprobado!';

  String get challengeNotPassed =>
      isEnglish ? 'Challenge not passed' : 'Reto no aprobado';

  String challengePassedMessage(int score, int total, int xp) => isEnglish
      ? 'You got $score/$total correct answers.\n\nThe lesson was completed and you earned +$xp XP.'
      : 'Obtuviste $score/$total respuestas correctas.\n\nLa lección fue completada y ganaste +$xp XP.';

  String challengeFailedMessage(int score, int total) => isEnglish
      ? 'You got $score/$total correct answers.\n\nYou need at least 2 correct answers to complete the lesson.'
      : 'Obtuviste $score/$total respuestas correctas.\n\nNecesitas al menos 2 correctas para completar la lección.';

  String get retry => isEnglish ? 'Retry' : 'Reintentar';

  String get answerAllQuestions => isEnglish
      ? 'Answer all questions before continuing'
      : 'Responde todas las preguntas antes de continuar';

  String get lessonAlreadyCompletedToday => isEnglish
      ? 'This lesson was already completed today'
      : 'Esta lección ya fue completada hoy';

  String estimatedDurationLabel(String duration) => isEnglish
      ? 'Estimated duration: $duration'
      : 'Duración estimada: $duration';

  String get lessonDurationHelp => isEnglish
      ? 'The duration is estimated and includes reading, visual resources, and the final mini challenge.'
      : 'La duración es estimada e incluye lectura, recursos visuales y mini reto final.';

  String get miniVideo => isEnglish ? 'Mini video' : 'Mini video';

  String get illustrations => isEnglish ? 'Illustrations' : 'Ilustraciones';

  String get noIllustrations => isEnglish
      ? 'No illustrations available'
      : 'No hay ilustraciones disponibles';

  String get requiredMiniChallenge =>
      isEnglish ? 'Required mini challenge' : 'Mini reto obligatorio';

  String get requiredMiniChallengeDescription => isEnglish
      ? 'To complete this micro-lesson you must pass a mini quiz.'
      : 'Para completar esta micro-lección debes aprobar un mini examen.';

  String quizRequirements(int questionCount) => isEnglish
      ? '• $questionCount questions\n• You need at least 2 correct answers\n• You only earn XP and complete the lesson if you pass'
      : '• $questionCount preguntas\n• Necesitas al menos 2 correctas\n• Solo al aprobar ganas XP y completas la lección';

  String get lessonCompletedToday =>
      isEnglish ? 'Lesson completed today' : 'Lección completada hoy';

  String get continueMiniChallenge =>
      isEnglish ? 'Continue mini challenge' : 'Continuar mini reto';

  String get solveMiniChallenge =>
      isEnglish ? 'Solve mini challenge' : 'Resolver mini reto';
}
