
//We are using the lichess puzzle database and these are all the fields extracted
class Puzzle {
  Puzzle()  {}
  
  String puzzleID;
  String fen;
  String[] moveList;
  int currentStep = 1; // index 0 is the opponent's initial move, start with 1 for player
  int rating;
  String themes;
  String gameURL;

  Puzzle(String puzzleID, String fen, String movesStr, int rating, String themes, String gameURL) {
    this.puzzleID = puzzleID;
    this.fen  = fen;
    this.moveList = split(trim(movesStr), " ");
    this.rating = rating;
    this.themes = themes;
    this.gameURL = gameURL;
  }
  
  void loadIntoDecks(String filename, 
                     ArrayList<Puzzle> easy, 
                     ArrayList<Puzzle> med, 
                     ArrayList<Puzzle> hard)  {
                       
    Table table = loadTable(filename, "header");
    
    for (TableRow row : table.rows()) {
      String id     = row.getString("PuzzleId");
      String fen    = row.getString("FEN");
      String moves  = row.getString("Moves");
      int rating    = row.getInt("Rating");
      String themes = row.getString("Themes");
      String url    = row.getString("GameUrl");

      Puzzle p = new Puzzle(id, fen, moves, rating, themes, url);

      if (rating < 1200) {
        easy.add(p);
      } else if (rating < 1800) {
        med.add(p);
      } else {
        hard.add(p);
      }
    }
  }
  
  
  
  
  // returns index 0, i.e. the opponent's inital setup move
  String getSetupMove()  {
    if (moveList.length > 0) return moveList[0];
    return "";
  }
  
  // checks if player's move is correct
  boolean checkSolution(String playerMove) {
    if (currentStep < moveList.length && playerMove.equals(moveList[currentStep])) {
      currentStep++; // increment to next move if player was correct
      return true;
    }
    return false;
  }
  
  // plays next move (if there is one), else puzzle is solved
  String getOpponentReply()  {
    if (currentStep < moveList.length)  {
      String reply = moveList[currentStep];
      currentStep++;
      return reply;
    }
    return "";
  }
  
  boolean isSolved()  {
    return currentStep >= moveList.length;
  }

  // Calculate reward based on difficulty
  int calculateRating() {

    if (rating < 1200) {
      return 20;
    } 
    else if (rating < 1800) {
      return 30;
    } 
    else {
      return 50;
    }
  }
}
