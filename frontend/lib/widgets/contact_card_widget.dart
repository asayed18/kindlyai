import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

import '../models/face_detection.dart';
import '../models/contact.dart';
import '../core/constants/app_constants.dart';

class ContactCard extends StatelessWidget {
  final FaceRecognitionResult faceResult;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onCall;
  final VoidCallback? onMessage;

  const ContactCard({
    super.key,
    required this.faceResult,
    this.onTap,
    this.onEdit,
    this.onCall,
    this.onMessage,
  });

  @override
  Widget build(BuildContext context) {
    final contact = faceResult.contact!;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.padding),
          child: Column(
            children: [
              Row(
                children: [
                  // Profile Avatar
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    child: Text(
                      contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Contact Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          contact.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (contact.relationship != null && contact.relationship!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            contact.relationship!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.face,
                              size: 16,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Match: ${(faceResult.matchConfidence * 100).toStringAsFixed(1)}%',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Quick Actions
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleMenuAction(value),
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                      if (contact.phone != null && contact.phone!.isNotEmpty && onCall != null)
                        const PopupMenuItem(
                          value: 'call',
                          child: Row(
                            children: [
                              Icon(Icons.phone),
                              SizedBox(width: 8),
                              Text('Call'),
                            ],
                          ),
                        ),
                      if (contact.phone != null && contact.phone!.isNotEmpty && onMessage != null)
                        const PopupMenuItem(
                          value: 'message',
                          child: Row(
                            children: [
                              Icon(Icons.message),
                              SizedBox(width: 8),
                              Text('Message'),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              
              // Contact Details (Collapsible)
              if (_shouldShowDetails) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                _buildContactDetails(context, contact),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool get _shouldShowDetails {
    final contact = faceResult.contact!;
    return contact.phone != null || 
           contact.email != null || 
           contact.notes != null;
  }

  Widget _buildContactDetails(BuildContext context, Contact contact) {
    return Column(
      children: [
        if (contact.phone != null && contact.phone!.isNotEmpty)
          _buildDetailRow(
            context,
            icon: Icons.phone,
            label: 'Phone',
            value: contact.phone!,
            onTap: onCall,
          ),
        
        if (contact.email != null && contact.email!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildDetailRow(
            context,
            icon: Icons.email,
            label: 'Email',
            value: contact.email!,
          ),
        ],
        
        if (contact.notes != null && contact.notes!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildDetailRow(
            context,
            icon: Icons.note,
            label: 'Notes',
            value: contact.notes!,
            maxLines: 3,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    int maxLines = 1,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 18,
              color: Colors.grey.shade600,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: maxLines,
                    overflow: maxLines > 1 ? TextOverflow.ellipsis : null,
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        onEdit?.call();
        break;
      case 'call':
        onCall?.call();
        break;
      case 'message':
        onMessage?.call();
        break;
    }
  }
}

class SimpleContactCard extends StatelessWidget {
  final Contact contact;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const SimpleContactCard({
    super.key,
    required this.contact,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Text(
            contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          contact.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contact.relationship != null && contact.relationship!.isNotEmpty)
              Text(
                contact.relationship!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            if (contact.phone != null && contact.phone!.isNotEmpty)
              Text(contact.phone!),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleAction(value),
          itemBuilder: (context) => [
            if (onEdit != null)
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
            if (onDelete != null)
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }

  void _handleAction(String action) {
    switch (action) {
      case 'edit':
        onEdit?.call();
        break;
      case 'delete':
        onDelete?.call();
        break;
    }
  }
}
