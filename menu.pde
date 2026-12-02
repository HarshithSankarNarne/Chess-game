import processing.video.*;
import processing.sound.*;

SoundFile clickSound;
SoundManager sounds;
//SoundFile bgMusic;
Movie bgVideo;

PFont menuFont;
PFont titleFont;

GameState menuState = GameState.MENU;
int gameMode = 0;

LeaderBoard leaderboard;
int currentDifficulty = 0; // 0 is easy, 1 is medium, 2 is hard
int currentRunScore = 0;
int lives = 3;
String statusMessage = "";
String playerMove = "";

// AIEngine tab will own the engine declaration and initialization (?)
Engine aiEngine;

boolean whiteToMove = true;
boolean aiThinking = false;

ArrayList<Puzzle> easyPuzzles = new ArrayList<Puzzle>();
ArrayList<Puzzle> medPuzzles = new ArrayList<Puzzle>();
ArrayList<Puzzle> hardPuzzles = new ArrayList<Puzzle>();
ArrayList<Puzzle> activeDeck;
Puzzle currentPuzzle;
int puzzleIndex = 0;
String filename = "scores.txt";

PImage wk, wq, wr, wb, wn, wp;
PImage bk, bq, br, bb, bn, bp;
PImage muteButton, unmuteButton;

int muteImgHeight;
int muteImgWidth;

char[][] board = new char[8][8];

UI ui;

Button btnPuzzles, btnNormal, btnLeader, btnVersus, btnHow, btnQuit;
Button btnEasy, btnMed, btnHard, btnBackDiff;
Button btnBackHow, btnBackLeader, btnBackGame;
Button btnRestart, btnMainMenu, btnResume, btnPauseMenu;
Button btnMute;

int selectedRow = -1;
int selectedCol = -1;
ArrayList<String> selectedLegalMoves = new ArrayList<String>();

int lastFromRow = -1;
int lastFromCol = -1;
int lastToRow = -1;
int lastToCol = -1;

boolean hintVisible = false;
boolean hintUsed = false;
int hintFromRow = -1;
int hintFromCol = -1;
int hintToRow = -1;
int hintToCol = -1;

boolean promotionPending = false;
ArrayList<String> promotionChoices = new ArrayList<String>();

GameState pausedState = GameState.PLAYING;

String castlingRights = "KQkq";
int enPassantRow = -1;
int enPassantCol = -1;


void movieEvent(Movie m) { // loading video background
  m.read();
}


class Button {
  float x, y, w, h;
  String label;

  Button(float x, float y, float w, float h, String label) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.label = label;
  }

  boolean isHovered() {
    return mouseX >= x - w / 2 &&
           mouseX <= x + w / 2 &&
           mouseY >= y - h / 2 &&
           mouseY <= y + h / 2;
  }

  void display() {
    textFont(menuFont);
    textAlign(CENTER, CENTER);
    textSize(50);

    fill(0, 80);
    text(label, x + 2, y + 2);

    if (isHovered()) {
      fill(255, 220, 100, 230);
      cursor(HAND);
    } else {
      fill(255, 200);
    }

    text(label, x, y);
  }
}


class UI {
  UI() {
  }

  void drawTitle(String txt, float y) {
    textFont(titleFont);
    textAlign(CENTER, CENTER);
    textSize(80);

    fill(0, 100);
    text(txt, width / 2 + 3, y + 3);

    fill(255, 230);
    text(txt, width / 2, y);
  }


  void drawBackground() {
    if (bgVideo.duration() > 0 &&
        bgVideo.duration() - bgVideo.time() < 0.05) {
      bgVideo.jump(0);
    }

    image(bgVideo, 0, 0, width, height);
    
    noStroke();
    fill(0, 100);
    rect(0, 0, width, height);
    
    rectMode(CENTER);
    fill(255, 200);
    rect(40, 40, 60, 60, 10);
    rectMode(CORNER);
    
    //handle clicking mute
    if (!sounds.muted){
      imageMode(CENTER);
      image(unmuteButton, 40, 40, muteImgWidth, muteImgHeight);
      imageMode(CORNER);
    } else{
      imageMode(CENTER);
      image(muteButton, 40, 40, muteImgWidth, muteImgHeight);
      imageMode(CORNER);
    }
  }


  void drawMainMenu() {
    drawTitle("Ultimate\nChess Trainer", 180);

    btnPuzzles.display();
    btnNormal.display();
    btnVersus.display();
    btnLeader.display();
    btnHow.display();
    btnQuit.display();
    
    //muteButton.display();
  }


  void drawDifficultyMenu() {
    if (gameMode == 0) {
      drawTitle("Puzzle Difficulty", 200);
    } else {
      drawTitle("Match Difficulty", 200);
    }

    btnEasy.display();
    btnMed.display();
    btnHard.display();
    btnBackDiff.display();
  }


