import 'package:flutter/material.dart';
import '../controllers/note_controller.dart';

class TodoDetailPage extends StatefulWidget {
  final NoteController controller;
  final int fileIndex;

  const TodoDetailPage({super.key, required this.controller, required this.fileIndex});

  @override
  State<TodoDetailPage> createState() => _TodoDetailPageState();
}

class _TodoDetailPageState extends State<TodoDetailPage> {
  late final NoteItem file;

  @override
  void initState() {
    super.initState();
    file = widget.controller.notes[widget.fileIndex];
  }

  void _showAddSubtaskDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah Subtugas'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Tulis subtugas...'),
            autofocus: true,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    widget.controller.addSubtask(widget.fileIndex, text);
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }

  void _showEditSubtaskDialog(int index) {
    final editController = TextEditingController(text: widget.controller.notes[widget.fileIndex].subtasks[index].text);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Subtugas'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(hintText: 'Ubah teks subtugas...'),
            autofocus: true,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                final text = editController.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    widget.controller.updateSubtask(widget.fileIndex, index, text);
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fileRef = widget.controller.notes[widget.fileIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          fileRef.text,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0E4068),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView.separated(
          itemCount: fileRef.subtasks.length,
          separatorBuilder: (_, __) => const Divider(height: 8),
          itemBuilder: (context, index) {
            final sub = fileRef.subtasks[index];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              leading: Checkbox(
                value: sub.done,
                onChanged: (v) {
                  setState(() {
                    widget.controller.toggleSubtask(widget.fileIndex, index, v);
                  });
                },
              ),
              title: Text(
                sub.text,
                style: TextStyle(
                  decoration: sub.done ? TextDecoration.lineThrough : TextDecoration.none,
                  color: sub.done ? Colors.grey : const Color.fromARGB(221, 0, 0, 0),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Color(0xFF0E4068)),
                    onPressed: () => _showEditSubtaskDialog(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () {
                      setState(() {
                        widget.controller.deleteSubtask(widget.fileIndex, index);
                      });
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSubtaskDialog,
        backgroundColor: const Color(0xFF0E4068),
        child: const Icon(Icons.add),
      ),
    );
  }
}
