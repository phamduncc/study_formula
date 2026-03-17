class Subject {
  final int id;
  final String name;
  final String icon;
  final int color;

  const Subject({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  Map<String, dynamic> toMap() => {'id': id, 'name': name};

  factory Subject.fromMap(Map<String, dynamic> map) => Subject(
        id: map['id'],
        name: map['name'],
        icon: '',
        color: 0,
      );
}

class Topic {
  final int id;
  final int subjectId;
  final String name;
  final int grade;

  const Topic({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.grade,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'subject_id': subjectId,
        'name': name,
        'grade': grade,
      };

  factory Topic.fromMap(Map<String, dynamic> map) => Topic(
        id: map['id'],
        subjectId: map['subject_id'],
        name: map['name'],
        grade: map['grade'] ?? 0,
      );
}

class Formula {
  final int id;
  final int topicId;
  final String title;
  final String formula;
  final String description;
  final String example;
  final List<String> variables;
  final int grade;
  final String subjectName;
  final String topicName;

  const Formula({
    required this.id,
    required this.topicId,
    required this.title,
    required this.formula,
    required this.description,
    required this.example,
    this.variables = const [],
    this.grade = 0,
    this.subjectName = '',
    this.topicName = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'topic_id': topicId,
        'title': title,
        'formula': formula,
        'description': description,
        'example': example,
        'variables': variables.join('|'),
        'grade': grade,
      };

  factory Formula.fromMap(Map<String, dynamic> map) => Formula(
        id: map['id'],
        topicId: map['topic_id'],
        title: map['title'],
        formula: map['formula'],
        description: map['description'] ?? '',
        example: map['example'] ?? '',
        variables: map['variables'] != null && map['variables'] != ''
            ? (map['variables'] as String).split('|')
            : [],
        grade: map['grade'] ?? 0,
        subjectName: map['subject_name'] ?? '',
        topicName: map['topic_name'] ?? '',
      );

  Formula copyWith({
    int? id,
    int? topicId,
    String? title,
    String? formula,
    String? description,
    String? example,
    List<String>? variables,
    int? grade,
    String? subjectName,
    String? topicName,
  }) =>
      Formula(
        id: id ?? this.id,
        topicId: topicId ?? this.topicId,
        title: title ?? this.title,
        formula: formula ?? this.formula,
        description: description ?? this.description,
        example: example ?? this.example,
        variables: variables ?? this.variables,
        grade: grade ?? this.grade,
        subjectName: subjectName ?? this.subjectName,
        topicName: topicName ?? this.topicName,
      );
}

class QuizQuestion {
  final Formula formula;
  final String question;
  final List<String> options;
  final int correctIndex;

  const QuizQuestion({
    required this.formula,
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}
