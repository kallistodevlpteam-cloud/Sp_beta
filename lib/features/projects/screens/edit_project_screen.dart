import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/project_model.dart';
import '../widgets/add_project_form.dart';

class EditProjectScreen extends StatelessWidget {
  final Project? project;
  const EditProjectScreen({super.key, this.project});

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Edit Project',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFamily: 'Manrope',
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isWideScreen ? 600 : double.infinity),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: AddProjectForm(
                isEdit: true,
                project: project,
                onCancel: () => context.pop(),
                onSubmit: () => context.pop(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
