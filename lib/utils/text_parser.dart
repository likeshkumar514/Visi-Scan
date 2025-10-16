import 'dart:core';

/// A utility class that intelligently parses OCR-extracted raw text
/// from a business card and identifies key fields such as:
/// - Name
/// - Company
/// - Email
/// - Phone number
/// - Address
///
/// The goal is to infer structured information from unstructured OCR output.
class TextParser {
  /// Parses the raw OCR text and returns a map containing detected fields.
  static Map<String, String?> parseBusinessCard(String raw) {
    // Split text into clean, non-empty lines.
    final lines = raw
        .split(RegExp(r'[\r\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    // Declare field variables.
    String? email;
    String? phone;
    String? name;
    String? company;
    String? address;

    // Common patterns to identify structured data
    final emailRegex = RegExp(
      r'[\w.+-]+@[\w-]+\.[\w.-]+',
      caseSensitive: false,
    );
    final phoneRegex = RegExp(
      r'(\+?\d{0,3}[-.\s]?)?(\(?\d{2,5}\)?[-.\s]*)?\d{3,5}[-.\s]*\d{3,5}',
    );

    // Company-related keywords to detect organization names.
    final companyKeywords = [
      'Inc',
      'LLC',
      'Ltd',
      'Private',
      'Solutions',
      'Technologies',
      'Company',
      'Co.',
      'Corp',
      'Corporation',
      'Insurance',
      'Agency',
      'Enterprises',
      'Services',
    ];

    // Address-related hints to detect likely address lines.
    final addressHints = [
      'road',
      'street',
      'st.',
      'nagar',
      'colony',
      'avenue',
      'chennai',
      'india',
      'pincode',
      'pin',
      'no.',
    ];

    // Common job-related words to help separate name from job title.
    final jobWords = [
      'officer',
      'manager',
      'director',
      'engineer',
      'executive',
      'developer',
      'assistant',
      'coordinator',
      'representative',
      'consultant',
    ];

    // 🔍 Extract Email and Phone Number
    for (final l in lines) {
      if (email == null) {
        final m = emailRegex.firstMatch(l);
        if (m != null) email = m.group(0);
      }
      if (phone == null) {
        final m = phoneRegex.firstMatch(l);
        if (m != null) {
          // Clean and normalize phone number
          final p = m.group(0)!.replaceAll(RegExp(r'[^+\d]'), '');
          if (p.length >= 7) phone = p;
        }
      }
    }

    // 👤 Attempt to detect the name
    for (int i = 0; i < lines.length; i++) {
      final l = lines[i];
      final lower = l.toLowerCase();

      // Check if line is in all uppercase (often company name)
      final isAllUpper =
          l.replaceAll(RegExp(r'[^A-Z]'), '').length >=
          (l.replaceAll(RegExp(r'[^A-Za-z]'), '').length * 0.8);

      // Identify line type
      final isCompanyLine = companyKeywords.any(
        (k) => lower.contains(k.toLowerCase()),
      );
      final hasDigits = RegExp(r'\d').hasMatch(l);
      final hasEmail = l.contains('@');
      final hasAddressHint = addressHints.any((k) => lower.contains(k));
      final isJobLine = jobWords.any((k) => lower.contains(k));

      // Skip lines that clearly aren't names
      if (isAllUpper ||
          isCompanyLine ||
          hasDigits ||
          hasEmail ||
          hasAddressHint) {
        continue;
      }

      // If this line describes a job, assume previous line is the person's name
      if (isJobLine && i > 0) {
        final prev = lines[i - 1];
        if (!RegExp(r'\d|@').hasMatch(prev) &&
            !companyKeywords.any(
              (k) => prev.toLowerCase().contains(k.toLowerCase()),
            ) &&
            !jobWords.any((k) => prev.toLowerCase().contains(k))) {
          name = prev;
          break;
        }
      }

      // Lines starting with initials (e.g., "A. Kumar")
      if (RegExp(r'^[A-Z]\.', caseSensitive: false).hasMatch(l)) {
        name = l;
        break;
      }

      // If the line looks like a person’s name (2–3 capitalized words)
      final tokens = l.split(RegExp(r'\s+'));
      final capitalizedWords = tokens
          .where(
            (t) =>
                t.isNotEmpty &&
                RegExp(r'^[A-Z]').hasMatch(t[0]) &&
                !jobWords.any((j) => t.toLowerCase().contains(j)),
          )
          .length;

      if (tokens.length <= 4 && capitalizedWords >= 2 && !isJobLine) {
        name = l;
        break;
      }
    }

    // 🏢 Detect company name (bottom lines often contain it)
    for (final l in lines.reversed) {
      if (company == null) {
        for (final k in companyKeywords) {
          if (l.toLowerCase().contains(k.toLowerCase())) {
            company = l;
            break;
          }
        }
      }
    }

    // 🏠 Detect address lines
    final addressCandidates = <String>[];
    for (final l in lines) {
      if (RegExp(r'\d+').hasMatch(l) ||
          addressHints.any((k) => l.toLowerCase().contains(k))) {
        addressCandidates.add(l);
      }
    }
    if (addressCandidates.isNotEmpty) {
      address = addressCandidates.join(', ');
    }

    // Default fallback if no name detected
    name ??= lines.isNotEmpty ? lines.first : 'Unknown';

    // Return structured map
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'address': address,
    };
  }
}
