import 'dart:async';
import '../widgets/glass/app_glass_surface.dart';
import '../widgets/glass/app_glass_button.dart';
import '../widgets/glass/app_glass_toolbar.dart';
import '../widgets/glass/app_glass_segmented_control.dart';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'note_edit_screen.dart';
import 'wishlist_edit_screen.dart';
import 'wishlist_hub_screen.dart';
import 'wishlist_view_screen.dart';
import '../services/wishlist_service.dart';
import '../widgets/wishlist_widgets.dart';
import 'note_view_screen.dart';
import 'profile_screen.dart';
import '../providers/notes_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../models/note_model.dart';
import '../models/note_filters.dart';
import '../services/api_config.dart';
import '../services/nfc_reader_service.dart';

class NotesGridScreen extends StatefulWidget {
  const NotesGridScreen({super.key});

  @override
  State<NotesGridScreen> createState() => _NotesGridScreenState();
}

class _NotesGridScreenState extends State<NotesGridScreen> {
  final _nfcReader = NfcReaderService();
  final _searchController = TextEditingController();
  NoteSection _section = NoteSection.all;
  DateTimeRange? _dateRange;
  bool _showGrid = true;
  bool _readingNfc = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      final token = Uri.base.queryParameters['wishlist'];
      if (token != null && RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(token)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => WishlistHubScreen(
                        initialLink: 'https://s-notes.ru/w/$token')));
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nfcReader.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: AppGlassBackdrop()),
        SafeArea(
            child: Column(children: [
          _buildFilters(),
          Expanded(
              child: Stack(children: [
            Positioned.fill(child: _buildNotes()),
            if (!keyboard)
              Positioned(
                  bottom: 12, left: 12, right: 12, child: _buildBottomBar()),
          ])),
        ])),
      ]),
    );
  }

  Widget _buildFilters() {
    final strings = context.strings;
    final locale = MaterialLocalizations.of(context);
    return Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppGlassSurface(
              padding: const EdgeInsets.all(6),
              child: Column(children: [
                TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        hintText: strings.searchNotesHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: strings.clearSearch,
                                icon: const Icon(Icons.close),
                                onPressed: () =>
                                    setState(() => _searchController.clear()))),
                    onChanged: (_) => setState(() {})),
                const SizedBox(height: 6),
                AppGlassSegmentedControl<NoteSection>(
                    surface: false,
                    value: _section,
                    options: {
                      for (final section in NoteSection.values)
                        section: switch (section) {
                          NoteSection.all => strings.allNotes,
                          NoteSection.incoming => strings.incomingNotes,
                          NoteSection.created => strings.createdNotes,
                          NoteSection.wishlists => strings.wishlists,
                          NoteSection.archived => strings.archive
                        }
                    },
                    onChanged: (section) => setState(() => _section = section)),
              ])),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            ActionChip(
                avatar: const Icon(Icons.date_range, size: 18),
                label: Text(_dateRange == null
                    ? strings.filterByDate
                    : '${locale.formatShortDate(_dateRange!.start)} – ${locale.formatShortDate(_dateRange!.end)}'),
                onPressed: _chooseDateFilter),
            if (_dateRange != null)
              ActionChip(
                  label: Text(strings.resetDateFilter),
                  onPressed: () => setState(() => _dateRange = null)),
          ]),
        ]));
  }

  Future<void> _chooseDateFilter() async {
    final strings = context.readStrings;
    final now = DateTime.now();
    final action = await showModalBottomSheet<String>(
        context: context,
        builder: (ctx) => SafeArea(
                child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final option in {
                  'all': strings.allDates,
                  'today': strings.today,
                  'week': strings.lastSevenDays,
                  'month': strings.lastThirtyDays,
                  'custom': strings.chooseDateRange
                }.entries)
                  ListTile(
                      title: Text(option.value),
                      onTap: () => Navigator.pop(ctx, option.key)),
              ],
            )));
    if (!mounted || action == null) return;
    if (action == 'custom') {
      final range = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2000),
          lastDate: DateTime(now.year + 1),
          initialDateRange: _dateRange);
      if (range != null && mounted) setState(() => _dateRange = range);
    } else {
      setState(() => _dateRange = action == 'all'
          ? null
          : DateTimeRange(
              start: DateTime(
                  now.year,
                  now.month,
                  now.day -
                      (action == 'week'
                          ? 6
                          : action == 'month'
                              ? 29
                              : 0)),
              end: now));
    }
  }

  Widget _buildNotes() {
    final allNotes = context.watch<NotesProvider>().notes;
    final notes = filterNotes(allNotes,
        section: _section,
        query: _searchController.text,
        start: _dateRange?.start,
        end: _dateRange?.end);
    if (notes.isEmpty) {
      if (allNotes.every((n) => n.isArchived) &&
          _section == NoteSection.all &&
          _dateRange == null &&
          _searchController.text.isEmpty) {
        return _buildEmptyState();
      }
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                  _section == NoteSection.archived &&
                          _searchController.text.isEmpty &&
                          _dateRange == null
                      ? context.strings.archiveEmpty
                      : context.strings.noMatchingNotes,
                  textAlign: TextAlign.center)));
    }

    if (!_showGrid) {
      return ListView.separated(
        itemCount: notes.length,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 112),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final note = notes[index];
          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => _openNote(note),
            onLongPress: () => _showNoteActions(note),
            child: _buildNoteRow(note),
          );
        },
      );
    }

    return _buildMasonryGrid(notes);
  }

  Widget _buildEmptyState() {
    final scheme = Theme.of(context).colorScheme;
    final strings = context.strings;
    return SingleChildScrollView(
        child: Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 80, left: 24, right: 24, bottom: 112),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.noNotesTitle,
            style: const TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              fontFamily: 'Georgia',
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            strings.noNotesSubtitle,
            style: TextStyle(
              fontSize: 18,
              color: scheme.onSurface.withValues(alpha: 0.68),
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildMasonryGrid(List<Note> notes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final columnWidth = (constraints.maxWidth - spacing * 3) / 2;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(spacing, spacing, spacing, 112),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: columnWidth,
                child: _buildMasonryColumn(notes, 0, columnWidth),
              ),
              const SizedBox(width: spacing),
              SizedBox(
                width: columnWidth,
                child: _buildMasonryColumn(notes, 1, columnWidth),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMasonryColumn(
    List<Note> notes,
    int startIndex,
    double columnWidth,
  ) {
    final children = <Widget>[];
    for (var index = startIndex; index < notes.length; index += 2) {
      final note = notes[index];
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SizedBox(
            height: _masonryTileHeight(index, columnWidth),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openNote(note),
              onLongPress: () => _showNoteActions(note),
              child: _buildNoteTile(note),
            ),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  double _masonryTileHeight(int index, double width) {
    const ratios = [1.56, 1.08, 1.35, 1.72, 1.2, 1.46];
    final ratio = ratios[index % ratios.length];
    return (width * ratio).clamp(132.0, 280.0).toDouble();
  }

  Future<void> _openNote(Note note, {bool editWishlist = false}) async {
    final notesProvider = context.read<NotesProvider>();
    final authToken = context.read<AuthProvider>().token;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    var noteToOpen = note;
    if (note.hasProtection) {
      final password = await _showProtectedNoteDialog();
      if (password == null) return;
      if (!mounted) return;

      try {
        noteToOpen = await notesProvider.verifyNotePassword(
          note,
          password: password,
          token: authToken,
        );
      } catch (e) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
              content: Text(context.readStrings.errorMessage(e)),
              backgroundColor: Colors.red[700]),
        );
        return;
      }
    }

    if (!mounted) return;
    navigator.push(
      MaterialPageRoute(
        builder: (_) => noteToOpen.isWishlist
            ? editWishlist
                ? !noteToOpen.hasProtection &&
                        !noteToOpen.isHidden &&
                        !noteToOpen.isArchived &&
                        !noteToOpen.isPending &&
                        !noteToOpen.id.startsWith('guest_') &&
                        !noteToOpen.id.startsWith('local_')
                    ? WishlistTeamScreen(
                        noteId: noteToOpen.id, editImmediately: true)
                    : WishlistEditScreen(initialNote: noteToOpen)
                : WishlistViewScreen(note: noteToOpen)
            : NoteViewScreen(
                note: noteToOpen,
                initiallyUnlocked: noteToOpen.hasProtection,
              ),
      ),
    );
  }

  Future<String?> _showProtectedNoteDialog() {
    return showDialog<String>(
      context: context,
      builder: (_) => const _ProtectedNotePasswordDialog(),
    );
  }

  void _showNoteActions(Note note) {
    final strings = context.readStrings;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(strings.edit),
              onTap: () async {
                Navigator.pop(sheetContext);
                if (note.isWishlist) {
                  await _openNote(note, editWishlist: true);
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NoteEditScreen(initialNote: note),
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(note.isArchived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined),
              title: Text(
                  note.isArchived ? strings.restoreNote : strings.archiveNote),
              onTap: () {
                Navigator.pop(sheetContext);
                _setArchived(note);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: Text(
                strings.delete,
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _showDeleteDialog(note);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setArchived(Note note) async {
    final strings = context.readStrings;
    try {
      if (note.isWishlist &&
          !note.isArchived &&
          !note.isPending &&
          !note.id.startsWith('guest_')) {
        final token = context.read<AuthProvider>().token;
        if (token != null) {
          final state = await WishlistService().request(note.id, token);
          if (!mounted) return;
          if (state.active &&
              !await wishlistConfirm(
                  context, strings.wishlistRevocationWarning)) {
            return;
          }
          if (!mounted) return;
        }
      }
      await context.read<NotesProvider>().setArchived(note.id,
          archived: !note.isArchived,
          token: context.read<AuthProvider>().token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              note.isArchived ? strings.noteRestored : strings.noteArchived)));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.errorMessage(error))));
    }
  }

  void _showDeleteDialog(Note note) {
    final strings = context.readStrings;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.deleteNoteQuestion),
        content: Text(
          note.title.isNotEmpty ? '«${note.title}»' : strings.noteWillBeDeleted,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () {
              final messenger = ScaffoldMessenger.of(context);
              final provider = context.read<NotesProvider>();
              final token = context.read<AuthProvider>().token;
              Navigator.pop(ctx);
              provider.deleteNote(note.id, token: token).catchError((e) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('$e'),
                    backgroundColor: Colors.red[700],
                  ),
                );
              });
            },
            child: Text(
              strings.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Color _noteForeground(Note note, {bool image = false}) {
    if (image) return Colors.white;
    final background = Color.alphaBlend(note.color.withValues(alpha: .85),
        Theme.of(context).scaffoldBackgroundColor);
    return background.computeLuminance() > .179 ? Colors.black : Colors.white;
  }

  Widget _buildNoteTile(Note note) {
    final imageProvider = _noteImageProvider(note);
    final strings = context.strings;
    final foreground = _noteForeground(note, image: imageProvider != null);

    return DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: note.color.withValues(alpha: 0.85),
                image: imageProvider != null
                    ? DecorationImage(
                        image: imageProvider,
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                            Colors.black.withValues(alpha: .62),
                            BlendMode.darken))
                    : null,
              ),
              padding: const EdgeInsets.all(8),
              child: Stack(
                children: [
                  if (note.hasProtection)
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.lock, size: 32),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: 108,
                              child: Text(
                                strings.protectedNoteMultiline,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (note.hasProtection)
                    Positioned(
                      top: 0,
                      right: note.isPending ? 24 : 0,
                      child: Tooltip(
                        message: strings.protectedNote,
                        child: const Icon(Icons.lock, size: 18),
                      ),
                    ),
                  if (!note.hasProtection && note.title.isNotEmpty)
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: note.isPending ? 22 : 0,
                          bottom: note.isVoice || note.isVideo ? 22 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Georgia',
                              ),
                            ),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Text(
                                _notePreview(note),
                                maxLines: 5,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 14,
                                    color: foreground.withValues(alpha: .87)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (note.isPending)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Tooltip(
                        message: strings.notUploaded,
                        child: const Icon(
                          Icons.cloud_off,
                          size: 18,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  if (!note.hasProtection &&
                      (note.isVoice || note.isVideo || note.isWishlist))
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: _MediaBadges(note: note, compact: true),
                    ),
                ],
              ),
            )));
  }

  Widget _buildNoteRow(Note note) {
    final imageProvider = _noteImageProvider(note);
    final strings = context.strings;
    final foreground = _noteForeground(note);
    final title = note.hasProtection
        ? strings.protectedNote
        : (note.title.isNotEmpty ? note.title : strings.noTitle);
    final body =
        note.hasProtection ? strings.enterPasswordToView : _notePreview(note);

    return DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: Container(
              height: 92,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: note.color.withValues(alpha: 0.85),
              ),
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 72,
                      height: 72,
                      color: Colors.black.withValues(alpha: 0.08),
                      child: imageProvider != null
                          ? Image(image: imageProvider, fit: BoxFit.cover)
                          : Icon(
                              note.hasProtection
                                  ? Icons.lock_outline
                                  : Icons.sticky_note_2_outlined,
                              size: 28,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Georgia',
                                ),
                              ),
                            ),
                            if (note.hasProtection) ...[
                              const SizedBox(width: 8),
                              Tooltip(
                                message: strings.protectedNote,
                                child: const Icon(Icons.lock, size: 18),
                              ),
                            ],
                            if (note.isPending) ...[
                              const SizedBox(width: 8),
                              Tooltip(
                                message: strings.notUploaded,
                                child: const Icon(
                                  Icons.cloud_off,
                                  size: 18,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          body.isNotEmpty ? body : strings.noText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: foreground.withValues(alpha: .87),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!note.hasProtection &&
                      (note.isVoice || note.isVideo || note.isWishlist)) ...[
                    const SizedBox(width: 8),
                    _MediaBadges(note: note),
                  ],
                ],
              ),
            )));
  }

  ImageProvider? _noteImageProvider(Note note) {
    if (note.hasProtection || note.imagePath == null) return null;

    final path = note.imagePath!;
    if (path.startsWith('assets/')) {
      return AssetImage(path);
    }
    if (isRemoteMedia(path)) {
      final token = context.read<AuthProvider>().token;
      return NetworkImage(
        resolveMediaUrl(path),
        headers: token == null || token.isEmpty
            ? null
            : {'Authorization': 'Bearer $token'},
      );
    }
    if (kIsWeb) return NetworkImage(path);
    return FileImage(File(path));
  }

  String _plainTextPreview(String markdown) {
    return markdown
        .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]+\)'), '')
        .replaceAllMapped(
          RegExp(r'\[([^\]]+)\]\([^)]+\)'),
          (match) => match.group(1) ?? '',
        )
        .replaceAll(RegExp(r'[*_`>#-]'), '')
        .replaceAll(RegExp(r'\[[ xX]\]'), '')
        .trim();
  }

  Widget _buildBottomBar() {
    final notesProvider = context.watch<NotesProvider>();
    final strings = context.strings;
    return AppGlassToolbar(children: [
      AppGlassButton(
          tooltip: strings.profile,
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ProfileScreen())),
          child: MediaQuery.sizeOf(context).width >= 420 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 18
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.person),
                  const SizedBox(width: 8),
                  Text(strings.profile)
                ])
              : const Icon(Icons.person)),
      if (!context.watch<AuthProvider>().isGuest)
        _HiddenNotesButton(
            active: notesProvider.isHiddenNotesVisible,
            loading: _readingNfc || notesProvider.unlockingHiddenNotes,
            remaining: notesProvider.hiddenSessionRemaining,
            onPressed: _toggleHiddenNotes),
      AppGlassButton(
          tooltip: _showGrid ? strings.showList : strings.showGrid,
          onPressed: () => setState(() => _showGrid = !_showGrid),
          child: Icon(_showGrid ? Icons.view_list : Icons.grid_view)),
      _buildFabMenu(),
    ]);
  }

  Future<void> _toggleHiddenNotes() async {
    if (_readingNfc) return;

    final notesProvider = context.read<NotesProvider>();
    final token = context.read<AuthProvider>().token;

    if (notesProvider.isHiddenNotesVisible) {
      await notesProvider.lockHiddenNotes(token: token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.readStrings.hiddenNotesHidden)),
      );
      return;
    }

    var dialogOpen = true;
    setState(() => _readingNfc = true);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return _NfcWaitingDialog(
            onCancel: () {
              _nfcReader.cancel();
              Navigator.pop(dialogContext);
            },
          );
        },
      ).whenComplete(() => dialogOpen = false),
    );

    try {
      await Future<void>.delayed(Duration.zero);
      final payload = await _nfcReader.readUnlockPayload();
      if (!mounted) return;
      if (dialogOpen) Navigator.of(context, rootNavigator: true).pop();

      await notesProvider.unlockHiddenNotes(
        payload: payload,
        token: token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.readStrings.hiddenNotesOpened)),
      );
    } catch (e) {
      if (!mounted) return;
      if (dialogOpen) Navigator.of(context, rootNavigator: true).pop();
      if (!e.toString().contains('Сканирование отменено')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(context.readStrings.errorMessage(e)),
              backgroundColor: Colors.red[700]),
        );
      }
    } finally {
      if (mounted) setState(() => _readingNfc = false);
    }
  }

  String _notePreview(Note note) {
    if (note.isWishlist && !note.hasProtection) {
      try {
        return '${context.readStrings.wishlistItemsLabel}: ${note.wishlist.items.length}\n${_plainTextPreview(note.body)}';
      } catch (_) {
        return context.readStrings.wishlistUnsupported;
      }
    }
    return _plainTextPreview(note.body);
  }

  Future<void> _createNote() async {
    final s = context.readStrings;
    final wishlist = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (ctx) => AppGlassSheet(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              ListTile(
                  leading: const Icon(Icons.note_add_outlined),
                  title: Text(s.ordinaryNote),
                  onTap: () => Navigator.pop(ctx, 'note')),
              ListTile(
                  leading: const Icon(Icons.card_giftcard),
                  title: Text(s.wishlist),
                  onTap: () => Navigator.pop(ctx, 'wishlist')),
              ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: Text(s.wishlistHub),
                  onTap: () => Navigator.pop(ctx, 'hub')),
            ])));
    if (wishlist == null || !mounted) return;
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => wishlist == 'hub'
                ? const WishlistHubScreen()
                : wishlist == 'wishlist'
                    ? const WishlistEditScreen()
                    : const NoteEditScreen()));
  }

  Widget _buildFabMenu() => AppGlassButton(
      prominent: true,
      tooltip: context.strings.ordinaryNote,
      onPressed: _createNote,
      child: const Icon(Icons.add, size: 28));
}

