import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NoteService {
  static const String _keyNotes = 'notes';

  // Get all notes
  Future<List<Note>> getNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getStringList(_keyNotes) ?? [];
      
      return notesJson.map((json) {
        final map = jsonDecode(json) as Map<String, dynamic>;
        return Note.fromMap(map);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  // Save all notes
  Future<bool> saveNotes(List<Note> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = notes.map((note) {
        return jsonEncode(note.toMap());
      }).toList();
      
      await prefs.setStringList(_keyNotes, notesJson);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Add new note
  Future<bool> addNote(Note note) async {
    try {
      final notes = await getNotes();
      notes.add(note);
      return await saveNotes(notes);
    } catch (e) {
      return false;
    }
  }

  // Update existing note
  Future<bool> updateNote(Note updatedNote) async {
    try {
      final notes = await getNotes();
      final index = notes.indexWhere((note) => note.id == updatedNote.id);
      
      if (index != -1) {
        notes[index] = updatedNote;
        return await saveNotes(notes);
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Delete note
  Future<bool> deleteNote(String noteId) async {
    try {
      final notes = await getNotes();
      notes.removeWhere((note) => note.id == noteId);
      return await saveNotes(notes);
    } catch (e) {
      return false;
    }
  }

  // Clear all notes
  Future<bool> clearAllNotes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyNotes);
      return true;
    } catch (e) {
      return false;
    }
  }
}