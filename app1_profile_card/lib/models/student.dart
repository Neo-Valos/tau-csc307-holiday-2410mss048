/// A student's public profile details shown on the ID card.
class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.matricNumber,
    required this.department,
    required this.level,
    required this.bio,
    required this.email,
    required this.phone,
    required this.githubHandle,
  });

  final String fullName;
  final String matricNumber;
  final String department;
  final String level;
  final String bio;
  final String email;
  final String phone;
  final String githubHandle;

  /// Initials for the avatar, e.g. "Tobi Adeyemi" -> "TA" and
  /// "Olusegun Philemon Omoyitola" -> "OPO".
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final onlyWord = words.first;
      return onlyWord.substring(0, onlyWord.length >= 2 ? 2 : 1).toUpperCase();
    }

    return words.take(3).map((word) => word[0]).join().toUpperCase();
  }
}
