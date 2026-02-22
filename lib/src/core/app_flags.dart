class AppFlags {
  static const bool showInternalTools = bool.fromEnvironment(
    'SHOW_INTERNAL_TOOLS',
    defaultValue: false,
  );
}
