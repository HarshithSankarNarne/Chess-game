# Chess Engine: Integration README

This explains how to hook the `Engine` and `Move` classes into the UI. The engine knows the rules and picks the AI's moves. It does no drawing and no input.

## Files

| Tab | Contents |
|---|---|
| `Engine` | Board state, move generation, check/checkmate, minimax AI |
| `Move` | One move (from square, to square, piece, captured piece) |

Create ONE shared engine in the main tab: `Engine game = new Engine();`

**Delete** the old UI globals `char[][] board`, `boolean whiteTurn`, and `initializeBoard()`. The engine owns the board now. Use `game.board` and `game.reset()` instead.

## Board conventions

- `game.board[row][col]` is an 8x8 `char` array. `game.pieceat(r, c)` reads one square.
- Row 0 = top of screen = black's back rank. Row 7 = bottom = white's back rank. Col 0 = file a.
- Uppercase = white (`P N B R Q K`), lowercase = black, `' '` = empty.
- Screen position: `x = startX + col * squareSize`, `y = startY + row * squareSize`.
- Mouse to square: `col = (mouseX - startX) / squareSize`, `row = (mouseY - startY) / squareSize`.
- `game.white_Turn` is true when it is white's turn.

## Functions you will use

| Call | Does |
|---|---|
| `game.reset()` | Starts a new game, white to move |
| `game.tryMove(fromRow, fromCol, toRow, toCol)` | Plays the move if legal and switches turns. Returns `true` if played, `false` if illegal (ignore the click) |
| `game.legalMoves(game.white_Turn)` | `ArrayList<Move>` of legal moves. Use it to draw move dots |
| `game.gameStatus()` | `"playing"`, `"check"`, `"checkmate"`, or `"stalemate"` for the side to move |
| `game.chooseMove(white, difficulty)` | AI move. Difficulty 0 = easy, 1 = medium, 2 = hard. Returns `null` if no legal moves |
| `game.copy()` | Independent copy of the engine (needed for the AI thread, see below) |
| `game.inbounds(r, c)`, `game.isWhitePiece(ch)` | Small helpers for click handling |

`Move` fields: `from_row, from_col, to_row, to_col, piece, captured`. A capture is `m.captured != ' '`.



## Integration steps (match mode)

1. **Globals (main tab):**
   ```java
   Engine game = new Engine();
   int selRow = -1, selCol = -1;
   String status = "playing";
   int difficulty = 1;
   volatile boolean aiBusy = false;
   volatile Move aiMove = null;
   ```
2. **Start a match** (difficulty buttons call this with 0, 1, or 2):
   ```java
   void startMatch(int diff) {
     difficulty = diff;
     game.reset();
     selRow = -1; selCol = -1;
     status = game.gameStatus();
     aiMove = null;
     menuState = 4;
   }
   ```
3. **Drawing:** in `drawBoard()`, read pieces from `game.board[row][col]`. For a selected piece, loop `game.legalMoves(game.white_Turn)` and draw a dot at `m.to_row, m.to_col` for moves where `m.from_row == selRow && m.from_col == selCol`.
4. **Clicking:** first click selects a white piece. Second click calls `game.tryMove(selRow, selCol, row, col)`. If it returns true, call `status = game.gameStatus()` **once**. Do not call `gameStatus()` every frame, because it generates all moves and is slow. Ignore clicks while `aiBusy` or when it is not white's turn.
5. **AI turn** (in `draw()`, after drawing the board):
   ```java
   boolean gameOn = status.equals("playing") || status.equals("check");
   if (gameOn && !game.white_Turn && !aiBusy && aiMove == null) {
     aiBusy = true;
     thread("runAI");
   }
   if (!aiBusy && aiMove != null) {
     game.tryMove(aiMove.from_row, aiMove.from_col, aiMove.to_row, aiMove.to_col);
     aiMove = null;
     status = game.gameStatus();
   }
   ```
   ```java
   void runAI() {
     Engine copy = game.copy();
     aiMove = copy.chooseMove(false, difficulty);   // AI plays black
     aiBusy = false;
   }
   ```
6. Show "Thinking..." while `aiBusy` is true.

**Why a copy on a thread?** `chooseMove` makes and undoes thousands of moves on the board it is given, and can take seconds on Hard. On the real board the screen would flicker and freeze.

## Test before hooking up the UI

```java
void setup() {
  game = new Engine();
  game.printBoard();
  println(game.legalMoves(true).size());   // expect 20
  println(game.gameStatus());              // expect "playing"
}
```

If this does not print 20, fix the engine before touching the UI. Then test in this order: board draws, dots show, white can move, AI replies.

## Known limits (not bugs)

- Pawns always promote to a queen (no menu).
- No castling, en passant, 50-move rule, repetition, or insufficient-material draws.
- Hard (depth 4) may take several seconds per move. If so, lower the depths in `chooseMove`.
- If the player leaves the match mid-think, a stale `aiMove` could land in the next game. `startMatch` sets `aiMove = null`. If it still bites, add a `gameId` counter and ignore results from an old game.

## Not connected yet (needs an owner)

- **Puzzles:** need a FEN loader in Engine (`setPosition(String fen)`: fill `board` from the first part of the FEN and set `white_Turn`), then `tryMove` for each solution move. UCI moves like `e2e4` convert with `col = letter - 'a'`, `row = '8' - digit`.
- **Bug in `Puzzle.checkSolution`:** `split(moves, "3")` splits on the digit 3. Lichess moves are space-separated, so use `split(moves, " ")`.
- **H hint key:** call `chooseMove` on a copy, on a thread, and show the result.
- **Leaderboard updates:** call `saveScores` after a win or solved puzzle.

## Do not change without testing

`makeMove`, `undoMove`, `legalMoves`, and `minimax` depend on each other. A small edit can silently corrupt the board and make the AI play nonsense. Re-run the 20-moves test after any change to them.
