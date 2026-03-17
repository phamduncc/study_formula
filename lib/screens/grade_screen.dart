import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/formula.dart';
import '../widgets/formula_card.dart';

class GradeScreen extends StatefulWidget {
  final int? initialGrade;

  const GradeScreen({super.key, this.initialGrade});

  @override
  State<GradeScreen> createState() => _GradeScreenState();
}

class _GradeScreenState extends State<GradeScreen> {
  int _selectedGrade = 10;
  List<Formula> _formulas = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _selectedGrade = widget.initialGrade ?? 10;
    _loadFormulas();
  }

  Future<void> _loadFormulas() async {
    setState(() => _loading = true);
    final formulas =
        await DatabaseHelper.instance.getFormulasByGrade(_selectedGrade);
    setState(() {
      _formulas = formulas;
      _loading = false;
    });
  }

  void _selectGrade(int grade) {
    setState(() => _selectedGrade = grade);
    _loadFormulas();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isStandalone = widget.initialGrade != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Học theo lớp'),
        automaticallyImplyLeading: isStandalone,
      ),
      body: Column(
        children: [
          // Grade selector
          Container(
            color: colorScheme.surfaceContainerLow,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: List.generate(7, (i) {
                  final grade = i + 6;
                  final isSelected = _selectedGrade == grade;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => _selectGrade(grade),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colorScheme.primary
                              : colorScheme.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.outlineVariant,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color:
                                        colorScheme.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : null,
                        ),
                        child: Text(
                          'Lớp $grade',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: isSelected
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Formula count
          if (!_loading)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  Icon(Icons.school,
                      size: 16, color: colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '${_formulas.length} công thức lớp $_selectedGrade',
                    style: TextStyle(
                      fontSize: 13,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // Formula list
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _formulas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.school_outlined,
                                size: 64,
                                color: colorScheme.outlineVariant),
                            const SizedBox(height: 12),
                            Text(
                              'Chưa có công thức cho lớp $_selectedGrade',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _formulas.length,
                        itemBuilder: (context, index) => FormulaCard(
                          formula: _formulas[index],
                          showSubject: true,
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
