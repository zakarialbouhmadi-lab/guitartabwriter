/*
 * Chord = ONE COLUMN of the tablature: one value for each of the 6 strings.
 * A single note is also a Chord (one string set), and a "space" is an empty Chord.
 *
 * Values stored in chord[string]:
 *   -1      string not played (shown as "---")
 *   -2      muted string (shown as "x--"), set by right-clicking the string on the neck
 *   0       open string
 *   1..24   fret number
 *
 * String index: 0 = high e ... 5 = low E (same order as TUNING in constants.pde).
 */
class Chord {
  int[] chord = new int[]{-1,-1,-1,-1,-1,-1};
  // Palm mute applies to the whole column, not to a single string.
  boolean palmMute=false;
  
  // Empty chord: no string played.
  Chord() {
    return;
  }
  
  // Copy constructor: lets the neck edit a chord without altering the one in the tab.
  Chord(Chord c){
   System.arraycopy(c.chord, 0,this.chord,0,  c.chord.length);
   this.palmMute=c.palmMute;
  }
  
  // Builds a chord from 6 fret values. The array is copied; palmMute stays false.
  Chord(int[] chord) {
    for (int s = 0; s < 6; s++) {
        this.chord[s] = chord[s];
    }
  }
  
  // Builds a single-note chord: fret 'pos' on string 'string'. Not used yet.
  Chord(int string, int pos) {
      chord[string] = pos;
  }
  
  // Converts the column to text, one 3-character cell per string,
  // e.g. "---", "5--", "12-". Used by Tablature.draw().
  String[] toStringArray() {      
    String[] c = new String[6];
    for (int s = 0; s < 6; s++) {
      if (chord[s] == -2) 
        c[s] = "x--";
      else if (chord[s] == -1) 
        c[s] = "---";
      else if (chord[s] >= 10) 
        c[s] = chord[s] + "-";
      else if (chord[s] >= 0) 
        c[s] = chord[s] + "--";     
    }
    return c;
  }
}
