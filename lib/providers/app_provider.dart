import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database_helper.dart';
import '../models/formula.dart';

class AppProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  double _formulaFontSize = 18.0;
  List<int> _bookmarkedIds = [];
  List<Formula> _bookmarkedFormulas = [];
  bool _isLoaded = false;

  bool get isDarkMode => _isDarkMode;
  double get formulaFontSize => _formulaFontSize;
  List<int> get bookmarkedIds => _bookmarkedIds;
  List<Formula> get bookmarkedFormulas => _bookmarkedFormulas;

  AppProvider() {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('dark_mode') ?? false;
    _formulaFontSize = prefs.getDouble('formula_font_size') ?? 18.0;
    _bookmarkedIds = (prefs.getStringList('bookmarks') ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e > 0)
        .toList();
    _isLoaded = true;
    await _loadBookmarkedFormulas();
    notifyListeners();
  }

  Future<void> _loadBookmarkedFormulas() async {
    if (_bookmarkedIds.isEmpty) {
      _bookmarkedFormulas = [];
      return;
    }
    _bookmarkedFormulas =
        await DatabaseHelper.instance.getFormulasByIds(_bookmarkedIds);
  }

  void toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', _isDarkMode);
    notifyListeners();
  }

  Future<void> setFormulaFontSize(double size) async {
    _formulaFontSize = size;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('formula_font_size', size);
    notifyListeners();
  }

  Future<void> clearAllBookmarks() async {
    _bookmarkedIds.clear();
    _bookmarkedFormulas.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('bookmarks', []);
    notifyListeners();
  }

  bool isBookmarked(int formulaId) => _bookmarkedIds.contains(formulaId);

  Future<void> toggleBookmark(Formula formula) async {
    if (_bookmarkedIds.contains(formula.id)) {
      _bookmarkedIds.remove(formula.id);
      _bookmarkedFormulas.removeWhere((f) => f.id == formula.id);
    } else {
      _bookmarkedIds.add(formula.id);
      _bookmarkedFormulas.add(formula);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        'bookmarks', _bookmarkedIds.map((e) => e.toString()).toList());
    notifyListeners();
  }

  Future<void> refreshBookmarks() async {
    await _loadBookmarkedFormulas();
    notifyListeners();
  }

  bool get isLoaded => _isLoaded;
}
