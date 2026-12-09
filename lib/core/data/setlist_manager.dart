import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'database_helper.dart';
import '../models/song.dart';

/// Manages setlists (collections of songs with tempo/time-sig settings).
class SetlistManager extends ChangeNotifier {
  List<Setlist> _setlists = [];
  int _currentSetlistIndex = -1;
  int _currentSongIndex = 0;

  // Getters
  List<Setlist> get setlists => _setlists;
  Setlist? get currentSetlist =>
      _currentSetlistIndex >= 0 && _currentSetlistIndex < _setlists.length
          ? _setlists[_currentSetlistIndex]
          : null;
  Song? get currentSong {
    final setlist = currentSetlist;
    if (setlist == null || _currentSongIndex >= setlist.songs.length) {
      return null;
    }
    return setlist.songs[_currentSongIndex];
  }

  int get currentSongIndex => _currentSongIndex;
  int get currentSetlistIndex => _currentSetlistIndex;
  bool get hasPreviousSong => _currentSongIndex > 0;
  bool get hasNextSong {
    final setlist = currentSetlist;
    return setlist != null && _currentSongIndex < setlist.songs.length - 1;
  }

  SetlistManager() {
    _loadSetlists();
  }

  Future<void> _loadSetlists() async {
    if (!DatabaseHelper.instance.isAvailable) return;

    try {
      final db = DatabaseHelper.instance;
      final rows = await db.getSetlists();

      _setlists = rows.map((row) {
        final songsJson = jsonDecode(row['songsJson'] as String) as List;
        return Setlist(
          id: row['id'] as String,
          name: row['name'] as String,
          songs: songsJson
              .map((s) => Song.fromMap(s as Map<String, dynamic>))
              .toList(),
        );
      }).toList();

      notifyListeners();
    } catch (e) {
      debugPrint('SetlistManager: Failed to load setlists: $e');
    }
  }

  /// Create a new setlist
  Future<void> createSetlist(String name) async {
    final setlist = Setlist(name: name);
    _setlists.add(setlist);
    await _saveSetlist(setlist);
    notifyListeners();
  }

  /// Add a song to a setlist
  Future<void> addSong(String setlistId, Song song) async {
    final index = _setlists.indexWhere((s) => s.id == setlistId);
    if (index == -1) return;

    _setlists[index].songs.add(song);
    await _saveSetlist(_setlists[index]);
    notifyListeners();
  }

  /// Remove a song from a setlist
  Future<void> removeSong(String setlistId, int songIndex) async {
    final index = _setlists.indexWhere((s) => s.id == setlistId);
    if (index == -1) return;

    _setlists[index].songs.removeAt(songIndex);
    await _saveSetlist(_setlists[index]);
    notifyListeners();
  }

  /// Reorder songs within a setlist
  Future<void> reorderSong(
      String setlistId, int oldIndex, int newIndex) async {
    final index = _setlists.indexWhere((s) => s.id == setlistId);
    if (index == -1) return;

    if (newIndex > oldIndex) newIndex--;
    final song = _setlists[index].songs.removeAt(oldIndex);
    _setlists[index].songs.insert(newIndex, song);
    await _saveSetlist(_setlists[index]);
    notifyListeners();
  }

  /// Delete a setlist
  Future<void> deleteSetlist(String id) async {
    _setlists.removeWhere((s) => s.id == id);
    if (DatabaseHelper.instance.isAvailable) {
      await DatabaseHelper.instance.deleteSetlist(id);
    }
    if (_currentSetlistIndex >= _setlists.length) {
      _currentSetlistIndex = _setlists.length - 1;
    }
    notifyListeners();
  }

  /// Select a setlist for playback
  void selectSetlist(int index) {
    _currentSetlistIndex = index;
    _currentSongIndex = 0;
    notifyListeners();
  }

  /// Navigate to next song
  Song? nextSong() {
    if (!hasNextSong) return null;
    _currentSongIndex++;
    notifyListeners();
    return currentSong;
  }

  /// Navigate to previous song
  Song? previousSong() {
    if (!hasPreviousSong) return null;
    _currentSongIndex--;
    notifyListeners();
    return currentSong;
  }

  /// Jump to a specific song
  void selectSong(int index) {
    final setlist = currentSetlist;
    if (setlist == null || index >= setlist.songs.length) return;
    _currentSongIndex = index;
    notifyListeners();
  }

  Future<void> _saveSetlist(Setlist setlist) async {
    if (!DatabaseHelper.instance.isAvailable) return;

    await DatabaseHelper.instance.saveSetlist({
      'id': setlist.id,
      'name': setlist.name,
      'songsJson': jsonEncode(setlist.songs.map((s) => s.toMap()).toList()),
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
