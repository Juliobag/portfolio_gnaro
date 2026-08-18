import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/portfolio_content.dart';
import '../models/piece_theatre.dart';
import '../models/cycle.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/image_helper.dart';
import '../utils/image_picker_dialog.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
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

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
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
      final storage = context.read<StorageService>();
      try {
        url = await storage.uploadImage(result, 'author').timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            debugPrint("Author image upload timeout");
            return null;
          },
        );
      } catch (e) {
        debugPrint("Exception during author upload flow: $e");
        if (mounted) {
          setState(() => _isAuthorImageUploading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur : $e")),
          );
        }
        return;
      }
      if (mounted) {
        setState(() => _isAuthorImageUploading = false);
      }
    } else if (result == "url") {
      url = await UrlInputDialog.show(context, initialValue: _authorImageOverride);
    }

    if (url != null && url.isNotEmpty) {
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur DB : $e")),
          );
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

  Future<void> _editGlobalField(BuildContext context, String field, String currentValue) async {
    final controller = TextEditingController(text: currentValue);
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              await context.read<DatabaseService>().updateGlobalContent({field: controller.text});
              if (context.mounted) Navigator.pop(context);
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
              )
            ],
          )
        : null,
      body: StreamBuilder<DocumentSnapshot>(
        stream: db.getGlobalContent(),
        builder: (context, globalSnapshot) {
          final globalData = globalSnapshot.data?.data() as Map<String, dynamic>?;
          final authorImageUrl = globalData?['authorImageUrl'] ?? PortfolioContent.authorImageUrl;
          final authorName = globalData?['authorName'] ?? PortfolioContent.authorName;
          final vision = globalData?['vision'] ?? PortfolioContent.vision;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.surface,
                  const Color(0xFF050B16),
                ],
              ),
            ),
            child: FadeTransition(
              opacity: _fadeIn,
              child: SingleChildScrollView(
                child: StreamBuilder<List<Cycle>>(
                  stream: db.getCycles(),
                  builder: (context, cyclesSnapshot) {
                    final cycles = cyclesSnapshot.data ?? [];
                    final patchImages = (cycles.isEmpty ? PortfolioContent.cycles : cycles)
                        .expand((c) => c.pieces.map((p) => (piece: p, cycleId: c.id)))
                        .take(6)
                        .toList();

                    return Column(
                      children: [
                        const SizedBox(height: 60),
                        // Artistic Patch Section
                        SizedBox(
                          height: 400,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Author Image in the center
                              GestureDetector(
                                onLongPress: () {
                                  if (!isAdmin) {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginView()));
                                  }
                                },
                                onTap: () {
                                  final imageUrl = _authorImageOverride ?? authorImageUrl;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => FullScreenImagePage(
                                        imageUrl: imageUrl,
                                        tag: 'author_photo',
                                      ),
                                    ),
                                  );
                                },
                                child: Stack(
                                  children: [
                                    Hero(
                                      tag: 'author_photo',
                                      child: Container(
                                        width: 150,
                                        height: 150,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: theme.colorScheme.secondary, width: 2),
                                          image: DecorationImage(
                                            image: NetworkImage(_authorImageOverride ?? authorImageUrl),
                                            fit: BoxFit.cover,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.1),
                                              blurRadius: 20,
                                              offset: const Offset(0, 10),
                                            ),
                                          ],
                                        ),
                                        child: _isAuthorImageUploading
                                            ? const Center(child: CircularProgressIndicator())
                                            : null,
                                      ),
                                    ),
                                    if (isAdmin)
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: GestureDetector(
                                          onTap: _changeAuthorImage,
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.secondary,
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withOpacity(0.4),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: Icon(Icons.edit, size: 22, color: theme.colorScheme.primary),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              // Piece images in a circle
                              ...List.generate(patchImages.length, (index) {
                                final double angle = (index * 2 * math.pi) / patchImages.length;
                                const double radius = 135.0;
                                final double x = radius * math.cos(angle);
                                final double y = radius * math.sin(angle);

                                return Transform.translate(
                                  offset: Offset(x, y),
                                  child: _ArtisticCircleImage(
                                    piece: patchImages[index].piece,
                                    cycleId: patchImages[index].cycleId,
                                    size: 75,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40.0),
                          child: Column(
                            children: [
                              GestureDetector(
                                onLongPress: () {
                                  if (isAdmin) {
                                    _editGlobalField(context, "authorName", authorName);
                                  }
                                },
                                child: Text(
                                  authorName.toUpperCase(),
                                  style: theme.textTheme.displayLarge?.copyWith(
                                    letterSpacing: 10,
                                    fontWeight: FontWeight.w300,
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                height: 1,
                                width: 60,
                                color: theme.colorScheme.secondary.withOpacity(0.5),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "DRAMATURGE / AUTRICE",
                                style: theme.textTheme.labelLarge?.copyWith(
                                  letterSpacing: 3,
                                ),
                              ),
                              const SizedBox(height: 40),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 600),
                                child: GestureDetector(
                                  onLongPress: () {
                                    if (isAdmin) {
                                      _editGlobalField(context, "vision", vision);
                                    }
                                  },
                                  child: Text(
                                    "\"${vision.split('.').first}.\"",
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontStyle: FontStyle.italic,
                                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.85),
                                      height: 1.6,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 50),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _NavButton(
                                    label: "BIOGRAPHIE",
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const BioView()),
                                    ),
                                  ),
                                  const SizedBox(width: 30),
                                  _NavButton(
                                    label: "RÉPERTOIRE",
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const RepertoireView()),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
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
              builder: (_) => PieceDetailView(
                piece: piece,
                cycleId: cycleId,
              ),
            ),
          ),
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.secondary.withOpacity(0.8), width: 2),
              image: piece.imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(piece.imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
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
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      ),
      child: Text(
        label,
        style: TextStyle(
          letterSpacing: 2,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.secondary,
        ),
      ),
    );
  }
}


class FullScreenImagePage extends StatelessWidget {
  final String imageUrl;
  final String tag;

  const FullScreenImagePage({super.key, required this.imageUrl, required this.tag});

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
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Icon(Icons.broken_image, color: Colors.white54, size: 100),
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
