import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/playground_bloc.dart';

class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaygroundBloc, PlaygroundState>(
      builder: (context, state) {
        final theme = Theme.of(context);
        final String title = state.instruction.titleText ?? 'My Profile';
        final Color background = _parseColor(state.instruction.backgroundColor) ?? Colors.blue;
        final Color accent = _parseColor(state.instruction.accentColor) ?? Colors.white;
        final bool emphasizeSave = state.instruction.emphasizeSaveButton ?? false;

        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(color: accent, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _ProfileCard(accent: accent),
                      const SizedBox(height: 16),
                      _SaveButton(emphasize: emphasizeSave, accent: accent),
                      const SizedBox(height: 24),
                      _ExamplesHelpCard(accent: accent),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Colors.black26),
                _PromptBar(controller: _controller),
              ],
            ),
          ),
        );
      },
    );
  }

  Color? _parseColor(String? value) {
    if (value == null) return null;
    final lower = value.toLowerCase().trim();
    switch (lower) {
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'teal':
        return Colors.teal;
      case 'white':
        return Colors.white;
      case 'black':
        return Colors.black;
      default:
        // Hex like #RRGGBB
        if (lower.startsWith('#') && (lower.length == 7 || lower.length == 9)) {
          final hex = lower.substring(1);
          final intColor = int.tryParse(hex, radix: 16);
          if (intColor != null) {
            return Color(lower.length == 7 ? 0xFF000000 | intColor : intColor);
          }
        }
        return null;
    }
  }
}

class _ProfileCard extends StatelessWidget {
  final Color accent;
  const _ProfileCard({required this.accent});

  @override
  Widget build(BuildContext context) {
    final labels = context.read<PlaygroundBloc>().state.instruction.profileCard;
    final String nameLabel = (labels?['nameLabel'] as String?) ?? 'Name';
    final String emailLabel = (labels?['emailLabel'] as String?) ?? 'Email';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _LabeledField(label: nameLabel, hint: 'Enter your name', accent: accent),
          const SizedBox(height: 12),
          _LabeledField(label: emailLabel, hint: 'Enter your email', accent: accent),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final Color accent;
  const _LabeledField({required this.label, required this.hint, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: accent, fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 6),
        TextField(
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.7),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            hintText: hint,
          ),
        ),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  final bool emphasize;
  final Color accent;
  const _SaveButton({required this.emphasize, required this.accent});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: emphasize ? 1.05 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: ElevatedButton.icon(
        onPressed: () {},
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: emphasize ? 0.9 : 0.75),
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: Icon(Icons.save, color: emphasize ? Colors.black : Colors.black87),
        label: const Text('[ Save ]'),
      ),
    );
  }
}

class _PromptBar extends StatelessWidget {
  final TextEditingController controller;
  const _PromptBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PlaygroundBloc>();
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Describe a change: "make the background green", "emphasize the save button"... ',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onSubmitted: (value) => bloc.add(PlaygroundEvent.promptSubmitted(value)),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => bloc.add(PlaygroundEvent.promptSubmitted(controller.text)),
            icon: const Icon(Icons.send),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => bloc.add(PlaygroundEvent.resetRequested()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }
}

class _ExamplesHelpCard extends StatelessWidget {
  final Color accent;
  const _ExamplesHelpCard({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text('Try these prompts:'),
          SizedBox(height: 8),
          Text('- make the background green'),
          Text('- change the title to My Dashboard'),
          Text('- set accent color to black'),
          Text('- emphasize the save button'),
          Text('- set name label to Full Name'),
          Text('- reset'),
        ],  
      ),
    );
  }
}


