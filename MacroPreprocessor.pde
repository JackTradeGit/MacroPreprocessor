// Developed in Processing 4.3.2 since I can't get Processing 4.5.4 working with CLI stuff...

import java.util.UUID; // used for generation of unique local labels
import java.util.Map; // used for handling of _TmpGlobalVars
import java.util.Arrays;
import java.io.File;
import java.util.Comparator;
import org.quark.jasmine.*; // used for complex expression evaluation (#eval)
import drop.*; // used for file/folder drag and drop

StringList _output;
String _outputFile;
PathReturn _baseIncludePath; // used to set the base path for includes, absolute/relative includes can still be used too
boolean _exit = false;
boolean _run = false;
StringDict _Vars; // variables that can be changed
StringDict _Equates; // variables that are set once and can't be changed
HashMap<String, String> _TmpGlobalVars; // ditto, but a way to easily save and restore global variables
ArrayList<HashMap<String, String>> _TmpGlobalVarsArr; // ditto, but a way to easily save and restore global variables
HashMap<String, StringList> Stacks; // hashmap of data stacks for use in complex preprocessing
HashMap<String, Struct> Structs; // hashmap of user defined structs
HashMap<String, Enum> Enums; // hashmap of user defined enums

StringList processedFiles;
StringList onlyOnceFiles;
boolean forceTest = false;

// How many changes, and how much effort, would it be to change _Vars, Stacks, and the other bits, to use Token's?

// boolean directive variables
boolean maintainComments = false; // should comments be passed on, or cleaned up
boolean showLines = false; // show all lines, including 'eaten' ones
boolean concatenateFiles = true; // combine all input files into one output file
boolean initEmptyStacks = false; // will an uninintialized stack be created on push, or generate an error?
boolean ignoreMacroRecreate = false; // will an overwritten macro output a warning?
boolean outputBinaryFile = false; // Do we use saveStrings() or spit out a binary file?
boolean hexNotUnicode = false; // do we output 0x??, or \\u{??} for escaped value?
boolean asmMultipleSplit = false; // do we interpret "\ " as a need to newline multiple ASM? I.E. rhi \ pla \ ply \ plx \ txi \ tyx \ tay
boolean filePathSlashDir = true; // are file path slashes \ (false) or / (true)
PathReturn strictPathTraversal; // .include and .import can't traverse to directories higher than this, can only be set once!
boolean strictPathTraversalSet = false; // when set to true, stops further setting of __strictPathTraversal

// integer directive variables
int hyperVerboseOutput = 0; // will all the println's in the universe be printed? (-1 = all, 0 = none)
int minLogLevel = 0; // what's the minimum level of log that will be output? (-1 = all, 0 = none)

PathReturn CurrentDirectory; // current working directory for file includes...
String CurrentLineOutput; // current working line for output
StringList _switch_Args; // stack for switch arguments
ArrayList<String[]> _while_Args; // stack for while loop arguments
ArrayList<int[]> _begin_Args; // stack for .begin .again .while .repeat

SDrop drop;

//processing-java's directory must be added to PATH
//--sketch refers to the directory, not the file
//anything after --run is passed as args
//processing-java.exe --sketch=%~dp0 --run 123 123

// takes in .asm files (w/ includes) and outputs single .obj file

/*
  has to handle includes as well, but should be able to be told not to bother
    #pragma noFloats #include "path/file.ext"
    #include "path/file.ext"
  needs to be told what needs to be converted, and how
    convert to hexadecimal (binary)
      f8(1234.5678)   8 bit floating point number - Quarter-Precision Float (1 byte)
      f16(1234.5678) 16 bit floating point number - Half-Precision Float (2 bytes)
      f32(1234.5678) 32 bit floating point number - Float (4 bytes)
      f64(1234.5678) 64 bit floating point number - Double (8 bytes)
*/