  void drawHowToPlay() {
    drawTitle("How To Play", 150);

    textFont(menuFont);
    textSize(40);
    textAlign(CENTER, CENTER);
    textLeading(28);

    String instructions =
      "Select a game mode and difficulty.\n" +
      "Solve puzzles or play a full match.\n" +
      "Puzzle mistakes cost one of your 3 lives.\n\n" +
      "H: Hint     M: Menu\n" +
      "R: Restart  Esc: Pause";

    fill(255, 210);
    text(instructions, width / 2 - 300, 270, 600, 230);

    btnBackHow.display();
  }


  void drawLeaderboard() {
    drawTitle("Leaderboard", 150);

    textFont(menuFont);
    textSize(50);
    textAlign(CENTER, CENTER);
    textLeading(50);

    String stats =
      "Easy High Score: " + leaderboard.easyScore + "\n" +
      "Medium High Score: " + leaderboard.medScore + "\n" +
      "Hard High Score: " + leaderboard.hardScore + "\n\n" +
      "Total XP: " + leaderboard.totalXP;

    fill(255, 210);
    text(stats, width / 2, 370);

    btnBackLeader.display();
  }


  void drawBoard() {
    int squareSize = 75;

    int startX = 100;
    int startY = 120;

    drawTitle((gameMode == 0) ? "Chess Puzzle" : (gameMode == 2 ? "1v1 Match" : "Chess Match"), 55);

    boolean[][] drawnTargets = new boolean[8][8];

    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        int x = startX + col * squareSize;
        int y = startY + row * squareSize;

        if ((row + col) % 2 == 0) {
          fill(226, 230, 235);
        } else {
          fill(112, 128, 144);
        }

        noStroke();
        rect(x, y, squareSize, squareSize);

        // Last-move highlight.
        if ((row == lastFromRow && col == lastFromCol) ||
            (row == lastToRow && col == lastToCol)) {
          fill(245, 205, 65, 120);
          rect(x, y, squareSize, squareSize);
        }

        // Selected-piece highlight.
        if (row == selectedRow && col == selectedCol) {
          fill(80, 150, 255, 105);
          rect(x, y, squareSize, squareSize);
        }

        // Hint highlight.
        if (hintVisible &&
            ((row == hintFromRow && col == hintFromCol) ||
             (row == hintToRow && col == hintToCol))) {
          fill(120, 220, 150, 130);
          rect(x, y, squareSize, squareSize);
        }

        // Full-square legal-move highlight. Promotion moves can share a square.
        for (String move : selectedLegalMoves) {
          if (move == null || move.length() < 4) continue;

          int toRow = uciRow(move, 3);
          int toCol = uciCol(move, 2);

          if (!insideBoard(toRow, toCol)) continue;

          if (toRow == row && toCol == col && !drawnTargets[row][col]) {
            drawnTargets[row][col] = true;

            if (board[row][col] == ' ') {
              fill(45, 190, 90, 120);    // Empty destination
            } else {
              fill(235, 85, 70, 135);    // Capture destination
            }

            noStroke();
            rect(x, y, squareSize, squareSize);
          }
        }

        // Draw pieces after the highlight so sprites stay visible.
        char piece = board[row][col];

        if (piece != ' ') {
          PImage img = getPieceImage(piece);

          if (img != null) {
            image(
              img,
              x + 5,
              y + 5,
              squareSize - 10,
              squareSize - 10
            );
          }
        }
      }
    }

    // Lives system for puzzles
    textFont(menuFont);
    textSize(30);
    textAlign(CENTER, CENTER);
    fill(255, 230);

    String boardMessage = aiThinking ? "Thinking..." : statusMessage;

    if (boardMessage == null) {
      boardMessage = "";
    }

    String statusLine;

    if (gameMode == 0) {
      statusLine =
        "Lives: " + lives + " / 3  |  Run XP: " +
        currentRunScore + "  |  " + boardMessage;
    } else {
      String turnText = whiteToMove ? "White to move" : "Black to move";
      statusLine = turnText + "  |  " + boardMessage;
    }

    // Keep the board status to one line inside the board width.
    if (statusLine.length() > 78) {
      statusLine = statusLine.substring(0, 75) + "...";
    }

    text(statusLine, 100, 88, 600, 26);

    btnBackGame.display();

    if (promotionPending) {
      drawPromotionPicker();
    }
  }

//promotes pawn if it gets to opposite side of board
  void drawPromotionPicker() {
    noStroke();
    fill(0, 205);
    rect(0, 0, width, height);

    fill(255);
    textFont(menuFont);
    textAlign(CENTER, CENTER);
    textSize(26);
    text("Choose promotion", width / 2, height / 2 - 65);

    String[] labels = {
      "Q  Queen", "R  Rook", "B  Bishop", "N  Knight"
    };

    float boxW = 105;
    float boxH = 56;
    float gap = 10;
    float startX = width / 2 - (4 * boxW + 3 * gap) / 2;
    float boxY = height / 2;

    for (int i = 0; i < 4; i++) {
      float x = startX + i * (boxW + gap);

      fill(255, 230);
      rect(x, boxY, boxW, boxH, 6);

      fill(20);
      textSize(24);
      text(labels[i], x + boxW / 2, boxY + boxH / 2);
    }

    textSize(24);
    fill(255);
    text(
      "Click a choice or press Q, R, B, or N",
      width / 2,
      boxY + 82
    );
  }

