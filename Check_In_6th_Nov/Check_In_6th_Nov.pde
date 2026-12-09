void setup() {
  size(600,600);
}

void draw() {
  int answer = drawCircle(300,300,100,7);
  println(answer);
}
  
int drawCircle(float x, float y, float size, int num) {
  fill(255,255,0);
  ellipse(x, y, size, size);
  int numSquared = num * num;
  return numSquared;
}
