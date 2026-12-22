/*
 * Neck = the clickable guitar neck at the top of the window.
 * It tracks the hovered fret/string and holds the chord being built (selectedChord).
 * It does not modify the tab itself: the main file passes selectedChord to Tablature.
 */
class Neck {
  // Size and top-left corner of the board, in pixels
  float w, h, x, y;
  // df = width of one fret, ds = height of one string row
  float df, ds; 
  // Position under the mouse; -1 = mouse is not on the neck. Fret 0 = open string.
  int totalFrets = 24, hoveredFret = -1, hoveredString = -1;
  // true = chord mode, false = single-note mode
  boolean selectMultiple = false;
  // The chord currently being built or edited on the neck
  Chord selectedChord;
  // Off-screen image of the neck, drawn once and reused every frame
  PGraphics pg;

  Neck(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
    // +1 because fret 0 (open string) has its own column
    this.df = w / (totalFrets + 1);  
    this.ds = h / 6;
    this.selectedChord = new Chord();
    
    // Larger than the board, to leave room for fret numbers and string names
    pg = createGraphics((int)w + 100, (int)h + 50);
    renderStatic();
  }

  // Draws everything that never changes into pg. Called once, by the constructor.
  void renderStatic() {
    pg.beginDraw();
    pg.clear();
    
    // Margins of the board inside pg; draw() subtracts the same 50 and 20.
    float offX = 50;
    float offY = 20;

    // Fret numbers above the board
    pg.textAlign(CENTER, BOTTOM);
    pg.textSize(14);
    pg.fill(C_TEXT);
    for (int i = 0; i <= totalFrets; i++) {
      pg.text(i, offX + (i * df) + (df / 2), offY - 5);
    }

    // Board: one rectangle per fret, with a darker one for the open-string column
    for (int i = 0; i <= totalFrets; i++) {
      pg.fill(i == 0 ? C_NUT : C_BOARD);
      pg.noStroke();
      pg.rect(offX + (i * df), offY, df, h);
    }

    // Fret markers: single dots, and double dots at frets 12 and 24
    pg.fill(C_INLAY);
    for (int i = 1; i <= totalFrets; i++) {
      float centerX = offX + (i * df) + (df / 2);
      float centerY = offY + (h / 2);
      if (i == 3 || i == 5 || i == 7 || i == 9 || i == 15 || i == 17 || i == 19) {
        pg.ellipse(centerX, centerY, 15, 15);
      } else if (i == 12 || i == 24) {
        pg.ellipse(centerX, centerY - (h / 6), 15, 15);
        pg.ellipse(centerX, centerY + (h / 6), 15, 15);
      }
    }

    // Fret wires
    pg.stroke(C_FRET_WIRE);
    pg.strokeWeight(2);
    for (int i = 0; i <= totalFrets; i++) {
      float fx = offX + (i * df);
      pg.line(fx, offY, fx, offY + h);
    }

    // String names and strings (thicker towards the low E)
    pg.textAlign(RIGHT, CENTER);
    for (int i = 0; i < 6; i++) {
      float sy = offY + (ds / 2) + (i * ds);
      pg.fill(C_TEXT);
      pg.text(TUNING[i], offX - 10, sy);
      pg.stroke(C_STRING);
      pg.strokeWeight(1 + (i * 0.5));
      pg.line(offX, sy, offX + w, sy);
    }
    
    pg.endDraw();
  }

  // Draws the neck image, the selected notes (chord mode only) and the hover dot.
  void draw() {
    // Shifted by the pg margins so that the board itself lands on (x, y)
    image(pg, x - 50, y - 20);
    
    // Chord mode: a dot on every selected note
    if (selectMultiple) {
      fill(C_HIGHLIGHT);
      noStroke();
      for (int i = 0; i < selectedChord.chord.length; i++) {
        int fret = selectedChord.chord[i];
        if (fret == -2) {
          // Muted string: an x in the open-string column
          textAlign(CENTER, CENTER);
          textSize(36);
          fill(C_BTN_TEXT);
          text("x", x + (df / 2), y + (i * ds) + (ds / 2) - 5);
          fill(C_HIGHLIGHT);
        } else if (fret != -1) { 
           float fx = x + (fret * df) + (df / 2);
           float fy = y + (i * ds) + (ds / 2);
           ellipse(fx, fy, 25, 25);
        }
      }
    }
    
    // Hover dot, snapped to the center of the fret/string cell
    if (hoveredFret >= 0 && hoveredString >= 0) {
      noStroke();
      fill(C_CURSOR);
      float snapX = x + (hoveredFret * df) + (df / 2);
      float snapY = y + (hoveredString * ds) + (ds / 2);
      ellipse(snapX, snapY, 30, 30);
    }
  }

  // Converts the mouse position to a fret and string. Called every frame.
  void update() {
    if (isHovered()) {
      hoveredString = floor((mouseY - y) / ds);
      hoveredFret = floor((mouseX - x) / df);
    } else {
      hoveredString = -1;
      hoveredFret = -1;
    }
  }
  
  // Sets the input mode; entering chord mode starts from an empty chord.
  void changeSelectionMode(boolean selectMultiple) {
      this.selectMultiple = selectMultiple;
      if (selectMultiple) this.selectedChord = new Chord();
  }

  // true if the mouse is over the board. The right and bottom edges are excluded (<, not <=):
  // they would give a fret or string that does not exist.
  boolean isHovered() {
    return mouseX >= x && mouseX < x + w && mouseY >= y && mouseY < y + h;
  }
  
  // Puts the hovered note into selectedChord. Called from mouseClicked(),
  // only when the neck is hovered. mute = true (right click) mutes the string,
  // whatever the fret.
  void onClick(boolean mute) {
    int value = mute ? -2 : hoveredFret;
    // Single-note mode: start from an empty chord, so only one note is kept
    if (!selectMultiple)
      selectedChord = new Chord();

    
    // Clicking a selected note (or muting a muted string) removes it;
    // otherwise it is set (one value per string)
    if (selectedChord.chord[hoveredString] == value)
        selectedChord.chord[hoveredString] = -1;
    else { 
      selectedChord.chord[hoveredString] = value;
    }
  }
}
