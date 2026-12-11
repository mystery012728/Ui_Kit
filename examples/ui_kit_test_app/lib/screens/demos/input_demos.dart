import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Text field demo.
class TextFieldDemo extends StatefulWidget {
  /// Creates the demo.
  const TextFieldDemo({super.key});

  @override
  State<TextFieldDemo> createState() => _TextFieldDemoState();
}

class _TextFieldDemoState extends State<TextFieldDemo> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitTextField',
      child: UIKitVStack(
        spacing: 12,
        children: [
          UIKitTextField(
            controller: controller,
            placeholder: 'Email',
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => setState(() {}),
          ),
          UIKitTextField(
            placeholder: 'Custom branded',
            renderingMode: UIKitRenderingMode.custom,
            style: UIKitTextFieldStyle(
              fillColor: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          Text('Typed: ${controller.text}'),
        ],
      ),
    );
  }
}

/// Secure field demo.
class SecureFieldDemo extends StatefulWidget {
  /// Creates the demo.
  const SecureFieldDemo({super.key});

  @override
  State<SecureFieldDemo> createState() => _SecureFieldDemoState();
}

class _SecureFieldDemoState extends State<SecureFieldDemo> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitSecureField',
      child: UIKitSecureField(
        controller: controller,
        placeholder: 'Password',
        onChanged: (_) => setState(() {}),
      ),
    );
  }
}

/// Search field demo.
class SearchFieldDemo extends StatefulWidget {
  /// Creates the demo.
  const SearchFieldDemo({super.key});

  @override
  State<SearchFieldDemo> createState() => _SearchFieldDemoState();
}

class _SearchFieldDemoState extends State<SearchFieldDemo> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitSearchField',
      child: UIKitVStack(
        spacing: 12,
        children: [
          UIKitSearchField(
            placeholder: 'Search components',
            onChanged: (v) => setState(() => query = v),
          ),
          Text(query.isEmpty ? 'No query' : 'Query: $query'),
        ],
      ),
    );
  }
}