//game over screen, gives final score and prompts user to 
//    either restart or go to main menu
  void drawGameOver() {
    String title = "Game Over";

    if (menuState == GameState.CHECKMATE) {
      title = "Checkmate";
    } else if (menuState == GameState.DRAW) {
      title = "Draw";
    }

    drawTitle(title, 190);

    textFont(menuFont);
    textAlign(CENTER, CENTER);
    textSize(45);
    fill(255, 230);
    text(statusMessage, width / 2 - 300, 310, 600, 72);

    if (gameMode == 0) {
      textSize(20);
      text("Final Run XP: " + currentRunScore, width / 2, 410);
    }

    btnRestart.display();
    btnMainMenu.display();
  }

  //draws paused screen
  void drawPaused() {
    noStroke();
    fill(0, 190);
    rect(0, 0, width, height);

    drawTitle("Paused", 300);

    textFont(menuFont);
    textAlign(CENTER, CENTER);
    textSize(40);
    fill(255);
    text(
      "Esc to resume  |  R to restart  |  M for menu",
      width / 2,
      385
    );

    btnResume.display();
    btnPauseMenu.display();
  }
}

//get image based on piece code
PImage getPieceImage(char piece) {
  switch (piece) {
  case 'K': return wk;
  case 'Q': return wq;
  case 'R': return wr;
  case 'B': return wb;
  case 'N': return wn;
  case 'P': return wp;

  case 'k': return bk;
  case 'q': return bq;
  case 'r': return br;
  case 'b': return bb;
  case 'n': return bn;
  case 'p': return bp;
  }

  return null;
}


//init board
void initializeBoard() {
  // Clear board
  for (int row = 0; row < 8; row++) {
    for (int col = 0; col < 8; col++) {
      board[row][col] = ' ';
    }
  }

  // Black pieces
  board[0][0] = 'r';
  board[0][1] = 'n';
  board[0][2] = 'b';
  board[0][3] = 'q';
  board[0][4] = 'k';
  board[0][5] = 'b';
  board[0][6] = 'n';
  board[0][7] = 'r';

  for (int col = 0; col < 8; col++) {
    board[1][col] = 'p';
  }

  // White pieces
  board[7][0] = 'R';
  board[7][1] = 'N';
  board[7][2] = 'B';
  board[7][3] = 'Q';
  board[7][4] = 'K';
  board[7][5] = 'B';
  board[7][6] = 'N';
  board[7][7] = 'R';

  for (int col = 0; col < 8; col++) {
    board[6][col] = 'P';
  }
}


void setup() {
  size(800, 800);
  smooth(8);

  menuFont = createFont("Pixel.ttf", 28);
  titleFont = createFont("Pixel.ttf", 64);
  
  aiEngine = new Engine();
  
  //mute button
  unmuteButton = loadImage("audioOn.png");
  muteButton = loadImage("audioOff.png");
  muteImgWidth  = 50;
  muteImgHeight = 50;


  // Background
  bgVideo = new Movie(this, "bg.mkv");
  bgVideo.play();

  // Sounds
  sounds = new SoundManager(this);
  
  try {
    clickSound = new SoundFile(this, "click.mp3");
 
    //bgMusic = new SoundFile(this, "music.mp3");
    //bgMusic.loop();
  } catch (Exception e) {
    println("Sound loading error: " + e.getMessage());
  }

  // Chess pieces
  wk = loadImage("wk.png");
  wq = loadImage("wq.png");
  wr = loadImage("wr.png");
  wb = loadImage("wb.png");
  wn = loadImage("wn.png");
  wp = loadImage("wp.png");

  bk = loadImage("bk.png");
  bq = loadImage("bq.png");
  br = loadImage("br.png");
  bb = loadImage("bb.png");
  bn = loadImage("bn.png");
  bp = loadImage("bp.png");

  // Initialize board
  initializeBoard();

  // Initialize UI
  ui = new UI();
  leaderboard = new LeaderBoard();

  // AIEngine initialization is intentionally left to AIEngine.pde.
  // aiEngine = new AIEngine(3);

  float cx = width / 2;
  float bw = 320;
  float bh = 44;

  // Main menu buttons
  btnPuzzles = new Button(cx, 300, bw, bh, "Play Puzzles");
  btnNormal = new Button(cx, 365, bw, bh, "Play Match");
  btnVersus = new Button(cx, 430, bw, bh, "Play 1v1");
  btnLeader = new Button(cx, 495, bw, bh, "Leaderboard");
  btnHow = new Button(cx, 560, bw, bh, "How To Play");
  btnQuit = new Button(cx, 625, bw, bh, "Quit");
  
  //mute button width-40, 20, muteImgWidth, muteImgHeight
  btnMute = new Button(40, 40, muteImgWidth, muteImgHeight, "Mute");
  

  // Difficulty buttons
  btnEasy = new Button(cx, 340, bw, bh, "Easy");
  btnMed = new Button(cx, 405, bw, bh, "Medium");
  btnHard = new Button(cx, 470, bw, bh, "Hard");
  btnBackDiff = new Button(cx, 555, bw, bh, "Back");

  btnBackHow = new Button(cx, 640, bw, bh, "Back");
  btnBackLeader = new Button(cx, 640, bw, bh, "Back");
  btnBackGame = new Button(cx, 740, bw, bh, "Back");

  btnRestart = new Button(cx, 520, bw, bh, "Play Again (R)");
  btnMainMenu = new Button(cx, 580, bw, bh, "Main Menu (M)");
  btnResume = new Button(cx, 470, bw, bh, "Resume (Esc)");
  btnPauseMenu = new Button(cx, 535, bw, bh, "Main Menu (M)");

  // Puzzle loading and sorting
  new Puzzle().loadIntoDecks(
    "puzzles_300.csv", easyPuzzles, medPuzzles, hardPuzzles
  );
}


