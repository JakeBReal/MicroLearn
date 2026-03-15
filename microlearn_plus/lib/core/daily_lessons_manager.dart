import 'package:flutter/material.dart';
import 'user_manager.dart';

class QuizQuestion {
  final String questionEs;
  final String questionEn;
  final List<String> optionsEs;
  final List<String> optionsEn;
  final int correctIndex;
  final String explanationEs;
  final String explanationEn;

  const QuizQuestion({
    required this.questionEs,
    required this.questionEn,
    required this.optionsEs,
    required this.optionsEn,
    required this.correctIndex,
    required this.explanationEs,
    required this.explanationEn,
  });

  String question(bool isEnglish) => isEnglish ? questionEn : questionEs;

  List<String> options(bool isEnglish) => isEnglish ? optionsEn : optionsEs;

  String explanation(bool isEnglish) =>
      isEnglish ? explanationEn : explanationEs;
}

class LocalizedQuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const LocalizedQuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class DailyLesson {
  final String id;
  final String titleEs;
  final String titleEn;
  final String descriptionEs;
  final String descriptionEn;
  final String categoryEs;
  final String categoryEn;
  final String difficultyEs;
  final String difficultyEn;
  final String estimatedDurationEs;
  final String estimatedDurationEn;
  final int xp;
  final IconData icon;
  final String contentEs;
  final String contentEn;
  final String videoTitleEs;
  final String videoTitleEn;
  final String videoDurationEs;
  final String videoDurationEn;
  final String videoSummaryEs;
  final String videoSummaryEn;
  final String videoThumbnailUrl;
  final List<String> imageUrls;
  final List<String> tags;
  final List<QuizQuestion> quizQuestions;
  final bool completed;
  final bool started;

  const DailyLesson({
    required this.id,
    required this.titleEs,
    required this.titleEn,
    required this.descriptionEs,
    required this.descriptionEn,
    required this.categoryEs,
    required this.categoryEn,
    required this.difficultyEs,
    required this.difficultyEn,
    required this.estimatedDurationEs,
    required this.estimatedDurationEn,
    required this.xp,
    required this.icon,
    required this.contentEs,
    required this.contentEn,
    required this.videoTitleEs,
    required this.videoTitleEn,
    required this.videoDurationEs,
    required this.videoDurationEn,
    required this.videoSummaryEs,
    required this.videoSummaryEn,
    required this.videoThumbnailUrl,
    required this.imageUrls,
    required this.tags,
    required this.quizQuestions,
    this.completed = false,
    this.started = false,
  });

  DailyLesson copyWith({bool? completed, bool? started}) {
    return DailyLesson(
      id: id,
      titleEs: titleEs,
      titleEn: titleEn,
      descriptionEs: descriptionEs,
      descriptionEn: descriptionEn,
      categoryEs: categoryEs,
      categoryEn: categoryEn,
      difficultyEs: difficultyEs,
      difficultyEn: difficultyEn,
      estimatedDurationEs: estimatedDurationEs,
      estimatedDurationEn: estimatedDurationEn,
      xp: xp,
      icon: icon,
      contentEs: contentEs,
      contentEn: contentEn,
      videoTitleEs: videoTitleEs,
      videoTitleEn: videoTitleEn,
      videoDurationEs: videoDurationEs,
      videoDurationEn: videoDurationEn,
      videoSummaryEs: videoSummaryEs,
      videoSummaryEn: videoSummaryEn,
      videoThumbnailUrl: videoThumbnailUrl,
      imageUrls: imageUrls,
      tags: tags,
      quizQuestions: quizQuestions,
      completed: completed ?? this.completed,
      started: started ?? this.started,
    );
  }
}

class DailyLessonsManager extends ChangeNotifier {
  final int dailyGoal = 3;

