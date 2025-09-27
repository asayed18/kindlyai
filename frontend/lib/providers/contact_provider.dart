import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../services/api_service.dart';

enum ContactState {
  idle,
  loading,
  success,
  error,
}

class ContactProvider with ChangeNotifier {
  final ApiService _apiService;

  ContactProvider({required ApiService apiService}) : _apiService = apiService;

  ContactState _state = ContactState.idle;
  List<Contact> _contacts = [];
  Contact? _selectedContact;
  String? _errorMessage;
  int _totalCount = 0;
  String _searchQuery = '';

  // Getters
  ContactState get state => _state;
  List<Contact> get contacts => _contacts;
  Contact? get selectedContact => _selectedContact;
  String? get errorMessage => _errorMessage;
  int get totalCount => _totalCount;
  String get searchQuery => _searchQuery;
  bool get isLoading => _state == ContactState.loading;
  bool get hasContacts => _contacts.isNotEmpty;

  void _setState(ContactState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(ContactState.error);
  }

  void clearError() {
    _errorMessage = null;
    if (_state == ContactState.error) {
      _setState(ContactState.idle);
    }
  }

  void clearSelectedContact() {
    _selectedContact = null;
    notifyListeners();
  }

  // Load Contacts
  Future<void> loadContacts({
    int skip = 0,
    int limit = 100,
    String? search,
  }) async {
    try {
      _setState(ContactState.loading);
      _searchQuery = search ?? '';
      
      final response = await _apiService.getContacts(
        skip: skip,
        limit: limit,
        search: search,
      );
      
      if (skip == 0) {
        _contacts = response.contacts;
      } else {
        _contacts.addAll(response.contacts);
      }
      
      _totalCount = response.totalCount;
      _setState(ContactState.success);
    } catch (e) {
      _setError('Failed to load contacts: $e');
    }
  }

  // Refresh Contacts
  Future<void> refreshContacts() async {
    await loadContacts(search: _searchQuery.isNotEmpty ? _searchQuery : null);
  }

  // Load More Contacts (Pagination)
  Future<void> loadMoreContacts() async {
    if (_state == ContactState.loading) return;
    
    await loadContacts(
      skip: _contacts.length,
      search: _searchQuery.isNotEmpty ? _searchQuery : null,
    );
  }

  // Search Contacts
  Future<void> searchContacts(String query) async {
    _searchQuery = query;
    await loadContacts(search: query.isNotEmpty ? query : null);
  }

  // Get Contact by ID
  Future<void> getContact(String contactId) async {
    try {
      _setState(ContactState.loading);
      
      final contact = await _apiService.getContact(contactId);
      _selectedContact = contact;
      
      _setState(ContactState.success);
    } catch (e) {
      _setError('Failed to get contact: $e');
    }
  }

  // Create Contact
  Future<Contact?> createContact(Contact contact) async {
    try {
      _setState(ContactState.loading);
      
      final newContact = await _apiService.createContact(contact);
      
      // Add to local list
      _contacts.insert(0, newContact);
      _totalCount++;
      
      _setState(ContactState.success);
      return newContact;
    } catch (e) {
      _setError('Failed to create contact: $e');
      return null;
    }
  }

  // Update Contact
  Future<Contact?> updateContact(String contactId, Map<String, dynamic> updateData) async {
    try {
      _setState(ContactState.loading);
      
      final updatedContact = await _apiService.updateContact(contactId, updateData);
      
      // Update local list
      final index = _contacts.indexWhere((c) => c.contactId == contactId);
      if (index != -1) {
        _contacts[index] = updatedContact;
      }
      
      // Update selected contact if it's the same
      if (_selectedContact?.contactId == contactId) {
        _selectedContact = updatedContact;
      }
      
      _setState(ContactState.success);
      return updatedContact;
    } catch (e) {
      _setError('Failed to update contact: $e');
      return null;
    }
  }

  // Delete Contact
  Future<bool> deleteContact(String contactId) async {
    try {
      _setState(ContactState.loading);
      
      final success = await _apiService.deleteContact(contactId);
      
      if (success) {
        // Remove from local list
        _contacts.removeWhere((c) => c.contactId == contactId);
        _totalCount = (_totalCount > 0) ? _totalCount - 1 : 0;
        
        // Clear selected contact if it's the same
        if (_selectedContact?.contactId == contactId) {
          _selectedContact = null;
        }
      }
      
      _setState(ContactState.success);
      return success;
    } catch (e) {
      _setError('Failed to delete contact: $e');
      return false;
    }
  }

  // Search Contacts by Name (Quick Search)
  Future<List<Contact>> searchContactsByName(String name, {int limit = 10}) async {
    try {
      return await _apiService.searchContactsByName(name, limit: limit);
    } catch (e) {
      _setError('Failed to search contacts: $e');
      return [];
    }
  }

  // Utility methods
  Contact? findContactById(String contactId) {
    try {
      return _contacts.firstWhere((c) => c.contactId == contactId);
    } catch (e) {
      return null;
    }
  }

  List<Contact> getContactsByRelationship(String relationship) {
    return _contacts.where((c) => 
      c.relationship?.toLowerCase() == relationship.toLowerCase()).toList();
  }

  List<String> get allRelationships {
    final relationships = _contacts
        .where((c) => c.relationship != null && c.relationship!.isNotEmpty)
        .map((c) => c.relationship!)
        .toSet()
        .toList();
    relationships.sort();
    return relationships;
  }

  // Statistics
  int get totalContacts => _totalCount;
  int get contactsWithPhone => _contacts.where((c) => c.phone != null && c.phone!.isNotEmpty).length;
  int get contactsWithEmail => _contacts.where((c) => c.email != null && c.email!.isNotEmpty).length;
  int get contactsWithNotes => _contacts.where((c) => c.notes != null && c.notes!.isNotEmpty).length;

  @override
  void dispose() {
    super.dispose();
  }
}
