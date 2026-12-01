import processing.sound.*;

class SoundManager{
  SoundFile movePlay;
  SoundFile capturePlay;
  SoundFile checkPlay;
  SoundFile solvedPlay;
  SoundFile heartPlay;
  AudioSample bgMusic;
  boolean muted = false;

  SoundManager(PApplet app) {
    movePlay = new SoundFile(app, "move.mp3");
    capturePlay = new SoundFile(app, "capture.mp3");
    solvedPlay = new SoundFile(app, "solved.mp3");
    bgMusic = new SoundFile(app, "music.mp3");
    heartPlay = new SoundFile(app, "heart.mp3");
    
    bgMusic.loop();
  }
  
  void playMove(){
    if (!muted) movePlay.play();
  }
  void playCapture(){
    if (!muted) capturePlay.play();
  }
  void playCheck(){
    if (!muted) checkPlay.play();
  }
  void playSolved(){
    if (!muted) solvedPlay.play();
  }
  void playHeart(){
    if (!muted) heartPlay.play();
  }
  
  void toggleMute() {
    muted = !muted;
    if (muted) {
      if (movePlay != null)movePlay.stop();
      if (capturePlay != null) capturePlay.stop();
      if (checkPlay != null) checkPlay.stop();
      if (solvedPlay != null) solvedPlay.stop();
      if (solvedPlay != null) heartPlay.stop();
      if (bgMusic != null)bgMusic.stop();
    } else {
      bgMusic.loop();
    }
  }
}