String _program_name = "Macro Preprocessor";
String _version_major = "5";
String _version_minor = "12";
String _version_patch;// = "1";
String _version_preRelease; // = "1"
String[] _version = {_version_major, _version_minor, _version_patch, _version_preRelease};
String _VERSION = buildVersion(_version);
void setup(){
  println(_program_name + " " + _VERSION);
  println("sketchPath() = " + sketchPath());
  
  initCore();
  
  boolean showHelp = false;
  
  if(args != null){ // allows input from command line
    for (int i = 0; i < args.length && !_exit; i++) {
      String arg = args[i];
      print(arg);
      switch(arg){
        case "--input":
          arg = args[++i]; // get source file
          File extFile = new File(sketchPath(arg + ".asm"));
          if(extFile.exists()){
            PathReturn filename = splitFilepath(arg + ".asm");
            CurrentDirectory = filename;
            println(" " + filename + " [" + filename.Reverse + "]");
            _outputFile = filename.getPath() + filename.Name + ".obj";
            println("--input Arg: Loading " + splitFilepath(sketchPath()), filename);
            getNewFile(splitFilepath(sketchPath()), filename);
            _exit = false;
            _run = true;
          }else{
            println("Error: file passed to --input does not exist! [" + arg + ".asm]");
            showHelp = true;
            _exit = true;
            _run = false;
          }
          break;
        
        case "--basePath":
          arg = args[++i]; // get base directory of current folder
          _baseIncludePath = splitFilepath(arg.replace("\"", ""));
          println(": " + arg);
          break;
        
        //case "--output": // set output directory for generated files
        //case "--outputFormat": // set outputBinaryFile (-> outputType) to a type [string, binary, etc.]
        //case "--concatFiles": // set concatenateFiles to boolean true/false
        //case "--hexNotUcode": // set hexNotUnicode to boolean true/false
        
        case "--var":
          arg = args[++i]; // get name=value
          print(" " + arg);
          String[] pair = split(arg, '=');
          if(pair.length != 2){
            println(" - bad var assignment! - " + arg);
            showHelp = true;
          }else{
            println(" - set variable \"" + pair[0] + "\" to \"" + pair[1] + "\"");
            updateVariable(pair[0], pair[1]);
          }
          break;
        
        case "--help":
          showHelp = true;
          _exit = true;
          _run = false;
          break;
        
        case "--force-test":
          forceTest = true; // Used to make the tests generate their own 'Compare' files...
          break;
        
        case "--self-test":
          println(" - Attempting self-test...");
          File tests_Source = new File(sketchPath("Tests/Source")); // Test source files
          File tests_Destination = new File(sketchPath("Tests/Destination")); // Test output directory
          File tests_Compare = new File(sketchPath("Tests/Compare")); // File to compare outputs to
          
          if(!tests_Source.exists() || !tests_Destination.exists() || !tests_Compare.exists()){
            log(Log.Error, "One or more of the 'Tests' directories do not exist!");
            if(!tests_Source.exists()){ log(Log.Error, "Tests/Source does not exist!"); }
            if(!tests_Destination.exists()){ log(Log.Error, "Tests/Destination does not exist!"); }
            if(!tests_Compare.exists()){ log(Log.Error, "Tests/Compare does not exist!"); }
            _exit = true;
            continue;
          }
          
          File[] testFiles = getFiles(tests_Source, true);
          log(Log.Normal, "Total tests to run: " + testFiles.length);
          int testsPassed = 0;
          
          for(int j = 0; j < testFiles.length; j++){
            initCore();
            initBuiltinVars(true);
            
            String testName = split(testFiles[j].getName(), '.')[0];
            File testCompare = new File(tests_Compare + "/" + testName + ".bin");
            
            if(forceTest || testCompare.exists()){
              println(); log(Log.Normal, "Running test [" + testName + "] " + (j + 1) + "/" + testFiles.length);
              _outputFile = tests_Destination + "/" + testName + ".bin";
              
              PathReturn filename = splitFilepath(testFiles[j].getName());
              CurrentDirectory = filename;
              getNewFile(splitFilepath(tests_Source.getAbsolutePath()), filename);
              
              startProcess(false);
              
              if(testCompare.exists()){
                byte[] fileCompare = loadBytes(testCompare);
                byte[] fileDestination = loadBytes(_outputFile);
                
                boolean testPassed = Arrays.equals(fileCompare, fileDestination);
                if(testPassed){
                  log(Log.Normal, "Test Passed!");
                  testsPassed ++;
                }else{
                  log(Log.Error, "Test Failed!");
                }
              }
            }else{
              log(Log.Error, "Test source file [" + testName + "] does not have a 'Compare' file!");
            }
          }
          
          println(); log(testsPassed == testFiles.length ? Log.Normal : Log.Error, "Tests passed: " + testsPassed + "/" + testFiles.length);
          _exit = true;
          _run = false;
          break;
        
        default:
          if(arg.contains("--") && i+1 < args.length){
            arg = args[++i];
            println(" " + arg + " = unknown arg!");
          }else{
            println(" = unknown arg!");
          }
          showHelp = true;
          _exit = true;
          _run = false;
          break;
      }
    }
  }else{
    File mainAsm = new File(sketchPath("main.asm")); // if run from the IDE, we'll either auto run a "main.asm" in the root dir...
    if(mainAsm.exists()){
      println("Main.asm Default: Loading main.asm");
      PathReturn filename = splitFilepath("main.asm");
      CurrentDirectory = filename;
      println(" " + filename + " [" + filename.Reverse + "]");
      _outputFile = filename.getPath() + filename.Name + ".obj";
      getNewFile(splitFilepath(sketchPath()), filename);
      _exit = false; // don't exit...
      _run = true; // ...and begin processing the file
    }else{
      //selectInput(prompt, callback, file, callbackObject) // Dialog name, callback function, initial location?, ??
      // , new File(sketchPath(), "/input/")
      selectInput("Select a file to preprocess:", "fileSelected"); // ...or enable selecting a file via the file browser
      drop = new SDrop(this); // do we just do drag and drop instead?
        // the Drop library as served by Processing wierdly has "Hello world two!" and "h" as debug outputs...
      _exit = false; // don't exit...
      _run = false; // ...and wait for file to be selected
    }
  }
  
  if(!_exit && _run){
    startProcess(true);
    _exit = true;
  }
  
  //for(int i = 0; i < Log.Foreground.length; i++){
  //  for(int j = 0; j < Log.Background.length; j++){
  //    print(Log.Foreground[i] + Log.Background[j] + "#");
  //  }
  //  println(Log.CTRL_ResetFG + Log.CTRL_ResetBG);
  //}
  
  if(showHelp){ printHelp(); }
  if(_exit){ exit(); }
  
  //testRPN();
}

