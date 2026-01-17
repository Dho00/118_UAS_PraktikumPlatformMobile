import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';
import '../services/note_service.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({Key? key, this.note}) : super(key: key);

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen>
    with SingleTickerProviderStateMixin {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _noteService = NoteService();

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  DateTime _selectedDateTime = DateTime.now();
  bool _loading = false;

  bool get _isEdit => widget.note != null;

  @override
  void initState() {
    super.initState();

    if (_isEdit) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _selectedDateTime = widget.note!.date;
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_titleController.text.trim().length < 3 ||
        _contentController.text.trim().length < 5) return;

    setState(() => _loading = true);

    final note = Note(
      id: _isEdit
          ? widget.note!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      date: _selectedDateTime,
    );

    final ok = _isEdit
        ? await _noteService.updateNote(note)
        : await _noteService.addNote(note);

    setState(() => _loading = false);

    if (ok && mounted) Navigator.pop(context, true);
  }

  // ================= UI COMPONENT =================

  Widget _glass({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white24),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Catatan' : 'Catatan Baru'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    _glass(
                      child: TextField(
                        controller: _titleController,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 18),
                        decoration: const InputDecoration(
                          hintText: 'Judul catatan',
                          hintStyle: TextStyle(color: Colors.white60),
                          border: InputBorder.none,
                          prefixIcon:
                              Icon(Icons.title_rounded, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ===== DATE & TIME =====
                    _glass(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Tanggal & Waktu',
                            style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _dateButton(),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _timeButton(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                    _glass(
                      child: TextField(
                        controller: _contentController,
                        maxLines: 8,
                        style:
                            const TextStyle(color: Colors.white, height: 1.4),
                        decoration: const InputDecoration(
                          hintText: 'Tulis catatanmu di sini...',
                          hintStyle: TextStyle(color: Colors.white60),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.black,
        onPressed: _loading ? null : _save,
        icon: _loading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.save_rounded),
        label: Text(_isEdit ? 'Update' : 'Simpan'),
      ),
    );
  }

  // ================= DATE TIME BUTTON =================

  Widget _dateButton() {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      icon: const Icon(Icons.calendar_today, size: 18),
      label: Text(DateFormat('dd MMM yyyy').format(_selectedDateTime)),
      onPressed: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: _selectedDateTime,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (d != null) {
          setState(() {
            _selectedDateTime = DateTime(
              d.year,
              d.month,
              d.day,
              _selectedDateTime.hour,
              _selectedDateTime.minute,
            );
          });
        }
      },
    );
  }

  Widget _timeButton() {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      icon: const Icon(Icons.schedule, size: 18),
      label:
          Text(DateFormat('HH:mm').format(_selectedDateTime)),
      onPressed: () async {
        final t = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
        );
        if (t != null) {
          setState(() {
            _selectedDateTime = DateTime(
              _selectedDateTime.year,
              _selectedDateTime.month,
              _selectedDateTime.day,
              t.hour,
              t.minute,
            );
          });
        }
      },
    );
  }
}
