/// Helper utility to dynamically scale ingredient quantities based on serving adjustments.
class QuantityScaler {
  /// Scales a quantity string by [multiplier] (e.g. "2 cups" with multiplier 2 -> "4 cups")
  static String scale(String quantity, double multiplier) {
    if (quantity.trim().isEmpty || multiplier <= 0 || multiplier == 1.0) {
      return quantity;
    }

    final trimmed = quantity.trim();

    // Check for fractions like "1/2", "1/4", "3/4", etc.
    final fractionRegex = RegExp(r'^(\d+)?\s*(\d+)/(\d+)\s*(.*)$');
    final fracMatch = fractionRegex.firstMatch(trimmed);

    if (fracMatch != null) {
      final wholeStr = fracMatch.group(1);
      final numStr = fracMatch.group(2)!;
      final denStr = fracMatch.group(3)!;
      final unit = fracMatch.group(4) ?? '';

      final whole = wholeStr != null ? double.tryParse(wholeStr) ?? 0 : 0.0;
      final num = double.tryParse(numStr) ?? 0.0;
      final den = double.tryParse(denStr) ?? 1.0;

      final originalVal = whole + (num / den);
      final scaledVal = originalVal * multiplier;
      return '${_formatNumber(scaledVal)} $unit'.trim();
    }

    // Check for regular decimal or integer numbers at the start of the string (e.g. "400g", "2.5 tbsp", "4")
    final numberRegex = RegExp(r'^(\d+(?:\.\d+)?)\s*(.*)$');
    final match = numberRegex.firstMatch(trimmed);

    if (match != null) {
      final numberStr = match.group(1)!;
      final unit = match.group(2) ?? '';
      final originalNumber = double.tryParse(numberStr);

      if (originalNumber != null) {
        final scaledNumber = originalNumber * multiplier;
        return '${_formatNumber(scaledNumber)} $unit'.trim();
      }
    }

    // If no leading number found (e.g. "For serving", "To taste"), return original
    return quantity;
  }

  static String _formatNumber(double val) {
    // If integer, display without decimal places
    if (val == val.roundToDouble()) {
      return val.toInt().toString();
    }

    // Common culinary fraction conversions
    final tolerance = 0.05;
    final whole = val.floor();
    final remainder = val - whole;

    String? fraction;
    if ((remainder - 0.25).abs() < tolerance) {
      fraction = '1/4';
    } else if ((remainder - 0.33).abs() < tolerance) {
      fraction = '1/3';
    } else if ((remainder - 0.50).abs() < tolerance) {
      fraction = '1/2';
    } else if ((remainder - 0.66).abs() < tolerance) {
      fraction = '2/3';
    } else if ((remainder - 0.75).abs() < tolerance) {
      fraction = '3/4';
    }

    if (fraction != null) {
      return whole > 0 ? '$whole $fraction' : fraction;
    }

    // Otherwise round to 1 decimal place
    return val.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  }
}

