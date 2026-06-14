enum EmotionType { sad, stressed, angry, happy, anxious, neutral, crisis }

class EmotionResult {
  final EmotionType emotion;
  final String label;
  final String response;
  final bool isCrisis;

  const EmotionResult({
    required this.emotion,
    required this.label,
    required this.response,
    required this.isCrisis,
  });
}

class EmotionDetectionService {
  static const _crisisKeywords = [
    'suicide',
    'kill myself',
    'self harm',
    'self-harm',
    'end my life',
    'want to die',
    'hurt myself',
  ];

  static const _sadKeywords = [
    'sad',
    'lonely',
    'depressed',
    'depression',
    'hopeless',
    'miserable',
    'unhappy',
    'crying',
    'cry',
    'cried',
    'heartbroken',
    'heart broken',
    'lost',
    'empty',
    'worthless',
    'grief',
    'sorrow',
    'break up',
    'breakup',
    'broke up',
    'broken up',
    'dumped',
    'rejected',
    'left me',
    'left alone',
    'miss her',
    'miss him',
    'miss you',
    'miss them',
    'relationship ended',
    'she left',
    'he left',
    'no one cares',
    'nobody cares',
    'feel alone',
    'feel like crying',
    'want to cry',
    'pain',
    'hurt',
    'hurting',
    'disappointed',
    'failure',
    'failed',
    'give up',
    'unloved',
    'unwanted',
    'abandoned',
    'betrayed',
    'cheated',
    'no hope',
    'cant be happy',
    "can't be happy",
  ];

  static const _stressedKeywords = [
    'stress',
    'stressed',
    'stressful',
    'exam',
    'exams',
    'test',
    'pressure',
    'overwhelmed',
    'too much',
    'deadline',
    'work',
    'so much work',
    'exhausted',
    'tired',
    'can\'t sleep',
    'cant sleep',
    'no sleep',
    'sleepless',
    'burned out',
    'burnout',
    'overloaded',
    'busy',
    'behind',
    'not enough time',
    'overwhelm',
    'struggling',
    'study',
    'assignment',
    'project',
    'late',
    'running late',
    'panic attack',
    'cannot handle',
    'can\'t handle',
    'falling apart',
  ];

  static const _anxiousKeywords = [
    'anxious',
    'anxiety',
    'worry',
    'worried',
    'panic',
    'panicking',
    'nervous',
    'nerves',
    'fear',
    'afraid',
    'scared',
    'terrified',
    'uneasy',
    'restless',
    'dread',
    'overthinking',
    'can\'t stop thinking',
    'cant stop thinking',
    'what if',
    'heart racing',
    'heart beating fast',
    'shaking',
    'trembling',
    'uncertain',
    'unsure',
    'confused',
    'lost control',
    'out of control',
  ];

  static const _angryKeywords = [
    'angry',
    'anger',
    'frustrated',
    'frustration',
    'mad',
    'furious',
    'irritated',
    'irritating',
    'annoyed',
    'annoying',
    'rage',
    'hate',
    'hating',
    'fed up',
    'sick of',
    'sick and tired',
    'can\'t stand',
    'cant stand',
    'so angry',
    'so mad',
    'really mad',
    'pissed',
    'outraged',
    'upset',
    'so upset',
    'boiling',
    'explode',
    'fight',
    'argument',
    'arguing',
    'argued',
    'yelled',
    'shouted',
    'screamed',
    'betrayed me',
  ];

  static const _happyKeywords = [
    'happy',
    'happiness',
    'good',
    'great',
    'amazing',
    'wonderful',
    'excited',
    'joy',
    'joyful',
    'love',
    'fantastic',
    'excellent',
    'blessed',
    'grateful',
    'thankful',
    'proud',
    'accomplished',
    'achieved',
    'success',
    'successful',
    'so happy',
    'very happy',
    'feeling good',
    'feeling great',
    'on top of the world',
    'best day',
    'great day',
    'good day',
    'celebrate',
    'celebration',
    'winning',
    'won',
    'passed',
    'got the job',
    'promotion',
    'cheerful',
    'delighted',
    'overjoyed',
    'thrilled',
    'energetic',
    'motivated',
    'inspired',
    'peaceful',
    'content',
    'satisfied',
  ];

