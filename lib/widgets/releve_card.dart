import 'package:flutter/material.dart';
import '../models/releve_model.dart';
import 'package:intl/intl.dart';

class ReleveCard extends StatelessWidget {
  final ReleveQualite releve;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onTap;

  const ReleveCard({
    Key? key,
    required this.releve,
    required this.onDelete,
    required this.onEdit,
    required this.onTap,
  }) : super(key: key);

  Color _getPhColor(double ph) {
    if (ph < 6.5 || ph > 8.5) return Colors.redAccent;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: _getPhColor(releve.ph).withOpacity(0.2),
          child: Text(
            releve.ph.toStringAsFixed(1),
            style: TextStyle(color: _getPhColor(releve.ph), fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          releve.forage,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text('Turbidité: ${releve.turbidite} NTU • ${DateFormat('dd/MM/yyyy').format(releve.date)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: releve.isPotable ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                releve.isPotable ? "Potable" : "Non P.",
                style: TextStyle(
                  color: releve.isPotable ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
              onPressed: onEdit, // Action de modification
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
              onPressed: onDelete, // Action de suppression
            ),
          ],
        ),
      ),
    );
  }
}