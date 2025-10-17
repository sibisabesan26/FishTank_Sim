ArrayList<Fish> fishList;
ArrayList<PVector> foodList;
boolean isDay = true;
Button toggleButton;

void setup() {
  size(800, 600);
  smooth();
  fishList = new ArrayList<Fish>();
  foodList = new ArrayList<PVector>();
  for (int i = 0; i < 20; i++) {
    fishList.add(new Fish(random(width), random(height - 100))); // avoid spawning in sand
  }
  toggleButton = new Button(width - 120, 20, 100, 30, "Toggle Day/Night");
}

void draw() {
  background(isDay ? color(135, 206, 250) : color(10, 10, 50));

  drawSandAndSeaweed();

  // Draw food
  fill(255, 200, 0);
  noStroke();
  for (PVector f : foodList) {
    ellipse(f.x, f.y, 8, 8);
  }

  // Update and draw fish
  for (Fish f : fishList) {
    f.update(foodList);
    f.display();
  }

  // Draw button
  toggleButton.display();
}

void mousePressed() {
  if (toggleButton.isHovered(mouseX, mouseY)) {
    isDay = !isDay;
  } else {
    foodList.add(new PVector(mouseX, mouseY));
  }
}

// 🟫 Sand + 🌿 Static Seaweed
void drawSandAndSeaweed() {
  // Sand
  noStroke();
  fill(194, 178, 128); // sandy beige
  rect(0, height - 60, width, 60);

  // Seaweed (static)
  stroke(34, 139, 34); // forest green
  strokeWeight(3);
  for (int x = 20; x < width; x += 40) {
    bezier(x, height - 60,
           x - 10, height - 80,
           x + 10, height - 100,
           x, height - 120);
  }
}

// 🐟 Fish class
class Fish {
  PVector pos, vel;
  float hunger;
  float angle = 0;
  color bodyColor;

  Fish(float x, float y) {
    pos = new PVector(x, y);
    vel = PVector.random2D().mult(2);
    hunger = random(100);
    bodyColor = color(random(100, 255), random(100, 255), random(100, 255));
  }

  void update(ArrayList<PVector> foodList) {
    hunger -= 0.1;
    PVector steer = new PVector(0, 0);

    // Avoid mouse
    PVector mouse = new PVector(mouseX, mouseY);
    float mouseDist = PVector.dist(pos, mouse);
    if (mouseDist < 100) {
      PVector flee = PVector.sub(pos, mouse).normalize().mult(2);
      steer.add(flee);
    }

    // Chase nearest food
    PVector closest = null;
    float closestDist = Float.MAX_VALUE;
    for (PVector f : foodList) {
      float d = PVector.dist(pos, f);
      if (d < closestDist) {
        closestDist = d;
        closest = f;
      }
    }
    if (closest != null && closestDist < 100) {
      PVector chase = PVector.sub(closest, pos).normalize().mult(1.5);
      steer.add(chase);
    }

    // Gentle drift
    steer.add(PVector.random2D().mult(0.5));

    // Apply steering
    vel.add(steer);
    vel.mult(0.95);
    vel.limit(map(hunger, 0, 100, 1, 3));
    pos.add(vel);
    pos.x = constrain(pos.x, 0, width);
    pos.y = constrain(pos.y, 0, height - 60); // avoid swimming into sand

    // Smooth rotation
    float targetAngle = atan2(vel.y, vel.x);
    angle = lerp(angle, targetAngle, 0.1);
  }

  void display() {
    pushMatrix();
    translate(pos.x, pos.y);
    rotate(angle);

    // Body
    fill(bodyColor);
    ellipse(0, 0, 30, 15);

    // Tail wiggle
    float tailWiggle = sin(frameCount * 0.2 + pos.x * 0.01) * 5;
    triangle(-15, 0, -25, -7 + tailWiggle, -25, 7 - tailWiggle);

    // Eye
    fill(255);
    ellipse(8, -3, 4, 4);
    fill(0);
    ellipse(8, -3, 2, 2);

    popMatrix();

    // Hunger bar
    fill(255, 0, 0);
    noStroke();
    rect(pos.x - 15, pos.y - 20, hunger / 5, 3);
  }
}

// 🟦 Button class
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

  void display() {
    fill(255);
    stroke(0);
    rect(x, y, w, h, 5); 
    fill(0);
    textAlign(CENTER, CENTER);
    textSize(12);
    text(label, x + w / 2, y + h / 2);
  }

  boolean isHovered(float mx, float my) {
    return mx > x && mx < x + w && my > y && my < y + h;
  }
}