void draw() {
  //always have ui background
  ui.drawBackground();
  cursor(ARROW);

  switch (menuState) {
  case MENU:
    ui.drawMainMenu();
    break;

  case DIFFICULTY_SELECT:
    ui.drawDifficultyMenu();
    break;

  case HOW_TO:
    ui.drawHowToPlay();
    break;

  case LEADERBOARD:
    ui.drawLeaderboard();
    break;

  case PLAYING:
  case PUZZLE:
  case CHECK:
    ui.drawBoard();
    break;

  case PAUSED:
    ui.drawBoard();
    ui.drawPaused();
    break;

  case GAME_OVER:
  case CHECKMATE:
  case DRAW:
    ui.drawGameOver();
    break;
  }
}

//plays click sound
void playClick() {
  if (clickSound != null) {
    if (!sounds.muted) clickSound.play();
  }
}

//check what is being clicked
void mousePressed() {
  if (btnMute.isHovered()){
    sounds.toggleMute();
  }
  
  if (menuState == GameState.MENU) {
    if (btnPuzzles.isHovered()) {
      playClick();
      gameMode = 0;
      menuState = GameState.DIFFICULTY_SELECT;
    } else if (btnNormal.isHovered()) {
      playClick();
      gameMode = 1;
      menuState = GameState.DIFFICULTY_SELECT;
    } else if (btnLeader.isHovered()) {
      playClick();
      menuState = GameState.LEADERBOARD;
    } else if (btnHow.isHovered()) {
      playClick();
      menuState = GameState.HOW_TO;
    } else if (btnQuit.isHovered()) {
      playClick();
      delay(150);
      exit();
    } else if (btnVersus.isHovered())  {
        gameMode = 2;
        playClick();
        startVersusSession();
    }
    return;
  }

  if (menuState == GameState.DIFFICULTY_SELECT) {
    if (btnEasy.isHovered()) {
      playClick();
      startSelectedMode(0, easyPuzzles);
    } else if (btnMed.isHovered()) {
      playClick();
      startSelectedMode(1, medPuzzles);
    } else if (btnHard.isHovered()) {
      playClick();
      startSelectedMode(2, hardPuzzles);
    } else if (btnBackDiff.isHovered()) {
      playClick();
      menuState = GameState.MENU;
    }
    return;
  }

  if (menuState == GameState.HOW_TO) {
    if (btnBackHow.isHovered()) {
      playClick();
      menuState = GameState.MENU;
    }
    return;
  }

  if (menuState == GameState.LEADERBOARD) {
    if (btnBackLeader.isHovered()) {
      playClick();
      menuState = GameState.MENU;
    }
    return;
  }

  if (menuState == GameState.PAUSED) {
    if (btnResume.isHovered()) {
      playClick();
      menuState = pausedState;
    } else if (btnPauseMenu.isHovered()) {
      playClick();
      returnToMainMenu();
    }
    return;
  }

  if (menuState == GameState.GAME_OVER ||
      menuState == GameState.CHECKMATE ||
      menuState == GameState.DRAW) {
    if (btnRestart.isHovered()) {
      playClick();
      restartCurrentGame();
    } else if (btnMainMenu.isHovered()) {
      playClick();
      returnToMainMenu();
    }
    return;
  }

  if (isBoardState(menuState)) {
    if (promotionPending) {
      handlePromotionMouse();
    } else if (btnBackGame.isHovered()) {
      playClick();
      clearBoardSelection();
      menuState = (gameMode == 2) ? GameState.MENU : GameState.DIFFICULTY_SELECT;
    } else {
      handleBoardSquareClick();
    }
  }
}


