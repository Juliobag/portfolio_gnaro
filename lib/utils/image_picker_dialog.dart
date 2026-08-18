import 'package:flutter/material.dart';
import 'image_helper.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerDialog extends StatelessWidget {
  const ImagePickerDialog({super.key});

  static Future<dynamic> show(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => const ImagePickerDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("CHOISIR UNE IMAGE"),
      backgroundColor: Colors.grey[900],
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library, color: Colors.white),
            title: const Text("Galerie (Upload)"),
            onTap: () async {
              final image = await ImageHelper.pickImageFromGallery();
              if (context.mounted) Navigator.pop(context, image);
            },
          ),
          ListTile(
            leading: const Icon(Icons.link, color: Colors.white),
            title: const Text("Lien Cloud (URL)"),
            onTap: () {
              Navigator.pop(context, "url");
            },
          ),
        ],
      ),
    );
  }
}

class UrlInputDialog extends StatefulWidget {
  final String? initialValue;
  const UrlInputDialog({super.key, this.initialValue});

  static Future<String?> show(BuildContext context, {String? initialValue}) {
    return showDialog<String>(
      context: context,
      builder: (context) => UrlInputDialog(initialValue: initialValue),
    );
  }

  @override
  State<UrlInputDialog> createState() => _UrlInputDialogState();
}

class _UrlInputDialogState extends State<UrlInputDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("ENTRER L'URL DE L'IMAGE"),
      backgroundColor: Colors.grey[900],
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: "https://exemple.com/image.jpg",
          labelText: "URL de l'image",
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("ANNULER"),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text("VALIDER"),
        ),
      ],
    );
  }
}