void startProcess(boolean addHeader){
  int time = millis();
  
  if(addHeader){
    _output.append("; This .obj file was produced by: " + _program_name + " " + _VERSION); // append some data to the start of the output file
    _output.append("; " + getLabelUUID());
    _output.append(""); _output.append("");
  }
  
  initBuiltinVars(false);
  
  try{ // make every child function throw Exception?
    // CurrentWorker.getLine(-1); // gives an easy error...
    processInput(0, ParseState.Entry, false);
  }catch(Exception e){ // allows for soft errors instead of hard ones...
    log(Log.Error, e.getMessage() + "\n" + STraceToStr(e.getStackTrace()));
  }
  
  print("Stacks: "); printArray(Stacks);
  print("Variables: "); printArray(_Vars);
  
  if(!outputBinaryFile){
    saveStrings(_outputFile, _output.toArray());
  }else{
    int totalBytes = 0;
    for(int i = 0; i < _output.size(); i++){
      totalBytes += _output.get(i).length(); // has to be done this way due to saveStrings appending \r\n after every line...
    }
    
    byte[] bytes = new byte[totalBytes];
    int index = 0;
    for(int i = 0; i < _output.size(); i++){
      String line = _output.get(i);
      for(int j = 0; j < line.length(); j++){
        bytes[index++] = (byte)line.charAt(j); // TODO: this does not account for multi-byte characters!
      }
    }
    
    saveBytes(_outputFile, bytes);
  }
  
  print("Total Macros: " + Macros.size());printArray(Macros);
  println("Total Macro Args Pushed: " + MacroArgsStack.size()); // should be 0 when done
  println("Base Path was: " + _baseIncludePath.toString());
  if(strictPathTraversalSet){ println("Strict Path was: " + strictPathTraversal.toString()); }
  print("Files processed: ");printArray(processedFiles);
  
  println("Output file: " + _outputFile);
  println("program ran for: " + (millis() - time) + " millis.");
}

String STraceToStr(StackTraceElement[] STrace){
  String out = "";
  for(int i = 0; i < STrace.length; i++){
    out += STrace[i].toString() + "\n";
  }
  return out;
}

void fileSelected(File selection){
  if(selection == null){
    //println("Did not select file to process");
    //printHelp();
    //exit(); // don't exit, let drop take over...
  }else{
    PathReturn filename = splitFilepath(selection.getName());
    CurrentDirectory = filename;
    println(" " + filename + " [" + filename.Reverse + "]");
    _outputFile = new File(selection.getParent(), filename.Name + ".obj").toString();
    println("File Selected: Loading " + splitFilepath(selection.getParent()), filename);
    getNewFile(splitFilepath(selection.getParent()), filename);
    startProcess(true);
    exit();
  }
}

void dropEvent(DropEvent theDropEvent){
  if(theDropEvent.isFile()){
    File myFile = theDropEvent.file();
    if(myFile.isDirectory()){ // how do we handle being passed a directory? do we look for a "Main.asm" and use that?
      //println(myFile.listFiles()); // list the directory, not recursive, with the File api. returns File[].

      //println(theDropEvent.listFilesAsArray(myFile,true)); // list the directory recursively with listFilesAsArray. returns File[]
      
      //println(theDropEvent.listFilesAsArray(myFile,2)); // list the directory and control the depth of the search. returns File[]
    }else if(myFile.isFile()){
      PathReturn filename = splitFilepath(myFile.getName());
      CurrentDirectory = filename;
      println(" " + filename + " [" + filename.Reverse + "]");
      _outputFile = new File(myFile.getParent(), filename.Name + ".obj").toString();
      println("File Selected: Loading " + splitFilepath(myFile.getParent()), filename);
      getNewFile(splitFilepath(myFile.getParent()), filename);
      startProcess(true);
      //exit();
    }else{
      println("How did you manage to drop a file that isn't a file!?");
    }
  }
}