//check what key was pressed
void keyPressed() {
  if (key == ESC) {
    key = 0;

    if (menuState == GameState.PAUSED) {
      menuState = pausedState;
    } else if (isBoardState(menuState)) {
      pausedState = menuState;
      menuState = GameState.PAUSED;
    }
    return;
  }

  if (key == 'm' || key == 'M') {
    returnToMainMenu();
    return;
  }

  if (promotionPending && isBoardState(menuState)) {
    char choice = Character.toLowerCase(key);

    if (choice == 'q' || choice == 'r' ||
        choice == 'b' || choice == 'n') {
      completePromotion(choice);
    }
    return;
  }

  if (key == 'r' || key == 'R') {
    if (isBoardState(menuState) ||
        menuState == GameState.PAUSED ||
        menuState == GameState.GAME_OVER ||
        menuState == GameState.CHECKMATE ||
        menuState == GameState.DRAW) {
      restartCurrentGame();
    }
    return;
  }

  if (key == 'h' || key == 'H') {
    showPuzzleHint();
  }
}


//initialize a puzzle or match session based on the difficulty chosen
void startSelectedMode(int diff, ArrayList<Puzzle> deck) {
  currentDifficulty = diff;

  if (gameMode == 0) {
    startPuzzleSession(diff, deck);
  } else {
    startMatchSession(diff);
  }
}


//initialize a puzzle session
void startPuzzleSession(int diff, ArrayList<Puzzle> deck) {
  currentDifficulty = diff;
  gameMode = 0;
  currentRunScore = 0;
  lives = 3;
  activeDeck = deck;
  puzzleIndex = 0;

  aiThinking = false;
  clearBoardSelection();
  resetBoardHighlights();

  menuState = GameState.PUZZLE;
  loadCurrentPuzzle();
}


//initialize a chess match session
void startMatchSession(int diff) {
  currentDifficulty = diff;
  gameMode = 1;
  whiteToMove = true;
  aiThinking = false;
  statusMessage = "";

  clearBoardSelection();
  resetBoardHighlights();
  initializeBoard();

  castlingRights = "KQkq";
  enPassantRow = -1;
  enPassantCol = -1;

  menuState = GameState.PLAYING;
}

//initialize a chess versus session
void startVersusSession() {
  gameMode = 2;
  whiteToMove = true;
  aiThinking = false;
  statusMessage = "";

  clearBoardSelection();
  resetBoardHighlights();
  initializeBoard();

  castlingRights = "KQkq";
  enPassantRow = -1;
  enPassantCol = -1;

  menuState = GameState.PLAYING;
}


//reinitialize game based on what gamemode it is
void restartCurrentGame() {
  if (gameMode == 0) {
    startPuzzleSession(
      currentDifficulty,
      deckForDifficulty(currentDifficulty)
    );
  } else if (gameMode == 1) {
    startMatchSession(currentDifficulty);
  } else  {
    startVersusSession();
  }
}


//return puzzle in correct difficulty
ArrayList<Puzzle> deckForDifficulty(int diff) {
  if (diff == 0) return easyPuzzles;
  if (diff == 1) return medPuzzles;
  return hardPuzzles;
}


//go back to main menu
void returnToMainMenu() {
  setThinking(false);
  clearBoardSelection();
  resetBoardHighlights();
  statusMessage = "";
  menuState = GameState.MENU;
}

//check what state board is in
boolean isBoardState(GameState state) {
  return state == GameState.PLAYING ||
         state == GameState.PUZZLE ||
         state == GameState.CHECK;
}

//clear board selection
void clearBoardSelection() {
  selectedRow = -1;
  selectedCol = -1;
  selectedLegalMoves.clear();

  promotionPending = false;
  promotionChoices.clear();
}

//reset board highlights
void resetBoardHighlights() {
  hintVisible = false;
  hintUsed = false;

  hintFromRow = -1;
  hintFromCol = -1;
  hintToRow = -1;
  hintToCol = -1;

  lastFromRow = -1;
  lastFromCol = -1;
  lastToRow = -1;
  lastToCol = -1;
}

