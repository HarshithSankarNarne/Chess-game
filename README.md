# Chess-game
CAP3032 Final Project

Engine integration guide
Files: Engine and Move classes (separate tabs). Create one shared object in the main tab: Engine game = new Engine();
Board layout
* game.board[row][col] is an 8x8 char array. Use game.pieceat(r, c) to read a square.
* Row 0 is the top of the screen (black's back rank). Row 7 is the bottom (white's back rank). Col 0 is file a.
* Uppercase = white (P N B R Q K), lowercase = black, ' ' = empty.
* Screen position of a square: x = col * squareSize, y = row * squareSize. Mouse to square: col = mouseX / squareSize, row = mouseY / squareSize.
* game.white_Turn is true when it's white's turn.
Functions you will use
Function	What it does
game.tryMove(fromRow, fromCol, toRow, toCol)	Plays the move if legal and switches turns. Returns true if played, false if illegal (ignore the click).
game.legalMoves(game.white_Turn)	Returns an ArrayList<Move>. Use it to highlight squares: loop the list and keep moves where m.from_row == selectedRow && m.from_col == selectedCol, then draw a dot at m.to_row, m.to_col.
game.gameStatus()	Returns "playing", "check", "checkmate", or "stalemate" for the side to move.
game.chooseMove(white, difficulty)	AI move. Difficulty 0 = easy, 1 = medium, 2 = hard. Returns a Move, or null if no legal moves.
game.reset()	Restarts the game.
Move fields: from_row, from_col, to_row, to_col, piece, captured. A capture is m.captured != ' '.
Click handling (human plays white)
1. First click: if pieceat(row, col) is a white piece, store it as the selected square.
2. Second click: call game.tryMove(selRow, selCol, row, col). If it returns true, clear the selection. If false, clear it (or select the new piece if it's also white).
3. After each successful move, call game.gameStatus() once and store the result. Don't call it every frame, because it generates all moves and is slow.
