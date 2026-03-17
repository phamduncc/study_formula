import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/formula.dart';
import '../widgets/formula_card.dart';

class SubjectScreen extends StatefulWidget {
  final Subject subject;

  const SubjectScreen({super.key, required this.subject});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Topic> _topics = [];
  Map<int, List<Formula>> _formulasByTopic = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final topics = await DatabaseHelper.instance
        .getTopicsBySubject(widget.subject.id);
    final Map<int, List<Formula>> formulaMap = {};
    for (final t in topics) {
      formulaMap[t.id] =
          await DatabaseHelper.instance.getFormulasByTopic(t.id);
    }
    setState(() {
      _topics = topics;
      _formulasByTopic = formulaMap;
      _loading = false;
    });
    _tabController = TabController(length: topics.length, vsync: this);
  }

  @override
  void dispose() {
    if (!_loading) _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(widget.subject.color);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subject.name)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: color,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.subject.name,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, color.withValues(alpha: 0.7)],
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.subject.icon,
                    style: const TextStyle(fontSize: 60),
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white60,
              indicatorColor: Colors.white,
              tabAlignment: TabAlignment.start,
              tabs: _topics
                  .map((t) => Tab(
                        text: t.name,
                      ))
                  .toList(),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: _topics
              .map((t) => _TopicFormulaList(
                    topic: t,
                    formulas: _formulasByTopic[t.id] ?? [],
                  ))
              .toList(),
        ),
      ),
    );
  }
}

class _TopicFormulaList extends StatelessWidget {
  final Topic topic;
  final List<Formula> formulas;

  const _TopicFormulaList({
    required this.topic,
    required this.formulas,
  });

  @override
  Widget build(BuildContext context) {
    if (formulas.isEmpty) {
      return const Center(child: Text('Chưa có công thức'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: formulas.length,
      itemBuilder: (context, index) => FormulaCard(formula: formulas[index]),
    );
  }
}