//when square is clicked, handles movement
void handleBoardSquareClick() {
  if (aiThinking) return;

  if (mouseX < 100 || mouseX >= 700 ||
      mouseY < 120 || mouseY >= 720) {
    return;
  }

  int col = (mouseX - 100) / 75;
  int row = (mouseY - 120) / 75;

  if (selectedRow >= 0) {
    ArrayList<String> movesTo = new ArrayList<String>();

    for (String move : selectedLegalMoves) {
      if (move != null && move.length() >= 4 &&
          uciRow(move, 3) == row && uciCol(move, 2) == col) {
        movesTo.add(move);
      }
    }

    if (movesTo.size() > 0) {
      for (String move : movesTo) {
        if (move.length() >= 5) {
          promotionPending = true;
          promotionChoices = movesTo;
          return;
        }
      }

      submitHumanMove(movesTo.get(0));
      return;
    }
  }

  char piece = board[row][col];
  boolean humanTurn = gameMode == 0 || gameMode == 2 || whiteToMove;

  if (piece != ' ' &&
      Character.isUpperCase(piece) == whiteToMove &&
      humanTurn) {
    selectBoardPiece(row, col);
  } else {
    selectedRow = -1;
    selectedCol = -1;
    selectedLegalMoves.clear();
  }
}

//selects piece
void selectBoardPiece(int row, int col) {
  selectedRow = row;
  selectedCol = col;
  selectedLegalMoves.clear();

  ArrayList<String> legalMoves = getLegalMovesForUI(row, col);

  if (legalMoves != null) {
    selectedLegalMoves.addAll(legalMoves);
  }
}


// AIEngine hookup placeholder.
// Uncomment/adapt this line when AIEngine.pde supplies the legal-move method.
ArrayList<String> getLegalMovesForUI(int row, int col) {
  // return aiEngine.getLegalMovesForSquare(board, row, col, whiteToMove);
  aiEngine.board = board;
  aiEngine.white_Turn = whiteToMove;

  ArrayList<Move> moves = aiEngine.legalMoves(whiteToMove);
  ArrayList<String> uci = new ArrayList<String>();

  for (Move m : moves) {
    if (m.from_row == row && m.from_col == col) {
      uci.add(uciFromTo(m.from_row, m.from_col, m.to_row, m.to_col));
    }
  }
  return uci;
}

//convert to/from square coords to a UCI string
String uciFromTo(int fr, int fc, int tr, int tc) {
  char fromFile = (char)('a' + fc);
  char toFile   = (char)('a' + tc);
  int  fromRank = 8 - fr;   // row 0 → rank 8
  int  toRank   = 8 - tr;
  return "" + fromFile + fromRank + toFile + toRank;
}


//applies human move to game
void submitHumanMove(String move) {
  playerMove = move;
  hintVisible = false;
  clearBoardSelection();

  if (gameMode == 0) {
    handlePuzzleBoardClick();
  } else if (gameMode == 2) {  
    applyUCIMove(move);// allow black to move
    setLastMove(move);
    checkVersus();
  } else {
    applyUCIMove(move);
    setLastMove(move);
    setThinking(true);
    
    AIPlay();
  }
}

// checks both sides for a win/loss in versus mode
void checkVersus()  {
  aiEngine.board = board;
  aiEngine.white_Turn = whiteToMove;
  String status = aiEngine.gameStatus();
  
  if (status.equals("checkmate"))  {
    String winner = whiteToMove ? "Black wins!" : "White wins!";
    showCheckmate("Checkmate! " + winner);
  } else if (status.equals("stalemate")) {
    showDraw("Stalemate! It's a draw.");
  } else if (status.equals("check")) {
    statusMessage = "Check!";
    menuState = GameState.CHECK;
  } else {
    statusMessage = "";
    menuState = GameState.PLAYING;
  }
}

//let ai take its turn
void AIPlay(){
  if (!aiThinking) return;
  
  //ask for best move
  ArrayList<Move> moves = aiEngine.legalMoves(whiteToMove);
  if (moves.isEmpty()) {
    showGameOver("Stalemate or checkmate");
    return;
  }
  
  Move aiMove = moves.get(0);
  String uci = uciFromTo(aiMove.from_row, aiMove.from_col, aiMove.to_row, aiMove.to_col);
  applyUCIMove(uci);
  setLastMove(uci);
  setThinking(false);
}

//when a piece gets promoted, allow mouse to 
//    choose what you want to promote to
void handlePromotionMouse() {
  float boxW = 105;
  float boxH = 56;
  float gap = 10;
  float startX = width / 2 - (4 * boxW + 3 * gap) / 2;
  float boxY = height / 2;
  char[] choices = {'q', 'r', 'b', 'n'};

  for (int i = 0; i < 4; i++) {
    float x = startX + i * (boxW + gap);

    if (mouseX >= x && mouseX < x + boxW &&
        mouseY >= boxY && mouseY < boxY + boxH) {
      completePromotion(choices[i]);
      return;
    }
  }
}

//finish promotion based on choice
void completePromotion(char piece) {
  String chosenMove = "";

  for (String move : promotionChoices) {
    if (move != null && move.length() >= 5 &&
        Character.toLowerCase(move.charAt(4)) == piece) {
      chosenMove = move;
      break;
    }
  }

  if (!chosenMove.equals("")) {
    submitHumanMove(chosenMove);
  }
}

