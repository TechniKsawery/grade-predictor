/// Parses a number typed by the user. Accepts both "4.5" and "4,5",
/// because Polish and German keyboards use a decimal comma.
double? parseDecimal(String input) =>
    double.tryParse(input.trim().replaceAll(',', '.'));
