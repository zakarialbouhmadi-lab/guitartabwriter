/*
 * Saving, loading and exporting the tab.
 *   SAVE / LOAD  .json file: the format of this program, can be edited again later
 *   EXPORT       .txt file: a normal text tab, to print or share (cannot be loaded back)
 *
 * The file dialogs run in another thread. So fileChosen() only stores the answer, and
 * handleChosenFile(), called by draw(), does the work. This way the tab never changes
 * while it is being drawn.
 */

// Last message shown to the user, on the line between the neck and the tab
String message = "";
// The file last saved or loaded; proposed as default in the dialogs
File tabFile = new File(System.getProperty("user.home"), "my_tab.json");
// Content of the tab when it was last saved or loaded; used to detect unsaved changes
String savedContent = "";
// Remembers which "unsaved changes" warning was shown, and for which content
String warnedFor = "";

// What the open dialog is for: "SAVE", "LOAD" or "EXPORT"; empty if no dialog is open
String dialogAction = "";
// Answer of the dialog; chosenFile is null if the user cancelled
volatile File chosenFile;
volatile boolean dialogDone = false;

// Opens the file dialog for one of the three actions.
void openFileDialog(String action) {
  if (!dialogAction.isEmpty()) return; // One dialog at a time
  if (action.equals("LOAD") && !canDiscardChanges("press LOAD")) return;

  dialogAction = action;
  if (action.equals("SAVE"))
    selectOutput("Save the tab (.json)", "fileChosen", tabFile);
  else if (action.equals("LOAD"))
    selectInput("Load a tab (.json)", "fileChosen", tabFile);
  else
    selectOutput("Export as text (.txt)", "fileChosen", new File(tabFile.getPath().replaceAll("(?i)\\.json$", "") + ".txt"));
}

// Called by Processing when the dialog closes (not in the drawing thread).
void fileChosen(File file) {
  chosenFile = file;
  dialogDone = true;
}

// Called every frame; does something only when a dialog has just been closed.
void handleChosenFile() {
  if (!dialogDone) return;
  dialogDone = false;
  String action = dialogAction;
  dialogAction = "";
  if (chosenFile == null) return;

  try {
    if (action.equals("SAVE")) saveTab(chosenFile);
    else if (action.equals("LOAD")) loadTab(chosenFile);
    else exportTab(chosenFile);
  } catch (Exception e) {
    println(e);
    message = action + " failed: " + chosenFile.getName();
  }
}

void saveTab(File file) {
  file = withExtension(file, ".json");
  if (file == null) return;
  if (!saveJSONObject(tab.toJSON(), file.getAbsolutePath()))
    throw new RuntimeException("Could not write " + file);
  tabFile = file;
  savedContent = tab.toJSON().toString();
  message = "Saved: " + file.getName();
}

void loadTab(File file) {
  tab.fromJSON(loadJSONObject(file));
  loadHighlightedChord();
  tabFile = file;
  savedContent = tab.toJSON().toString();
  message = "Loaded: " + file.getName();
}

void exportTab(File file) {
  file = withExtension(file, ".txt");
  if (file == null) return;
  saveStrings(file, tab.toText());
  message = "Exported: " + file.getName();
}

// Adds the extension if it is missing. The dialog did not ask about overwriting that
// other name, so if it already exists nothing is written and null is returned.
File withExtension(File file, String extension) {
  if (file.getName().toLowerCase().endsWith(extension)) return file;
  File full = new File(file.getPath() + extension);
  if (full.exists()) {
    message = full.getName() + " already exists: select it in the list to replace it";
    return null;
  }
  return full;
}

// Returns true if there are no unsaved changes, or if the user repeats the action
// after being warned. 'how' says what to do again, e.g. "press LOAD".
boolean canDiscardChanges(String how) {
  String content = tab.toJSON().toString();
  if (content.equals(savedContent) || warnedFor.equals(how + content)) return true;
  warnedFor = how + content;
  message = "Unsaved changes: " + how + " again to discard them";
  return false;
}
