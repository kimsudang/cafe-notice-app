import 'types.dart';

const List<String> kPresetMessages = [
  '영업 마감 10분 전입니다.',
  '잠시 후 영업이 종료됩니다.',
  '주문이 많아 키오스크 이용 부탁드립니다.',
  '가게 내에서 외부 음식은 취식 불가합니다.',
];

enum TemplateInputType { number, text }

class MessageTemplate {
  final String label;
  final String template;
  final TemplateInputType inputType;

  const MessageTemplate({
    required this.label,
    required this.template,
    required this.inputType,
  });

  String build(String value) => template.replaceFirst(
    RegExp(r'\$\{[^}]+\}'),
    value,
  );
}

const List<MessageTemplate> kTemplates = [
  MessageTemplate(
    label: '번호 호출',
    template: r'${number}번 손님, 음료 나왔습니다.',
    inputType: TemplateInputType.number,
  ),
  MessageTemplate(
    label: '음료 호출',
    template: r'${string} 나왔습니다',
    inputType: TemplateInputType.text,
  ),
];

const Map<Day, String> kDayLabels = {
  Day.mon: '월',
  Day.tue: '화',
  Day.wed: '수',
  Day.thu: '목',
  Day.fri: '금',
  Day.sat: '토',
  Day.sun: '일',
};

class TtsVoice {
  final String name;
  final String label;

  const TtsVoice({required this.name, required this.label});
}

const List<TtsVoice> kGoogleTtsVoices = [
  TtsVoice(name: 'ko-KR-Neural2-A', label: 'Neural2 여성 A (고품질)'),
  TtsVoice(name: 'ko-KR-Neural2-B', label: 'Neural2 여성 B (고품질)'),
  TtsVoice(name: 'ko-KR-Neural2-C', label: 'Neural2 남성 C (고품질)'),
  TtsVoice(name: 'ko-KR-Wavenet-A', label: 'WaveNet 여성 A'),
  TtsVoice(name: 'ko-KR-Wavenet-B', label: 'WaveNet 여성 B'),
  TtsVoice(name: 'ko-KR-Wavenet-C', label: 'WaveNet 남성 C'),
  TtsVoice(name: 'ko-KR-Wavenet-D', label: 'WaveNet 남성 D'),
  TtsVoice(name: 'ko-KR-Standard-A', label: 'Standard 여성 A'),
  TtsVoice(name: 'ko-KR-Standard-B', label: 'Standard 여성 B'),
  TtsVoice(name: 'ko-KR-Standard-C', label: 'Standard 남성 C'),
  TtsVoice(name: 'ko-KR-Standard-D', label: 'Standard 남성 D'),
];

const int kMaxPresetMessages = 6;
