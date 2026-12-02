class Engine {


  //the board and when the white player plays
  char[][] board = new char[8][8];
  boolean white_Turn;

  //all the directions that the knight and king moves
  int[] KnightRowMoves = {-2, -2, -1, -1, 1, 1, 2, 2};
  int[] KnightColMoves = {-1, 1, -2, 2, -2, 2, -1, 1};
  int[] KingRowMoves = {-1, -1, -1, 0, 0, 1, 1, 1};
  int[] KingColMoves = {-1, 0, 1, -1, 1, -1, 0, 1};


  //This is the Constructor and it initializes the new engine with the board set up
  Engine() {
    reset();
  }

  //makes a copy of the board and turn so when you search you wont search with the real board. it allows the AI to change and iterate this one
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

  //This clears the board and then places all the pieces in their starting squares. We clear first incase there are left over pieces from the previous game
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

  //This is for debugging the engine class, it prints information to the console
  void printBoard() {
    for (int r = 0; r < 8; r++) {
      String line = "";
      for (int c = 0; c < 8; c++) {
        line += board[r][c];
      }
      println(line);
    }
  }

  //this is a getter that returns the location of a piece
  char pieceat(int r, int c) {
    return board[r][c];
  }

  //makes sure the row/col is on the board. a bound check
  boolean inbounds(int r, int c) {
    return r >= 0 && r < 8 && c >= 0 && c < 8;
  }

  //Returns true if a piece is white
  boolean isWhitePiece(char letter) {
    return Character.isUpperCase(letter);
  }


  //This generates all the knight moves and returns an array that we can display on the board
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

  //This returns all the available king moves. It does not check to see if the king is under check or not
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

  //This returns true if the chess peice belongs to thwe opponent of the given side
  boolean isEnemy(boolean white, char piece) {
    if (white) {
      return Character.isLowerCase(piece);
    } else {
      return Character.isUpperCase(piece);
    }
  }

  //this generates all the rook moves which is going up and down and right to left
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

  //This generates all the bishop moves which is along the diagonals as bishops move diagonally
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

  //A queen goes up, down, left, right and diagnoially. It is essentially a rook and a bishop combined so we just reuse those functions with function call
  ArrayList<Move> queenMoves(int r, int c, boolean whitePlayer) {
    ArrayList<Move> moves = rookMoves(whitePlayer, r, c);
    moves.addAll(bishopMoves(r, c, whitePlayer));
    return moves;
  }

  //This makes a move on the board, we first empty the starting square then place the piece on the location the user wants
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
  // White pawns move in forward up the board towards row 0 so we have their unique implemention to make sure they dont go backwards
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


  //Black pawns can only move towards row 7 so we make sure that they do and this generates the black pawn moves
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
  //It loops over the entire board and calls the right function to see what their moves are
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


  //This returns true if the king is attacked. It checks for everything like pawns, knights.
  boolean inCheck(boolean white) {
    //find king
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

    //enemy pieces
    char enemyPawn = 'P';
    char enemyKnight = 'N';
    char enemyBishop = 'B';
    char enemyRook = 'R';
    char enemyQueen = 'Q';
    char enemyKing = 'K';
    if (white) {
      enemyPawn = 'p';
      enemyKnight = 'n';
      enemyBishop = 'b';
      enemyRook = 'r';
      enemyQueen = 'q';
      enemyKing = 'k';
    }

    //rook and queen right
    int col = kingCol + 1;
    while (col <= 7) {
      char next = board[kingRow][col];
      if (next != ' ') {
        if (next == enemyRook || next == enemyQueen) return true;
        break;
      }
      col++;
    }

    //left
    col = kingCol - 1;
    while (col >= 0) {
      char next = board[kingRow][col];
      if (next != ' ') {
        if (next == enemyRook || next == enemyQueen) return true;
        break;
      }
      col--;
    }

    //down
    int row = kingRow + 1;
    while (row <= 7) {
      char next = board[row][kingCol];
      if (next != ' ') {
        if (next == enemyRook || next == enemyQueen) return true;
        break;
      }
      row++;
    }

    //up
    row = kingRow - 1;
    while (row >= 0) {
      char next = board[row][kingCol];
      if (next != ' ') {
        if (next == enemyRook || next == enemyQueen) return true;
        break;
      }
      row--;
    }

    //bishop and queen down right
    row = kingRow + 1;
    col = kingCol + 1;
    while (row <= 7 && col <= 7) {
      char next = board[row][col];
      if (next != ' ') {
        if (next == enemyBishop || next == enemyQueen) return true;
        break;
      }
      row++;
      col++;
    }

    //down left
    row = kingRow + 1;
    col = kingCol - 1;
    while (row <= 7 && col >= 0) {
      char next = board[row][col];
      if (next != ' ') {
        if (next == enemyBishop || next == enemyQueen) return true;
        break;
      }
      row++;
      col--;
    }

    //top right
    row = kingRow - 1;
    col = kingCol + 1;
    while (row >= 0 && col <= 7) {
      char next = board[row][col];
      if (next != ' ') {
        if (next == enemyBishop || next == enemyQueen) return true;
        break;
      }
      row--;
      col++;
    }

    //top left
    row = kingRow - 1;
    col = kingCol - 1;
    while (row >= 0 && col >= 0) {
      char next = board[row][col];
      if (next != ' ') {
        if (next == enemyBishop || next == enemyQueen) return true;
        break;
      }
      row--;
      col--;
    }

    //knight
    for (int i = 0; i < 8; i++) {
      int knightRow = kingRow + KnightRowMoves[i];
      int knightCol = kingCol + KnightColMoves[i];
      if (inbounds(knightRow, knightCol) && board[knightRow][knightCol] == enemyKnight) return true;
    }

    //pawn
    if (white) {
      if (inbounds(kingRow - 1, kingCol + 1) && board[kingRow - 1][kingCol + 1] == enemyPawn) return true;
      if (inbounds(kingRow - 1, kingCol - 1) && board[kingRow - 1][kingCol - 1] == enemyPawn) return true;
    } else {
      if (inbounds(kingRow + 1, kingCol + 1) && board[kingRow + 1][kingCol + 1] == enemyPawn) return true;
      if (inbounds(kingRow + 1, kingCol - 1) && board[kingRow + 1][kingCol - 1] == enemyPawn) return true;
    }

    //enemy king
    for (int i = 0; i < 8; i++) {
      int nearRow = kingRow + KingRowMoves[i];
      int nearCol = kingCol + KingColMoves[i];
      if (inbounds(nearRow, nearCol) && board[nearRow][nearCol] == enemyKing) return true;
    }

    return false;
  }

  //In chess, they are pseudo legal moves and legal moves. The difference is that you can only play legal moves while pseudo legal moves
  //Legal moves are the moves that a player can actually play based on as long as their king wont be checked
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


  //Reversesa move by putting the piece back and restoring any captured piece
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


  //This scores the position. Positive favors white and negative favors black
  //it adds up each peices vlaues plus bonuses for center control and pawn advancement and move development and so on so forth
  int evaluate() {
    int score = 0;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        char p = board[r][c];
        if (p == ' ') continue;

        char t = Character.toLowerCase(p);
        int value = pieceValue(t);
        int bonus = 0;

        if (t == 'p') {
          int pawn_advance = 0;
          if (isWhitePiece(p)) pawn_advance = 6 - r;
          else pawn_advance = r - 1;
          bonus += pawn_advance * 8;
          if (c == 3 || c == 4) bonus += pawn_advance * 4;
        }
        if (r >= 2 && r <= 5 && c >= 2 && c <= 5) bonus += 10;
        if (r >= 3 && r <= 4 && c >= 3 && c <= 4) bonus += 15;
        if (t == 'n' && (c == 0 || c == 7)) bonus -= 20;

        if (t == 'r') bonus = 0;

        if (t == 'q') bonus = bonus / 2;
        if (t == 'n' || t == 'b') {
          if (isWhitePiece(p) && r != 7) bonus += 20;
          if (!isWhitePiece(p) && r != 0) bonus += 20;
        }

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

  //this returns the value of each piece
  int pieceValue(char t) {
    if (t == 'p') return 100;
    if (t == 'n') return 320;
    if (t == 'b') return 330;
    if (t == 'r') return 500;
    if (t == 'q') return 900;
    return 0;
  }


  //This reorders the moves for fast search capability. it wants to capture the biggest moves essentially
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
  //at the end of the normal search, keeps searching captures only
  //This limites how many capture moves are searched
  int QuiescenceSearch(int alpha, int beta, boolean whiteTurn, int qDepth) {

    int static_eval = evaluate();
    int best_value = static_eval;
    if (qDepth <= 0) return best_value;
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
      int score = QuiescenceSearch(alpha, beta, !whiteTurn, qDepth - 1);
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

  //Minimax is the AI engine program. It is used in AI. It also has alpha-beta pruning and for white it tries to maximize the score and for black minmize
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
      return QuiescenceSearch(alpha, beta, whiteTurn, 4);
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

  //This picks the engine's moves and the difficulty sets the search depth and the chance ofa blunder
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
      depth = 4;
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
