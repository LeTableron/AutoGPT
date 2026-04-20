class Cell {
  final int value;
  final bool isGiven;
  final bool isError;
  final Set<int> notes;

  const Cell({
    this.value = 0,
    this.isGiven = false,
    this.isError = false,
    this.notes = const {},
  });

  Cell copyWith({
    int? value,
    bool? isGiven,
    bool? isError,
    Set<int>? notes,
  }) {
    return Cell(
      value: value ?? this.value,
      isGiven: isGiven ?? this.isGiven,
      isError: isError ?? this.isError,
      notes: notes ?? Set.from(this.notes),
    );
  }
}
