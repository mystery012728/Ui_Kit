/// Semantic role for a native dialog / sheet action.
enum UIKitNativeActionRole {
  /// Default action.
  normal,

  /// Cancel / dismiss.
  cancel,

  /// Destructive.
  destructive,
}

/// Action descriptor sent to native hosts.
class UIKitNativeAction {
  /// Creates a native action.
  const UIKitNativeAction({
    required this.id,
    required this.title,
    this.role = UIKitNativeActionRole.normal,
  });

  /// Stable id returned when the user selects this action.
  final String id;

  /// Visible title.
  final String title;

  /// Semantic role.
  final UIKitNativeActionRole role;

  /// JSON map for method channels.
  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'title': title,
        'role': role.name,
      };

  /// Parses from a channel map.
  factory UIKitNativeAction.fromMap(Map<Object?, Object?> map) {
    return UIKitNativeAction(
      id: map['id']! as String,
      title: map['title']! as String,
      role: UIKitNativeActionRole.values.firstWhere(
        (r) => r.name == map['role'],
        orElse: () => UIKitNativeActionRole.normal,
      ),
    );
  }
}
