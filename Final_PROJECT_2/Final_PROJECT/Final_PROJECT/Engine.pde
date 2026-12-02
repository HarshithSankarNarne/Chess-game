class Engine {

  char[][] board = new char[8][8];
  boolean white_Turn;

  int[] KnightRowMoves = {-2, -2, -1, -1, 1, 1, 2, 2};
  int[] KnightColMoves = {-1, 1, -2, 2, -2, 2, -1, 1};
  int[] KingRowMoves = {-1, -1, -1, 0, 0, 1, 1, 1};
  int[] KingColMoves = {-1, 0, 1, -1, 1, -1, 0, 1};


  // Constructor
  Engine() {
    reset();
  }

  Engine copy() {
    Engine e = new Engine();
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        e.board[r][c] = board[r][c];
      }
    }
    e.white_Turn = white_Turn;
    return e;
  }

  // Initialize the chessboard
  void reset() {
    //clear the board
    for (int i = 0; i < board.length; i++) {
      for (int j = 0; j < board[i].length; j++) {
        board[i][j] = ' ';
      }
    }
    // Place Black's pieces
    board[0][0] = 'r'; // Rook
    board[0][1] = 'n'; // Knight
    board[0][2] = 'b'; // Bishop
    board[0][3] = 'q'; // Queen
    board[0][4] = 'k'; // King
    board[0][5] = 'b'; // Bishop
    board[0][6] = 'n'; // Knight
    board[0][7] = 'r'; // Rook

    // Place Black's pawns
    for (int j = 0; j < 8; j++) {
      board[1][j] = 'p';
    }
    // Place White's pieces
    board[7][0] = 'R'; // Rook
    board[7][1] = 'N'; // Knight
    board[7][2] = 'B'; // Bishop
    board[7][3] = 'Q'; // Queen
    board[7][4] = 'K'; // King
    board[7][5] = 'B'; // Bishop
    board[7][6] = 'N'; // Knight
    board[7][7] = 'R'; // Rook

    // Place White's pawns
    for (int j = 0; j < 8; j++) {
      board[6][j] = 'P';
    }
    white_Turn = true;
  }
  void printBoard() {
    for (int r = 0; r < 8; r++) {
      String line = "";
      for (int c = 0; c < 8; c++) {
        line += (board[r][c] == ' ') ? "." : board[r][c];
        line += " ";
      }
      println(line);
    }
  }
  //this is a getter that returns the location of a piece
  char pieceat(int r, int c) {
    return board[r][c];
  }

  //makes sure the row/col is on the board
  boolean inbounds(int r, int c) {
    return r >= 0 && r < 8 && c >= 0 && c < 8;
  }

  boolean isWhitePiece(char letter) {
    return Character.isUpperCase(letter);
  }

  ArrayList<Move> knightMoves(int r, int c, boolean whitePlayer) {
    ArrayList<Move> moves = new ArrayList<Move>();
    char curr = board[r][c];

    for (int i = 0; i < 8; i++) {
      int row = r + KnightRowMoves[i];
      int col = c + KnightColMoves[i];

      if (!inbounds(row, col)) {
        continue;
      }
      char next = board[row][col];
      if (whitePlayer && Character.isUpperCase(next)) {
        continue;
      }
      if (!whitePlayer && Character.isLowerCase(next)) {
        continue;
      }
      moves.add(new Move(r, c, row, col, curr, next));
    }
    return moves;
  }
  ArrayList<Move> kingMoves(int r, int c, boolean whitePlayer) {
    ArrayList<Move> moves = new ArrayList<Move>();
    char curr = board[r][c];

    for (int i = 0; i < 8; i++) {
      int row = r + KingRowMoves[i];
      int col = c + KingColMoves[i];

      if (!inbounds(row, col)) {
        continue;
      }
      char next = board[row][col];
      if (whitePlayer && Character.isUpperCase(next)) {
        continue;
      }
      if (!whitePlayer && Character.isLowerCase(next)) {
        continue;
      }
      moves.add(new Move(r, c, row, col, curr, next));
    }
    return moves;
  }
  boolean isEnemy(boolean white, char piece) {
    if (white) {
      return Character.isLowerCase(piece);
    } else {
      return Character.isUpperCase(piece);
    }
  }

  //Rook
  ArrayList<Move> rookMoves(boolean whitePlayer, int r, int c) {
    ArrayList<Move> moves = new ArrayList<Move>();
    char curr = board[r][c];
    int row;
    int col;

    //Going up.
    row = r - 1;
    while (row >= 0) {
      char next = board[row][c];
      if (next == ' ') {
        moves.add(new Move(r, c, row, c, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, row, c, curr, next));
        break;
      }
      row--;
    }

    // right
    col = c + 1;
    while (col <= 7) {
      char next = board[r][col];
      if (next == ' ') {
        moves.add(new Move(r, c, r, col, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, r, col, curr, next));
        break;
      }
      col++;
    }

    // down
    row = r + 1;
    while (row <= 7) {
      char next = board[row][c];
      if (next == ' ') {
        moves.add(new Move(r, c, row, c, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, row, c, curr, next));
        break;
      }
      row++;
    }

    // Left
    col = c - 1;
    while (col >= 0) {
      char next = board[r][col];
      if (next == ' ') {
        moves.add(new Move(r, c, r, col, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, r, col, curr, next));
        break;
      }
      col--;
    }

    return moves;
  }

  // bishop. Similar to rook code
  ArrayList<Move> bishopMoves(int r, int c, boolean whitePlayer) {
    ArrayList<Move> moves = new ArrayList<Move>();
    char curr = board[r][c];
    int row;
    int col;

    // top right
    row = r - 1;
    col = c + 1;
    while (row >= 0 && col <= 7) {
      char next = board[row][col];
      if (next == ' ') {
        moves.add(new Move(r, c, row, col, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, row, col, curr, next));
        break;
      }
      row--;
      col++;
    }

    //top left
    row = r - 1;
    col = c - 1;
    while (row >= 0 && col >= 0) {
      char next = board[row][col];
      if (next == ' ') {
        moves.add(new Move(r, c, row, col, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, row, col, curr, next));
        break;
      }
      row--;
      col--;
    }

    // down left
    row = r + 1;
    col = c - 1;
    while (row <= 7 && col >= 0) {
      char next = board[row][col];
      if (next == ' ') {
        moves.add(new Move(r, c, row, col, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, row, col, curr, next));
        break;
      }
      row++;
      col--;
    }

    // down right
    row = r + 1;
    col = c + 1;
    while (row <= 7 && col <= 7) {
      char next = board[row][col];
      if (next == ' ') {
        moves.add(new Move(r, c, row, col, curr, ' '));
      } else {
        if (isEnemy(whitePlayer, next)) moves.add(new Move(r, c, row, col, curr, next));
        break;
      }
      row++;
      col++;
    }

    return moves;
  }

  // The queen is just a rook and bishop combined
  ArrayList<Move> queenMoves(int r, int c, boolean whitePlayer) {
    ArrayList<Move> moves = rookMoves(whitePlayer, r, c);
    moves.addAll(bishopMoves(r, c, whitePlayer));
    return moves;
  }

  void makeMove(Move m) {
    char piece = board[m.from_row][m.from_col];

    board[m.from_row][m.from_col] = ' '; //we have to make this empty otherwise there will be two pieces on the board
    board[m.to_row][m.to_col] = piece;     //put the piece where it should go.

    // ok if a pawn goes to the end of the board it turns into a queen
    if (piece == 'P' && m.to_row == 0) {
      board[m.to_row][m.to_col] = 'Q';
    }
    if (piece == 'p' && m.to_row == 7) {
      board[m.to_row][m.to_col] = 'q';
    }

    white_Turn = !white_Turn; //ok now black plays
  }

  // Pawns are different. They move in different ways. It is unique in chess. For example pawns cannot move back
  ArrayList<Move> whitePawnMoves(int r, int c) {
    ArrayList<Move> moves = new ArrayList<Move>();
    char curr = board[r][c];

    //go forward one from anywhere
    if (r - 1 >= 0 && board[r - 1][c] == ' ') {
      moves.add(new Move(r, c, r - 1, c, curr, ' '));

      //go forward two but only for row 6 not other rows
      if (r == 6 && board[r - 2][c] == ' ') {
        moves.add(new Move(r, c, r - 2, c, curr, ' '));
      }
    }

    // capture right pawn
    if (r - 1 >= 0 && c + 1 <= 7) {
      char next = board[r - 1][c + 1];
      if (Character.isLowerCase(next)) {
        moves.add(new Move(r, c, r - 1, c + 1, curr, next));
      }
    }

    //capture left pawn
    if (r - 1 >= 0 && c - 1 >= 0) {
      char next = board[r - 1][c - 1];
      if (Character.isLowerCase(next)) {
        moves.add(new Move(r, c, r - 1, c - 1, curr, next));
      }
    }
    return moves;
  }

  ArrayList<Move> blackPawnMoves(int r, int c) {
    ArrayList<Move> moves = new ArrayList<Move>();
    char curr = board[r][c];

    //go forward one from anywhere
    if (r + 1 <= 7 && board[r + 1][c] == ' ') {
      moves.add(new Move(r, c, r + 1, c, curr, ' '));

      //go forward two but only for row 1 not other rows
      if (r == 1 && board[r + 2][c] == ' ') {
        moves.add(new Move(r, c, r + 2, c, curr, ' '));
      }
    }

    // capture right pawn
    if (r + 1 <= 7 && c + 1 <= 7) {
      char next = board[r + 1][c + 1];
      if (Character.isUpperCase(next)) {
        moves.add(new Move(r, c, r + 1, c + 1, curr, next));
      }
    }

    //capture left pawn
    if (r + 1 <= 7 && c - 1 >= 0) {
      char next = board[r + 1][c - 1];
      if (Character.isUpperCase(next)) {
        moves.add(new Move(r, c, r + 1, c - 1, curr, next));
      }
    }
    return moves;
  }

  // Every move a side could try but we dont check for king safety.
  ArrayList<Move> pseudoMoves(boolean white) {
    ArrayList<Move> all = new ArrayList<Move>();

    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        char p = board[r][c];
        if (p == ' ') continue;
        if (white && !Character.isUpperCase(p)) continue;
        if (!white && !Character.isLowerCase(p)) continue;

        char t = Character.toLowerCase(p);
        if (p == 'P') all.addAll(whitePawnMoves(r, c));
        if (p == 'p') all.addAll(blackPawnMoves(r, c));
        if (t == 'n') all.addAll(knightMoves(r, c, white));
        if (t == 'b') all.addAll(bishopMoves(r, c, white));
        if (t == 'r') all.addAll(rookMoves(white, r, c));
        if (t == 'q') all.addAll(queenMoves(r, c, white));
        if (t == 'k') all.addAll(kingMoves(r, c, white));
      }
    }
    return all;
  }

  boolean inCheck(boolean white) {
    char king = 'k';
    if (white) king = 'K';
    int kingRow = -1;
    int kingCol = -1;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        if (board[r][c] == king) {
          kingRow = r;
          kingCol = c;
        }
      }
    }
    if (kingRow == -1) return false;

    // any enemy moves on my king?
    ArrayList<Move> enemyMoves = pseudoMoves(!white);
    for (Move m : enemyMoves) {
      if (m.to_row == kingRow && m.to_col == kingCol) {
        return true;
      }
    }
    return false;
  }


  ArrayList<Move> legalMoves(boolean white) {
    ArrayList<Move> legal = new ArrayList<Move>();
    ArrayList<Move> pseudo = pseudoMoves(white);

    for (Move m : pseudo) {
      makeMove(m);
      if (!inCheck(white)) legal.add(m);
      undoMove(m);
    }
    return legal;
  }

  void undoMove(Move m) {
    board[m.from_row][m.from_col] = m.piece;    // take the original piece
    board[m.to_row][m.to_col] = m.captured;     // it something was captured put it back
    white_Turn = !white_Turn;                   // switch the turn again
  }

  // Returns true if the move was legal and was played
  boolean tryMove(int fromRow, int fromCol, int toRow, int toCol) {
    ArrayList<Move> moves = legalMoves(white_Turn);

    for (Move m : moves) {
      if (m.from_row == fromRow && m.from_col == fromCol &&
        m.to_row == toRow && m.to_col == toCol) {
        makeMove(m);
        return true;
      }
    }
    return false;
  }

  // Returns "playing", "check", "checkmate", or "stalemate" for the side to move. So we know what is happening
  String gameStatus() {
    boolean check = inCheck(white_Turn);
    ArrayList<Move> moves = legalMoves(white_Turn);

    if (moves.size() == 0) {
      if (check) return "checkmate";
      return "stalemate";
    }
    if (check) return "check";
    return "playing";
  }

  int evaluate() {
    int score = 0;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        char p = board[r][c];
        if (p == ' ') continue;

        char t = Character.toLowerCase(p);
        int value = pieceValue(t);
        int bonus = 0;

        // pieces near the middle are good
        if (r >= 2 && r <= 5 && c >= 2 && c <= 5) bonus += 10;
        if (r >= 3 && r <= 4 && c >= 3 && c <= 4) bonus += 15;

        // pawns: push them forward, center pawns are worth more
        if (t == 'p') {
          int pawn_advance = 0;
          if (isWhitePiece(p)) pawn_advance = 6 - r;
          else pawn_advance = r - 1;
          bonus += pawn_advance * 8;
          if (c == 3 || c == 4) bonus += pawn_advance * 4;
        }

        // knights and bishops: get them off the back row (develop)
        if (t == 'n' || t == 'b') {
          if (isWhitePiece(p) && r != 7) bonus += 20;
          if (!isWhitePiece(p) && r != 0) bonus += 20;
        }

        // knights on the edge are bad
        if (t == 'n' && (c == 0 || c == 7)) bonus -= 20;

        // rooks dont get the center bonus, stops the shuffling
        if (t == 'r') bonus = 0;

        // queen: smaller bonus so it doesnt run out too early
        if (t == 'q') bonus = bonus / 2;

        // king: no center bonus, stay on the back row
        if (t == 'k') {
          bonus = 0;
          if (isWhitePiece(p) && r != 7) bonus -= 30;
          if (!isWhitePiece(p) && r != 0) bonus -= 30;
        }

        if (isWhitePiece(p)) {
          score += value + bonus;
        } else {
          score -= value + bonus;
        }
      }
    }
    return score;
  }

  int pieceValue(char t) {
    if (t == 'p') return 100;
    if (t == 'n') return 320;
    if (t == 'b') return 330;
    if (t == 'r') return 500;
    if (t == 'q') return 900;
    return 0;
  }

  ArrayList<Move> captureFirst(ArrayList<Move> moves) {
    ArrayList<Move> ordered = new ArrayList<Move>();

    //take the biggest pieces in order
    char[] pieces = {'q', 'r', 'b', 'n', 'p'};

    for (int v = 0; v < pieces.length; v++) {
      for (int i = 0; i < moves.size(); i++) {
        Move m = moves.get(i);
        if (Character.toLowerCase(m.captured) == pieces[v]) {
          ordered.add(m);
        }
      }
    }

    //everything that doesn't capture
    for (int i = 0; i < moves.size(); i++) {
      Move m = moves.get(i);
      if (m.captured == ' ') {
        ordered.add(m);
      }
    }

    return ordered;
  }


  //https://chessprogramming.org/Quiescence_Search
  int QuiescenceSearch(int alpha, int beta, boolean whiteTurn) {

    int static_eval = evaluate();
    int best_value = static_eval;

    if (whiteTurn) {
      if (best_value >= beta)
        return best_value;

      if (best_value > alpha)
        alpha = best_value;
    } else {

      if (best_value <= alpha)
        return best_value;

      if (best_value < beta)
        beta = best_value;
    }

    ArrayList<Move> moves = legalMoves(whiteTurn);
    moves = captureFirst(moves);

    for (Move move : moves) {
      if (move.captured == ' ')
        continue;
      makeMove(move);
      int score = QuiescenceSearch(alpha, beta, !whiteTurn);
      undoMove(move);
      if (whiteTurn) {

        if (score > best_value)
          best_value = score;

        if (best_value > alpha)
          alpha = best_value;
      } else {

        if (score < best_value)
          best_value = score;

        if (best_value < beta)
          beta = best_value;
      }

      if (alpha >= beta)
        break;
    }

    return best_value;
  }

  int minimax(int depth, int alpha, int beta, boolean whiteTurn) {
    ArrayList<Move> moves = legalMoves(whiteTurn);

    if (moves.size() == 0) {
      if (inCheck(whiteTurn)) {
        if (whiteTurn) return -100000 - depth;
        return 100000 + depth;
      }
      return 0;
    }

    if (depth == 0) {
      return QuiescenceSearch(alpha, beta, whiteTurn);
    }
    moves = captureFirst(moves);
    if (whiteTurn) {
      int best = -1000000;
      for (Move m : moves) {
        makeMove(m);
        int score = minimax(depth - 1, alpha, beta, false);
        undoMove(m);

        if (score > best) best = score;
        if (best > alpha) alpha = best;
        if (alpha >= beta) break;
      }
      return best;
    } else {
      int best = 1000000;
      for (Move m : moves) {
        makeMove(m);
        int score = minimax(depth - 1, alpha, beta, true);
        undoMove(m);

        if (score < best) best = score;
        if (best < beta) beta = best;
        if (alpha >= beta) break;
      }
      return best;
    }
  }

  Move chooseMove(boolean white, int difficulty) {
    ArrayList<Move> moves = legalMoves(white);
    if (moves.size() == 0) return null;

    int depth = 1;
    float blunder = 0.25;

    if (difficulty == 1) {
      depth = 3;
      blunder = 0.025;
    }
    if (difficulty == 2) {
      depth = 5;
      blunder = 0;
    }

    // sometimes just play a random move
    if (random(1) < blunder) {
      return moves.get(int(random(moves.size())));
    }

    moves = captureFirst(moves);
    ArrayList<Move> bestMoves = new ArrayList<Move>();
    int bestScore = 0;
    boolean first = true;

    for (Move m : moves) {
      makeMove(m);
      int score = minimax(depth - 1, -1000000, 1000000, !white);
      undoMove(m);

      boolean better = false;
      if (first) better = true;
      else if (white && score > bestScore) better = true;
      else if (!white && score < bestScore) better = true;

      if (better) {
        bestScore = score;
        bestMoves.clear();
        bestMoves.add(m);
        first = false;
      } else if (score == bestScore) {
        bestMoves.add(m);
      }
    }

    return bestMoves.get(int(random(bestMoves.size())));
  }
}
