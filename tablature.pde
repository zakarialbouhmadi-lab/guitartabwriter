/*
 * Tablature = the tab being written: an ordered list of Chords (columns),
 * plus a highlighted column that acts as the edit cursor.
 * New columns are inserted right after the highlighted one.
 */
class Tablature {  //<>//
  // Top-left corner and size of the tab area, in pixels
  float x, y, w, h;
  // Index in 'chords' of the highlighted column; -1 when the tab is empty
  int highlightedChord = -1;
  // The content of the tab, from left to right
  ArrayList<Chord> chords=new ArrayList<>();
  

  final int TEXT_SIZE = 16, STRINGS=6;
  // Horizontal space taken by one column, in pixels
  final float CHAR_WIDTH = 20;
  // Not used yet
  final byte CHORD_LENGTH = 4;
  // Same content as TUNING in constants.pde
  final String[] stringNames = {"e", "B", "G", "D", "A", "E"};

  Tablature(float x, float y, float w, float h) {
    this.x = x; this.y = y; this.w = w; this.h = h;
  }

  // Moves the highlight one column right. Returns false if it cannot move.
  boolean selectRight() { 
    if (highlightedChord >= 0 && highlightedChord < chords.size()-1){
      highlightedChord++;
      return true;
    }
    return false;
  }
  
  // Moves the highlight one column left. Returns false if it cannot move.
  boolean selectLeft() { 
    if (highlightedChord > 0){
      highlightedChord--;
      return true;
    } 
    return false;
  }

  // Inserts a copy of the chord after the highlighted column and highlights it.
  void add(int[] chord, boolean palmMute) {
    Chord c = new Chord(chord);
    c.palmMute = palmMute;
    chords.add(++highlightedChord, c);
  }
  
  // Replaces the highlighted column: inserts the new chord before the old one,
  // then removes the old one. Does nothing if the tab is empty.
  void updateSelected(int[] chord, boolean palmMute){
    if (chords.isEmpty())
      return;
    Chord c = new Chord(chord);
    c.palmMute = palmMute;
    chords.add(highlightedChord, c);
    chords.remove(highlightedChord+1);
  }
  
  // Inserts an empty column after the highlighted one and highlights it.
  void addSpace() {
    chords.add(++highlightedChord, new Chord());
  }
  
  // Returns a COPY of the highlighted chord (or an empty chord if the tab is empty).
  Chord getHighlightedChord(){ //<>//
     return chords.isEmpty() ? new Chord() : new Chord(chords.get(highlightedChord));
  }
  

  // Deletes the highlighted column.
  void remove() {
    if (chords.isEmpty()) 
      return;
    chords.remove(highlightedChord);
    // Highlight the previous column. If the first one was deleted, stay at 0,
    // or go to -1 if the tab is now empty.
    if (highlightedChord > 0 || chords.isEmpty()) highlightedChord--;
    
    // Debug output
    println(highlightedChord);
  }



  // Draws the frame, the string names, then every column on a single line.
  void draw() {
    noFill();
    stroke(0);
    strokeWeight(1);
    rect(x, y, w, h);
    
    textSize(TEXT_SIZE);
    textAlign(CENTER, TOP);
    // 7 rows: row 0 is for the palm mute marks, rows 1 to 6 are the strings
    float lineSpacing = h / (STRINGS+1); 
    fill(C_TEXT);
    
    // (string names, at the left of each row)
    //draw prefix
    for (int i = 1; i <= stringNames.length; i++) {    
      float lineY = y  + (i * lineSpacing);       
      text(stringNames[i-1]+"|-", x + (CHAR_WIDTH / 2), lineY);
    }
    
    // (the highlighted column is drawn in C_HIGHLIGHT)
    // draw chords
    
    for (int j = 0; j < chords.size(); j++) {
        if (j == highlightedChord) fill(C_HIGHLIGHT); else fill(C_TEXT);
        String[]c=chords.get(j).toStringArray();
        // j+1 because the first column position holds the string names
        float charX = x + ((j+1) * CHAR_WIDTH);
         //draw palm mute           
        if(chords.get(j).palmMute) 
          text("X", charX + (CHAR_WIDTH / 2), y);
        for (int i=1;i<=c.length;i++) {
            float lineY = y + (i * lineSpacing);            
            text(c[i-1], charX + (CHAR_WIDTH / 2), lineY);
      }
    }
  }
}
