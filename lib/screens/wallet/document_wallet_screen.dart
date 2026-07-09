import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/wallet_document_model.dart';
import '../../services/buddy_api_service.dart';

// ── Palette ───────────────────────────────────────────────────────────────────
const _bgTop     = Color(0xFF002F3A);
const _bgBot     = Color(0xFF000D12);
const _surface   = Color(0xFF0A2A38);
const _surfaceEl = Color(0xFF1A3A4A);
const _border    = Color(0xFF1C4A56);
const _verdigris = Color(0xFF1B998B);
const _white     = Color(0xFFFFFFFF);
const _textSec   = Color(0xFF9A9A9A);
const _textTer   = Color(0xFF4A4A4A);
const _crimson   = Color(0xFFFF3B30);
const _amber     = Color(0xFFCB9A2D);

// ─────────────────────────────────────────────────────────────────────────────
class DocumentWalletScreen extends ConsumerStatefulWidget {
  const DocumentWalletScreen({super.key});

  @override
  ConsumerState<DocumentWalletScreen> createState() =>
      _DocumentWalletScreenState();
}

class _DocumentWalletScreenState
    extends ConsumerState<DocumentWalletScreen> {

  List<WalletDocumentModel> _docs   = [];
  bool    _loading = true;
  String? _error;
  final Set<int> _deletingIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final docs = await BuddyApiService.instance.getWalletDocuments();
      if (mounted) setState(() { _docs = docs; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ── Delete ─────────────────────────────────────────────────────────────────
  Future<void> _confirmDelete(WalletDocumentModel doc) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _DeleteSheet(filename: doc.filename),
    );
    if (confirmed == true) await _deleteDoc(doc);
  }

  Future<void> _deleteDoc(WalletDocumentModel doc) async {
    setState(() => _deletingIds.add(doc.id));
    try {
      await BuddyApiService.instance.deleteWalletDocument(doc.id);
      if (!mounted) return;
      setState(() {
        _docs.removeWhere((d) => d.id == doc.id);
        _deletingIds.remove(doc.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Deleted "${_trimName(doc.filename)}"',
            style: GoogleFonts.inter(fontSize: 13)),
        backgroundColor: _surfaceEl,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
      ));
    } catch (_) {
      if (!mounted) return;
      setState(() => _deletingIds.remove(doc.id));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Delete failed. Try again.',
            style: GoogleFonts.inter(fontSize: 13)),
        backgroundColor: _crimson,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ));
    }
  }

  String _trimName(String name) =>
      name.length > 28 ? '${name.substring(0, 26)}…' : name;

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, Color(0xFF001E29), _bgBot],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildInfoBanner(),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: _white, size: 16),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Document Wallet',
                    style: GoogleFonts.poppins(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: _white)),
                Text('${_docs.length} file${_docs.length == 1 ? '' : 's'} in Drive',
                    style: GoogleFonts.inter(fontSize: 12, color: _textSec)),
              ],
            ),
          ),
          GestureDetector(
            onTap: _load,
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _border),
              ),
              child: const Icon(Icons.refresh_rounded, color: _textSec, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _verdigris.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _verdigris.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.drive_file_move_rounded, color: _verdigris, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Files uploaded via Buddy chat are saved to your '
              'Google Drive and indexed here.',
              style: GoogleFonts.inter(fontSize: 12, color: _textSec, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _verdigris, strokeWidth: 2));
    }
    if (_error != null) return _buildError();
    if (_docs.isEmpty)  return _buildEmpty();

    return RefreshIndicator(
      color: _verdigris,
      backgroundColor: _surface,
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        itemCount: _docs.length,
        itemBuilder: (_, i) {
          final doc = _docs[i];
          return Dismissible(
            key: ValueKey(doc.id),
            direction: DismissDirection.endToStart,
            dismissThresholds: const {DismissDirection.endToStart: 0.40},
            confirmDismiss: (_) async { _confirmDelete(doc); return false; },
            background: _SwipeDeleteBackground(),
            child: _DocCard(
              doc: doc,
              isDeleting: _deletingIds.contains(doc.id),
              onOpen: doc.webViewLink != null
                  ? () => _openLink(doc.webViewLink!)
                  : null,
              onDelete: _deletingIds.contains(doc.id)
                  ? null
                  : () => _confirmDelete(doc),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: _surfaceEl, shape: BoxShape.circle,
              border: Border.all(color: _border),
            ),
            child: const Icon(Icons.folder_open_rounded, color: _textSec, size: 34),
          ),
          const SizedBox(height: 20),
          Text('No documents yet',
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600, color: _white)),
          const SizedBox(height: 8),
          Text(
            'Upload a PDF, image, or document in Buddy chat '
            '(tap the + button) to see it here.',
            style: GoogleFonts.inter(fontSize: 13, color: _textSec, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ]),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_rounded, color: _textSec, size: 48),
          const SizedBox(height: 16),
          Text('Could not load documents',
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600, color: _white)),
          const SizedBox(height: 8),
          Text('Check your connection and try again.',
              style: GoogleFonts.inter(fontSize: 13, color: _textSec)),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _load,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                  color: _verdigris, borderRadius: BorderRadius.circular(20)),
              child: Text('Retry',
                  style: GoogleFonts.inter(
                      fontSize: 13, color: _white,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Swipe-left background
// ─────────────────────────────────────────────────────────────────────────────
class _SwipeDeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: _crimson.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _crimson.withOpacity(0.40)),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.delete_outline_rounded, color: _crimson, size: 24),
        const SizedBox(height: 4),
        Text('Delete',
            style: GoogleFonts.inter(
                fontSize: 11, color: _crimson, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Delete confirmation bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _DeleteSheet extends StatelessWidget {
  final String filename;
  const _DeleteSheet({required this.filename});

  @override
  Widget build(BuildContext context) {
    final short = filename.length > 38
        ? '${filename.substring(0, 36)}…'
        : filename;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(
              color: _crimson.withOpacity(0.12), shape: BoxShape.circle),
          child: const Icon(Icons.delete_outline_rounded,
              color: _crimson, size: 26),
        ),
        const SizedBox(height: 16),
        Text('Delete Document?',
            style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.w700, color: _white)),
        const SizedBox(height: 8),
        Text(
          '"$short" will be removed from your wallet.\n'
          'The file in Google Drive will not be affected.',
          style: GoogleFonts.inter(
              fontSize: 13, color: _textSec, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context, false),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                  color: _surfaceEl,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                alignment: Alignment.center,
                child: Text('Cancel',
                    style: GoogleFonts.inter(
                        fontSize: 14, color: _textSec,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: () => Navigator.pop(context, true),
              child: Container(
                height: 46,
                decoration: BoxDecoration(
                    color: _crimson,
                    borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Text('Delete',
                    style: GoogleFonts.inter(
                        fontSize: 14, color: _white,
                        fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 8),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Thumbnail fetcher
// Routes through the Wyle backend (/v1/document-wallet/documents/{id}/thumbnail)
// so the server fetches from Google Drive server-side.  This avoids the CORS
// restriction that blocks direct browser fetches to drive.google.com.
// Falls back gracefully to the icon preview if the endpoint isn't available.
// ─────────────────────────────────────────────────────────────────────────────
class _ThumbnailLoader extends StatefulWidget {
  final WalletDocumentModel doc;
  final double height;

  const _ThumbnailLoader({required this.doc, this.height = 170});

  @override
  State<_ThumbnailLoader> createState() => _ThumbnailLoaderState();
}

class _ThumbnailLoaderState extends State<_ThumbnailLoader> {
  late Future<Uint8List?> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetchThumbnail();
  }

  Future<Uint8List?> _fetchThumbnail() async {
    // Route through the Wyle API — the backend fetches from Google Drive
    // server-side using the user's stored credentials.  The Wyle API has
    // proper CORS headers, so this works on both web and mobile.
    return BuddyApiService.instance.getWalletDocumentThumbnail(widget.doc.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          // Shimmer skeleton while loading
          return _PreviewSkeleton(height: widget.height);
        }

        final bytes = snap.data;
        if (bytes != null && bytes.isNotEmpty) {
          // Actual image thumbnail
          return ClipRRect(
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14)),
            child: SizedBox(
              height: widget.height,
              width: double.infinity,
              child: Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            ),
          );
        }

        // Fallback: styled icon preview
        return _IconPreview(
            mimeType: widget.doc.mimeType, height: widget.height);
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shimmer skeleton — shown while thumbnail is loading
// ─────────────────────────────────────────────────────────────────────────────
class _PreviewSkeleton extends StatefulWidget {
  final double height;
  const _PreviewSkeleton({required this.height});

  @override
  State<_PreviewSkeleton> createState() => _PreviewSkeletonState();
}

class _PreviewSkeletonState extends State<_PreviewSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          color: Color.lerp(
            const Color(0xFF0F2F3D),
            const Color(0xFF1A3A4A),
            _anim.value,
          ),
        ),
        child: const Center(
          child: SizedBox(
            width: 24, height: 24,
            child: CircularProgressIndicator(
                color: _verdigris, strokeWidth: 2),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Icon preview (for non-image or failed thumbnails)
// ─────────────────────────────────────────────────────────────────────────────
class _IconPreview extends StatelessWidget {
  final String mimeType;
  final double height;
  const _IconPreview({required this.mimeType, required this.height});

  @override
  Widget build(BuildContext context) {
    final accent = _fileAccentColor(mimeType);
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: accent.withOpacity(0.07),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        border: Border(bottom: BorderSide(color: accent.withOpacity(0.15))),
      ),
      child: Center(
        child: Container(
          width: 72, height: 72,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withOpacity(0.30)),
          ),
          child: Icon(_fileIcon(mimeType), color: accent, size: 36),
        ),
      ),
    );
  }

  IconData _fileIcon(String mime) {
    if (mime.startsWith('image/'))     return Icons.image_rounded;
    if (mime == 'application/pdf')     return Icons.picture_as_pdf_rounded;
    if (mime.contains('word') ||
        mime.contains('docx') ||
        mime.contains('document'))     return Icons.description_rounded;
    if (mime.contains('sheet') ||
        mime.contains('excel') ||
        mime.contains('spreadsheet'))  return Icons.table_chart_rounded;
    return Icons.insert_drive_file_rounded;
  }

  Color _fileAccentColor(String mime) {
    if (mime.startsWith('image/'))     return const Color(0xFF42A5F5);
    if (mime == 'application/pdf')     return _crimson;
    if (mime.contains('word') ||
        mime.contains('document'))     return const Color(0xFF5C9DE8);
    if (mime.contains('sheet') ||
        mime.contains('excel') ||
        mime.contains('spreadsheet'))  return const Color(0xFF4CAF50);
    return _amber;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Document card  (redesigned with full-width preview zone at top)
// ─────────────────────────────────────────────────────────────────────────────
class _DocCard extends StatelessWidget {
  final WalletDocumentModel doc;
  final VoidCallback? onOpen;
  final VoidCallback? onDelete;
  final bool isDeleting;

  const _DocCard({
    required this.doc,
    this.onOpen,
    this.onDelete,
    this.isDeleting = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Preview zone ────────────────────────────────────────────────
          _ThumbnailLoader(doc: doc, height: 160),

          // ── Metadata row ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Filename
                      Text(
                        doc.filename,
                        style: GoogleFonts.inter(
                            fontSize: 13, fontWeight: FontWeight.w600,
                            color: _white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Type · size · date pills
                      Row(children: [
                        _pill(_mimeLabel(doc.mimeType)),
                        const SizedBox(width: 6),
                        _pill(doc.readableSize),
                        const Spacer(),
                        Text(_dateLabel(doc.createdAt),
                            style: GoogleFonts.inter(
                                fontSize: 11, color: _textTer)),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Delete button / spinner
                SizedBox(
                  width: 34, height: 34,
                  child: isDeleting
                      ? const Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(
                              color: _crimson, strokeWidth: 2),
                        )
                      : GestureDetector(
                          onTap: onDelete,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _crimson.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: _crimson.withOpacity(0.25)),
                            ),
                            child: const Icon(
                                Icons.delete_outline_rounded,
                                color: _crimson, size: 17),
                          ),
                        ),
                ),
              ],
            ),
          ),

          // ── Open in Drive ────────────────────────────────────────────────
          if (onOpen != null) ...[
            Divider(color: _border, height: 1),
            InkWell(
              onTap: onOpen,
              borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 11),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.open_in_new_rounded,
                        color: _verdigris, size: 15),
                    const SizedBox(width: 6),
                    Text('Open in Google Drive',
                        style: GoogleFonts.inter(
                            fontSize: 13, color: _verdigris,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _pill(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: _surfaceEl,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(label,
        style: GoogleFonts.inter(
            fontSize: 10, color: _textSec, fontWeight: FontWeight.w500)),
  );

  String _mimeLabel(String mime) {
    if (mime.startsWith('image/'))        return 'Image';
    if (mime == 'application/pdf')        return 'PDF';
    if (mime.contains('word') ||
        mime.contains('document'))        return 'Word';
    if (mime.contains('sheet') ||
        mime.contains('excel') ||
        mime.contains('spreadsheet'))     return 'Excel';
    return 'File';
  }

  String _dateLabel(DateTime? dt) {
    if (dt == null) return '';
    final now   = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d     = DateTime(dt.year, dt.month, dt.day);
    if (d == today) return 'Today';
    if (d == today.subtract(const Duration(days: 1))) return 'Yesterday';
    const months = ['Jan','Feb','Mar','Apr','May','Jun',
                    'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }
}