//show hint
void showPuzzleHint() {
  if (menuState != GameState.PUZZLE ||
      currentPuzzle == null ||
      currentPuzzle.currentStep >= currentPuzzle.moveList.length) {
    return;
  }

  String hint = currentPuzzle.moveList[currentPuzzle.currentStep];
  if (hint == null || hint.length() < 4) return;

  hintFromCol = uciCol(hint, 0);
  hintFromRow = uciRow(hint, 1);
  hintToCol = uciCol(hint, 2);
  hintToRow = uciRow(hint, 3);

  hintVisible = true;
  hintUsed = true;
  statusMessage = "Hint shown";
}


//handle clicks on puzzle board
void handlePuzzleBoardClick() {
  if (currentPuzzle != null &&
      currentPuzzle.checkSolution(playerMove)) {
    playClick();
    applyUCIMove(playerMove);
    setLastMove(playerMove);

    if (currentPuzzle.isSolved()) {
      int reward = currentPuzzle.calculateRating();
      currentRunScore += reward;
      leaderboard.addPuzzleXP(currentDifficulty, currentRunScore, reward);

      puzzleIndex++;

      if (activeDeck == null || puzzleIndex >= activeDeck.size()) {
        showGameOver(
          "Puzzle run complete! Final Run XP: " + currentRunScore
        );
      } else {
        resetBoardHighlights();
        loadCurrentPuzzle();
        statusMessage = "Solved! +" + reward + " XP";
      }
    } else {
      // Play computer's reply
      String reply = currentPuzzle.getOpponentReply();

      if (reply != null && reply.length() >= 4) {
        applyUCIMove(reply);
        setLastMove(reply);
      }

      statusMessage = "Correct move!";
    }
  } else {
    lives--;
    sounds.playHeart();

    if (lives <= 0) {
      showGameOver(
        "No more lives! Final Run XP: " + currentRunScore
      );
    } else {
      statusMessage = "Incorrect move!";
    }
  }

  clearBoardSelection();
}

//load puzzle into board
void loadCurrentPuzzle() {
  if (activeDeck == null || puzzleIndex >= activeDeck.size()) {
    currentPuzzle = null;
    showGameOver("No more puzzles. Final Run XP: " + currentRunScore);
    return;
  }

  clearBoardSelection();
  resetBoardHighlights();

  currentPuzzle = activeDeck.get(puzzleIndex);
  currentPuzzle.currentStep = 1;

  loadFenPosition(currentPuzzle.fen);

  String setupMove = currentPuzzle.getSetupMove();
  if (setupMove != null && setupMove.length() >= 4) {
    applyUCIMove(setupMove);
  }

  menuState = GameState.PUZZLE;
  statusMessage = "Puzzle " + (puzzleIndex + 1);
}

//assigns each cell a fen code
void loadFenPosition(String fen) {
  for (int row = 0; row < 8; row++) {
    for (int col = 0; col < 8; col++) {
      board[row][col] = ' ';
    }
  }

  if (fen == null || fen.length() == 0) {
    initializeBoard();
    whiteToMove = true;
    castlingRights = "KQkq";
    enPassantRow = -1;
    enPassantCol = -1;
    return;
  }

  String[] fields = splitTokens(fen);
  if (fields.length == 0) return;

  String[] ranks = split(fields[0], "/");

  for (int row = 0; row < 8 && row < ranks.length; row++) {
    int col = 0;

    for (int i = 0; i < ranks[row].length() && col < 8; i++) {
      char token = ranks[row].charAt(i);

      if (Character.isDigit(token)) {
        col += token - '0';
      } else {
        board[row][col] = token;
        col++;
      }
    }
  }

  whiteToMove = fields.length < 2 || fields[1].equals("w");
  castlingRights = fields.length > 2 ? fields[2] : "-";

  enPassantRow = -1;
  enPassantCol = -1;

  if (fields.length > 3 && !fields[3].equals("-")) {
    enPassantCol = fields[3].charAt(0) - 'a';
    enPassantRow = 8 - (fields[3].charAt(1) - '0');
  }
}

