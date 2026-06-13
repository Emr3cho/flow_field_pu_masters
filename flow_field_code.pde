boolean RANDOMIZE     = true;
int     NUM_PARTICLES = 1500;
float   NOISE_SCALE   = 0.0018;
float   ANGLE_TURNS   = 2.2;
float   STEP_LENGTH   = 2.2;
int     STEPS         = 220;
float   LINE_WEIGHT   = 1.2;
float   LINE_ALPHA    = 16;
int     MARGIN        = 80;
int     PALETTE_INDEX = 0;

color[][] palettes = {
  { #F72585, #B5179E, #7209B7, #560BAD, #3A0CA3, #4361EE, #4CC9F0 },
  { #370617, #6A040F, #9D0208, #D00000, #E85D04, #F48C06, #FFBA08 },
  { #012A4A, #01497C, #2A6F97, #468FAF, #61A5C2, #89C2D9, #A9D6E5 },
  { #0B3D2E, #1E8449, #28B463, #52BE80, #82E0AA, #ABEBC6 },
  { #240046, #5A189A, #7B2CBF, #9D4EDD, #C77DFF, #E0AAFF }
};
color[] bgs = { #0A0A14, #1A0500, #001523, #04130B, #0B0320 };

Particle[] particles;
int  stepCount = 0;
long seed;
boolean saved = false;


void setup() {
  size(1200, 1200);
  colorMode(RGB, 255);
  smooth();
  newComposition();
}


void draw() {
  for (int i = 0; i < particles.length; i++) {
    particles[i].update();
    particles[i].display();
  }
  stepCount++;

  if (stepCount >= STEPS && !saved) {
    save("flowfield-" + seed + ".png");
    saved = true;
    noLoop();
    println("Saved flowfield-" + seed + ".png");
  }
}


void newComposition() {
  seed = System.nanoTime() & 0xFFFFFFL;
  randomSeed((int) seed);
  noiseSeed((int) seed);

  if (RANDOMIZE) {
    PALETTE_INDEX = int(random(palettes.length));
    NOISE_SCALE   = random(0.0011, 0.0026);
    ANGLE_TURNS   = random(1.6, 3.0);
    NUM_PARTICLES = int(random(1100, 1800));
    STEP_LENGTH   = random(1.6, 2.8);
  }

  background(bgs[PALETTE_INDEX]);

  particles = new Particle[NUM_PARTICLES];
  for (int i = 0; i < NUM_PARTICLES; i++) particles[i] = new Particle();

  stepCount = 0;
  saved = false;
  loop();
}


void keyPressed() {
  if (key == 'r' || key == 'R' || key == ' ') {
    newComposition();
  } else if (key == 's' || key == 'S') {
    save("flowfield-" + seed + "-manual.png");
  }
}


class Particle {
  float x, y, px, py;
  color col;
  float wt;

  Particle() {
    reset();
  }

  void reset() {
    x = random(width);
    y = random(height);
    px = x;
    py = y;
    col = pickColor(x, y);
    wt = LINE_WEIGHT * random(0.5, 1.9);
  }

  void update() {
    px = x;
    py = y;
    float a = noise(x * NOISE_SCALE, y * NOISE_SCALE) * TWO_PI * ANGLE_TURNS;
    x += cos(a) * STEP_LENGTH;
    y += sin(a) * STEP_LENGTH;

    if (x < -MARGIN || x > width + MARGIN || y < -MARGIN || y > height + MARGIN) {
      reset();
    }
  }

  void display() {
    stroke(col, LINE_ALPHA);
    strokeWeight(wt);
    line(px, py, x, y);
  }
}


color pickColor(float x, float y) {
  color[] pal = palettes[PALETTE_INDEX];
  float t = (x / width) * 0.6 + (y / height) * 0.4;
  t += (noise(x * 0.0018 + 1000, y * 0.0018 + 1000) - 0.5) * 0.6;
  color c = paletteLerp(pal, t);

  if (random(1) < 0.5) c = lerpColor(c, color(255), random(0, 0.10));
  else                 c = lerpColor(c, color(0),   random(0, 0.10));
  return c;
}


color paletteLerp(color[] pal, float t) {
  t = constrain(t, 0, 1);
  float s = t * (pal.length - 1);
  int i = floor(s);
  int j = min(i + 1, pal.length - 1);
  return lerpColor(pal[i], pal[j], s - i);
}
