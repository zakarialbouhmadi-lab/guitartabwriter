/*
 * GUITAR TAB WRITER - main sketch file
 *
 * Write guitar tabs by clicking on a drawn guitar neck.
 *
 * Files:
 *   guitar_tab_writer.pde  setup/draw loop, layout, button actions, mouse input
 *   neck.pde               Neck: the clickable guitar neck (input)
 *   tablature.pde          Tablature: the list of chords and its display (output)
 *   chord.pde              Chord: one column of the tab
 *   files.pde              save, load and export
 *   ui.pde                 Button, ToggleSwitch, ClickListener
 *   constants.pde          tuning and colors
 *
 * Two input modes, chosen with the CHORDS toggle:
 *   OFF  single note: each click on the neck is added to the tab immediately
 *   ON   chord: clicks build a chord on the neck, then ADD or UPDATE sends it to the tab
 *
 * Left click on the neck = note, right click = muted string (x).
 * The sketch is full screen; Esc quits.
 *
 * Data flow: click on neck -> neck.selectedChord -> tab.add() -> tab.chords -> tab.draw()
 */

// The two main areas of the window: neck on top, tablature below.
Neck neck;
Tablature tab;
// Every button and toggle, so draw() and mouseClicked() can loop over them.
ArrayList<Button> uiElements = new ArrayList<Button>();

// Only the widgets that other code needs to access are global;
// the other buttons are local to initializeUI().
Button buttonClear, buttonAdd, buttonUpdate;
ToggleSwitch toggleSelectMultiple, togglePalmMute;

void setup() {
  fullScreen(P2D);
  initializeUI();
  savedContent = tab.toJSON().toString();
}

// Creates the neck, the tab and the sidebar, then defines what each button does.
void initializeUI() {
  // Layout: positions are fractions of the screen size.
  float marginX = width * 0.05;
  float marginY = height * 0.04;
  float mainWidth = width * 0.75;
  float sidebarX = width * 0.88;
  float btnW = width * 0.1;
  float btnH = height * 0.05;
  float spacing = height * 0.065; 

  neck = new Neck(marginX, marginY, mainWidth, height * 0.45);
  tab = new Tablature(marginX, height * 0.52, mainWidth, height * 0.43);
  
  // --- Initialize Sidebar Buttons ---
  // Group 1 (top): input mode and chord editing
  float group1Y = height * 0.04;
  toggleSelectMultiple = new ToggleSwitch(sidebarX, group1Y, btnW, btnH, "CHORDS");
  togglePalmMute = new ToggleSwitch(sidebarX, group1Y+ spacing, btnW, btnH, "P.MUTE");
  buttonAdd   = new Button(sidebarX, group1Y + spacing*2, btnW, btnH, "ADD");
  buttonUpdate = new Button(sidebarX, group1Y + spacing * 3, btnW, btnH, "UPDATE");
  buttonClear = new Button(sidebarX, group1Y + spacing * 4, btnW, btnH, "CLEAR");
  // These three only work in chord mode; the CHORDS toggle enables them.
  buttonAdd.isEnabled = false;
  buttonClear.isEnabled = false;
  buttonUpdate.isEnabled = false;
  
  
  // Group 2 (middle): editing the tab
  float group2Y = height * 0.42;
  Button buttonRemove = new Button(sidebarX, group2Y, btnW, btnH, "REMOVE");
  Button buttonSpace  = new Button(sidebarX, group2Y + spacing, btnW, btnH, "SPACE");

  // Navigation: move the highlighted column left or right
  float navY = group2Y + spacing * 2;
  Button buttonLeft  = new Button(sidebarX, navY, btnW/2 - 5, btnH, "<");
  Button buttonRight = new Button(sidebarX + btnW/2 + 5, navY, btnW/2 - 5, btnH, ">");

  // Group 3 (bottom): files (see files.pde)
  float group3Y = height * 0.77;
  Button buttonSave   = new Button(sidebarX, group3Y, btnW, btnH, "SAVE");
  Button buttonLoad   = new Button(sidebarX, group3Y + spacing, btnW, btnH, "LOAD");
  Button buttonExport = new Button(sidebarX, group3Y + spacing * 2, btnW, btnH, "EXPORT");

  // Add all to list for easy rendering
  uiElements.add(toggleSelectMultiple);
  uiElements.add(togglePalmMute);
  uiElements.add(buttonAdd);
  uiElements.add(buttonClear);
  uiElements.add(buttonRemove);
  uiElements.add(buttonSpace);
  uiElements.add(buttonLeft);
  uiElements.add(buttonRight);
  uiElements.add(buttonUpdate);
  uiElements.add(buttonSave);
  uiElements.add(buttonLoad);
  uiElements.add(buttonExport);
  // --- Assign Listeners ---
  // CHORDS: switches between single-note and chord mode.
  // When turned on, the highlighted chord is loaded onto the neck for editing.
  toggleSelectMultiple.setListener(new ClickListener() {
    void onButtonClick(Button b) {
      boolean active = ((ToggleSwitch)b).isActive;
      neck.changeSelectionMode(active);
      buttonClear.isEnabled = active;
      buttonAdd.isEnabled = active;
      buttonUpdate.isEnabled = active;
      if(active)
        loadHighlightedChord();
    }
  });
  
  // REMOVE: deletes the highlighted column, then loads the newly highlighted one onto the neck.
  buttonRemove.setListener(new ClickListener() { void onButtonClick(Button b) { tab.remove(); loadHighlightedChord(); } });
  // > : highlights the next column, and syncs the neck and the P.MUTE toggle with it.
  buttonRight.setListener(new ClickListener() { void onButtonClick(Button b) { 
        if(!tab.selectRight())
          return;
        loadHighlightedChord();
   }});
  // < : same as above, for the previous column.
  buttonLeft.setListener(new ClickListener() { void onButtonClick(Button b) { 
        if(!tab.selectLeft())
          return;
        loadHighlightedChord();
   }});
  // CLEAR: empties the chord being built on the neck (the tab is not changed).
  buttonClear.setListener(new ClickListener() { void onButtonClick(Button b) { neck.selectedChord = new Chord(); } });
  // ADD: inserts the neck's chord after the highlighted column.
  buttonAdd.setListener(new ClickListener() { void onButtonClick(Button b) { tab.add(neck.selectedChord.chord, togglePalmMute.isActive); } });
  // SPACE: inserts an empty column after the highlighted one.
  buttonSpace.setListener(new ClickListener() { void onButtonClick(Button b) { tab.addSpace(); loadHighlightedChord(); } });
   // UPDATE: replaces the highlighted column with the neck's chord.
   buttonUpdate.setListener(new ClickListener() { 
     void onButtonClick(Button b) {
       tab.updateSelected(neck.selectedChord.chord, togglePalmMute.isActive); //<>//
     }     
    });
  // SAVE, LOAD, EXPORT: open a file dialog.
  buttonSave.setListener(new ClickListener() { void onButtonClick(Button b) { openFileDialog("SAVE"); } });
  buttonLoad.setListener(new ClickListener() { void onButtonClick(Button b) { openFileDialog("LOAD"); } });
  buttonExport.setListener(new ClickListener() { void onButtonClick(Button b) { openFileDialog("EXPORT"); } });
}