  final List<DailyLesson> _lessons = [
    DailyLesson(
      id: 'flutter_intro',
      titleEs: 'Introducción a Flutter',
      titleEn: 'Introduction to Flutter',
      descriptionEs: 'Aprende qué es Flutter y para qué sirve.',
      descriptionEn: 'Learn what Flutter is and what it is used for.',
      categoryEs: 'Programación',
      categoryEn: 'Programming',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '8 min',
      estimatedDurationEn: '8 min',
      xp: 20,
      icon: Icons.phone_android,
      contentEs:
          'Flutter es un framework de Google que permite crear aplicaciones móviles, web y de escritorio con una sola base de código. Usa Dart y se enfoca en interfaces rápidas y bonitas.',
      contentEn:
          'Flutter is a Google framework that allows you to build mobile, web, and desktop apps from a single codebase. It uses Dart and focuses on fast, beautiful interfaces.',
      videoTitleEs: 'Flutter explicado',
      videoTitleEn: 'Flutter explained',
      videoDurationEs: '45 s',
      videoDurationEn: '45 s',
      videoSummaryEs: 'Concepto básico de Flutter.',
      videoSummaryEn: 'Basic Flutter concept.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1516321318423-f06f85e504b3?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1515879218367-8466d910aaa4?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['programación', 'flutter', 'mobile', 'app'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Qué es Flutter?',
          questionEn: 'What is Flutter?',
          optionsEs: ['Framework', 'Sistema operativo', 'Base de datos'],
          optionsEn: ['Framework', 'Operating system', 'Database'],
          correctIndex: 0,
          explanationEs: 'Flutter es un framework.',
          explanationEn: 'Flutter is a framework.',
        ),
        QuizQuestion(
          questionEs: '¿Qué lenguaje usa Flutter principalmente?',
          questionEn: 'Which language does Flutter mainly use?',
          optionsEs: ['Java', 'Dart', 'C#'],
          optionsEn: ['Java', 'Dart', 'C#'],
          correctIndex: 1,
          explanationEs: 'Flutter trabaja principalmente con Dart.',
          explanationEn: 'Flutter mainly works with Dart.',
        ),
        QuizQuestion(
          questionEs: 'Flutter permite crear apps para:',
          questionEn: 'Flutter allows building apps for:',
          optionsEs: ['Solo Android', 'Solo iPhone', 'Móvil, web y escritorio'],
          optionsEn: ['Only Android', 'Only iPhone', 'Mobile, web and desktop'],
          correctIndex: 2,
          explanationEs:
              'Flutter permite desarrollar para móvil, web y escritorio.',
          explanationEn:
              'Flutter allows development for mobile, web, and desktop.',
        ),
      ],
    ),
    DailyLesson(
      id: 'dart_basics',
      titleEs: 'Fundamentos de Dart',
      titleEn: 'Dart Basics',
      descriptionEs: 'Conoce las bases del lenguaje Dart.',
      descriptionEn: 'Learn the basics of the Dart language.',
      categoryEs: 'Programación',
      categoryEn: 'Programming',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '9 min',
      estimatedDurationEn: '9 min',
      xp: 20,
      icon: Icons.code,
      contentEs:
          'Dart es el lenguaje principal de Flutter. Tiene variables, funciones, clases, listas, mapas y soporte orientado a objetos.',
      contentEn:
          'Dart is Flutter’s main language. It has variables, functions, classes, lists, maps, and object-oriented support.',
      videoTitleEs: 'Dart en 1 minuto',
      videoTitleEn: 'Dart in 1 minute',
      videoDurationEs: '1 min',
      videoDurationEn: '1 min',
      videoSummaryEs: 'Variables y funciones básicas.',
      videoSummaryEn: 'Basic variables and functions.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1517180102446-f3ece451e9d8?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1526379095098-d400fd0bf935?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['programación', 'dart', 'flutter'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Qué lenguaje usa Flutter principalmente?',
          questionEn: 'Which language does Flutter mainly use?',
          optionsEs: ['Java', 'Dart', 'Python'],
          optionsEn: ['Java', 'Dart', 'Python'],
          correctIndex: 1,
          explanationEs: 'Flutter usa Dart.',
          explanationEn: 'Flutter uses Dart.',
        ),
        QuizQuestion(
          questionEs: 'Dart soporta programación:',
          questionEn: 'Dart supports:',
          optionsEs: ['Orientada a objetos', 'Solo ensamblador', 'Solo SQL'],
          optionsEn: [
            'Object-oriented programming',
            'Only assembly',
            'Only SQL',
          ],
          correctIndex: 0,
          explanationEs: 'Dart soporta programación orientada a objetos.',
          explanationEn: 'Dart supports object-oriented programming.',
        ),
        QuizQuestion(
          questionEs: 'Dart incluye estructuras como:',
          questionEn: 'Dart includes structures like:',
          optionsEs: ['Listas y mapas', 'Solo tablas', 'Solo imágenes'],
          optionsEn: ['Lists and maps', 'Only tables', 'Only images'],
          correctIndex: 0,
          explanationEs:
              'Dart incluye listas y mapas, entre otras estructuras.',
          explanationEn:
              'Dart includes lists and maps, among other structures.',
        ),
      ],
    ),
    DailyLesson(
      id: 'python_intro',
      titleEs: 'Introducción a Python',
      titleEn: 'Introduction to Python',
      descriptionEs: 'Conoce uno de los lenguajes más populares.',
      descriptionEn: 'Learn about one of the most popular languages.',
      categoryEs: 'Programación',
      categoryEn: 'Programming',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '7 min',
      estimatedDurationEn: '7 min',
      xp: 20,
      icon: Icons.terminal,
      contentEs:
          'Python es un lenguaje fácil de leer y muy usado en automatización, ciencia de datos, web, IA y scripts.',
      contentEn:
          'Python is an easy-to-read language widely used in automation, data science, web development, AI, and scripting.',
      videoTitleEs: 'Python básico',
      videoTitleEn: 'Basic Python',
      videoDurationEs: '50 s',
      videoDurationEn: '50 s',
      videoSummaryEs: 'Qué es y por qué aprenderlo.',
      videoSummaryEn: 'What it is and why learn it.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1526379879527-8559ecfcaec0?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1516259762381-22954d7d3ad2?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1516116216624-53e697fedbea?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1517430816045-df4b7de11d1d?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['programación', 'python', 'backend'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Python es conocido por ser?',
          questionEn: 'Python is known for being?',
          optionsEs: ['Difícil de leer', 'Fácil de leer', 'Solo para móviles'],
          optionsEn: ['Hard to read', 'Easy to read', 'Only for mobile'],
          correctIndex: 1,
          explanationEs: 'Python se destaca por su sintaxis clara.',
          explanationEn: 'Python stands out for its clear syntax.',
        ),
        QuizQuestion(
          questionEs: 'Python se usa mucho en:',
          questionEn: 'Python is widely used in:',
          optionsEs: ['IA y automatización', 'Solo pintura', 'Solo música'],
          optionsEn: ['AI and automation', 'Only painting', 'Only music'],
          correctIndex: 0,
          explanationEs: 'Python se usa mucho en IA, automatización y más.',
          explanationEn: 'Python is widely used in AI, automation, and more.',
        ),
        QuizQuestion(
          questionEs: 'Python es un lenguaje:',
          questionEn: 'Python is a language that is:',
          optionsEs: ['Popular', 'Obsoleto', 'Solo visual'],
          optionsEn: ['Popular', 'Obsolete', 'Only visual'],
          correctIndex: 0,
          explanationEs: 'Python es uno de los lenguajes más populares.',
          explanationEn: 'Python is one of the most popular languages.',
        ),
      ],
    ),
    DailyLesson(
      id: 'web_html_css',
      titleEs: 'HTML y CSS desde cero',
      titleEn: 'HTML and CSS from Scratch',
      descriptionEs: 'Aprende la base de las páginas web.',
      descriptionEn: 'Learn the foundation of web pages.',
      categoryEs: 'Programación',
      categoryEn: 'Programming',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '10 min',
      estimatedDurationEn: '10 min',
      xp: 25,
      icon: Icons.web,
      contentEs:
          'HTML estructura el contenido de una página y CSS se encarga del estilo, colores, espacios, tamaños y diseño visual.',
      contentEn:
          'HTML structures the content of a page, and CSS handles style, colors, spacing, sizes, and visual design.',
      videoTitleEs: 'HTML y CSS rápido',
      videoTitleEn: 'Quick HTML and CSS',
      videoDurationEs: '55 s',
      videoDurationEn: '55 s',
      videoSummaryEs: 'Estructura y estilo web.',
      videoSummaryEn: 'Web structure and styling.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1461749280684-dccba630e2f6?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1507721999472-8ed4421c4af2?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1547658719-da2b51169166?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['programación', 'web', 'html', 'css'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Qué hace CSS?',
          questionEn: 'What does CSS do?',
          optionsEs: ['Diseña estilos', 'Guarda datos', 'Ejecuta hardware'],
          optionsEn: ['Styles design', 'Stores data', 'Runs hardware'],
          correctIndex: 0,
          explanationEs: 'CSS define la apariencia visual.',
          explanationEn: 'CSS defines the visual appearance.',
        ),
        QuizQuestion(
          questionEs: 'HTML se usa para:',
          questionEn: 'HTML is used to:',
          optionsEs: ['Estructurar contenido', 'Editar fotos', 'Grabar audio'],
          optionsEn: ['Structure content', 'Edit photos', 'Record audio'],
          correctIndex: 0,
          explanationEs: 'HTML organiza el contenido de una página web.',
          explanationEn: 'HTML organizes the content of a web page.',
        ),
        QuizQuestion(
          questionEs: 'CSS controla:',
          questionEn: 'CSS controls:',
          optionsEs: ['Colores y diseño', 'Base de datos', 'Contraseñas'],
          optionsEn: ['Colors and design', 'Database', 'Passwords'],
          correctIndex: 0,
          explanationEs: 'CSS controla colores, espacios y diseño visual.',
          explanationEn: 'CSS controls colors, spacing, and visual design.',
        ),
      ],
    ),
    DailyLesson(
      id: 'ai_intro',
      titleEs: 'Introducción a la Inteligencia Artificial',
      titleEn: 'Introduction to Artificial Intelligence',
      descriptionEs: 'Descubre qué es la IA y cómo se usa hoy.',
      descriptionEn: 'Discover what AI is and how it is used today.',
      categoryEs: 'IA',
      categoryEn: 'AI',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '8 min',
      estimatedDurationEn: '8 min',
      xp: 22,
      icon: Icons.smart_toy,
      contentEs:
          'La inteligencia artificial busca que las máquinas realicen tareas que normalmente requieren inteligencia humana, como reconocer patrones, responder preguntas o tomar decisiones.',
      contentEn:
          'Artificial intelligence aims to make machines perform tasks that normally require human intelligence, such as recognizing patterns, answering questions, or making decisions.',
      videoTitleEs: 'IA en simple',
      videoTitleEn: 'AI made simple',
      videoDurationEs: '48 s',
      videoDurationEn: '48 s',
      videoSummaryEs: 'Definición y ejemplos de IA.',
      videoSummaryEn: 'Definition and examples of AI.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1677442135703-1787eea5ce01?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1535378917042-10a22c95931a?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1620712943543-bcc4688e7485?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['ia', 'ai', 'machine learning'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Qué busca la IA?',
          questionEn: 'What does AI aim to do?',
          optionsEs: [
            'Pintar paredes',
            'Hacer tareas que requieren inteligencia humana',
            'Solo guardar archivos',
          ],
          optionsEn: [
            'Paint walls',
            'Perform tasks requiring human intelligence',
            'Only store files',
          ],
          correctIndex: 1,
          explanationEs: 'Ese es el objetivo general de la IA.',
          explanationEn: 'That is the general goal of AI.',
        ),
        QuizQuestion(
          questionEs: 'La IA puede ayudar a:',
          questionEn: 'AI can help with:',
          optionsEs: ['Reconocer patrones', 'Solo lavar ropa', 'Solo cocinar'],
          optionsEn: ['Recognize patterns', 'Only wash clothes', 'Only cook'],
          correctIndex: 0,
          explanationEs: 'Una función clave de la IA es reconocer patrones.',
          explanationEn: 'A key function of AI is recognizing patterns.',
        ),
        QuizQuestion(
          questionEs: 'La IA se usa hoy para:',
          questionEn: 'AI is used today to:',
          optionsEs: [
            'Responder preguntas',
            'Solo hacer dibujos a mano',
            'Solo leer papel',
          ],
          optionsEn: [
            'Answer questions',
            'Only draw by hand',
            'Only read paper',
          ],
          correctIndex: 0,
          explanationEs: 'La IA se usa en tareas como responder preguntas.',
          explanationEn: 'AI is used in tasks such as answering questions.',
        ),
      ],
    ),
    DailyLesson(
      id: 'machine_learning',
      titleEs: 'Machine Learning básico',
      titleEn: 'Basic Machine Learning',
      descriptionEs: 'Aprende cómo una máquina puede aprender de datos.',
      descriptionEn: 'Learn how a machine can learn from data.',
      categoryEs: 'IA',
      categoryEn: 'AI',
      difficultyEs: 'Intermedio',
      difficultyEn: 'Intermediate',
      estimatedDurationEs: '11 min',
      estimatedDurationEn: '11 min',
      xp: 28,
      icon: Icons.insights,
      contentEs:
          'Machine Learning es una rama de la IA en la que los sistemas aprenden patrones a partir de datos para hacer predicciones o clasificaciones.',
      contentEn:
          'Machine Learning is a branch of AI in which systems learn patterns from data to make predictions or classifications.',
      videoTitleEs: 'ML básico',
      videoTitleEn: 'Basic ML',
      videoDurationEs: '1 min',
      videoDurationEn: '1 min',
      videoSummaryEs: 'Modelos, datos y predicción.',
      videoSummaryEn: 'Models, data, and prediction.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1527474305487-b87b222841cc?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1555949963-aa79dcee981c?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1516321497487-e288fb19713f?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['ia', 'machine learning', 'datos'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'Machine Learning aprende a partir de:',
          questionEn: 'Machine Learning learns from:',
          optionsEs: ['Datos', 'Cables', 'Baterías'],
          optionsEn: ['Data', 'Cables', 'Batteries'],
          correctIndex: 0,
          explanationEs: 'Los modelos aprenden de datos.',
          explanationEn: 'Models learn from data.',
        ),
        QuizQuestion(
          questionEs: 'Machine Learning es una rama de:',
          questionEn: 'Machine Learning is a branch of:',
          optionsEs: ['La IA', 'La música', 'La fotografía'],
          optionsEn: ['AI', 'Music', 'Photography'],
          correctIndex: 0,
          explanationEs: 'Machine Learning es una rama de la IA.',
          explanationEn: 'Machine Learning is a branch of AI.',
        ),
        QuizQuestion(
          questionEs: 'Machine Learning sirve para:',
          questionEn: 'Machine Learning is used to:',
          optionsEs: [
            'Predecir o clasificar',
            'Solo imprimir',
            'Solo iluminar',
          ],
          optionsEn: ['Predict or classify', 'Only print', 'Only light up'],
          correctIndex: 0,
          explanationEs: 'Se usa para predicción y clasificación.',
          explanationEn: 'It is used for prediction and classification.',
        ),
      ],
    ),
    DailyLesson(
      id: 'prompt_engineering',
      titleEs: 'Prompt engineering',
      titleEn: 'Prompt Engineering',
      descriptionEs: 'Aprende a dar mejores instrucciones a la IA.',
      descriptionEn: 'Learn how to give better instructions to AI.',
      categoryEs: 'IA',
      categoryEn: 'AI',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '6 min',
      estimatedDurationEn: '6 min',
      xp: 18,
      icon: Icons.chat,
      contentEs:
          'Prompt engineering consiste en redactar instrucciones claras y específicas para obtener mejores respuestas de modelos de IA.',
      contentEn:
          'Prompt engineering is the practice of writing clear and specific instructions to get better responses from AI models.',
      videoTitleEs: 'Prompts efectivos',
      videoTitleEn: 'Effective prompts',
      videoDurationEs: '42 s',
      videoDurationEn: '42 s',
      videoSummaryEs: 'Cómo pedir mejor a una IA.',
      videoSummaryEn: 'How to ask an AI better.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1516321165247-4aa89a48be28?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1516321310764-8d4f6f5d8b2e?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['ia', 'prompt', 'productividad'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'Un buen prompt debe ser:',
          questionEn: 'A good prompt should be:',
          optionsEs: ['Vago', 'Claro y específico', 'Muy corto siempre'],
          optionsEn: ['Vague', 'Clear and specific', 'Always very short'],
          correctIndex: 1,
          explanationEs: 'La claridad mejora la respuesta.',
          explanationEn: 'Clarity improves the response.',
        ),
        QuizQuestion(
          questionEs: 'Prompt engineering ayuda a obtener:',
          questionEn: 'Prompt engineering helps you get:',
          optionsEs: ['Mejores respuestas', 'Menos claridad', 'Más errores'],
          optionsEn: ['Better responses', 'Less clarity', 'More errors'],
          correctIndex: 0,
          explanationEs: 'Un mejor prompt suele dar mejores respuestas.',
          explanationEn: 'A better prompt usually gives better responses.',
        ),
        QuizQuestion(
          questionEs: 'La clave de un buen prompt es:',
          questionEn: 'The key to a good prompt is:',
          optionsEs: ['Claridad', 'Confusión', 'Silencio'],
          optionsEn: ['Clarity', 'Confusion', 'Silence'],
          correctIndex: 0,
          explanationEs: 'La claridad es la base de un buen prompt.',
          explanationEn: 'Clarity is the foundation of a good prompt.',
        ),
      ],
    ),
    DailyLesson(
      id: 'startup_basics',
      titleEs: 'Qué es una startup',
      titleEn: 'What is a Startup',
      descriptionEs: 'Comprende qué hace diferente a una startup.',
      descriptionEn: 'Understand what makes a startup different.',
      categoryEs: 'Negocios',
      categoryEn: 'Business',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '7 min',
      estimatedDurationEn: '7 min',
      xp: 20,
      icon: Icons.rocket_launch,
      contentEs:
          'Una startup es una empresa en etapa temprana, enfocada en crecer rápido, validar una idea y encontrar un modelo de negocio escalable.',
      contentEn:
          'A startup is an early-stage company focused on fast growth, validating an idea, and finding a scalable business model.',
      videoTitleEs: 'Startup en simple',
      videoTitleEn: 'Startup made simple',
      videoDurationEs: '50 s',
      videoDurationEn: '50 s',
      videoSummaryEs: 'Idea, validación y crecimiento.',
      videoSummaryEn: 'Idea, validation, and growth.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1521737604893-d14cc237f11d?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1516321497487-e288fb19713f?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['negocios', 'startup', 'emprendimiento'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'Una startup busca normalmente:',
          questionEn: 'A startup usually seeks:',
          optionsEs: ['Crecer rápido', 'No cambiar nunca', 'Vender solo local'],
          optionsEn: ['Grow fast', 'Never change', 'Sell only locally'],
          correctIndex: 0,
          explanationEs: 'El crecimiento acelerado es parte clave.',
          explanationEn: 'Fast growth is a key part.',
        ),
        QuizQuestion(
          questionEs: 'Una startup está en una etapa:',
          questionEn: 'A startup is in an:',
          optionsEs: ['Temprana', 'Final cerrada', 'Histórica'],
          optionsEn: ['Early stage', 'Closed final stage', 'Historical stage'],
          correctIndex: 0,
          explanationEs: 'Una startup normalmente está en etapa temprana.',
          explanationEn: 'A startup is usually in an early stage.',
        ),
        QuizQuestion(
          questionEs: 'Una startup busca un modelo de negocio:',
          questionEn: 'A startup looks for a business model that is:',
          optionsEs: ['Escalable', 'Invisible', 'Antiguo'],
          optionsEn: ['Scalable', 'Invisible', 'Old'],
          correctIndex: 0,
          explanationEs: 'La escalabilidad es muy importante en una startup.',
          explanationEn: 'Scalability is very important in a startup.',
        ),
      ],
    ),
    DailyLesson(
      id: 'marketing_digital',
      titleEs: 'Marketing digital',
      titleEn: 'Digital Marketing',
      descriptionEs: 'Conoce las bases del marketing online.',
      descriptionEn: 'Learn the basics of online marketing.',
      categoryEs: 'Negocios',
      categoryEn: 'Business',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '9 min',
      estimatedDurationEn: '9 min',
      xp: 22,
      icon: Icons.campaign,
      contentEs:
          'El marketing digital usa canales como redes sociales, buscadores, email y contenido para atraer clientes y generar ventas.',
      contentEn:
          'Digital marketing uses channels such as social media, search engines, email, and content to attract customers and generate sales.',
      videoTitleEs: 'Marketing online básico',
      videoTitleEn: 'Basic online marketing',
      videoDurationEs: '58 s',
      videoDurationEn: '58 s',
      videoSummaryEs: 'Redes, email y buscadores.',
      videoSummaryEn: 'Social media, email, and search.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1432888622747-4eb9a8efeb07?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1533750349088-cd871a92f312?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['negocios', 'marketing', 'ventas'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Cuál es un canal de marketing digital?',
          questionEn: 'Which is a digital marketing channel?',
          optionsEs: ['Redes sociales', 'Ladrillos', 'Tornillos'],
          optionsEn: ['Social media', 'Bricks', 'Screws'],
          correctIndex: 0,
          explanationEs: 'Las redes sociales son un canal digital.',
          explanationEn: 'Social media is a digital channel.',
        ),
        QuizQuestion(
          questionEs: 'El marketing digital ayuda a:',
          questionEn: 'Digital marketing helps to:',
          optionsEs: ['Atraer clientes', 'Apagar motores', 'Lavar carros'],
          optionsEn: ['Attract customers', 'Turn off engines', 'Wash cars'],
          correctIndex: 0,
          explanationEs: 'Ayuda a atraer clientes y generar ventas.',
          explanationEn: 'It helps attract customers and generate sales.',
        ),
        QuizQuestion(
          questionEs: 'Un canal digital puede ser:',
          questionEn: 'A digital channel can be:',
          optionsEs: ['Email', 'Cemento', 'Martillo'],
          optionsEn: ['Email', 'Cement', 'Hammer'],
          correctIndex: 0,
          explanationEs: 'El email es un canal de marketing digital.',
          explanationEn: 'Email is a digital marketing channel.',
        ),
      ],
    ),
    DailyLesson(
      id: 'finance_basics',
      titleEs: 'Finanzas personales',
      titleEn: 'Personal Finance Basics',
      descriptionEs: 'Aprende a manejar mejor tu dinero.',
      descriptionEn: 'Learn to manage your money better.',
      categoryEs: 'Finanzas',
      categoryEn: 'Finance',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '8 min',
      estimatedDurationEn: '8 min',
      xp: 21,
      icon: Icons.attach_money,
      contentEs:
          'Las finanzas personales incluyen presupuesto, ahorro, control de gastos, metas y decisiones inteligentes sobre el dinero.',
      contentEn:
          'Personal finance includes budgeting, saving, expense tracking, goals, and smart money decisions.',
      videoTitleEs: 'Dinero básico',
      videoTitleEn: 'Money basics',
      videoDurationEs: '47 s',
      videoDurationEn: '47 s',
      videoSummaryEs: 'Ahorro y presupuesto.',
      videoSummaryEn: 'Saving and budgeting.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1520607162513-77705c0f0d4a?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1554224155-6726b3ff858f?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1579621970795-87facc2f976d?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1556740749-887f6717d7e4?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['finanzas', 'dinero', 'ahorro'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Qué ayuda a controlar gastos?',
          questionEn: 'What helps control expenses?',
          optionsEs: ['Presupuesto', 'Desorden', 'Improvisación'],
          optionsEn: ['Budget', 'Chaos', 'Improvisation'],
          correctIndex: 0,
          explanationEs: 'Un presupuesto ayuda a controlar mejor el dinero.',
          explanationEn: 'A budget helps you control money better.',
        ),
        QuizQuestion(
          questionEs: 'Las finanzas personales incluyen:',
          questionEn: 'Personal finance includes:',
          optionsEs: ['Ahorro', 'Solo dibujos', 'Solo deportes'],
          optionsEn: ['Saving', 'Only drawings', 'Only sports'],
          correctIndex: 0,
          explanationEs:
              'El ahorro es parte importante de las finanzas personales.',
          explanationEn: 'Saving is an important part of personal finance.',
        ),
        QuizQuestion(
          questionEs: 'Una buena decisión financiera es:',
          questionEn: 'A good financial decision is:',
          optionsEs: [
            'Tener metas',
            'Gastar sin control',
            'Ignorar el presupuesto',
          ],
          optionsEn: [
            'Set goals',
            'Spend without control',
            'Ignore the budget',
          ],
          correctIndex: 0,
          explanationEs: 'Tener metas mejora la gestión del dinero.',
          explanationEn: 'Setting goals improves money management.',
        ),
      ],
    ),
    DailyLesson(
      id: 'ui_basics',
      titleEs: 'Fundamentos de UI',
      titleEn: 'UI Fundamentals',
      descriptionEs: 'Aprende qué es una interfaz visual efectiva.',
      descriptionEn: 'Learn what an effective visual interface is.',
      categoryEs: 'Diseño',
      categoryEn: 'Design',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '8 min',
      estimatedDurationEn: '8 min',
      xp: 20,
      icon: Icons.design_services,
      contentEs:
          'UI significa User Interface. Se enfoca en colores, tipografía, botones, jerarquía visual y consistencia.',
      contentEn:
          'UI means User Interface. It focuses on colors, typography, buttons, visual hierarchy, and consistency.',
      videoTitleEs: 'UI explicado',
      videoTitleEn: 'UI explained',
      videoDurationEs: '44 s',
      videoDurationEn: '44 s',
      videoSummaryEs: 'Interfaz visual y claridad.',
      videoSummaryEn: 'Visual interface and clarity.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1545239351-1141bd82e8a6?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1522542550221-31fd19575a2d?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1559028012-481c04fa702d?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['diseño', 'ui', 'ux'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'UI significa:',
          questionEn: 'UI stands for:',
          optionsEs: ['User Interface', 'Ultra Internet', 'User Input only'],
          optionsEn: ['User Interface', 'Ultra Internet', 'User Input only'],
          correctIndex: 0,
          explanationEs: 'UI significa User Interface.',
          explanationEn: 'UI stands for User Interface.',
        ),
        QuizQuestion(
          questionEs: 'UI se enfoca en:',
          questionEn: 'UI focuses on:',
          optionsEs: ['Jerarquía visual', 'Solo sonido', 'Solo motores'],
          optionsEn: ['Visual hierarchy', 'Only sound', 'Only engines'],
          correctIndex: 0,
          explanationEs: 'La jerarquía visual es parte de UI.',
          explanationEn: 'Visual hierarchy is part of UI.',
        ),
        QuizQuestion(
          questionEs: 'UI también incluye:',
          questionEn: 'UI also includes:',
          optionsEs: ['Tipografía', 'Gasolina', 'Baterías'],
          optionsEn: ['Typography', 'Gasoline', 'Batteries'],
          correctIndex: 0,
          explanationEs: 'La tipografía es parte clave del diseño de interfaz.',
          explanationEn: 'Typography is a key part of interface design.',
        ),
      ],
    ),
    DailyLesson(
      id: 'ux_basics',
      titleEs: 'Fundamentos de UX',
      titleEn: 'UX Fundamentals',
      descriptionEs: 'Descubre cómo mejorar la experiencia del usuario.',
      descriptionEn: 'Discover how to improve user experience.',
      categoryEs: 'Diseño',
      categoryEn: 'Design',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '8 min',
      estimatedDurationEn: '8 min',
      xp: 20,
      icon: Icons.psychology,
      contentEs:
          'UX significa User Experience. Se enfoca en facilidad de uso, claridad, flujo, satisfacción y solución real del problema del usuario.',
      contentEn:
          'UX means User Experience. It focuses on usability, clarity, flow, satisfaction, and solving the user’s real problem.',
      videoTitleEs: 'UX en simple',
      videoTitleEn: 'UX made simple',
      videoDurationEs: '46 s',
      videoDurationEn: '46 s',
      videoSummaryEs: 'Experiencia y facilidad de uso.',
      videoSummaryEn: 'Experience and ease of use.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1522542550221-31fd19575a2d?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1499951360447-b19be8fe80f5?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['diseño', 'ux', 'producto'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'UX se enfoca en:',
          questionEn: 'UX focuses on:',
          optionsEs: ['Experiencia del usuario', 'Solo colores', 'Solo logos'],
          optionsEn: ['User experience', 'Only colors', 'Only logos'],
          correctIndex: 0,
          explanationEs: 'UX trata sobre la experiencia total.',
          explanationEn: 'UX is about the overall experience.',
        ),
        QuizQuestion(
          questionEs: 'UX busca mejorar:',
          questionEn: 'UX seeks to improve:',
          optionsEs: [
            'Facilidad de uso',
            'Peso del celular',
            'Volumen del carro',
          ],
          optionsEn: ['Ease of use', 'Phone weight', 'Car volume'],
          correctIndex: 0,
          explanationEs: 'UX mejora la facilidad de uso.',
          explanationEn: 'UX improves ease of use.',
        ),
        QuizQuestion(
          questionEs: 'UX ayuda a resolver:',
          questionEn: 'UX helps solve:',
          optionsEs: [
            'Problemas del usuario',
            'Solo temas de pintura',
            'Solo temas de cables',
          ],
          optionsEn: [
            'User problems',
            'Only painting issues',
            'Only cable issues',
          ],
          correctIndex: 0,
          explanationEs: 'UX busca resolver problemas reales del usuario.',
          explanationEn: 'UX aims to solve real user problems.',
        ),
      ],
    ),
    DailyLesson(
      id: 'english_vocab',
      titleEs: 'Vocabulario en inglés',
      titleEn: 'English Vocabulary',
      descriptionEs: 'Aprende palabras útiles de uso diario.',
      descriptionEn: 'Learn useful everyday words.',
      categoryEs: 'Idiomas',
      categoryEn: 'Languages',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '6 min',
      estimatedDurationEn: '6 min',
      xp: 18,
      icon: Icons.language,
      contentEs:
          'Aprender vocabulario frecuente ayuda a comunicarte mejor en conversaciones, lectura, trabajo y estudio.',
      contentEn:
          'Learning frequent vocabulary helps you communicate better in conversations, reading, work, and study.',
      videoTitleEs: 'Inglés básico',
      videoTitleEn: 'Basic English',
      videoDurationEs: '40 s',
      videoDurationEn: '40 s',
      videoSummaryEs: 'Palabras comunes y útiles.',
      videoSummaryEn: 'Common and useful words.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1513258496099-48168024aec0?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1455390582262-044cdead277a?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1503676382389-4809596d5290?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['idiomas', 'english', 'vocabulario'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'Aprender vocabulario ayuda a:',
          questionEn: 'Learning vocabulary helps you:',
          optionsEs: ['Comunicarte mejor', 'Dormir menos', 'Olvidar idiomas'],
          optionsEn: ['Communicate better', 'Sleep less', 'Forget languages'],
          correctIndex: 0,
          explanationEs: 'Más vocabulario mejora la comunicación.',
          explanationEn: 'More vocabulary improves communication.',
        ),
        QuizQuestion(
          questionEs: 'El vocabulario útil sirve para:',
          questionEn: 'Useful vocabulary helps in:',
          optionsEs: ['Conversaciones', 'Solo carreras', 'Solo pintura'],
          optionsEn: ['Conversations', 'Only races', 'Only painting'],
          correctIndex: 0,
          explanationEs: 'El vocabulario ayuda en conversaciones.',
          explanationEn: 'Vocabulary helps in conversations.',
        ),
        QuizQuestion(
          questionEs: 'Aprender palabras frecuentes mejora:',
          questionEn: 'Learning frequent words improves:',
          optionsEs: ['Lectura y trabajo', 'Solo el clima', 'Solo el motor'],
          optionsEn: [
            'Reading and work',
            'Only the weather',
            'Only the engine',
          ],
          correctIndex: 0,
          explanationEs: 'Ayuda en lectura, trabajo y estudio.',
          explanationEn: 'It helps in reading, work, and study.',
        ),
      ],
    ),
    DailyLesson(
      id: 'study_habits',
      titleEs: 'Hábitos de estudio',
      titleEn: 'Study Habits',
      descriptionEs: 'Mejora tu forma de aprender cada día.',
      descriptionEn: 'Improve the way you learn every day.',
      categoryEs: 'Productividad',
      categoryEn: 'Productivity',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '7 min',
      estimatedDurationEn: '7 min',
      xp: 19,
      icon: Icons.menu_book,
      contentEs:
          'Los buenos hábitos de estudio incluyen consistencia, descanso, repaso activo, práctica y metas claras.',
      contentEn:
          'Good study habits include consistency, rest, active review, practice, and clear goals.',
      videoTitleEs: 'Estudia mejor',
      videoTitleEn: 'Study better',
      videoDurationEs: '43 s',
      videoDurationEn: '43 s',
      videoSummaryEs: 'Métodos para aprender mejor.',
      videoSummaryEn: 'Methods to learn better.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1503676382389-4809596d5290?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1456406644174-8ddd4cd52a06?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1513258496099-48168024aec0?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['productividad', 'estudio', 'aprendizaje'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'Un buen hábito de estudio es:',
          questionEn: 'A good study habit is:',
          optionsEs: ['Consistencia', 'Desorden total', 'No repasar nunca'],
          optionsEn: ['Consistency', 'Total disorder', 'Never review'],
          correctIndex: 0,
          explanationEs: 'La consistencia mejora el aprendizaje.',
          explanationEn: 'Consistency improves learning.',
        ),
        QuizQuestion(
          questionEs: 'Los hábitos de estudio incluyen:',
          questionEn: 'Study habits include:',
          optionsEs: ['Repaso activo', 'Solo correr', 'Solo dibujar'],
          optionsEn: ['Active review', 'Only running', 'Only drawing'],
          correctIndex: 0,
          explanationEs: 'El repaso activo es una técnica útil.',
          explanationEn: 'Active review is a useful technique.',
        ),
        QuizQuestion(
          questionEs: 'Tener metas claras ayuda a:',
          questionEn: 'Having clear goals helps to:',
          optionsEs: ['Aprender mejor', 'Perder tiempo', 'Olvidar más rápido'],
          optionsEn: ['Learn better', 'Waste time', 'Forget faster'],
          correctIndex: 0,
          explanationEs: 'Las metas claras mejoran el aprendizaje.',
          explanationEn: 'Clear goals improve learning.',
        ),
      ],
    ),
    DailyLesson(
      id: 'nutrition_basics',
      titleEs: 'Nutrición básica',
      titleEn: 'Basic Nutrition',
      descriptionEs: 'Conoce principios simples de alimentación saludable.',
      descriptionEn: 'Learn simple principles of healthy eating.',
      categoryEs: 'Salud',
      categoryEn: 'Health',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '8 min',
      estimatedDurationEn: '8 min',
      xp: 20,
      icon: Icons.local_dining,
      contentEs:
          'Una buena nutrición incluye equilibrio entre proteínas, carbohidratos, grasas saludables, frutas, vegetales e hidratación.',
      contentEn:
          'Good nutrition includes balance among proteins, carbohydrates, healthy fats, fruits, vegetables, and hydration.',
      videoTitleEs: 'Comer mejor',
      videoTitleEn: 'Eat better',
      videoDurationEs: '49 s',
      videoDurationEn: '49 s',
      videoSummaryEs: 'Base de una alimentación saludable.',
      videoSummaryEn: 'Foundation of healthy eating.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1490645935967-10de6ba17061?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1547592180-85f173990554?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1482049016688-2d3e1b311543?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['salud', 'nutrición', 'fitness'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: 'Una buena nutrición requiere:',
          questionEn: 'Good nutrition requires:',
          optionsEs: ['Equilibrio', 'Solo azúcar', 'Solo comida rápida'],
          optionsEn: ['Balance', 'Only sugar', 'Only fast food'],
          correctIndex: 0,
          explanationEs: 'El equilibrio es fundamental.',
          explanationEn: 'Balance is essential.',
        ),
        QuizQuestion(
          questionEs: 'Una buena nutrición incluye:',
          questionEn: 'Good nutrition includes:',
          optionsEs: ['Frutas y vegetales', 'Solo refresco', 'Solo dulces'],
          optionsEn: ['Fruits and vegetables', 'Only soda', 'Only sweets'],
          correctIndex: 0,
          explanationEs:
              'Frutas y vegetales son parte de una buena alimentación.',
          explanationEn: 'Fruits and vegetables are part of a healthy diet.',
        ),
        QuizQuestion(
          questionEs: 'La hidratación es:',
          questionEn: 'Hydration is:',
          optionsEs: ['Importante', 'Opcional siempre', 'Inútil'],
          optionsEn: ['Important', 'Always optional', 'Useless'],
          correctIndex: 0,
          explanationEs: 'La hidratación es importante para la salud.',
          explanationEn: 'Hydration is important for health.',
        ),
      ],
    ),
    DailyLesson(
      id: 'engine_basics',
      titleEs: 'Partes del motor',
      titleEn: 'Engine Parts',
      descriptionEs: 'Conoce cómo funciona el motor de un carro.',
      descriptionEn: 'Learn how a car engine works.',
      categoryEs: 'Carros',
      categoryEn: 'Cars',
      difficultyEs: 'Básico',
      difficultyEn: 'Basic',
      estimatedDurationEs: '7 min',
      estimatedDurationEn: '7 min',
      xp: 20,
      icon: Icons.directions_car,
      contentEs:
          'El motor produce la energía que mueve el vehículo. Sus partes trabajan juntas para generar combustión, potencia y movimiento.',
      contentEn:
          'The engine produces the energy that moves the vehicle. Its parts work together to generate combustion, power, and motion.',
      videoTitleEs: 'Motor básico',
      videoTitleEn: 'Basic engine',
      videoDurationEs: '40 s',
      videoDurationEn: '40 s',
      videoSummaryEs: 'Partes básicas del motor.',
      videoSummaryEn: 'Basic engine parts.',
      videoThumbnailUrl:
          'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=1200&q=80',
      imageUrls: [
        'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1503736334956-4c8f8e92946d?auto=format&fit=crop&w=1200&q=80',
      ],
      tags: ['carros', 'motor', 'mecánica'],
      quizQuestions: const [
        QuizQuestion(
          questionEs: '¿Qué mueve el carro?',
          questionEn: 'What moves the car?',
          optionsEs: ['Motor', 'Puerta', 'Radio'],
          optionsEn: ['Engine', 'Door', 'Radio'],
          correctIndex: 0,
          explanationEs: 'El motor produce el movimiento.',
          explanationEn: 'The engine produces movement.',
        ),
        QuizQuestion(
          questionEs: 'El motor genera:',
          questionEn: 'The engine generates:',
          optionsEs: ['Potencia', 'Agua', 'Pintura'],
          optionsEn: ['Power', 'Water', 'Paint'],
          correctIndex: 0,
          explanationEs:
              'El motor genera la potencia necesaria para mover el auto.',
          explanationEn:
              'The engine generates the power needed to move the car.',
        ),
        QuizQuestion(
          questionEs: 'Las partes del motor trabajan juntas para producir:',
          questionEn: 'Engine parts work together to produce:',
          optionsEs: [
            'Combustión y movimiento',
            'Música',
            'Electricidad doméstica',
          ],
          optionsEn: [
            'Combustion and motion',
            'Music',
            'Household electricity',
          ],
          correctIndex: 0,
          explanationEs:
              'Las partes del motor colaboran para generar combustión y movimiento.',
          explanationEn:
              'Engine parts work together to generate combustion and motion.',
        ),
      ],
    ),
  ];

  List<DailyLesson> getAllLessons() => List.unmodifiable(_lessons);

  List<DailyLesson> getTodayLessons(UserManager user) {
    final interests = _extractUserInterests(user);
    final preferredLevel = user.preferredLevel.toLowerCase().trim();
    final sorted = [..._lessons];

    sorted.sort((a, b) {
      final scoreA = _recommendationScore(a, interests, preferredLevel);
      final scoreB = _recommendationScore(b, interests, preferredLevel);
      return scoreB.compareTo(scoreA);
    });

    return sorted.take(6).toList();
  }

  List<DailyLesson> getRecommendedLessons(UserManager user, {int limit = 6}) {
    final interests = _extractUserInterests(user);
    final preferredLevel = user.preferredLevel.toLowerCase().trim();
    final sorted = [..._lessons];

    sorted.sort((a, b) {
      final scoreA = _recommendationScore(a, interests, preferredLevel);
      final scoreB = _recommendationScore(b, interests, preferredLevel);
      return scoreB.compareTo(scoreA);
    });

    return sorted.take(limit).toList();
  }

  DailyLesson? getLessonById(UserManager user, String id) {
    try {
      return _lessons.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  DailyLesson? getCurrentLesson(UserManager user) {
    try {
      return _lessons.firstWhere((e) => e.started && !e.completed);
    } catch (_) {
      return null;
    }
  }

  bool completeLesson(UserManager user, String id) {
    final index = _lessons.indexWhere((lesson) => lesson.id == id);
    if (index == -1) return false;

    final lesson = _lessons[index];
    if (lesson.completed) return false;

    _lessons[index] = lesson.copyWith(completed: true, started: true);
    notifyListeners();
    return true;
  }

  void markLessonOpened(UserManager user, String id) {
    final index = _lessons.indexWhere((lesson) => lesson.id == id);
    if (index == -1) return;

    final lesson = _lessons[index];
    if (!lesson.started) {
      _lessons[index] = lesson.copyWith(started: true);
      notifyListeners();
    }
  }

  bool isFavorite(UserManager user, String id) => false;

  void toggleFavorite(UserManager user, String id) {}

  int favoriteCount(UserManager user) => 0;

  List<DailyLesson> favoriteLessons(UserManager user) => [];

  int completedTodayCount(UserManager user) {
    return _lessons.where((lesson) => lesson.completed).length;
  }

  int totalTodayCount(UserManager user) => getTodayLessons(user).length;

  bool dailyGoalCompleted(UserManager user) {
    return completedTodayCount(user) >= dailyGoal;
  }

  String dailyGoalMessage(UserManager user, {required bool isEnglish}) {
    if (dailyGoalCompleted(user)) {
      return isEnglish
          ? 'Great job! You completed your daily learning goal.'
          : '¡Muy bien! Completaste tu objetivo diario.';
    }

    return isEnglish
        ? 'Start today with your first micro-lesson.'
        : 'Empieza hoy con tu primera micro-lección.';
  }

  void resetTodayLessons(UserManager user) {
    for (int i = 0; i < _lessons.length; i++) {
      _lessons[i] = _lessons[i].copyWith(completed: false, started: false);
    }
    notifyListeners();
  }

  String localizedTitle(DailyLesson lesson, {required bool isEnglish}) {
    return isEnglish ? lesson.titleEn : lesson.titleEs;
  }

  String localizedDescription(DailyLesson lesson, {required bool isEnglish}) {
    return isEnglish ? lesson.descriptionEn : lesson.descriptionEs;
  }

  String localizedContent(DailyLesson lesson, {required bool isEnglish}) {
    return isEnglish ? lesson.contentEn : lesson.contentEs;
  }

  String localizedDifficulty(String difficulty, {required bool isEnglish}) {
    if (isEnglish) {
      switch (difficulty) {
        case 'Básico':
          return 'Basic';
        case 'Intermedio':
          return 'Intermediate';
        case 'Avanzado':
          return 'Advanced';
      }
    } else {
      switch (difficulty) {
        case 'Basic':
          return 'Básico';
        case 'Intermediate':
          return 'Intermedio';
        case 'Advanced':
          return 'Avanzado';
      }
    }
    return difficulty;
  }

  String localizedCategory(String category, {required bool isEnglish}) {
    if (isEnglish) {
      switch (category) {
        case 'Programación':
          return 'Programming';
        case 'Negocios':
          return 'Business';
        case 'Diseño':
          return 'Design';
        case 'Idiomas':
          return 'Languages';
        case 'Salud':
          return 'Health';
        case 'Carros':
          return 'Cars';
        case 'Finanzas':
          return 'Finance';
        case 'Productividad':
          return 'Productivity';
        case 'IA':
          return 'AI';
      }
    } else {
      switch (category) {
        case 'Programming':
          return 'Programación';
        case 'Business':
          return 'Negocios';
        case 'Design':
          return 'Diseño';
        case 'Languages':
          return 'Idiomas';
        case 'Health':
          return 'Salud';
        case 'Cars':
          return 'Carros';
        case 'Finance':
          return 'Finanzas';
        case 'Productivity':
          return 'Productividad';
        case 'AI':
          return 'IA';
      }
    }
    return category;
  }

  String localizedEstimatedDuration(
    DailyLesson lesson, {
    required bool isEnglish,
  }) {
    return isEnglish ? lesson.estimatedDurationEn : lesson.estimatedDurationEs;
  }

  String localizedVideoTitle(DailyLesson lesson, {required bool isEnglish}) {
    return isEnglish ? lesson.videoTitleEn : lesson.videoTitleEs;
  }

  String localizedVideoDuration(DailyLesson lesson, {required bool isEnglish}) {
    return isEnglish ? lesson.videoDurationEn : lesson.videoDurationEs;
  }

  String localizedVideoSummary(DailyLesson lesson, {required bool isEnglish}) {
    return isEnglish ? lesson.videoSummaryEn : lesson.videoSummaryEs;
  }

  List<LocalizedQuizQuestion> localizedQuizQuestions(
    DailyLesson lesson, {
    required bool isEnglish,
  }) {
    return lesson.quizQuestions
        .map(
          (q) => LocalizedQuizQuestion(
            question: q.question(isEnglish),
            options: q.options(isEnglish),
            correctIndex: q.correctIndex,
            explanation: q.explanation(isEnglish),
          ),
        )
        .toList();
  }

  List<String> _extractUserInterests(UserManager user) {
    return user.interests.map((e) => e.toLowerCase().trim()).toList();
  }

  int _recommendationScore(
    DailyLesson lesson,
    List<String> interests,
    String preferredLevel,
  ) {
    int score = 0;

    for (final interest in interests) {
      if (lesson.categoryEs.toLowerCase().contains(interest) ||
          lesson.categoryEn.toLowerCase().contains(interest) ||
          lesson.titleEs.toLowerCase().contains(interest) ||
          lesson.titleEn.toLowerCase().contains(interest) ||
          lesson.tags.any((tag) => tag.toLowerCase().contains(interest))) {
        score += 10;
      }
    }

    final lessonLevelEs = lesson.difficultyEs.toLowerCase().trim();
    final lessonLevelEn = lesson.difficultyEn.toLowerCase().trim();

    if (preferredLevel == lessonLevelEs || preferredLevel == lessonLevelEn) {
      score += 6;
    }

    if (lesson.difficultyEs == 'Básico') score += 2;
    if (lesson.xp <= 20) score += 1;

    return score;
  }
}
