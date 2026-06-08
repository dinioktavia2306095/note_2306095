import 'package:flutter/material.dart';
import '../controllers/note_controller.dart';
import 'todo_detail_page.dart';

class NoteListPage extends StatefulWidget {
  const NoteListPage({super.key});

  @override
  State<NoteListPage> createState() => _NoteListPageState();
}

class _NoteListPageState extends State<NoteListPage> {
  final NoteController _controller = NoteController();
  late TextFormat _currentFormat;

  @override
  void initState() {
    super.initState();
    _currentFormat = TextFormat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showNoteTypeSelection() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Pilih Jenis Catatan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0E4068)),
              ),
              const SizedBox(height: 20),
              _buildTypeButton(
                icon: Icons.note_outlined,
                title: 'Catatan Biasa',
                subtitle: 'Dengan opsi format teks',
                onTap: () {
                  Navigator.pop(context);
                  _showAddNoteDialog(NoteType.regular);
                },
              ),
              const SizedBox(height: 12),
                _buildTypeButton(
                icon: Icons.checklist,
                title: 'To-Do List (File)',
                subtitle: 'Buat file To-Do (buka detail)',
                onTap: () {
                  Navigator.pop(context);
                  _showAddNoteDialog(NoteType.todo);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypeButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2E8F0)),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7EBF0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFF0E4068), size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddNoteDialog(NoteType type) {
    _controller.textController.clear();
    _currentFormat = TextFormat();

    final TextEditingController itemController = TextEditingController();
    final List<Subtask> tempItems = <Subtask>[];
    final focusNode = FocusNode();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          bool isFocused = false;

          focusNode.addListener(() {
            setDialogState(() {});
          });

          isFocused = focusNode.hasFocus;

          Widget todoEditor() {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title
                TextField(
                  controller: _controller.textController,
                  decoration: const InputDecoration(
                    hintText: 'Judul To-Do List (mis: Belanja Mingguan)',
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 12),
                // input row for adding items
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: itemController,
                        decoration: const InputDecoration(
                          hintText: 'Tambah item tugas...',
                          border: OutlineInputBorder(),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        ),
                        onSubmitted: (_) {
                          final t = itemController.text.trim();
                          if (t.isNotEmpty) {
                            setDialogState(() {
                              tempItems.add(Subtask(text: t));
                              itemController.clear();
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 42,
                      width: 42,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: const Color(0xFF0E4068),
                        ),
                        onPressed: () {
                          final t = itemController.text.trim();
                          if (t.isNotEmpty) {
                            setDialogState(() {
                              tempItems.add(Subtask(text: t));
                              itemController.clear();
                            });
                          }
                        },
                        child: const Icon(Icons.add, size: 20),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Live preview of items with checkboxes
                if (tempItems.isEmpty)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Belum ada item. Tambahkan dengan tombol +', style: TextStyle(color: Colors.grey)),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: tempItems.length,
                      separatorBuilder: (_, __) => const Divider(height: 6),
                      itemBuilder: (context, i) {
                        final itm = tempItems[i];
                        return Row(
                          children: [
                            Checkbox(
                              value: itm.done,
                              activeColor: const Color(0xFF0E4068),
                              side: BorderSide(color: Colors.grey.shade400),
                              onChanged: (v) {
                                setDialogState(() {
                                  itm.done = v ?? false;
                                });
                              },
                            ),
                            Expanded(child: Text(itm.text)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () {
                                setDialogState(() {
                                  tempItems.removeAt(i);
                                });
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            );
          }

          return AlertDialog(
            title: Text(type == NoteType.regular ? 'Tambah Catatan Baru' : 'Buat To-Do'),
            contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (type == NoteType.regular)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: isFocused ? 420 : 360,
                      constraints: BoxConstraints(minHeight: isFocused ? 180 : 140),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isFocused ? const Color(0xFF0E4068) : const Color(0xFFCBD5E0),
                          width: isFocused ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isFocused ? const Color(0x220E4068) : const Color(0x14000000),
                            blurRadius: isFocused ? 18 : 10,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: TextField(
                        focusNode: focusNode,
                        controller: _controller.textController,
                        decoration: const InputDecoration(
                          hintText: 'Tulis catatanmu di sini...',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        autofocus: true,
                        maxLines: 6,
                      ),
                    ),

                  if (type == NoteType.todo) todoEditor(),

                  if (type == NoteType.regular) ...[
                    const SizedBox(height: 16),
                    const Text('Format Teks:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildFormatButton(
                          icon: Icons.format_bold,
                          isActive: _currentFormat.isBold,
                          onTap: () {
                            setDialogState(() {
                              _currentFormat = _currentFormat.copyWith(isBold: !_currentFormat.isBold);
                            });
                          },
                        ),
                        _buildFormatButton(
                          icon: Icons.format_italic,
                          isActive: _currentFormat.isItalic,
                          onTap: () {
                            setDialogState(() {
                              _currentFormat = _currentFormat.copyWith(isItalic: !_currentFormat.isItalic);
                            });
                          },
                        ),
                        _buildFormatButton(
                          icon: Icons.format_underlined,
                          isActive: _currentFormat.isUnderline,
                          onTap: () {
                            setDialogState(() {
                              _currentFormat = _currentFormat.copyWith(isUnderline: !_currentFormat.isUnderline);
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _controller.textController.clear();
                  Navigator.pop(context);
                },
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (type == NoteType.todo) {
                    final result = {
                      'title': _controller.textController.text,
                      'items': tempItems,
                    };
                    Navigator.pop(context, result);
                  } else {
                    setState(() {
                      _controller.addNote(
                        _controller.textController.text,
                        type,
                        _currentFormat,
                      );
                    });
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0E4068),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Simpan'),
              ),
            ],
          );
        });
      },
    ).then((result) {
      // handle todo creation result
      if (result is Map && result['title'] != null) {
        final title = result['title'] as String;
        final items = result['items'] as List<Subtask>?;
        if (items != null) {
          setState(() {
            _controller.addTodoWithSubtasks(title, items);
          });
        } else {
          // fallback: create empty todo file
          setState(() {
            _controller.addTodoFile(title);
          });
        }
      }
      // dispose local controllers
      itemController.dispose();
      focusNode.dispose();
    });
  }

  Widget _buildFormatButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0E4068) : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: isActive ? Colors.white : Colors.grey, size: 20),
      ),
    );
  }

  void _showEditNoteDialog(int index) {
    final note = _controller.notes[index];
    _controller.textController.text = note.text;
    _currentFormat = note.format;
    _controller.textController.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.textController.text.length),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final focusNode = FocusNode();
            bool isFocused = false;

            focusNode.addListener(() {
              setDialogState(() {});
            });

            isFocused = focusNode.hasFocus;

            return AlertDialog(
              title: const Text('Edit Catatan'),
              contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      width: isFocused ? 420 : 360,
                      constraints: BoxConstraints(minHeight: isFocused ? 180 : 140),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isFocused ? const Color(0xFF0E4068) : const Color(0xFFCBD5E0),
                          width: isFocused ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isFocused ? const Color(0x220E4068) : const Color(0x14000000),
                            blurRadius: isFocused ? 18 : 10,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: TextField(
                        focusNode: focusNode,
                        controller: _controller.textController,
                        decoration: const InputDecoration(
                          hintText: 'Ubah catatanmu di sini...',
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        autofocus: true,
                        maxLines: 6,
                      ),
                    ),
                    if (note.type == NoteType.regular) ...[
                      const SizedBox(height: 16),
                      const Text('Format Teks:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildFormatButton(
                            icon: Icons.format_bold,
                            isActive: _currentFormat.isBold,
                            onTap: () {
                              setDialogState(() {
                                _currentFormat = _currentFormat.copyWith(isBold: !_currentFormat.isBold);
                              });
                            },
                          ),
                          _buildFormatButton(
                            icon: Icons.format_italic,
                            isActive: _currentFormat.isItalic,
                            onTap: () {
                              setDialogState(() {
                                _currentFormat = _currentFormat.copyWith(isItalic: !_currentFormat.isItalic);
                              });
                            },
                          ),
                          _buildFormatButton(
                            icon: Icons.format_underlined,
                            isActive: _currentFormat.isUnderline,
                            onTap: () {
                              setDialogState(() {
                                _currentFormat = _currentFormat.copyWith(isUnderline: !_currentFormat.isUnderline);
                              });
                            },
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _controller.textController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _controller.updateNote(index, _controller.textController.text, _currentFormat);
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0E4068),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  TextStyle _buildTextStyle(TextFormat format) {
    return TextStyle(
      fontSize: 15,
      height: 1.3,
      color: const Color(0xFF1F2937),
      fontWeight: format.isBold ? FontWeight.bold : FontWeight.normal,
      fontStyle: format.isItalic ? FontStyle.italic : FontStyle.normal,
      decoration: format.isUnderline ? TextDecoration.underline : TextDecoration.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE7EBF0),
      appBar: AppBar(
        title: const Text('NOTE 2306095', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0E4068),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Catatan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0E4068))),
                  SizedBox(height: 8),
                  Text(
                    'Tulis dan simpan catatan',
                    style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _controller.notes.isEmpty
                  ? Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Text(
                          'Tidak ada catatan untuk ditampilkan. Tekan tombol + untuk membuat catatan baru.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _controller.notes.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        return _buildNoteCard(index);
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNoteTypeSelection,
        backgroundColor: const Color(0xFF0E4068),
        icon: const Icon(Icons.note_add, color: Colors.white),
        label: const Text('Catatan Baru', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildNoteCard(int index) {
    final note = _controller.notes[index];

    if (note.type == NoteType.todo) {
      // Render a single file-card; clicking navigates to detail page
      return InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TodoDetailPage(controller: _controller, fileIndex: index),
            ),
          ).then((_) => setState(() {}));
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.folder_open, color: Color(0xFF0E4068)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(note.text, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      '${note.subtasks.where((s) => !s.done).length} pending • ${note.subtasks.length} total',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Color(0xFF0E4068), size: 20),
                onPressed: () => _showEditNoteDialog(index),
                tooltip: 'Edit',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Color(0xFFB71C1C), size: 20),
                onPressed: () {
                  setState(() {
                    _controller.deleteNote(index);
                  });
                },
                tooltip: 'Hapus',
              ),
            ],
          ),
        ),
      );
    }

    // Regular note
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              note.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _buildTextStyle(note.format),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF0E4068), size: 20),
            onPressed: () => _showEditNoteDialog(index),
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFB71C1C), size: 20),
            onPressed: () {
              setState(() {
                _controller.deleteNote(index);
              });
            },
            tooltip: 'Hapus',
          ),
        ],
      ),
    );
  }
}

