class LeaderBoard {
  int easyScore;
  int medScore;
  int hardScore;
  int totalXP;
  String filename = "scores.txt";

  LeaderBoard() {
    easyScore = 0;
    medScore = 0;
    hardScore = 0;
    totalXP = 0;

    String[] lines = loadStrings("data/" + filename);
    if (lines == null || lines.length < 4) {
      saveScores(0, 0, 0, 0);
    } else {
      loadScores();
    }
  }

  //loads scores from saved scores file
  void loadScores() {
    String[] lines = loadStrings(filename);
    if (lines != null && lines.length >= 4) {
      easyScore = int(lines[0].trim());
      medScore  = int(lines[1].trim());
      hardScore = int(lines[2].trim());
      totalXP   = int(lines[3].trim());
    }
  }

  //write final scores to saved scores file
  void saveScores(int e, int m, int h, int xp) {
    easyScore = e;
    medScore = m;
    hardScore = h;
    totalXP = xp;

    String[] data = {
      str(easyScore),
      str(medScore),
      str(hardScore),
      str(totalXP)
    };
    saveStrings("data/" + filename, data);
  }
  
  //increments xp in accordance with every difficulty setting, calls function to save scores
  void addPuzzleXP(int difficulty, int currentRunScore, int xpEarned) {
    totalXP += xpEarned;

    if (difficulty == 0 && currentRunScore > easyScore) {
      easyScore = currentRunScore;
    } else if (difficulty == 1 && currentRunScore > medScore) {
      medScore = currentRunScore;
    } else if (difficulty == 2 && currentRunScore > hardScore) {
      hardScore = currentRunScore;
    }

    saveScores(easyScore, medScore, hardScore, totalXP);
  }

}
