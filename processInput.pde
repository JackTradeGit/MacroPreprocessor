enum ParseState{
  Entry,
  If_True,
  If_False,
  If_Skip,
  Switch_Look,
  Switch_Taken,
  Switch_Skip,
  Begin_Search,
  Begin_Loop,
}

void processInput(int depth_, ParseState state_, boolean preIncLine) throws Exception{ // current depth of if statements for debuging
  ParseState state = state_; // state machines FTW!
  int curDepth = depth_;
  
  if(preIncLine){ incLineIndex(); } // .if, .switch, and .begin need to move to the next line, while also going a layer deeper in processInput...
  
  for(; getLineIndex() < getFileLength(); incLineIndex()){
    CurrentLineOutput = getLine();
    setCharacterIndex(0);
    Token token = getNextToken(false, false);
    String TokString = token.toString();
    if(TokString.length() > 0){
      if(TokString.charAt(0) == ';'){ // skip comment-only lines
        if(maintainComments){ _output.append(getLine()); }
        popFileIfLastLine();
        continue;
      }
    }
    boolean skip = true;
    logVerbose(Log.Minimum, Log.Function, Log.Console, "[" + getLineIndex() + "]{" + state.name() + "}<" + TokString + "> " + getLine());
    
    switch(state){
      case Entry:
        switch(TokString){
          case ".include": checkIncludeFile(); break; // include a file and parse its contents
          case ".import": checkImportFile(); break; // import a file but ignore its contents
          case ".once": setupFileOnce(); break; // let this file only be .included once
          case ".if": doIf(depth_); break;
          case ".let": parseLet(); break; // let/set? - set a variable that can be modified
          case ".equ": break; // equate - create a constant that can't be modified, outputs error if .let/.set/.equ afterwards
          case ".set": break; // set a global variable, .let would become temporary variable setting
          case ".macro": buildMacro(); break;
          case ".switch": doSwitch(depth_); break;
          case ".begin": doBegin(depth_); break;
          case "/*": cleanMultilineComments(); break;
          default: skip = checkMacros(TokString); break;
        }
        break;
      
      case If_True: // if statement true
        switch(TokString){
          case ".include": checkIncludeFile(); break;
          case ".import": checkImportFile(); break;
          case ".once": setupFileOnce(); break;
          case ".if": doIf(depth_); break;
          case ".else": case ".elseif": state = ParseState.If_Skip; break;
          case ".endif": return;
          case ".let": parseLet(); break;
          case ".macro": buildMacro(); break;
          case ".switch": doSwitch(depth_); break;
          case ".begin": doBegin(depth_); break;
          case "/*": cleanMultilineComments(); break;
          default: skip = checkMacros(TokString); break;
        }
        break;
      
      case If_False: // if statement false
        switch(TokString){
          case ".if": curDepth++; break;
          case ".elseif": if(curDepth == depth_){ state = checkElseIf(); } break;
          case ".else": if(curDepth == depth_){ state = ParseState.If_True; } break;
          case ".endif": curDepth--; if(curDepth < depth_){ return; } break;
          case "/*": cleanMultilineComments(); break;
          default: break;
        }
        break;
      
      case If_Skip: // skip all until .endif
        switch(TokString){
          case ".if": curDepth++; break;
          case ".endif": curDepth--; if(curDepth < depth_){ return; } break;
          case "/*": cleanMultilineComments(); break;
          default: break;
        }
        break;
      
      case Switch_Look: // scan through lines looking for .case or .default
        switch(TokString){
          case ".case": state = checkCase(state); break;
          case ".default": state = ParseState.Switch_Taken; break;
          case ".endsw": popSwitchArg(); return;
          case "/*": cleanMultilineComments(); break;
          default: break;
        }
        break;
        
      case Switch_Taken: // case was found, output contents until .case, .default, or .endsw
        switch(TokString){
          case ".include": checkIncludeFile(); break;
          case ".import": checkImportFile(); break;
          case ".once": setupFileOnce(); break;
          case ".if": doIf(depth_); break;
          case ".let": parseLet(); break;
          case ".macro": buildMacro(); break;
          case ".switch": doSwitch(depth_); break;
          case ".case": case ".default": break;
          case ".break": state = ParseState.Switch_Skip; break;
          case ".endsw": popSwitchArg(); return;
          case ".begin": doBegin(depth_); break;
          case "/*": cleanMultilineComments(); break;
          default: skip = checkMacros(TokString); break;
        }
        break;
        
      case Switch_Skip: // skip all lines until .endsw is found
        switch(TokString){
          case ".switch": curDepth++; break;
          case ".endsw": curDepth--; if(curDepth < depth_){ popSwitchArg(); return; } break;
          case "/*": cleanMultilineComments(); break;
          default: break;
        }
        break;
      
      case Begin_Search:
        switch(TokString){
          case ".begin": curDepth++; break;
          case ".until":
          case ".repeat": curDepth--; if(curDepth < depth_){ doBeginEnd(); state = ParseState.Begin_Loop; } break;
          case "/*": cleanMultilineComments(); break;
          default: break;
        }
        break;
      
      case Begin_Loop:
        switch(TokString){
          case ".include": checkIncludeFile(); break;
          case ".import": checkImportFile(); break;
          case ".once": setupFileOnce(); break;
          case ".if": doIf(depth_); break;
          case ".let": parseLet(); break;
          case ".macro": buildMacro(); break;
          case ".switch": doSwitch(depth_); break;
          case ".begin": doBegin(depth_); break;
          case ".while": if(!checkIf(true)){ popBegin(); return; } break;
          case ".until": if(checkIf(true)){ popBegin(); return; }else{ setLineIndex(peekBegin()); } break;
          case ".repeat": setLineIndex(peekBegin()); break;
          case "/*": cleanMultilineComments(); break;
          default: skip = checkMacros(TokString); break;
        }
        break;
    }
    
    outputLine(skip);
    popFileIfLastLine();
  }
}