// Loads the highlighted column onto the neck and sets the P.MUTE toggle to match it.
// If the tab is empty, the neck and the toggle are left as they are.
void loadHighlightedChord() {
  if (tab.chords.isEmpty())
    return;
  neck.selectedChord = tab.getHighlightedChord();
  togglePalmMute.isActive = neck.selectedChord.palmMute;
}

// Main loop, runs every frame: refresh hover states, then draw everything.
void draw() {
  background(C_BG);
  handleChosenFile();
  
  neck.update();
  neck.draw();
  tab.draw();
  drawInfoLine();
  
  for (Button b : uiElements) {
    b.update();
    b.draw();
  }
}

// Line between the neck and the tab: mouse help on the left, last message on the right.
void drawInfoLine() {
  float infoY = (neck.y + neck.h + tab.y) / 2;
  fill(C_TEXT);
  textSize(14);
  textAlign(LEFT, CENTER);
  text("Left click: note    Right click: muted string (x)    Wheel on the tab: scroll    Esc: quit", tab.x, infoY);
  textAlign(RIGHT, CENTER);
  text(message, tab.x + tab.w, infoY);
}

// Scrolls the tab, 3 columns per wheel step.
void mouseWheel(MouseEvent event) {
  if (tab.isHovered()) tab.scrollTo(tab.scrollColumn + event.getCount() * 3);
}

// Dragging the scrollbar of the tab
void mousePressed() {
  tab.isDragging = tab.isScrollbarHovered();
  if (tab.isDragging) tab.scrollToMouse();
}

void mouseDragged() {
  if (tab.isDragging) tab.scrollToMouse();
}

void mouseReleased() {
  tab.isDragging = false;
}

// Processing quits on Esc. With unsaved changes, the first press only shows a warning.
void keyPressed() {
  if (key == ESC && !canDiscardChanges("press Esc")) key = 0;
}

// Called by Processing on each mouse click: handles the neck first, then the buttons.
void mouseClicked() {
  if (neck.isHovered()) {
     neck.onClick(mouseButton == RIGHT);
     // Single-note mode: the clicked note goes straight into the tab.
     if (!neck.selectMultiple) {
       tab.add(neck.selectedChord.chord, togglePalmMute.isActive);
     }
  }
  
  for (Button b : uiElements) {
    if (b.checkClick()) break; // Prevent clicking multiple overlapping elements
  }
}
