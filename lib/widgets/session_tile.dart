import 'package:flutter/material.dart';

class SessionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool isSelected;

  const SessionTile({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.onDelete,
    this.isSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 12.0),
      ),
      selected: isSelected,
      selectedTileColor: Colors.grey[200],
      onTap: onTap,
      trailing: onDelete != null
          ? PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Text('Delete'),
                  value: 'delete',
                ),
              ],
              onSelected: (value) {
                if (value == 'delete') {
                  onDelete?.call();
                }
              },
            )
          : null,
    );
  }
}

