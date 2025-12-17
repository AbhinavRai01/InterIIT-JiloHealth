class EmergencyDetector {
  // English emergency keywords
  static const List<String> _emergencyKeywordsEnglish = [
    // Heart-related
    'heart attack',
    'chest pain',
    'severe chest pain',
    'crushing chest pain',
    'chest pressure',
    'heart pain',
    'cardiac arrest',
    'heart stopping',
    'irregular heartbeat',
    'heart racing',
    'extreme chest discomfort',
    'chest tightness',
    'angina',
    'myocardial infarction',
    
    // Stroke-related
    'stroke',
    'facial drooping',
    'face drooping',
    'arm weakness',
    'speech difficulty',
    'slurred speech',
    'can\'t speak',
    'unable to speak',
    'sudden confusion',
    'sudden severe headache',
    'worst headache',
    'brain attack',
    'paralysis',
    'sudden numbness',
    'one side weak',
    'facial paralysis',
    
    // Breathing-related
    'can\'t breathe',
    'cannot breathe',
    'difficulty breathing',
    'shortness of breath',
    'gasping for air',
    'choking',
    'suffocating',
    'severe asthma attack',
    'breathing stopped',
    'turning blue',
    'blue lips',
    'respiratory failure',
    'can\'t catch breath',
    
    // Bleeding-related
    'severe bleeding',
    'heavy bleeding',
    'uncontrollable bleeding',
    'bleeding won\'t stop',
    'hemorrhage',
    'blood loss',
    'coughing blood',
    'vomiting blood',
    'bleeding profusely',
    'massive bleeding',
    
    // Consciousness-related
    'unconscious',
    'loss of consciousness',
    'passed out',
    'fainted',
    'fainting',
    'unresponsive',
    'not responding',
    'collapsed',
    'seizure',
    'convulsions',
    'fitting',
    
    // Head injury
    'severe head injury',
    'head trauma',
    'skull fracture',
    'severe head pain',
    'head bleeding',
    'concussion severe',
    
    // Vision-related emergencies
    'sudden vision loss',
    'sudden blindness',
    'eye injury severe',
    'chemical in eye',
    'severe eye pain',
    'retinal detachment',
    
    // Allergic reaction
    'severe allergic reaction',
    'anaphylaxis',
    'throat swelling',
    'throat closing',
    'tongue swelling',
    'severe rash',
    'allergic shock',
    
    // Abdominal emergencies
    'severe abdominal pain',
    'appendicitis',
    'severe stomach pain',
    'internal bleeding',
    'abdominal trauma',
    
    // Poisoning
    'poisoning',
    'overdose',
    'ingested poison',
    'drug overdose',
    
    // Burns
    'severe burn',
    'major burn',
    'electrical burn',
    
    // Other critical
    'suicide',
    'suicidal',
    'severe injury',
    'major accident',
    'trauma',
    'emergency',
    'critical condition',
    'life threatening',
  ];

  // Hindi emergency keywords
  static const List<String> _emergencyKeywordsHindi = [
    // Heart-related (दिल संबंधी)
    'दिल का दौरा',
    'हार्ट अटैक',
    'सीने में दर्द',
    'सीने में तेज दर्द',
    'छाती में दर्द',
    'दिल में दर्द',
    'कार्डियक अरेस्ट',
    'दिल रुक',
    'दिल की धड़कन',
    'सीने में जकड़न',
    
    // Stroke-related (स्ट्रोक)
    'स्ट्रोक',
    'लकवा',
    'चेहरा लटक',
    'बोलने में दिक्कत',
    'बोल नहीं पा रहा',
    'बोल नहीं पा रही',
    'अचानक कमजोरी',
    'तेज सिरदर्द',
    'अचानक भ्रम',
    'हाथ कमजोर',
    'पैर कमजोर',
    'अचानक सुन्न',
    
    // Breathing-related (सांस संबंधी)
    'सांस नहीं आ रही',
    'सांस लेने में दिक्कत',
    'सांस फूल',
    'दम घुट',
    'घुटन',
    'सांस रुक',
    'नीला पड़',
    'होंठ नीले',
    'श्वसन विफलता',
    
    // Bleeding-related (खून बहना)
    'तेज खून बह रहा',
    'खून नहीं रुक रहा',
    'बहुत खून',
    'खून की उल्टी',
    'खून बह रहा है',
    'रक्तस्राव',
    
    // Consciousness-related (होश)
    'बेहोश',
    'होश खो',
    'गिर गया',
    'गिर गई',
    'दौरा पड़',
    'मिर्गी',
    'जवाब नहीं दे रहा',
    'कोमा',
    
    // Head injury (सिर की चोट)
    'सिर में चोट',
    'सिर में गहरी चोट',
    'खोपड़ी टूट',
    'सिर से खून',
    
    // Vision (आंख)
    'अचानक अंधा',
    'आंख में चोट',
    'देख नहीं पा रहा',
    'दृष्टि खो',
    'आंख में तेज दर्द',
    
    // Allergic reaction (एलर्जी)
    'एलर्जी',
    'गला सूज',
    'सांस रुक रही',
    'जीभ सूज',
    
    // Abdominal (पेट)
    'पेट में तेज दर्द',
    'अपेंडिक्स',
    'पेट में गंभीर दर्द',
    'आंतरिक रक्तस्राव',
    
    // Poisoning (जहर)
    'जहर',
    'ओवरडोज',
    'विषाक्तता',
    
    // Burns (जलना)
    'गंभीर रूप से जल',
    'बुरी तरह जल',
    'जलने की चोट',
    
    // Other (अन्य)
    'आत्महत्या',
    'गंभीर चोट',
    'दुर्घटना',
    'आपातकाल',
    'जीवन खतरे में',
    'मौत हो रही',
  ];

  /// Detects if the given symptoms indicate a medical emergency
  /// Returns a map with 'isEmergency', 'type', and 'matchedKeywords'
  static Map<String, dynamic> detectEmergency(String symptoms) {
    final symptomsLower = symptoms.toLowerCase();
    
    List<String> matchedKeywords = [];
    String emergencyType = '';
    
    // Check English keywords
    for (var keyword in _emergencyKeywordsEnglish) {
      if (symptomsLower.contains(keyword.toLowerCase())) {
        matchedKeywords.add(keyword);
      }
    }
    
    // Check Hindi keywords
    for (var keyword in _emergencyKeywordsHindi) {
      if (symptomsLower.contains(keyword.toLowerCase())) {
        matchedKeywords.add(keyword);
      }
    }
    
    // Determine emergency type based on matched keywords
    bool isEmergency = matchedKeywords.isNotEmpty;
    
    if (isEmergency) {
      // Categorize emergency type
      if (_containsAny(matchedKeywords, ['heart', 'chest', 'दिल', 'सीने', 'छाती', 'हार्ट', 'cardiac'])) {
        emergencyType = 'Heart Emergency / दिल की आपातकाल';
      } else if (_containsAny(matchedKeywords, ['stroke', 'paralysis', 'स्ट्रोक', 'लकवा', 'facial drooping', 'चेहरा'])) {
        emergencyType = 'Stroke / स्ट्रोक';
      } else if (_containsAny(matchedKeywords, ['breath', 'choking', 'suffocating', 'सांस', 'दम', 'घुटन'])) {
        emergencyType = 'Breathing Emergency / सांस की आपातकाल';
      } else if (_containsAny(matchedKeywords, ['bleeding', 'blood', 'खून', 'रक्तस्राव'])) {
        emergencyType = 'Severe Bleeding / गंभीर रक्तस्राव';
      } else if (_containsAny(matchedKeywords, ['unconscious', 'fainted', 'seizure', 'बेहोश', 'होश', 'दौरा'])) {
        emergencyType = 'Unconsciousness / बेहोशी';
      } else if (_containsAny(matchedKeywords, ['head injury', 'skull', 'सिर', 'खोपड़ी'])) {
        emergencyType = 'Head Injury / सिर की चोट';
      } else if (_containsAny(matchedKeywords, ['poison', 'overdose', 'जहर', 'ओवरडोज'])) {
        emergencyType = 'Poisoning / विषाक्तता';
      } else if (_containsAny(matchedKeywords, ['suicide', 'आत्महत्या'])) {
        emergencyType = 'Mental Health Emergency / मानसिक स्वास्थ्य आपातकाल';
      } else {
        emergencyType = 'Medical Emergency / चिकित्सा आपातकाल';
      }
    }
    
    return {
      'isEmergency': isEmergency,
      'type': emergencyType,
      'matchedKeywords': matchedKeywords,
    };
  }
  
  static bool _containsAny(List<String> list, List<String> keywords) {
    for (var item in list) {
      for (var keyword in keywords) {
        if (item.toLowerCase().contains(keyword.toLowerCase())) {
          return true;
        }
      }
    }
    return false;
  }
  
  /// Get emergency message based on language
  static String getEmergencyMessage(String type, String languageCode) {
    if (languageCode == 'hi') {
      return '''
**तुरंत 108 पर कॉल करें!**

आपके द्वारा बताए गए लक्षण गंभीर चिकित्सा आपातकाल का संकेत देते हैं।

**तुरंत कार्रवाई की आवश्यकता है:**
- नीचे दिए गए बटन को दबाकर 108 पर कॉल करें
- शांत रहें और मदद का इंतजार करें
- यदि संभव हो तो किसी को अपने साथ रखें

⚠️ **देरी न करें - हर सेकंड मायने रखता है!**
''';
    } else {
      return '''
**Call 108 Immediately!**

The symptoms you described indicate a serious medical emergency.

**Immediate action required:**
- Press the button below to call 108
- Stay calm and wait for help
- If possible, have someone stay with you

⚠️ **Do not delay - every second counts!**
''';
    }
  }
}

