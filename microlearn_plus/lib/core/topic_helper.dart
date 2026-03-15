class TopicHelper {
  static String emojiFor(String topic) {
    switch (topic) {
      case 'Programación':
        return '💻';
      case 'Carros':
        return '🚗';
      case 'Medicina':
        return '🩺';
      case 'Idiomas':
        return '🌍';
      default:
        return '📘';
    }
  }

  static String withEmoji(String topic) {
    return '${emojiFor(topic)} $topic';
  }
}
