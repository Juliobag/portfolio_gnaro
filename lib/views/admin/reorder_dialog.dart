import 'package:flutter/material.dart';

class ReorderItemsDialog<T> extends StatefulWidget {
  final String title;
  final List<T> initialItems;
  final Widget Function(T) itemBuilder;
  final Future<void> Function(List<T>) onSave;

  const ReorderItemsDialog({
    super.key,
    required this.title,
    required this.initialItems,
    required this.itemBuilder,
    required this.onSave,
  });

  @override
  State<ReorderItemsDialog<T>> createState() => _ReorderItemsDialogState<T>();
}

class _ReorderItemsDialogState<T> extends State<ReorderItemsDialog<T>> {
  late List<T> _items;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.initialItems);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.title, 
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            "Maintenez et faites glisser pour changer l'ordre",
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ReorderableListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return ListTile(
                  key: ValueKey(item),
                  leading: const Icon(Icons.drag_handle, color: Colors.white54),
                  title: widget.itemBuilder(item),
                );
              },
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = _items.removeAt(oldIndex);
                  _items.insert(newIndex, item);
                });
              },
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () async {
                setState(() => _isLoading = true);
                await widget.onSave(_items);
                if (mounted) Navigator.pop(context);
              },
              child: _isLoading 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text("ENREGISTRER L'ORDRE"),
            ),
          ),
        ],
      ),
    );
  }
}
