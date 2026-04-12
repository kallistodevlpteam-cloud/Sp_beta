import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'add_project_form.dart';
import '../../../core/providers/project_provider.dart';

class AddProjectDialog extends StatefulWidget {
  const AddProjectDialog({super.key});

  @override
  State<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<AddProjectDialog> {
  final GlobalKey<AddProjectFormState> _formKey = GlobalKey<AddProjectFormState>();

  @override
  void initState() {
    super.initState();
    // Clear any previous error when opening the dialog
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProjectProvider>().clearError();
    });
  }

  @override
  Widget build(BuildContext context) {
    final projectProvider = context.watch<ProjectProvider>();
    final isLoading = projectProvider.isLoading;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 850,
        height: MediaQuery.of(context).size.height * 0.85,
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   const Text(
                     'Add Project',
                     style: TextStyle(
                       fontSize: 18,
                       fontWeight: FontWeight.w800,
                       fontFamily: 'Manrope',
                     ),
                   ),
                   IconButton(
                     onPressed: () => Navigator.pop(context),
                     icon: const Icon(Icons.close, size: 20),
                     constraints: const BoxConstraints(),
                     padding: EdgeInsets.zero,
                   ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                child: AddProjectForm(
                  key: _formKey,
                  isDialog: true,
                  onSubmit: () => Navigator.pop(context),
                ),
              ),
            ),
            
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            
            // Footer
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  if (projectProvider.error != null)
                    Expanded(
                      child: Text(
                        'ℹ️ ${projectProvider.error}',
                        style: TextStyle(
                          color: Colors.orange[800], 
                          fontSize: 12, 
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Manrope'
                        ),
                      ),
                    ),
                  if (projectProvider.error == null) const Spacer(),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      backgroundColor: const Color(0xFFF1F5F9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: isLoading ? null : () => _formKey.currentState?.submit(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: isLoading 
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Add Project', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
