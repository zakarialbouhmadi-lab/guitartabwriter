/*
 * Tablature = the tab being written: an ordered list of Chords (columns),
 * plus a highlighted column that acts as the edit cursor.
 * New columns are inserted right after the highlighted one.
 * When the tab is wider than its frame, only the columns from scrollColumn are drawn.
 */
class Tablature {  //<>//
  // Top-left corner and size of the tab area, in pixels
  float x, y, w, h;
  // Index in 'chords' of the highlighted column; -1 when the tab is empty
  int highlightedChord = -1;
  // The content of the tab, from left to right
  ArrayList<Chord> chords=new ArrayList<>();
  // Scrolling: index of the first visible column, and whether the scrollbar is being dragged
  int scrollColumn = 0;
  boolean isDragging = false;
  

  final int TEXT_SIZE = 16, STRINGS=6;
  // Horizontal space taken by one column, in pixels
  final float CHAR_WIDTH = 20;
  // Height of the scrollbar, in pixels, and number of columns per line in the text export
  final float SCROLLBAR_HEIGHT = 14;
  final int EXPORT_COLUMNS = 24;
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
      showHighlighted();
      return true;
    }
    return false;
  }
  
  // Moves the highlight one column left. Returns false if it cannot move.
  boolean selectLeft() { 
    if (highlightedChord > 0){
      highlightedChord--;
      showHighlighted();
      return true;
    } 
    return false;
  }

  // Inserts a copy of the chord after the highlighted column and highlights it.
  void add(int[] chord, boolean palmMute) {
    Chord c = new Chord(chord);
    c.palmMute = palmMute;
    chords.add(++highlightedChord, c);
    showHighlighted();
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
    showHighlighted();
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
    showHighlighted();
    
    // Debug output
    println(highlightedChord);
  }

  // --- Scrolling ---

  // Number of columns that fit in the frame, next to the string names.
  int visibleColumns() {
    return max(1, floor(w / CHAR_WIDTH) - 2);
  }

  // Largest value of scrollColumn; 0 when everything fits.
  int maxScroll() {
    return max(0, chords.size() - visibleColumns());
  }

  // Scrolls so that 'column' is the first visible one, within the limits.
  void scrollTo(int column) {
    scrollColumn = constrain(column, 0, maxScroll());
  }

  // Scrolls just enough to make the highlighted column visible.
  void showHighlighted() {
    int first = scrollColumn;
    if (highlightedChord < first) first = highlightedChord;
    else if (highlightedChord >= first + visibleColumns()) first = highlightedChord - visibleColumns() + 1;
    scrollTo(first);
  }

  // Width of the scrollbar handle: the visible part of the tab, but never too small to grab.
  float handleWidth() {
    return max(40, w * visibleColumns() / max(chords.size(), visibleColumns()));
  }

  // Moves the scrollbar handle under the mouse. Called while dragging.
  void scrollToMouse() {
    if (maxScroll() == 0) return;
    float position = (mouseX - x - handleWidth() / 2) / (w - handleWidth());
    scrollTo(round(position * maxScroll()));
  }

  // true if the mouse is over the tab
  boolean isHovered() {
    return mouseX >= x && mouseX < x + w && mouseY >= y && mouseY < y + h;
  }

  // true if the mouse is over the scrollbar, and there is something to scroll
  boolean isScrollbarHovered() {
    return maxScroll() > 0 && isHovered() && mouseY >= y + h - SCROLLBAR_HEIGHT;
  }

  // --- Files (see files.pde) ---

  // The tab as JSON: {"chords": [{"frets": [6 values], "palmMute": true/false}, ...]}
  JSONObject toJSON() {
    JSONArray list = new JSONArray();
    for (Chord c : chords) {
      JSONArray frets = new JSONArray();
      for (int fret : c.chord) frets.append(fret);
      JSONObject column = new JSONObject();
      column.setJSONArray("frets", frets);
      column.setBoolean("palmMute", c.palmMute);
      list.append(column);
    }
    JSONObject json = new JSONObject();
    json.setJSONArray("chords", list);
    return json;
  }

  // Replaces the tab with the one in the JSON, and highlights its last column.
  // If the JSON is not valid, throws an exception and leaves the current tab untouched.
  void fromJSON(JSONObject json) {
    ArrayList<Chord> loaded = new ArrayList<Chord>();
    JSONArray list = json.getJSONArray("chords");
    for (int i = 0; i < list.size(); i++) {
      JSONObject column = list.getJSONObject(i);
      int[] frets = column.getJSONArray("frets").toIntArray();
      if (frets.length != STRINGS) throw new RuntimeException("Column " + i + ": expected 6 strings");
      for (int fret : frets)
        if (fret < -2 || fret > 24) throw new RuntimeException("Column " + i + ": invalid fret " + fret);
      Chord c = new Chord(frets);
      c.palmMute = column.getBoolean("palmMute");
      loaded.add(c);
    }
    chords = loaded;
    highlightedChord = chords.size() - 1;
    showHighlighted();
  }

  // The tab as lines of text, split into blocks of EXPORT_COLUMNS columns.
  // Palm-muted columns are marked "PM" above the block.
  String[] toText() {
    StringList lines = new StringList();
    for (int start = 0; start < chords.size(); start += EXPORT_COLUMNS) {
      int end = min(start + EXPORT_COLUMNS, chords.size());
      String marks = "  ";
      String[] strings = new String[STRINGS];
      for (int s = 0; s < STRINGS; s++) strings[s] = stringNames[s] + "|";

      for (int j = start; j < end; j++) {
        String[] c = chords.get(j).toStringArray();
        marks += chords.get(j).palmMute ? "PM " : "   ";
        for (int s = 0; s < STRINGS; s++) strings[s] += c[s];
      }

      if (!marks.trim().isEmpty()) lines.append(marks);
      for (String line : strings) lines.append(line + "|");
      lines.append("");
    }
    return lines.toArray();
  }

  // Draws the frame, the string names, the visible columns and the scrollbar.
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
    
    int lastColumn = min(chords.size(), scrollColumn + visibleColumns());
    for (int j = scrollColumn; j < lastColumn; j++) {
        if (j == highlightedChord) fill(C_HIGHLIGHT); else fill(C_TEXT);
        String[]c=chords.get(j).toStringArray();
        // +1 because the first column position holds the string names
        float charX = x + ((j - scrollColumn + 1) * CHAR_WIDTH);
         //draw palm mute           
        if(chords.get(j).palmMute) 
          text("X", charX + (CHAR_WIDTH / 2), y);
        for (int i=1;i<=c.length;i++) {
            float lineY = y + (i * lineSpacing);            
            text(c[i-1], charX + (CHAR_WIDTH / 2), lineY);
      }
    }

    // Scrollbar, only when the tab is wider than the frame
    if (maxScroll() > 0) {
      float handleX = x + (w - handleWidth()) * scrollColumn / maxScroll();
      noStroke();
      fill(isDragging || isScrollbarHovered() ? C_BTN_HOVER : C_BTN_BASE);
      rect(handleX, y + h - SCROLLBAR_HEIGHT, handleWidth(), SCROLLBAR_HEIGHT, SCROLLBAR_HEIGHT / 2);
    }
  }
}
