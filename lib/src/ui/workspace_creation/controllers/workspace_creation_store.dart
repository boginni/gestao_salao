import 'package:flutter/material.dart';

class WorkspaceCreationStore extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();

  final addressController = TextEditingController();

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  set isSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }

  bool _hasCreationFailed = false;

  bool get hasCreationFailed => _hasCreationFailed;

  set hasCreationFailed(bool value) {
    _hasCreationFailed = value;
    notifyListeners();
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    super.dispose();
  }
}
