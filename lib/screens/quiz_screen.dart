import 'dart:math';
import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../data/formula_data.dart';
import '../models/formula.dart';
import '../widgets/math_widget.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  int? _selectedAnswer;
  int _score = 0;
  bool _answered = false;
  bool _loading = false;
  bool _finished = false;
  bool _started = false;

  // setup options
  int? _selectedSubjectId;
  int _questionCount = 10;

  Future<void> _loadQuestions() async {
    setState(() => _loading = true);
    List<Formula> pool;
    if (_selectedSubjectId != null) {
      final topics = await DatabaseHelper.instance
          .getTopicsBySubject(_selectedSubjectId!);
      final List<Formula> buf = [];
      for (final t in topics) {
        buf.addAll(await DatabaseHelper.instance.getFormulasByTopic(t.id));
      }
      pool = buf;
    } else {
      pool = await DatabaseHelper.instance.getAllFormulas();
    }
    final all = await DatabaseHelper.instance.getAllFormulas();
    pool.shuffle(Random());
    final selected = pool.take(_questionCount).toList();
    final questions =
        selected.map((f) => _generateQuestion(f, all)).toList();
    setState(() {
      _questions = questions;
      _loading = false;
      _started = true;
    });
  }

  QuizQuestion _generateQuestion(Formula formula, List<Formula> all) {
    final others = all.where((f) => f.id != formula.id).toList()..shuffle(Random());
    final wrongOptions = others.take(3).map((f) => f.title).toList();
    final options = [formula.title, ...wrongOptions]..shuffle(Random());
    final correctIndex = options.indexOf(formula.title);

    return QuizQuestion(
      formula: formula,
      question: 'Công thức sau có tên là gì?',
      options: options,
      correctIndex: correctIndex,
    );
  }

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) {
        _score++;
      }
    });
  }

  void _next() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _selectedAnswer = null;
      _score = 0;
      _answered = false;
      _finished = false;
      _started = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz ôn tập'),
        actions: [
          if (_started && !_loading && !_finished)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${_currentIndex + 1}/${_questions.length}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _finished
              ? _buildResult(context)
              : _started
                  ? _buildQuestion(context)
                  : _buildSetup(context),
    );
  }

  Widget _buildSetup(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final countOptions = [5, 10, 15, 20];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('🧠', style: TextStyle(fontSize: 48)),
                const SizedBox(height: 12),
                const Text(
                  'Quiz ôn tập',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kiểm tra kiến thức của bạn',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Subject picker
          Text(
            'Chọn môn học',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SubjectChip(
                label: 'Tất cả',
                icon: '📚',
                selected: _selectedSubjectId == null,
                onTap: () => setState(() => _selectedSubjectId = null),
              ),
              ...kSubjects.map((s) => _SubjectChip(
                    label: s.name,
                    icon: s.icon,
                    selected: _selectedSubjectId == s.id,
                    onTap: () =>
                        setState(() => _selectedSubjectId = s.id),
                  )),
            ],
          ),
          const SizedBox(height: 28),

          // Question count
          Text(
            'Số câu hỏi',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: countOptions
                .map((c) => Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _questionCount = c),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: _questionCount == c
                                  ? colorScheme.primary
                                  : colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _questionCount == c
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '$c',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: _questionCount == c
                                      ? colorScheme.onPrimary
                                      : colorScheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 36),

          // Start button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                'Bắt đầu · $_questionCount câu',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: _loadQuestions,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final q = _questions[_currentIndex];
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (_currentIndex + 1) / _questions.length,
          minHeight: 4,
          backgroundColor: colorScheme.surfaceContainerHighest,
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Score
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      'Điểm: $_score',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Subject / Topic tags
                Wrap(
                  spacing: 6,
                  children: [
                    if (q.formula.subjectName.isNotEmpty)
                      _QuizTag(label: q.formula.subjectName),
                    if (q.formula.topicName.isNotEmpty)
                      _QuizTag(label: q.formula.topicName),
                  ],
                ),
                const SizedBox(height: 16),

                // Question
                Text(
                  q.question,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),

                // Formula to identify
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: MathWidget(
                      latex: q.formula.formula,
                      fontSize: 22,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Options
                ...List.generate(
                  q.options.length,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _OptionButton(
                      label: q.options[i],
                      index: i,
                      selected: _selectedAnswer == i,
                      correct: i == q.correctIndex,
                      answered: _answered,
                      onTap: () => _selectAnswer(i),
                    ),
                  ),
                ),

                if (_answered) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _selectedAnswer == q.correctIndex
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _selectedAnswer == q.correctIndex
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedAnswer == q.correctIndex
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: _selectedAnswer == q.correctIndex
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedAnswer == q.correctIndex
                                ? 'Chính xác! 🎉'
                                : 'Sai rồi! Đáp án đúng: ${q.options[q.correctIndex]}',
                            style: TextStyle(
                              color: _selectedAnswer == q.correctIndex
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: Icon(_currentIndex < _questions.length - 1
                          ? Icons.arrow_forward
                          : Icons.emoji_events),
                      label: Text(_currentIndex < _questions.length - 1
                          ? 'Câu tiếp theo'
                          : 'Xem kết quả'),
                      onPressed: _next,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final percent = (_score / _questions.length * 100).round();

    String emoji;
    String message;
    Color color;

    if (percent >= 90) {
      emoji = '🏆';
      message = 'Xuất sắc!';
      color = Colors.amber;
    } else if (percent >= 70) {
      emoji = '😊';
      message = 'Khá tốt!';
      color = Colors.green;
    } else if (percent >= 50) {
      emoji = '🤔';
      message = 'Cần ôn thêm!';
      color = Colors.orange;
    } else {
      emoji = '📚';
      message = 'Hãy học thêm nhé!';
      color = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 80)),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    '$_score / ${_questions.length}',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: 18,
                      color: color.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Làm lại'),
                onPressed: _restart,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('Quay về'),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final int index;
  final bool selected;
  final bool correct;
  final bool answered;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.index,
    required this.selected,
    required this.correct,
    required this.answered,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    Color bgColor;
    Color borderColor;
    Color textColor;
    Widget? trailing;

    if (!answered) {
      bgColor = selected
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerLow;
      borderColor = selected ? colorScheme.primary : colorScheme.outlineVariant;
      textColor = colorScheme.onSurface;
    } else if (correct) {
      bgColor = Colors.green.withValues(alpha: 0.15);
      borderColor = Colors.green;
      textColor = Colors.green.shade700;
      trailing = const Icon(Icons.check_circle, color: Colors.green, size: 20);
    } else if (selected) {
      bgColor = Colors.red.withValues(alpha: 0.15);
      borderColor = Colors.red;
      textColor = Colors.red.shade700;
      trailing = const Icon(Icons.cancel, color: Colors.red, size: 20);
    } else {
      bgColor = colorScheme.surfaceContainerLow;
      borderColor = colorScheme.outlineVariant;
      textColor = colorScheme.onSurfaceVariant;
    }

    final letters = ['A', 'B', 'C', 'D'];

    return GestureDetector(
      onTap: answered ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: borderColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  letters[index],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: borderColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
}

class _SubjectChip extends StatelessWidget {
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  const _SubjectChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizTag extends StatelessWidget {
  final String label;
  const _QuizTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}
