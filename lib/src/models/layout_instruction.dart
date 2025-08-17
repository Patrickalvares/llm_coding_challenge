import 'dart:convert';

/// A structured, extensible instruction for updating the playground UI.
/// Parsed from LLM output.
class LayoutInstruction {
  final String? titleText; // e.g. "My Profile"
  final String? backgroundColor; // hex or named
  final String? accentColor; // primary/accent color
  final bool? emphasizeSaveButton; // highlights CTA
  final Map<String, dynamic>? profileCard; // e.g. { nameLabel, emailLabel }

  const LayoutInstruction({
    this.titleText,
    this.backgroundColor,
    this.accentColor,
    this.emphasizeSaveButton,
    this.profileCard,
  });

  LayoutInstruction copyWith({
    String? titleText,
    String? backgroundColor,
    String? accentColor,
    bool? emphasizeSaveButton,
    Map<String, dynamic>? profileCard,
  }) {
    return LayoutInstruction(
      titleText: titleText ?? this.titleText,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      accentColor: accentColor ?? this.accentColor,
      emphasizeSaveButton: emphasizeSaveButton ?? this.emphasizeSaveButton,
      profileCard: profileCard ?? this.profileCard,
    );
  }

  factory LayoutInstruction.fromJson(Map<String, dynamic> json) {
    return LayoutInstruction(
      titleText: json['titleText'] as String?,
      backgroundColor: json['backgroundColor'] as String?,
      accentColor: json['accentColor'] as String?,
      emphasizeSaveButton: json['emphasizeSaveButton'] as bool?,
      profileCard: json['profileCard'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titleText': titleText,
      'backgroundColor': backgroundColor,
      'accentColor': accentColor,
      'emphasizeSaveButton': emphasizeSaveButton,
      'profileCard': profileCard,
    }..removeWhere((key, value) => value == null);
  }

  static LayoutInstruction fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> decoded = json.decode(jsonString);
      return LayoutInstruction.fromJson(decoded);
    } catch (_) {
      return const LayoutInstruction();
    }
  }
}


