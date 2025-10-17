import 'dart:core';

/// A utility class that intelligently parses OCR-extracted raw text
/// from a business card and identifies key fields such as:
/// - Name
/// - Company
/// - Email
/// - Phone number
/// - Address
///
/// Updated: Improved name-detection heuristics (scoring + job-line previous-line logic).
class TextParser {
  static Map<String, String?> parseBusinessCard(String raw) {
    final lines = raw
        .split(RegExp(r'[\r\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    String? email;
    String? phone;
    String? name;
    String? company;
    String? address;

    final emailRegex = RegExp(
      r'[\w.+-]+@[\w-]+\.[\w.-]+',
      caseSensitive: false,
    );
    final phoneRegex = RegExp(
      r'(\+?\d{0,3}[-.\s]?)?(\(?\d{2,5}\)?[-.\s]*)?\d{3,5}[-.\s]*\d{3,5}',
    );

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
      'Pvt',
      'GmbH',
      'LLP',
    ];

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
      'lane',
      'bldg',
      'block',
      'apt',
      'postal',
    ];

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
      'lead',
      'founder',
      'ceo',
      'cto',
      'cfo',
      'head',
      'sales',
      'marketing',
      'architect',
      'president',
      'analyst',
      'associate',
    ];

    // Extract email & phone
    for (final l in lines) {
      if (email == null) {
        final m = emailRegex.firstMatch(l);
        if (m != null) email = m.group(0);
      }
      if (phone == null) {
        final m = phoneRegex.firstMatch(l);
        if (m != null) {
          final p = m.group(0)!.replaceAll(RegExp(r'[^+\d]'), '');
          if (p.length >= 7) phone = p;
        }
      }
    }

    // Detect company name
    for (final l in lines.reversed) {
      if (company == null) {
        for (final k in companyKeywords) {
          if (l.toLowerCase().contains(k.toLowerCase())) {
            company = l;
            break;
          }
        }
      } else {
        break;
      }
    }

    // Detect address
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

    // --- Improved name detection ---
    int bestScore = -9999;
    String? bestCandidate;

    bool looksLikeJobLine(String s) =>
        jobWords.any((w) => s.toLowerCase().contains(w.toLowerCase()));
    bool looksLikeCompanyLine(String s) =>
        companyKeywords.any((w) => s.toLowerCase().contains(w.toLowerCase()));
    bool isAllUpper(String s) {
      final letters = s.replaceAll(RegExp(r'[^A-Za-z]'), '');
      if (letters.isEmpty) return false;
      final upper = letters.replaceAll(RegExp(r'[^A-Z]'), '');
      return upper.length / letters.length >= 0.8;
    }

    for (int i = 0; i < lines.length; i++) {
      final l = lines[i];
      final lower = l.toLowerCase();
      final hasEmail = l.contains('@');
      final hasDigits = RegExp(r'\d').hasMatch(l);
      final hasAddressHint = addressHints.any((k) => lower.contains(k));
      final isCompanyLine = looksLikeCompanyLine(l);
      final isJobLine = looksLikeJobLine(l);
      final allUpper = isAllUpper(l);

      final tokens = l
          .split(RegExp(r'\s+'))
          .where((t) => t.isNotEmpty)
          .toList();
      final tokenCount = tokens.length;
      int capitalizedCount = tokens
          .where((t) => RegExp(r'^[A-Z]').hasMatch(t))
          .length;
      final looksLikeInitials = RegExp(r'^[A-Za-z](\.)').hasMatch(tokens.first);
      final hasHonorific = RegExp(
        r'^(mr|ms|mrs|dr|prof)\.?$',
        caseSensitive: false,
      ).hasMatch(tokens.first.toLowerCase());

      int score = 0;
      score += capitalizedCount * 3;
      if (tokenCount == 2) score += 4;
      if (tokenCount == 3) score += 2;
      if (looksLikeInitials) score += 2;
      if (hasHonorific) score += 2;

      if (hasEmail) score -= 50;
      if (hasAddressHint) score -= 8;
      if (hasDigits) score -= 8;
      if (isCompanyLine) score -= 6;
      if (isJobLine) score -= 6;
      if (allUpper) score -= 2;
      if (tokenCount > 6) score -= (tokenCount - 6);
      if (i <= 2) score += 1;

      // job title -> previous line is likely the name
      if (isJobLine && i > 0) {
        final prev = lines[i - 1];
        final prevLower = prev.toLowerCase();
        if (!prev.contains('@') &&
            !RegExp(r'\d').hasMatch(prev) &&
            !looksLikeCompanyLine(prev) &&
            !addressHints.any((k) => prevLower.contains(k))) {
          bestCandidate = prev;
          bestScore = 999;
          break;
        }
      }

      if (score > bestScore) {
        bestScore = score;
        bestCandidate = l;
      }
    }

    if (bestCandidate != null &&
        !bestCandidate.contains('@') &&
        !RegExp(r'\d{4,}').hasMatch(bestCandidate) &&
        !looksLikeCompanyLine(bestCandidate)) {
      name = bestCandidate;
    }

    // Fallbacks
    name ??= lines.isNotEmpty ? lines.first : 'Unknown';

    return {
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'address': address,
    };
  }
}
