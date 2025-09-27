import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/contact_provider.dart';
import '../providers/face_detection_provider.dart';
import '../models/contact.dart';
import '../models/face_detection.dart';
import '../core/constants/app_constants.dart';

enum ContactFormMode {
  create,
  edit,
  registerFace,
}

class ContactFormScreen extends StatefulWidget {
  final ContactFormMode mode;
  final Contact? contact;
  final FaceRecognitionResult? faceToRegister;

  const ContactFormScreen({
    super.key,
    required this.mode,
    this.contact,
    this.faceToRegister,
  });

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _relationshipController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    if (widget.contact != null) {
      _nameController.text = widget.contact!.name;
      _relationshipController.text = widget.contact!.relationship ?? '';
      _phoneController.text = widget.contact!.phone ?? '';
      _emailController.text = widget.contact!.email ?? '';
      _notesController.text = widget.contact!.notes ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationshipController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _screenTitle {
    switch (widget.mode) {
      case ContactFormMode.create:
        return 'Add Contact';
      case ContactFormMode.edit:
        return 'Edit Contact';
      case ContactFormMode.registerFace:
        return 'Register Face';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_screenTitle),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _saveContact,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.padding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Face Registration Info
                    if (widget.mode == ContactFormMode.registerFace)
                      _buildFaceRegistrationInfo(),

                    // Form Fields
                    _buildFormFields(),

                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveContact,
                        child: Text(
                          widget.mode == ContactFormMode.edit 
                              ? 'Update Contact' 
                              : 'Save Contact',
                        ),
                      ),
                    ),

                    // Delete Button (for edit mode)
                    if (widget.mode == ContactFormMode.edit) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _showDeleteConfirmation,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: const Text('Delete Contact'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFaceRegistrationInfo() {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.face,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Registering New Face',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'You are registering an unknown face. Fill in the contact details below.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            if (widget.faceToRegister != null) ...[
              const SizedBox(height: 8),
              Text(
                'Detection Confidence: ${(widget.faceToRegister!.detection.confidence * 100).toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        
        // Name Field (Required)
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Name *',
            prefixIcon: Icon(Icons.person),
          ),
          textCapitalization: TextCapitalization.words,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Name is required';
            }
            return null;
          },
          autofocus: widget.mode != ContactFormMode.edit,
        ),

        const SizedBox(height: 16),

        // Relationship Field
        TextFormField(
          controller: _relationshipController,
          decoration: const InputDecoration(
            labelText: 'Relationship',
            prefixIcon: Icon(Icons.favorite_outline),
            helperText: 'e.g., Family, Friend, Colleague, Neighbor',
          ),
          textCapitalization: TextCapitalization.words,
        ),

        const SizedBox(height: 16),

        // Phone Field
        TextFormField(
          controller: _phoneController,
          decoration: const InputDecoration(
            labelText: 'Phone',
            prefixIcon: Icon(Icons.phone),
          ),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value != null && value.isNotEmpty) {
              // Basic phone validation
              final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]+$');
              if (!phoneRegex.hasMatch(value)) {
                return 'Invalid phone number format';
              }
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Email Field
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email',
            prefixIcon: Icon(Icons.email),
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (value != null && value.isNotEmpty) {
              final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
              if (!emailRegex.hasMatch(value)) {
                return 'Invalid email format';
              }
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Notes Field
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Notes',
            prefixIcon: Icon(Icons.note),
            helperText: 'Any additional information or reminders',
          ),
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) {
            if (value != null && value.length > 500) {
              return 'Notes must be less than 500 characters';
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final contactProvider = context.read<ContactProvider>();
      
      final contact = Contact(
        contactId: widget.contact?.contactId ?? '',
        name: _nameController.text.trim(),
        relationship: _relationshipController.text.trim().isEmpty 
            ? null 
            : _relationshipController.text.trim(),
        phone: _phoneController.text.trim().isEmpty 
            ? null 
            : _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty 
            ? null 
            : _emailController.text.trim(),
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
        createdAt: widget.contact?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      Contact? savedContact;

      if (widget.mode == ContactFormMode.edit) {
        // Update existing contact
        savedContact = await contactProvider.updateContact(
          widget.contact!.contactId,
          {
            'name': contact.name,
            'relationship': contact.relationship,
            'phone': contact.phone,
            'email': contact.email,
            'notes': contact.notes,
          },
        );
      } else {
        // Create new contact
        savedContact = await contactProvider.createContact(contact);
      }

      if (savedContact != null && widget.mode == ContactFormMode.registerFace) {
        // Register the face with the new contact
        final faceProvider = context.read<FaceDetectionProvider>();
        final boundingBox = widget.faceToRegister?.detection.boundingBox;
        
        final response = await faceProvider.registerFace(
          contactInfo: savedContact,
          faceBoundingBox: boundingBox != null 
              ? [boundingBox.top, boundingBox.right, boundingBox.bottom, boundingBox.left]
              : null,
        );

        if (response?.success != true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Contact saved but face registration failed: ${response?.message}'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }

      if (mounted && savedContact != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.mode == ContactFormMode.edit 
                  ? 'Contact updated successfully' 
                  : 'Contact saved successfully',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(savedContact);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving contact: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contact'),
        content: Text(
          'Are you sure you want to delete "${widget.contact!.name}"? This will also remove all associated face data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _deleteContact,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteContact() async {
    Navigator.of(context).pop(); // Close dialog
    
    setState(() {
      _isLoading = true;
    });

    try {
      final success = await context
          .read<ContactProvider>()
          .deleteContact(widget.contact!.contactId);

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${widget.contact!.name} deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(); // Go back to previous screen
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to delete contact'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting contact: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
