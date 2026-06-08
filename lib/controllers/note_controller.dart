import 'package:flutter/material.dart';

enum NoteType { regular, todo }

class TextFormat {
  bool isBold;
  bool isItalic;
  bool isUnderline;

  TextFormat({this.isBold = false, this.isItalic = false, this.isUnderline = false});

  TextFormat copyWith({bool? isBold, bool? isItalic, bool? isUnderline}) {
    return TextFormat(
      isBold: isBold ?? this.isBold,
      isItalic: isItalic ?? this.isItalic,
      isUnderline: isUnderline ?? this.isUnderline,
    );
  }
}

class Subtask {
  String text;
  bool done;

  Subtask({required this.text, this.done = false});
}

class NoteItem {
  String text; // For regular: content; For todo: title of the file
  NoteType type;
  TextFormat format;
  List<Subtask> subtasks;

  NoteItem({
    required this.text,
    this.type = NoteType.regular,
    TextFormat? format,
    List<Subtask>? subtasks,
  })  : format = format ?? TextFormat(),
        subtasks = subtasks ?? [];
}

class NoteController {
  // Data Catatan (Logika Data)
  List<NoteItem> notes = [
    NoteItem(text: 'Belajar Flutter hari ini', type: NoteType.regular),
    NoteItem(text: 'My Tasks', type: NoteType.todo, subtasks: [
      Subtask(text: 'Beli kopi'),
      Subtask(text: 'Buat presentasi'),
    ]),
  ];

  // Controller untuk menangkap input teks
  final TextEditingController textController = TextEditingController();

  // Logika Menambah Catatan
  void addNote(String title, NoteType type, TextFormat format) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) {
      notes.add(NoteItem(
        text: trimmed,
        type: type,
        format: type == NoteType.regular ? format : null,
      ));
      textController.clear();
    }
  }

  // Add a todo-file container
  void addTodoFile(String title) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) {
      notes.add(NoteItem(text: trimmed, type: NoteType.todo));
      textController.clear();
    }
  }

  // Add a todo-file with initial subtasks
  void addTodoWithSubtasks(String title, List<Subtask> subtasks) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty) {
      notes.add(NoteItem(text: trimmed, type: NoteType.todo, subtasks: subtasks));
      textController.clear();
    }
  }

  // Logika Menghapus Catatan
  void deleteNote(int index) {
    if (index >= 0 && index < notes.length) {
      notes.removeAt(index);
    }
  }

  // Logika Mengedit Catatan
  void updateNote(int index, String title, TextFormat format) {
    final trimmed = title.trim();
    if (trimmed.isNotEmpty && index >= 0 && index < notes.length) {
      notes[index].text = trimmed;
      if (notes[index].type == NoteType.regular) {
        notes[index].format = format;
      }
      textController.clear();
    }
  }

  // Subtask operations for todo files
  void addSubtask(int fileIndex, String text) {
    if (fileIndex >= 0 && fileIndex < notes.length) {
      final trimmed = text.trim();
      if (trimmed.isNotEmpty) {
        notes[fileIndex].subtasks.add(Subtask(text: trimmed));
      }
    }
  }

  void toggleSubtask(int fileIndex, int subIndex, bool? value) {
    if (fileIndex >= 0 && fileIndex < notes.length) {
      final file = notes[fileIndex];
      if (subIndex >= 0 && subIndex < file.subtasks.length) {
        file.subtasks[subIndex].done = value ?? false;
      }
    }
  }

  void deleteSubtask(int fileIndex, int subIndex) {
    if (fileIndex >= 0 && fileIndex < notes.length) {
      final file = notes[fileIndex];
      if (subIndex >= 0 && subIndex < file.subtasks.length) {
        file.subtasks.removeAt(subIndex);
      }
    }
  }

  void updateSubtask(int fileIndex, int subIndex, String text) {
    if (fileIndex >= 0 && fileIndex < notes.length) {
      final file = notes[fileIndex];
      if (subIndex >= 0 && subIndex < file.subtasks.length) {
        final trimmed = text.trim();
        if (trimmed.isNotEmpty) {
          file.subtasks[subIndex].text = trimmed;
        }
      }
    }
  }

  // Membersihkan memori controller teks saat tidak digunakan
  void dispose() {
    textController.dispose();
  }
}