  static EmotionResult detect(String text) {
    final lower = text.toLowerCase();

    // Check crisis first — top priority
    for (final keyword in _crisisKeywords) {
      if (lower.contains(keyword)) {
        return const EmotionResult(
          emotion: EmotionType.crisis,
          label: 'Crisis',
          response:
              "I'm really concerned about your safety. Please contact local emergency services or a trusted person right away. You are not alone — help is available. If you're in immediate danger, please call emergency services now.",
          isCrisis: true,
        );
      }
    }

    // Score each emotion
    final scores = <EmotionType, int>{
      EmotionType.sad: _score(lower, _sadKeywords),
      EmotionType.stressed: _score(lower, _stressedKeywords),
      EmotionType.anxious: _score(lower, _anxiousKeywords),
      EmotionType.angry: _score(lower, _angryKeywords),
      EmotionType.happy: _score(lower, _happyKeywords),
    };

    final top = scores.entries.reduce((a, b) => a.value >= b.value ? a : b);

    if (top.value == 0) {
      return const EmotionResult(
        emotion: EmotionType.neutral,
        label: 'Neutral',
        response:
            "I'm here with you. How are you feeling today? You can talk to me about anything — I'm listening.",
        isCrisis: false,
      );
    }

    return _buildResult(top.key);
  }

  static int _score(String text, List<String> keywords) {
    int count = 0;
    for (final kw in keywords) {
      if (text.contains(kw)) count++;
    }
    return count;
  }

  static EmotionResult _buildResult(EmotionType emotion) {
    switch (emotion) {
      case EmotionType.sad:
        return const EmotionResult(
          emotion: EmotionType.sad,
          label: 'Sad',
          response:
              "I hear you, and I want you to know it's completely okay to feel sad sometimes. Your feelings are valid. Would you like to try a breathing exercise to help calm your mind, or maybe write in your journal about what's weighing on you?",
          isCrisis: false,
        );
      case EmotionType.stressed:
        return const EmotionResult(
          emotion: EmotionType.stressed,
          label: 'Stressed',
          response:
              "It sounds like you're carrying a lot right now. Stress can feel overwhelming, but you don't have to face it alone. Let's try a 4-7-8 breathing technique together — it can help calm your nervous system in just a few minutes.",
          isCrisis: false,
        );
      case EmotionType.anxious:
        return const EmotionResult(
          emotion: EmotionType.anxious,
          label: 'Anxious',
          response:
              "Feeling anxious is really tough. Remember, anxiety is your body's way of trying to protect you, but it doesn't have to control you. Try grounding yourself: name 5 things you can see, 4 you can touch, 3 you can hear. I'm right here with you.",
          isCrisis: false,
        );
      case EmotionType.angry:
        return const EmotionResult(
          emotion: EmotionType.angry,
          label: 'Angry',
          response:
              "It's completely natural to feel angry — it's a healthy emotion when processed well. Try taking 3 deep breaths before responding to whatever triggered you. Would you like to try a quick breathing exercise to release that tension?",
          isCrisis: false,
        );
      case EmotionType.happy:
        return const EmotionResult(
          emotion: EmotionType.happy,
          label: 'Happy',
          response:
              "That's wonderful to hear! I'm so glad you're feeling good today. Savoring positive moments is great for your mental health. Would you like to capture this feeling in your journal so you can look back on it later?",
          isCrisis: false,
        );
      default:
        return const EmotionResult(
          emotion: EmotionType.neutral,
          label: 'Neutral',
          response:
              "I'm here for you. Feel free to share how you're really feeling — this is a safe space.",
          isCrisis: false,
        );
    }
  }
}