class _MediaBadges extends StatelessWidget {
  final Note note;
  final bool compact;

  const _MediaBadges({
    required this.note,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final icons = <IconData>[
      if (note.isWishlist) Icons.card_giftcard,
      if (note.isVoice) Icons.mic,
      if (note.isVideo) Icons.video_library_outlined,
    ];
    if (icons.isEmpty) return const SizedBox.shrink();

    final iconWidgets = icons
        .map(
          (icon) => Icon(
            icon,
            size: compact ? 14 : 20,
            color: compact
                ? Colors.white
                : DefaultTextStyle.of(context).style.color,
          ),
        )
        .toList();

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < iconWidgets.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          iconWidgets[i],
        ],
      ],
    );

    if (!compact) return content;

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: const BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: content,
    );
  }
}

class _HiddenNotesButton extends StatelessWidget {
  final bool active;
  final bool loading;
  final Duration remaining;
  final VoidCallback onPressed;

  const _HiddenNotesButton({
    required this.active,
    required this.loading,
    required this.remaining,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final tooltip = active
        ? context.strings.hideHiddenWithRemaining(_formatRemaining(remaining))
        : context.strings.showHiddenByNfc;
    return AppGlassButton(
      tooltip: tooltip,
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(active ? Icons.visibility : Icons.visibility_off),
    );
  }

  String _formatRemaining(Duration value) {
    if (value <= Duration.zero) return '0:00';
    final minutes = value.inMinutes;
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _NfcWaitingDialog extends StatelessWidget {
  final VoidCallback onCancel;

  const _NfcWaitingDialog({required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.strings.nfcWaitingTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 38,
            height: 38,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 18),
          Text(
            context.strings.nfcWaitingMessage,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: onCancel,
          child: Text(context.strings.cancel),
        ),
      ],
    );
  }
}

class _ProtectedNotePasswordDialog extends StatefulWidget {
  const _ProtectedNotePasswordDialog();

  @override
  State<_ProtectedNotePasswordDialog> createState() =>
      _ProtectedNotePasswordDialogState();
}

class _ProtectedNotePasswordDialogState
    extends State<_ProtectedNotePasswordDialog> {
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.strings.protectedNote),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.strings.enterPasswordToReadNote),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              autofocus: true,
              decoration: InputDecoration(
                labelText: context.strings.password,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              onSubmitted: (value) => Navigator.pop(context, value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _passwordCtrl.text),
          child: Text(context.strings.open),
        ),
      ],
    );
  }
}
