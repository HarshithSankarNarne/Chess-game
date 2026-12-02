class Move {

  int from_row;
  int from_col;

  int to_row;
  int to_col;

  char piece;
  char captured;

  Move(int from_row, int from_col,
    int to_row, int to_col,
    char piece, char captured) {

    this.from_row = from_row;
    this.from_col = from_col;

    this.to_row = to_row;
    this.to_col = to_col;

    this.piece = piece;
    this.captured = captured;
  }
}
