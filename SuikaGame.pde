//import libraries and define constants & variables
import processing.sound.*;
final int containerBottom = 950;
final int containerTop = 200;
final int containerLeft = 700;
final int containerRight = 1300;
final int containerThickness = 20;
int bigBallsCleared = 0;
SoundFile bgm;
ArrayList<Ball> ballList = new ArrayList<Ball>();
PVector[] colourList = new PVector[12];

void setup() {
  //set up the size of the viewing window and start playing the bgm 
  size(1920,1080);
  colourList = generateColourList(colourList);
  bgm = new SoundFile(this,"SuikaBGM.mp3");
  bgm.loop();
}

void draw() {
  //every tick draw the container, handle ball logic for each ball, and handle score & loss state
  background(0);
  handleScore();
  drawContainer();
  addBallsToBallList();
  for (int i = 0; i<ballList.size();i++) {
    Ball ballAtIndex = ballList.get(i);
    ballAtIndex.ballTick();
  }
  handleLossState();
}

void drawContainer() {
  //draw container
  fill(255);
  rect(containerLeft,containerTop,containerThickness,(containerBottom-containerTop)+containerThickness);
  rect(containerRight,containerTop,containerThickness,(containerBottom-containerTop)+containerThickness);
  rect(containerLeft,containerBottom,(containerRight-containerLeft)+containerThickness,containerThickness);
}

void addBallsToBallList() {
  //if there aren't any balls in balllist, add one to it, and if 1 second has passed since the last ball was released, add a new ball to balllist
  if (ballList.isEmpty()) {
    new Ball();
  } 
  Ball lastBall = ballList.get(ballList.size()-1);
  if ((millis() >= lastBall.timeDropped + 1000) && lastBall.ballReleased) {
    new Ball();
  }
}

//returns an array of vectors being the RGB value of each ballvalue
PVector[] generateColourList(PVector[] listOfColours) {
  for (int i = 1; i< listOfColours.length; i++) {
    listOfColours[i] = new PVector(random(100,255),random(100,255),random(100,255));
  }
  return listOfColours;
}

//calculate score based on amt of balls & their values, then write it in the top left
 void handleScore() {
  int score = 0;
  for (Ball ball : ballList) {
    if (ball.ballReleased){
    score += ball.ballValue;
    }
  }
  score += 4096*bigBallsCleared;
  fill(255);
  textSize(50);
  textAlign(LEFT);
  text("Score: "+score,20,50);
}

//if a ball is outside of the container and not moving, end the game
void handleLossState() {
  for (Ball ball : ballList) {
    if (ball.ballReleased && ball.isTouchingBall() && ball.ballVelocity.mag() < 0.1){
      if (ball.ballPosition.y < containerTop) {
        int score = 0;
        for (Ball ball2 : ballList) {
          if (ball2.ballReleased){
          score += ball2.ballValue;
          }
        }
        fill(255,0,0);
        textAlign(LEFT);
        textSize(100);
        text("Game Over! Score: "+score,width/2-400,height/2);
        noLoop();
      }
    }
  }
}