//applies move based on uci code
void applyUCIMove(String move) {
  if (move == null || move.length() < 4) return;

  int fromCol = uciCol(move, 0);
  int fromRow = uciRow(move, 1);
  int toCol = uciCol(move, 2);
  int toRow = uciRow(move, 3);

  if (!insideBoard(fromRow, fromCol) ||
      !insideBoard(toRow, toCol)) {
    return;
  }

  char movingPiece = board[fromRow][fromCol];
  if (movingPiece == ' ') return;

  char capturedPiece = board[toRow][toCol];
  int oldEnPassantRow = enPassantRow;
  int oldEnPassantCol = enPassantCol;

  setLastMove(move);

  // En passant capture.
  if (Character.toLowerCase(movingPiece) == 'p' &&
      toRow == oldEnPassantRow &&
      toCol == oldEnPassantCol &&
      capturedPiece == ' ' &&
      fromCol != toCol) {
    board[fromRow][toCol] = ' ';
  }

  updateCastlingRights(
    movingPiece, capturedPiece, fromRow, fromCol, toRow, toCol
  );

  board[fromRow][fromCol] = ' ';

  char placedPiece = movingPiece;

  // Promotion suffix in UCI is q, r, b, or n.
  if (move.length() >= 5) {
    char promotion = Character.toLowerCase(move.charAt(4));
    placedPiece = Character.isUpperCase(movingPiece)
      ? Character.toUpperCase(promotion)
      : promotion;
  }

  board[toRow][toCol] = placedPiece;
  sounds.playMove();
  
  if (capturedPiece != ' ') {
    sounds.playCapture();
  }

  // Castling rook movement.
  if (Character.toLowerCase(movingPiece) == 'k' &&
      Math.abs(toCol - fromCol) == 2) {
    if (toCol == 6) {
      board[fromRow][5] = board[fromRow][7];
      board[fromRow][7] = ' ';
    } else if (toCol == 2) {
      board[fromRow][3] = board[fromRow][0];
      board[fromRow][0] = ' ';
    }
  }

  enPassantRow = -1;
  enPassantCol = -1;

  if (Character.toLowerCase(movingPiece) == 'p' &&
      Math.abs(toRow - fromRow) == 2) {
    enPassantRow = (fromRow + toRow) / 2;
    enPassantCol = fromCol;
  }

  whiteToMove = !whiteToMove;
}


//is piece legally allowed to castle
void updateCastlingRights(char movingPiece, char capturedPiece,
                          int fromRow, int fromCol,
                          int toRow, int toCol) {
  if (movingPiece == 'K') {
    castlingRights = castlingRights.replace("K", "");
    castlingRights = castlingRights.replace("Q", "");
  } else if (movingPiece == 'k') {
    castlingRights = castlingRights.replace("k", "");
    castlingRights = castlingRights.replace("q", "");
  }

  if (movingPiece == 'R' && fromRow == 7 && fromCol == 0) {
    castlingRights = castlingRights.replace("Q", "");
  }
  if (movingPiece == 'R' && fromRow == 7 && fromCol == 7) {
    castlingRights = castlingRights.replace("K", "");
  }
  if (movingPiece == 'r' && fromRow == 0 && fromCol == 0) {
    castlingRights = castlingRights.replace("q", "");
  }
  if (movingPiece == 'r' && fromRow == 0 && fromCol == 7) {
    castlingRights = castlingRights.replace("k", "");
  }

  if (capturedPiece == 'R' && toRow == 7 && toCol == 0) {
    castlingRights = castlingRights.replace("Q", "");
  }
  if (capturedPiece == 'R' && toRow == 7 && toCol == 7) {
    castlingRights = castlingRights.replace("K", "");
  }
  if (capturedPiece == 'r' && toRow == 0 && toCol == 0) {
    castlingRights = castlingRights.replace("q", "");
  }
  if (capturedPiece == 'r' && toRow == 0 && toCol == 7) {
    castlingRights = castlingRights.replace("k", "");
  }

  if (castlingRights.length() == 0) {
    castlingRights = "-";
  }
}

//set ai's thinking status
void setThinking(boolean thinking) {
  aiThinking = thinking;

  if (thinking) {
    statusMessage = "";
  }
}

//show game over screen
void showGameOver(String message) {
  statusMessage = message;
  setThinking(false);
  menuState = GameState.GAME_OVER;
}

//show if checkmate happened
void showCheckmate(String message) {
  statusMessage = message;
  setThinking(false);
  menuState = GameState.CHECKMATE;
}

//draw a message
void showDraw(String message) {
  statusMessage = message;
  setThinking(false);
  menuState = GameState.DRAW;
}

//display check status
void showCheck(String message) {
  statusMessage = message;
  menuState = GameState.CHECK;
}

//converts piece from one row/col to another row/col
void setLastMove(String move) {
  if (move == null || move.length() < 4) return;

  lastFromCol = uciCol(move, 0);
  lastFromRow = uciRow(move, 1);
  lastToCol = uciCol(move, 2);
  lastToRow = uciRow(move, 3);
}


//change move and index to uci encoding col
int uciCol(String move, int index) {
  if (move == null || move.length() <= index) return -1;

  int col = move.charAt(index) - 'a';
  return (col >= 0 && col < 8) ? col : -1;
}

//change move and index to uci encoding row
int uciRow(String move, int index) {
  if (move == null || move.length() <= index) return -1;

  int rank = move.charAt(index) - '0';
  if (rank < 1 || rank > 8) return -1;

  return 8 - rank;
}

//check if row and col are valid and inside the board
boolean insideBoard(int row, int col) {
  return row >= 0 && row < 8 && col >= 0 && col < 8;
}
