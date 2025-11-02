class Ball {
  
  //Define Constants & Other Variables
  
  final PVector gravitationalAcceleration = new PVector(0, 1.6);
  final int[] powersOfTwo = {2,4,8,16,32,64,128,256,512,1024,2048};
  int ballValue;
  boolean deadState = false;
  PVector ballPosition = new PVector(mouseX, 100);
  PVector ballVelocity = new PVector(0, 0);
  int ballRadius;
  boolean ballReleased = false;
  int timeDropped;
  PVector lastPos;
  PVector ballColour;
  float negligentVelocity = 0.5;
  
  Ball() {
   //Set ball value and add ball to balllist when creating a new ball object instance
   int randInt = (int)random(1,17);
   while (!containsInteger(powersOfTwo,randInt)) {
     randInt = (int)random(1,17);
   } 
   ballValue = randInt;
   ballList.add(this);
  }
  
  //logic to run for every ball every tick of the program
  void ballTick() {
    //draw the ball
    ballRadius = 50+logBase2(ballValue)*5;
    ballColour = colourList[logBase2(ballValue)];
    fill(ballColour.x,ballColour.y,ballColour.z);
    ellipse(ballPosition.x,ballPosition.y,ballRadius*2,ballRadius*2);
    fill(0);
    textSize(30+logBase2(ballValue)*5);
    textAlign(CENTER,CENTER);
    text(ballValue,ballPosition.x,ballPosition.y);
    //apply logic for before and after the ball has been released
    if (!ballReleased) {
      preClickLogic();
      checkForBallRelease();
    }
    else {
      postClickLogic();
    }
  }
  
  void checkForBallRelease() {
    //run logic when ball is released
    if (mousePressed && mouseButton == LEFT) {
        ballReleased = true;
        timeDropped = millis();
    }
  }
  
  void preClickLogic() {
    ballPosition.x = mouseX;
  }
  
  void postClickLogic() {
    HandleGravity();
    handleFriction();
    changePosition();
    clearBall();
  }
  void HandleGravity() {
    //make the ball accelerate towards the ground if its not touching the ground
    if (!touchingGround()) {
      ballVelocity = ballVelocity.add(gravitationalAcceleration);
    }
      ballCollision();
  }
  void changePosition() {
    //handle collisions with other balls & the wall & change the ball's position
    ballCollision();
    handleWallCollisions();
    if (ballVelocity.mag() < negligentVelocity) {
      ballVelocity.mult(0);
    }
    
    if (ballPosition.y + ballVelocity.y > containerBottom) {
      ballVelocity.y = 0;
    }
    ballPosition = ballPosition.add(ballVelocity);
  }
  
  void handleFriction() {
    //make balls decelerate on the ground
    if (touchingGround()) {
      if (ballVelocity.x < 0) {
        ballVelocity.x+= 0.05;
      }
      else if (ballVelocity.x > 0) {
        ballVelocity.x -= 0.05;
      }
    }
  }
  boolean touchingGround() {
    //return true if the ball is touching the ground and false otherwise
    if (ballPosition.y + ballRadius >= containerBottom) {
      ballPosition.y = containerBottom - ballRadius;
      return true;
    } 
    else {
      return false;
    }
  }
  
  void clearBall() {
    //get the current ball this ball is touching and if ballvalue is equal, combine them
    Ball ball = getTouchingBall();
    if (ball != null) {
      if (ball.ballValue == ballValue) {
        ballValue *= 2;
        ballColour = new PVector(random(255),random(255),random(255));
        ballList.remove(ball);
        if (ballValue == 4096) {
        ballList.remove(this);
        bigBallsCleared++;
        }
      }
    }
  }
  
  void ballCollision() {
    //for all balls in balllist:
    for (Ball ball : ballList) {
      if (ball != this && ball.ballReleased) {
        //if balls are touching
        if ((dist(ballPosition.x,ballPosition.y,ball.ballPosition.x,ball.ballPosition.y) <= ballRadius+ball.ballRadius)) {
            println("detected contact");
            //handle collision velocities
            float ballDist = dist(ballPosition.x,ballPosition.y,ball.ballPosition.x,ball.ballPosition.y);
            PVector resultantVector = ballPosition.copy().sub(ball.ballPosition);
            PVector newVelocity = resultantVector.normalize().mult((ballVelocity.mag()+ball.ballVelocity.mag())/2);       
            PVector otherBallResultantVector = ball.ballPosition.copy().sub(ballPosition);
            PVector otherBallNewVelocity  = otherBallResultantVector.normalize().mult((ballVelocity.mag()+ball.ballVelocity.mag())/2);
            //handle edge cases concerning several balls
            if (touchingBallAmt() > 1) {
              if (ball.ballVelocity.y < 0.1) {
                 newVelocity.y += ballVelocity.y;
              }
              if (ball.ballVelocity.x < 0.1) {
                if (ballPosition.x < ball.ballPosition.x) {
                 newVelocity.x -= ballVelocity.x;
                }
                else {
                 newVelocity.x += ballVelocity.x;
                }
                
              }
            }
              ballVelocity = newVelocity;
              ball.ballVelocity = otherBallNewVelocity;           
        }
        else {
          println("no contact");
        }
      }
    }
  }
  
  boolean isTouchingBall() {
    //return true if ball is touching another ball, return false otherwise
    for (Ball ball : ballList) {
      if (ball != this) {
        if ((dist(ballPosition.x,ballPosition.y,ball.ballPosition.x,ball.ballPosition.y) <= ballRadius+ball.ballRadius)) { 
          return true;
        }
      }
     }
   return false;
  }
  
  Ball getTouchingBall() {
    //returns the current ball being touched
    if (isTouchingBall()) {
      for (Ball ball : ballList) {
        if (ball != this) {
          if ((dist(ballPosition.x,ballPosition.y,ball.ballPosition.x,ball.ballPosition.y) <= ballRadius+ball.ballRadius)) { 
            return ball;
          }
        }
       }
       return null;
    }
    else {
      return null;
    }
  }
  
  int touchingBallAmt() {
    //return the amount of balls any given ball is touching
    int ballCount = 0;
    for (Ball ball : ballList) {
      if (ball != this) {
        if ((dist(ballPosition.x,ballPosition.y,ball.ballPosition.x,ball.ballPosition.y) <= ballRadius+ball.ballRadius)) { 
          ballCount ++;
        }
      }
     }
   return ballCount;
  }
  
  void handleWallCollisions() {   
    //handle ball position & velocity when touching the container
    if (ballPosition.x - ballRadius <= containerLeft+containerThickness) {
      ballVelocity.x = 0;
      ballPosition.x = containerLeft+containerThickness+ballRadius;
    }
    if (ballPosition.x + ballRadius >= containerRight) {
      ballVelocity.x = 0;
      ballPosition.x = containerRight-ballRadius;
    }
    if (touchingGround()) {
      ballVelocity.y = 0;
    }
  }
  
  //checks if an array containers an integer, returns true if it does, returns false otherwise
  boolean containsInteger(int[] numbers, int value) {
    for (int i = 0; i < numbers.length; i++) {
      if (numbers[i] == value) {
        return true;
      } 
    }
    return false;
  }
  
  //returns log base 2 of the number passed
  int logBase2(int number) {
    return (int)(log(number)/log(2));
  }
}