FileHolder getFile(){
  return CurrentWorker.File;
}

int getCharacterIndex(){
  return CurrentWorker.CharacterIndex;
}

void setCharacterIndex(int i){
  CurrentWorker.CharacterIndex = i;
}

void incCharacterIndex(){
  CurrentWorker.CharacterIndex++;
}

int getLineIndex(){
  return CurrentWorker.LineIndex;
}

void setLineIndex(int i){
  CurrentWorker.LineIndex = i;
}

void incLineIndex(){
  CurrentWorker.LineIndex++;
}

void decLineIndex(){
  CurrentWorker.LineIndex--;
}

String getLine(){
  return CurrentWorker.getLine(CurrentWorker.LineIndex);
}

int getLineLength(){
  return getLine().length();
}

int getFileLength(){
  return CurrentWorker.getLength();
}

String getFileName(){
  return CurrentWorker.getFileName();
}

void appendOutput(String line){
  if(showLines){ // possibly show where it came from, and then...
    line += getTrace();
  }
  _output.append(line); // ...append it to the output.
}

String getTrace(){ // if we're in a macro, this needs to traverse up the file stack until it hits an actual file
  //String out = getFileName() + " @ " + (getIndex()+1);
  //if(CurrentWorker.Type == WorkerType.Macro){
    
  //}
  return "\t\t\t\t; " + CurrentWorker.getOrigin() + getFileName() + " @ " + (getLineIndex()+1);
}

String getLastOutputLine(){
  if(_output.size() > 0){
    return _output.get(_output.size() - 1);
  }
  return "";
}

void printHelp(){
  println("Supported command line options:");
  println();
  println("--help - Show this helpful(?) text...");
  println();
  println("--input=<file.ext> - Specify the input file.");
  println("\tOutput filename will be <input-filename>.obj");
  println("\t#include's will be opened and concatenated into a single output file.");
  println();
  println("--var <name=value> - Set a variable to a value.");
  println();
  println("--self-test [<name=value>] - Run tests to ensure Macro Preprocessor is correctly functioning.");
  println("\tThis feature has not been finished yet, and does not currently do anything...");
}

void initCore(){
  _output = new StringList();
  _Vars = new StringDict(); // variables that can be changed
  //_Equates; // variables that are set once and can't be changed
  _TmpGlobalVars = new HashMap<String, String>(); // ditto, but a way to easily save and restore global variables
  _TmpGlobalVarsArr = new ArrayList<HashMap<String, String>>(); // ditto, but a way to easily save and restore global variables
  Stacks = new HashMap<String, StringList>(); // hashmap of data stacks for use in complex preprocessing
  
  processedFiles = new StringList();
  onlyOnceFiles = new StringList();
  
  _switch_Args = new StringList(); // stack for switch arguments
  _while_Args = new ArrayList<String[]>(); // stack for while loop arguments
  _begin_Args = new ArrayList<int[]>(); // stack for .begin .again .while .repeat
  
  MacroStack = new ArrayList<Macro>(); // stack of macros for (nested) macros
  MacroArgsStack = new ArrayList<MacroArg[]>(); // stack of macro args for (nested) macros
  CurrentMacroArgs = null;
  Macros = new HashMap<String, Macro>(); // hashmap of defined macros
  
  Workers = new ArrayList<Worker>(); // how do we handle which file/macro we're currently working on!?
  CurrentWorker = null;
}

void initBuiltinVars(boolean overwrite){
  // boolean directive variables
  createVariable("__concatenateFiles", "true", overwrite);
  createVariable("__maintainComments", "false", overwrite);
  createVariable("__showLines", "false", overwrite);
  createVariable("__initEmptyStacks", "false", overwrite);
  createVariable("__ignoreMacroRecreate", "false", overwrite);
  createVariable("__outputBinaryFile", "false", overwrite);
  createVariable("__hexNotUnicode", "false", overwrite);
  createVariable("__asmMultipleSplit", "false", overwrite);
  createVariable("__filePathSlashDir", "true", overwrite);
  createVariable("__baseIncludePath", _baseIncludePath.toString(), overwrite);
  createVariable("__strictPathTraversal", _baseIncludePath.toString(), overwrite);
  strictPathTraversalSet = false;
  
  // integer directive variables
  createVariable("__hyperVerboseOutput", "0", overwrite);
  createVariable("__minLogLevel", "0", overwrite);
}
