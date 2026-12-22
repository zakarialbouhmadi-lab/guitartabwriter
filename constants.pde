// --- Global Application Constants ---

// Open string names, from high e (index 0) to low E (index 5). Used by Neck for its labels.
final String[] TUNING = {"e", "B", "G", "D", "A", "E"};

// --- Color Palette ---
// General
final color C_BG         = color(170);
final color C_TEXT       = color(50);
final color C_HIGHLIGHT  = color(220, 20, 20);

// Guitar neck (see Neck)
final color C_BOARD      = color(120, 75, 35);
final color C_NUT        = color(80, 50, 20);
final color C_FRET_WIRE  = color(180);
final color C_STRING     = color(200,180,50);
// Fret marker dots
final color C_INLAY      = color(200, 200, 200, 180);
// Translucent dot that follows the mouse on the neck
final color C_CURSOR     = color(220, 20, 20, 125);

// Buttons and toggles (see ui.pde).
// BASE = normal button or toggle OFF, ACTIVE = toggle ON.
final color C_BTN_DISABLED   = color(125);
final color C_BTN_BASE   = color(220, 20, 20);
final color C_BTN_HOVER  = color(170, 10, 10);
final color C_BTN_ACTIVE = color(20, 220, 20);
final color C_BTN_ACTIVE_HOVER = color(10, 170, 10);
final color C_BTN_TEXT   = color(255);
