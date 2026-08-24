import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/portfolio_content.dart';
import '../models/piece_theatre.dart';
import '../models/cycle.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/image_picker_dialog.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../utils/portfolio_image.dart';
import '../services/database_service.dart';
import 'bio_view.dart';
import 'repertoire_view.dart';
import 'piece_detail_view.dart';
import 'login_view.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  String? _authorImageOverride;
  bool _isAuthorImageUploading = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  Future<void> _changeAuthorImage() async {
    final user = context.read<User?>();
    if (user == null) return; // Only admin

    final result = await ImagePickerDialog.show(context);
    if (result == null) return;

    String? url;

    if (result is XFile) {
      setState(() => _isAuthorImageUploading = true);
      final storage = StorageService();
      try {
        url = await storage.uploadImage(result, 'author');
      } catch (e) {
        debugPrint("Exception during author upload flow: $e");
        if (mounted) {
          setState(() => _isAuthorImageUploading = false);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Erreur : $e")));
        }
        return;
      }
      if (mounted) {
        setState(() => _isAuthorImageUploading = false);
      }
    } else if (result == "url") {
      if (!mounted) return;
      url = await UrlInputDialog.show(
        context,
        initialValue: _authorImageOverride,
      );
    }

    if (url != null && url.isNotEmpty) {
      if (!mounted) return;
      final db = context.read<DatabaseService>();
      try {
        await db.updateGlobalContent({'authorImageUrl': url});
        setState(() {
          _authorImageOverride = url;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Image de profil mise à jour !")),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Erreur DB : $e")));
        }
      }
    } else if (result is XFile) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Échec du téléchargement.")),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _editGlobalField(
    BuildContext context,
    String field,
    String currentValue,
  ) async {
    final controller = TextEditingController(text: currentValue);
    final db = context.read<DatabaseService>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Modifier $field"),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(context);
              await db.updateGlobalContent({field: controller.text});
              if (navigator.mounted) navigator.pop();
            },
            child: const Text("ENREGISTRER"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<User?>();
    final isAdmin = user != null;
    final db = context.read<DatabaseService>();

    return Scaffold(
      appBar: isAdmin
          ? AppBar(
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => context.read<AuthService>().signOut(),
                ),
              ],
            )
          : null,
      body: StreamBuilder<DocumentSnapshot>(
        stream: db.getGlobalContent(),
        builder: (context, globalSnapshot) {
          final globalData =
              globalSnapshot.data?.data() as Map<String, dynamic>?;
          final authorImageUrl =
              globalData?['authorImageUrl'] ?? PortfolioContent.authorImageUrl;
          final authorName =
              globalData?['authorName'] ?? PortfolioContent.authorName;
          final vision = globalData?['vision'] ?? PortfolioContent.vision;

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StageBackgroundPainter(_controller.value),
                    ),
                  ),
                  FadeTransition(
                    opacity: _fadeIn,
                    child: SingleChildScrollView(
                      child: StreamBuilder<List<Cycle>>(
                        stream: db.getCycles(),
                        builder: (context, cyclesSnapshot) {
                          final cycles = cyclesSnapshot.data ?? [];
                          final patchImages =
                              (cycles.isEmpty
                                      ? PortfolioContent.cycles
                                      : cycles)
                                  .expand(
                                    (c) => c.pieces.map(
                                      (p) => (piece: p, cycleId: c.id),
                                    ),
                                  )
                                  .take(6)
                                  .toList();

                          return SafeArea(
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final isCompact = constraints.maxWidth < 640;
                                final stageHeight = isCompact ? 310.0 : 390.0;
                                final authorSize = isCompact ? 124.0 : 150.0;
                                final pieceSize = isCompact ? 58.0 : 74.0;
                                final orbitRadius = isCompact ? 100.0 : 135.0;
                                final horizontalPadding = isCompact
                                    ? 22.0
                                    : 40.0;

                                return Column(
                                  children: [
                                    SizedBox(height: isCompact ? 22 : 8),
                                    SizedBox(
                                      height: stageHeight,
                                      width: double.infinity,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          _OrbitLines(
                                            size: orbitRadius * 2.35,
                                            progress: _controller.value,
                                          ),
                                          GestureDetector(
                                            onLongPress: () {
                                              if (!isAdmin) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) =>
                                                        const LoginView(),
                                                  ),
                                                );
                                              }
                                            },
                                            onTap: () {
                                              final imageUrl =
                                                  _authorImageOverride ??
                                                  authorImageUrl;
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      _AuthorInfoPage(
                                                        imageUrl: imageUrl,
                                                      ),
                                                ),
                                              );
                                            },
                                            child: _AuthorPortrait(
                                              imageUrl:
                                                  _authorImageOverride ??
                                                  authorImageUrl,
                                              size: authorSize,
                                              isUploading:
                                                  _isAuthorImageUploading,
                                              isAdmin: isAdmin,
                                              onEdit: _changeAuthorImage,
                                            ),
                                          ),
                                          ...List.generate(patchImages.length, (
                                            index,
                                          ) {
                                            final double angle =
                                                (index * 2 * math.pi) /
                                                    patchImages.length -
                                                math.pi / 2;
                                            final double x =
                                                orbitRadius * math.cos(angle);
                                            final double y =
                                                orbitRadius * math.sin(angle);

                                            return Transform.translate(
                                              offset: Offset(x, y),
                                              child: _ArtisticCircleImage(
                                                piece: patchImages[index].piece,
                                                cycleId:
                                                    patchImages[index].cycleId,
                                                size: pieceSize,
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: horizontalPadding,
                                      ),
                                      child: Column(
                                        children: [
                                          SizedBox(height: isCompact ? 10 : 2),
                                          GestureDetector(
                                            onLongPress: () {
                                              if (isAdmin) {
                                                _editGlobalField(
                                                  context,
                                                  "authorName",
                                                  authorName,
                                                );
                                              }
                                            },
                                            child: Text(
                                              authorName.toUpperCase(),
                                              textAlign: TextAlign.center,
                                              style: theme
                                                  .textTheme
                                                  .displayLarge
                                                  ?.copyWith(
                                                    color: const Color(
                                                      0xFFF8FAFC,
                                                    ),
                                                    letterSpacing: isCompact
                                                        ? 5
                                                        : 8,
                                                    fontWeight: FontWeight.w300,
                                                    fontSize: isCompact
                                                        ? 22
                                                        : 30,
                                                    shadows: [
                                                      Shadow(
                                                        color: Colors.black
                                                            .withValues(
                                                              alpha: 0.45,
                                                            ),
                                                        blurRadius: 18,
                                                        offset: const Offset(
                                                          0,
                                                          8,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          const _SectionMark(),
                                          const SizedBox(height: 6),
                                          _HomeNavigationBand(
                                            isCompact: isCompact,
                                            roleStyle: theme
                                                .textTheme
                                                .labelLarge
                                                ?.copyWith(
                                                  color: const Color(
                                                    0xFFD7B646,
                                                  ),
                                                  letterSpacing: isCompact
                                                      ? 2.2
                                                      : 3.8,
                                                ),
                                            onBio: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => const BioView(),
                                              ),
                                            ),
                                            onRepertoire: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const RepertoireView(),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 680,
                                            ),
                                            child: _VisionPreview(
                                              vision: vision,
                                              isCompact: isCompact,
                                              onEdit: isAdmin
                                                  ? () => _editGlobalField(
                                                      context,
                                                      "vision",
                                                      vision,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(height: 28),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _StageBackgroundPainter extends CustomPainter {
  final double progress;

  _StageBackgroundPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF020617),
          Color(0xFF07121F),
          Color(0xFF1A0F18),
          Color(0xFF030712),
        ],
        stops: [0, 0.38, 0.72, 1],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    void glow(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: 0.34), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    glow(
      Offset(size.width * 0.18, size.height * (0.18 + progress * 0.03)),
      size.shortestSide * 0.62,
      const Color(0xFF7A1F3D),
    );
    glow(
      Offset(size.width * 0.82, size.height * 0.28),
      size.shortestSide * 0.56,
      const Color(0xFFB68B2E),
    );
    glow(
      Offset(size.width * 0.58, size.height * 0.88),
      size.shortestSide * 0.72,
      const Color(0xFF145B54),
    );

    final threadPaint = Paint()
      ..color = const Color(0xFFD7B646).withValues(alpha: 0.09)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 8; i++) {
      final y = size.height * (0.12 + i * 0.12);
      final path = Path()
        ..moveTo(-20, y)
        ..cubicTo(
          size.width * 0.25,
          y - 44 + i * 3,
          size.width * 0.62,
          y + 38 - i * 4,
          size.width + 20,
          y - 8,
        );
      canvas.drawPath(path, threadPaint);
    }

    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.44)],
        stops: const [0.58, 1],
      ).createShader(rect);
    canvas.drawRect(rect, vignette);
  }

  @override
  bool shouldRepaint(covariant _StageBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _OrbitLines extends StatelessWidget {
  final double size;
  final double progress;

  const _OrbitLines({required this.size, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: progress * 0.08,
      child: CustomPaint(size: Size.square(size), painter: _OrbitPainter()),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final gold = const Color(0xFFD7B646);
    final burgundy = const Color(0xFF8D2945);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 0; i < 3; i++) {
      paint.color = (i.isEven ? gold : burgundy).withValues(alpha: 0.16);
      final inset = 18.0 + i * 22;
      canvas.drawOval(
        Rect.fromCenter(
          center: center,
          width: size.width - inset,
          height: size.height - inset * 1.45,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AuthorPortrait extends StatelessWidget {
  final String imageUrl;
  final double size;
  final bool isUploading;
  final bool isAdmin;
  final VoidCallback onEdit;

  const _AuthorPortrait({
    required this.imageUrl,
    required this.size,
    required this.isUploading,
    required this.isAdmin,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size + 28,
          height: size + 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                const Color(0xFFD7B646).withValues(alpha: 0.15),
                const Color(0xFFD7B646),
                const Color(0xFF7A1F3D).withValues(alpha: 0.78),
                const Color(0xFFD7B646).withValues(alpha: 0.15),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD7B646).withValues(alpha: 0.22),
                blurRadius: 44,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Center(
            child: Hero(
              tag: 'author_photo',
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFFE9A6).withValues(alpha: 0.92),
                    width: 2.5,
                  ),
                  image: DecorationImage(
                    image: PortfolioImage.provider(imageUrl),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.46),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: isUploading
                    ? const Center(child: CircularProgressIndicator())
                    : null,
              ),
            ),
          ),
        ),
        if (isAdmin)
          Positioned(
            bottom: 8,
            right: 8,
            child: GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFD7B646),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.44),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.edit,
                  size: 21,
                  color: Color(0xFF06101D),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SectionMark extends StatelessWidget {
  const _SectionMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 42, height: 1, color: const Color(0xFFD7B646)),
        Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFD7B646),
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        Container(width: 42, height: 1, color: const Color(0xFFD7B646)),
      ],
    );
  }
}

class _HomeNavigationBand extends StatelessWidget {
  final bool isCompact;
  final TextStyle? roleStyle;
  final VoidCallback onBio;
  final VoidCallback onRepertoire;

  const _HomeNavigationBand({
    required this.isCompact,
    required this.roleStyle,
    required this.onBio,
    required this.onRepertoire,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return Column(
        children: [
          Text(
            "DRAMATURGE / AUTRICE",
            textAlign: TextAlign.center,
            style: roleStyle,
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 164,
                child: _NavButton(label: "BIOGRAPHIE", onPressed: onBio),
              ),
              SizedBox(
                width: 164,
                child: _NavButton(label: "RÉPERTOIRE", onPressed: onRepertoire),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: Row(
            children: [
              SizedBox(
                width: 164,
                child: _NavButton(label: "BIOGRAPHIE", onPressed: onBio),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: const Color(0xFFD7B646).withValues(alpha: 0.18),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text(
                  "DRAMATURGE / AUTRICE",
                  textAlign: TextAlign.center,
                  style: roleStyle,
                ),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: const Color(0xFFD7B646).withValues(alpha: 0.18),
                ),
              ),
              SizedBox(
                width: 164,
                child: _NavButton(label: "RÉPERTOIRE", onPressed: onRepertoire),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VisionPreview extends StatefulWidget {
  final String vision;
  final bool isCompact;
  final VoidCallback? onEdit;

  const _VisionPreview({
    required this.vision,
    required this.isCompact,
    required this.onEdit,
  });

  @override
  State<_VisionPreview> createState() => _VisionPreviewState();
}

class _VisionPreviewState extends State<_VisionPreview> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final preview = widget.vision.split('.').first.trim();

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => _showVisionDialog(context, widget.vision),
        onLongPress: widget.onEdit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: widget.isCompact ? 18 : 30,
            vertical: widget.isCompact ? 18 : 24,
          ),
          decoration: BoxDecoration(
            color: const Color(
              0xFF06101D,
            ).withValues(alpha: _isHovered ? 0.88 : 0.74),
            border: Border.all(
              color: const Color(
                0xFFD7B646,
              ).withValues(alpha: _isHovered ? 0.55 : 0.28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 30,
                offset: const Offset(0, 18),
              ),
              if (_isHovered)
                BoxShadow(
                  color: const Color(0xFFD7B646).withValues(alpha: 0.14),
                  blurRadius: 34,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  "\"$preview.\"",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: const Color(0xFFE8EDF5),
                    fontSize: widget.isCompact ? 17 : 20,
                    fontWeight: FontWeight.w600,
                    height: 1.6,
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Icon(
                  Icons.open_in_full,
                  size: 16,
                  color: const Color(
                    0xFFD7B646,
                  ).withValues(alpha: _isHovered ? 0.9 : 0.42),
                ),
              ),
              if (widget.onEdit != null)
                Positioned(
                  top: -8,
                  right: -8,
                  child: IconButton(
                    tooltip: 'Modifier la vision',
                    onPressed: widget.onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    color: const Color(0xFFF3D878),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVisionDialog(BuildContext context, String vision) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Container(
            padding: const EdgeInsets.fromLTRB(30, 28, 22, 22),
            decoration: BoxDecoration(
              color: const Color(0xFF06101D).withValues(alpha: 0.96),
              border: Border.all(
                color: const Color(0xFFD7B646).withValues(alpha: 0.42),
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 42,
                  offset: const Offset(0, 22),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFFF3D878)),
                  onPressed: () => Navigator.pop(context),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(4, 0, 8, 16),
                    child: Text(
                      "\"$vision\"",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFFE8EDF5),
                        fontStyle: FontStyle.italic,
                        fontSize: 21,
                        height: 1.75,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtisticCircleImage extends StatelessWidget {
  final PieceTheatre piece;
  final String cycleId;
  final double size;

  const _ArtisticCircleImage({
    required this.piece,
    required this.cycleId,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'piece_${piece.id}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PieceDetailView(piece: piece, cycleId: cycleId),
            ),
          ),
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFE4C768).withValues(alpha: 0.92),
                width: 2.2,
              ),
              image: piece.imageUrl != null
                  ? DecorationImage(
                      image: PortfolioImage.provider(piece.imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: const Color(0xFF102033),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.42),
                  blurRadius: 18,
                  offset: const Offset(0, 9),
                ),
                BoxShadow(
                  color: const Color(0xFFD7B646).withValues(alpha: 0.12),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _NavButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style:
          OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFF3D878),
            side: BorderSide(
              color: const Color(0xFFD7B646).withValues(alpha: 0.68),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
            minimumSize: const Size(164, 52),
            backgroundColor: const Color(0xFF06101D).withValues(alpha: 0.82),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ).copyWith(
            overlayColor: WidgetStateProperty.all(
              const Color(0xFFD7B646).withValues(alpha: 0.12),
            ),
          ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          label,
          softWrap: false,
          maxLines: 1,
          textAlign: TextAlign.center,
          style: const TextStyle(
            letterSpacing: 1.6,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class FullScreenImagePage extends StatelessWidget {
  final String imageUrl;
  final String tag;

  const FullScreenImagePage({
    super.key,
    required this.imageUrl,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Hero(
              tag: tag,
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image(
                  image: PortfolioImage.provider(imageUrl),
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.white54,
                      size: 100,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorInfoPage extends StatelessWidget {
  final String imageUrl;

  const _AuthorInfoPage({required this.imageUrl});

  static const String _defaultFullName = "GNARO Essoham Laurence";
  static const String _defaultTitle = "Dramaturge / Autrice";
  static const String _defaultMail = "laurencegnaro@gmail.com";
  static const String _defaultPhone = "+228 92 96 63 16";
  static const String _defaultFacebook =
      "https://web.facebook.com/lolo.carlington.5";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final db = context.read<DatabaseService>();
    final user = context.watch<User?>();
    final isAdmin = user != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const SizedBox.shrink()),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _StageBackgroundPainter(1)),
          ),
          SafeArea(
            child: StreamBuilder<DocumentSnapshot>(
              stream: db.getGlobalContent(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() as Map<String, dynamic>?;
                final fullName =
                    data?['authorFullName'] ??
                    data?['authorName'] ??
                    _defaultFullName;
                final title = data?['authorTitle'] ?? _defaultTitle;
                final mail = data?['authorMail'] ?? _defaultMail;
                final phone = data?['authorPhone'] ?? _defaultPhone;
                final facebook = data?['authorFacebook'] ?? _defaultFacebook;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact = constraints.maxWidth < 900;
                    final imageHeight = isCompact
                        ? 420.0
                        : (constraints.maxHeight - 42)
                              .clamp(520.0, 680.0)
                              .toDouble();

                    final portrait = Hero(
                      tag: 'author_photo',
                      child: Container(
                        height: imageHeight,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(
                              0xFFD7B646,
                            ).withValues(alpha: 0.2),
                          ),
                          image: DecorationImage(
                            image: PortfolioImage.provider(imageUrl),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 34,
                              offset: const Offset(0, 18),
                            ),
                          ],
                        ),
                      ),
                    );

                    final details = _AuthorDetailsPanel(
                      displayName: fullName,
                      theme: theme,
                      isAdmin: isAdmin,
                      fullName: fullName,
                      title: title,
                      mail: mail,
                      phone: phone,
                      facebook: facebook,
                      onGenerateCv: () => showCvExportSheet(context, db),
                      onEdit: (field, label, value) => _editAuthorField(
                        context,
                        db,
                        field: field,
                        label: label,
                        value: value,
                      ),
                    );

                    return SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        isCompact ? 22 : 112,
                        isCompact ? 24 : 8,
                        isCompact ? 22 : 102,
                        36,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1220),
                          child: isCompact
                              ? Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: portrait,
                                    ),
                                    const SizedBox(height: 24),
                                    details,
                                  ],
                                )
                              : Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(2),
                                        child: portrait,
                                      ),
                                    ),
                                    const SizedBox(width: 38),
                                    Expanded(flex: 7, child: details),
                                  ],
                                ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editAuthorField(
    BuildContext context,
    DatabaseService db, {
    required String field,
    required String label,
    required String value,
  }) async {
    final controller = TextEditingController(text: value);
    final newValue = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Modifier $label"),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: field == 'authorFacebook' ? 2 : 1,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: label,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANNULER"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text("ENREGISTRER"),
          ),
        ],
      ),
    );

    if (newValue == null || newValue.isEmpty) return;

    final data = <String, dynamic>{field: newValue};
    if (field == 'authorFullName') {
      data['authorName'] = newValue;
    }

    try {
      await db.updateGlobalContent(data);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Coordonnée mise à jour.")));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    }
  }
}

class _AuthorDetailsPanel extends StatelessWidget {
  final String displayName;
  final ThemeData theme;
  final bool isAdmin;
  final String fullName;
  final String title;
  final String mail;
  final String phone;
  final String facebook;
  final VoidCallback onGenerateCv;
  final void Function(String field, String label, String value) onEdit;

  const _AuthorDetailsPanel({
    required this.displayName,
    required this.theme,
    required this.isAdmin,
    required this.fullName,
    required this.title,
    required this.mail,
    required this.phone,
    required this.facebook,
    required this.onGenerateCv,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
      decoration: BoxDecoration(
        color: const Color(0xFF06101D).withValues(alpha: 0.84),
        border: Border.all(
          color: const Color(0xFFD7B646).withValues(alpha: 0.26),
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 34,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            displayName.toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.textTheme.displayLarge?.copyWith(
              color: const Color(0xFFF8FAFC),
              fontSize: 28,
              letterSpacing: 4.4,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          const _SectionMark(),
          const SizedBox(height: 30),
          _AuthorInfoRow(
            label: "Nom complet",
            value: fullName,
            onEdit: isAdmin
                ? () => onEdit("authorFullName", "Nom complet", fullName)
                : null,
          ),
          _AuthorInfoRow(
            label: "Titre",
            value: title,
            onEdit: isAdmin
                ? () => onEdit("authorTitle", "Titre", title)
                : null,
          ),
          _AuthorInfoRow(
            label: "Mail",
            value: mail,
            onLaunch: () => _openLink(Uri(scheme: 'mailto', path: mail)),
            launchIcon: Icons.email_outlined,
            launchTooltip: 'Envoyer un e-mail',
            onEdit: isAdmin ? () => onEdit("authorMail", "Mail", mail) : null,
          ),
          _AuthorInfoRow(
            label: "Téléphone",
            value: phone,
            onLaunch: () =>
                _openLink(Uri(scheme: 'tel', path: phone.replaceAll(' ', ''))),
            launchIcon: Icons.phone_outlined,
            launchTooltip: 'Appeler ce numéro',
            onEdit: isAdmin
                ? () => onEdit("authorPhone", "Téléphone", phone)
                : null,
          ),
          _AuthorInfoRow(
            label: "Facebook",
            value: facebook,
            onLaunch: () => _openLink(Uri.parse(facebook)),
            launchIcon: Icons.open_in_new,
            launchTooltip: 'Ouvrir le réseau social',
            onEdit: isAdmin
                ? () => onEdit("authorFacebook", "Facebook", facebook)
                : null,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: const Color(0xFFF3D878),
                foregroundColor: const Color(0xFF07101D),
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              onPressed: onGenerateCv,
              icon: const Icon(Icons.description_outlined),
              label: const Text('GÉNÉRER LE CV'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openLink(Uri link) async {
    await launchUrl(link, mode: LaunchMode.externalApplication);
  }
}

class _AuthorInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onEdit;
  final Future<void> Function()? onLaunch;
  final IconData? launchIcon;
  final String? launchTooltip;

  const _AuthorInfoRow({
    required this.label,
    required this.value,
    this.onEdit,
    this.onLaunch,
    this.launchIcon,
    this.launchTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onLaunch == null ? null : () => onLaunch!(),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF07121F).withValues(alpha: 0.68),
            border: Border.all(
              color: const Color(0xFFD7B646).withValues(alpha: 0.18),
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: const Color(0xFFD7B646),
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      value,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFFE8EDF5),
                        fontSize: 16,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (onLaunch != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => onLaunch!(),
                  tooltip: launchTooltip,
                  icon: Icon(launchIcon ?? Icons.open_in_new, size: 18),
                  style: IconButton.styleFrom(
                    foregroundColor: const Color(0xFFF3D878),
                    backgroundColor: const Color(
                      0xFF06101D,
                    ).withValues(alpha: 0.78),
                  ),
                ),
              ],
              if (onEdit != null) ...[
                const SizedBox(width: 12),
                IconButton(
                  onPressed: onEdit,
                  tooltip: "Modifier",
                  icon: const Icon(Icons.edit, size: 18),
                  style: IconButton.styleFrom(
                    foregroundColor: const Color(0xFFD7B646),
                    backgroundColor: const Color(
                      0xFF06101D,
                    ).withValues(alpha: 0.78),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
