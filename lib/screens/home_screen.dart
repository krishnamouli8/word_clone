// home_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:word_clone/models/recent_doc.dart';
import 'package:word_clone/services/file_service.dart';
import 'package:word_clone/services/storage_service.dart';
import 'package:word_clone/widgets/app_toolbar.dart';
import 'package:word_clone/widgets/status_bar.dart';
import 'package:word_clone/widgets/recent_docs_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late quill.QuillController _controller;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _editorScrollController = ScrollController();

  // Services
  final FileService _fileService = FileService();
  final StorageService _storageService = StorageService();

  // State
  String? _currentFilePath;
  String _currentFileName = 'Untitled';
  bool _isSaving = false;
  bool _showRecentDocs = false;
  List<RecentDoc> _recentDocs = [];

  // Stats
  int _wordCount = 0;
  int _charCount = 0;
  int _pageCount = 1;

  @override
  void initState() {
    super.initState();
    _controller = quill.QuillController.basic();
    _controller.addListener(_updateStats);
    _loadRecentDocs();
    _updateStats(); // Initial stats
  }

  @override
  void dispose() {
    _controller.removeListener(_updateStats);
    _controller.dispose();
    _focusNode.dispose();
    _editorScrollController.dispose();
    super.dispose();
  }

  void _updateStats() {
    final String text = _controller.document.toPlainText();
    final words = text.trim().isEmpty
        ? 0
        : text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final chars = text.length;
    final pages = (words / 500).ceil().clamp(1, 9999);

    if (mounted) {
      setState(() {
        _wordCount = words;
        // many quill documents include a trailing newline; keep your previous logic of subtracting 1
        _charCount = (chars > 0) ? chars - 1 : 0;
        _pageCount = pages;
      });
    }
  }

  Future<void> _loadRecentDocs() async {
    final docs = await _storageService.getRecentDocs();
    if (mounted) {
      setState(() {
        _recentDocs = docs;
      });
    }
  }

  void _showNotification(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red[400] : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        width: 400,
      ),
    );
  }

  // --- File Operations ---
  void _handleNew() {
    setState(() {
      // dispose previous listeners to avoid leaks
      _controller.removeListener(_updateStats);
      _controller = quill.QuillController.basic();
      _controller.addListener(_updateStats);
      _currentFilePath = null;
      _currentFileName = 'Untitled';
      _updateStats();
    });
    _showNotification('New document created');
  }

  Future<void> _handleOpen() async {
    final result = await _fileService.openFileDialog();
    if (result != null) {
      _openDocument(result['document'], result['path'], result['name']);
    }
  }

  Future<void> _handleOpenRecent(RecentDoc doc) async {
    final result = await _fileService.readFile(doc.path);
    if (result != null) {
      _openDocument(result['document'], result['path'], result['name']);
      setState(() => _showRecentDocs = false);
    } else {
      _showNotification('Failed to open file.', isError: true);
    }
  }

  void _openDocument(quill.Document doc, String path, String name) {
    setState(() {
      _controller.removeListener(_updateStats);
      _controller = quill.QuillController(document: doc, selection: const TextSelection.collapsed(offset: 0));
      _controller.addListener(_updateStats);
      _currentFilePath = path;
      _currentFileName = name;
    });
    _storageService.addToRecent(path, name);
    _loadRecentDocs();
    _showNotification('Opened: $name');
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      if (_currentFilePath == null) {
        final path = await _fileService.saveFileDialog(_controller.document);
        if (path != null) {
          final name = path.split(Platform.pathSeparator).last;
          setState(() {
            _currentFilePath = path;
            _currentFileName = name;
          });
          await _storageService.addToRecent(path, name);
          await _loadRecentDocs();
          _showNotification('Saved: $name');
        }
      } else {
        await _fileService.saveFile(_currentFilePath!, _controller.document);
        _showNotification('Saved: $_currentFileName');
      }
    } catch (e) {
      _showNotification('Failed to save file', isError: true);
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF5F5F0),
          body: SafeArea(
            child: Column(
              children: [
                // --- Header ---
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      if (MediaQuery.of(context).size.width > 400)
                        Text('Word Clone',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange[800])),
                      if (MediaQuery.of(context).size.width > 400) const SizedBox(width: 24),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _HeaderBtn(label: 'New', onTap: _handleNew),
                              _HeaderBtn(label: 'Open', onTap: _handleOpen),
                              _HeaderBtn(
                                label: _isSaving ? 'Saving...' : 'Save',
                                onTap: _handleSave,
                                isPrimary: true,
                              ),
                              _HeaderBtn(label: 'Recent', onTap: () => setState(() => _showRecentDocs = true)),
                            ],
                          ),
                        ),
                      ),
                      if (MediaQuery.of(context).size.width > 600)
                        Text(
                          _currentFileName,
                          style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1),

                // --- Toolbar ---
                AppToolbar(controller: _controller),

                // --- Responsive Editor Area ---
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final bool isDesktop = constraints.maxWidth > 850;
                      final double containerWidth = isDesktop ? 816 : constraints.maxWidth;

                      final EdgeInsets contentPadding =
                          isDesktop ? const EdgeInsets.all(96) : const EdgeInsets.symmetric(horizontal: 16, vertical: 24);

                      final List<BoxShadow>? shadows = isDesktop
                          ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]
                          : null;

                      final EdgeInsets margin = isDesktop ? const EdgeInsets.symmetric(vertical: 24) : EdgeInsets.zero;

                      return Container(
                        color: const Color(0xFFF5F5F0),
                        width: double.infinity,
                        child: SingleChildScrollView(
                          // Padding to allow scrolling past the end
                          padding: isDesktop ? null : const EdgeInsets.only(bottom: 400),
                          child: Center(
                            child: Container(
                              width: containerWidth,
                              constraints: BoxConstraints(minHeight: isDesktop ? 1056 : constraints.maxHeight),
                              margin: margin,
                              padding: contentPadding,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: shadows,
                              ),
                              // <-- Use the explicit QuillEditor constructor (stable across versions)
                              child: quill.QuillEditor(
                                controller: _controller,
                                scrollController: _editorScrollController,
                                scrollable: false, // editor won't handle its own scroll; outer SingleChildScrollView will
                                focusNode: _focusNode,
                                autoFocus: true,
                                readOnly: false,
                                expands: false,
                                padding: EdgeInsets.zero,
                                placeholder: 'Start typing your document...',
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // --- Status Bar ---
                StatusBar(wordCount: _wordCount, charCount: _charCount, pageCount: _pageCount),
              ],
            ),
          ),
        ),

        // Recent Docs Modal
        if (_showRecentDocs)
          RecentDocsModal(
            docs: _recentDocs,
            onOpen: _handleOpenRecent,
            onClose: () => setState(() => _showRecentDocs = false),
          ),
      ],
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _HeaderBtn({required this.label, required this.onTap, this.isPrimary = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: isPrimary ? Colors.orange[800] : Colors.transparent,
          foregroundColor: isPrimary ? Colors.white : Colors.grey[800],
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          minimumSize: const Size(0, 32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        child: Text(label),
      ),
    );
  }
}
