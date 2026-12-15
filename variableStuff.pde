enum TokenType{
  Integer,
  Float, // might need to be converted to hex format for some assemblers
  Boolean,
  String,
  Char, // to be used for character arithmetic (sbc 'A' - '0')
  Byte, // for db (Define Byte)
  Word, // for dw (Define Word)
  RWord, // for drw (Define Reverse Word)
  Struct, // struct with named members (variables)
  Array, // array of unnamed variables
  Argument, // macro argument
  Variable, // global variable
  Function, // built-in function
  StackFunction, // stack function
  FileFunction, // file functions
  Builtin, // built-in variables
  Error, // error output
  Expression, // Expression to be evaluated by Quark's Jasmine
}

class Token{
  TokenType Type;
  String String;
  int Integer;
  float Float;
  boolean Boolean;
  char Char;
  boolean isNumber;
  boolean hasIndex = false;
  int nextIndex;
  
  Token(String s){
    String = s;
    Type = TokenType.String;
  }
  
  Token(int i){
    Integer = i;
    isNumber = true;
    Type = TokenType.Integer;
  }
  
  Token(float f){
    Float = f;
    isNumber = true;
    Type = TokenType.Float;
  }
  
  Token(boolean b){
    Boolean = b;
    isNumber = true;
    Type = TokenType.Boolean;
  }
  
  Token(String s, int i){
    String = s;
    Integer = i;
    isNumber = true;
    Type = TokenType.Integer;
  }
  
  Token(String s, float f){
    String = s;
    Float = f;
    isNumber = true;
    Type = TokenType.Float;
  }
  
  Token(String s, boolean b){
    String = s;
    Boolean = b;
    isNumber = false;
    Type = TokenType.Boolean;
  }
  
  Token(TokenType t, String s){
    String = s;
    Type = t;
  }
  
  TokenType getType(){
    return Type;
  }
  
  boolean isType(TokenType t){
    return Type == t;
  }
  
  boolean hasIndex(){
    return hasIndex;
  }
  
  int getIndex(){
    return nextIndex;
  }
  
  void setIndex(int i){
    hasIndex = true;
    nextIndex = i;
  }
  
  //Token updateNumber(String action, Token secondVar){
  //  if(!Number){ log(Log.Always, Log.Error, Log.Output, "Token.updateNumber: Token Var1 type \"" + type() + "\" is not a number"); return this; }
  //  if(!secondVar.Number){ log(Log.Always, Log.Error, Log.Output, "Token.updateNumber: Token Var1 type \"" + secondVar.type() + "\" is not a number"); return this; }
  //  if(Type == TokenType.Float || secondVar.Type == TokenType.Float){
  //    switch(action){
  //      case "&=": // Bitwise AND
  //      case "|=": // Bitwise OR
  //      case "^=": // Bitwise XOR
  //      case "<<=": // Shift Left
  //      case ">>=": // Arithmetic Shift Right (Maintain Sign Bit)
  //      case ">>>=": // Logical Shift Right (Zero Sign Bit)
  //        log(Log.Always, Log.Error, Log.Output, "Token.updateNumber: " + action + " is an invalid action for floats!");
  //        return this;
  //    }
  //  }
  //  switch(Type){
  //    case Integer:
  //      switch(secondVar.Type){
  //        case Integer:
  //          switch(action){
  //            case "+=": Integer += secondVar.Integer; return this; // Addition
  //            case "-=": Integer -= secondVar.Integer; return this; // Subtraction
  //            case "*=": Integer *= secondVar.Integer; return this; // Multiplication
  //            case "/=": Integer /= secondVar.Integer; return this; // Division
  //            case "%=": Integer %= secondVar.Integer; return this; // Modulo
  //            case "**": Integer = (int)pow(Integer, secondVar.Integer); return this; // Exponent
  //            case "&=": Integer &= secondVar.Integer; return this; // Bitwise AND
  //            case "|=": Integer |= secondVar.Integer; return this; // Bitwise OR
  //            case "^=": Integer ^= secondVar.Integer; return this; // Bitwise XOR
  //            case "<<=": Integer <<= secondVar.Integer; return this; // Shift Left
  //            case ">>=": Integer >>= secondVar.Integer; return this; // Arithmetic Shift Right (Maintain Sign Bit)
  //            case ">>>=": Integer >>>= secondVar.Integer; return this; // Logical Shift Right (Zero Sign Bit)
  //            case "=": Integer = secondVar.Integer; return this; // Assignment
  //          }
          
  //        case Float:
  //          Type = TokenType.Float; // convert this Token to a float...
  //          switch(action){
  //            case "+=": Float = Integer + secondVar.Float; return this; // Addition
  //            case "-=": Float = Integer - secondVar.Float; return this; // Subtraction
  //            case "*=": Float = Integer * secondVar.Float; return this; // Multiplication
  //            case "/=": Float = Integer / secondVar.Float; return this; // Division
  //            case "%=": Float = Integer % secondVar.Float; return this; // Modulo
  //            case "**": Float = pow(Integer, secondVar.Float); return this; // Exponent
  //            case "=": Float = secondVar.Float; return this; // Assignment
  //          }
  //      }
      
  //    case Float:
  //      switch(secondVar.Type){
  //        case Integer:
  //          switch(action){
  //            case "+=": Float += secondVar.Integer; return this; // Addition
  //            case "-=": Float -= secondVar.Integer; return this; // Subtraction
  //            case "*=": Float *= secondVar.Integer; return this; // Multiplication
  //            case "/=": Float /= secondVar.Integer; return this; // Division
  //            case "%=": Float %= secondVar.Integer; return this; // Modulo
  //            case "**": Float = pow(Float, secondVar.Integer); return this; // Exponent
  //            case "=": // Assignment
  //              Type = TokenType.Integer; // convert this Token to a integer...
  //              Integer = secondVar.Integer;
  //              return this;
  //          }
          
  //        case Float:
  //          switch(action){
  //            case "+=": Float += secondVar.Float; return this; // Addition
  //            case "-=": Float -= secondVar.Float; return this; // Subtraction
  //            case "*=": Float *= secondVar.Float; return this; // Multiplication
  //            case "/=": Float /= secondVar.Float; return this; // Division
  //            case "%=": Float %= secondVar.Float; return this; // Modulo
  //            case "**": Float = pow(Float, secondVar.Float); return this; // Exponent
  //            case "=": Float = secondVar.Float; return this; // Assignment
  //          }
  //      }
  //  }
  //  log(Log.Always, Log.Error, Log.Output, "Token.updateNumber: " + action + " is an unknown action!");
  //  return this;
  //}
  
  boolean isNumber(){
    return isNumber;
  }
  
  String TypeName(){
    return Type.name();
    //switch(Type){
    //  case Integer: return "Integer";
    //  case Float: return "Float";
    //  case Argument: return "Argument";
    //  case Variable: return "Variable";
    //  case Function: return "Function";
    //  case Error: return "Error";
    //  case String:  return "String";
    //  case Char:  return "Char";
    //  default: return "Unkown";
    //}
  }
  
  int toInteger(){
    switch(Type){
      case Integer: return Integer;
      case Float: return (int)Float;
      default: return 0;
    }
  }
  
  String toString(){
    switch(Type){
      case Integer: return str(Integer);
      case Float: return str(Float);
      case Boolean: return str(Boolean);
      case Expression: return String;
      case Argument:
      case Variable:
      case Function:
      case Error:
      case String: return String;
      default: return "";
    }
  }
  
  void setString(String s){
    if(Type == TokenType.String){
      String = s;
    }
  }
}

Token getNumberVarAsToken(String variable) throws Exception{
  return parseVariables(_Vars.hasKey(variable) ? _Vars.get(variable) : "", true, true);
}

void parseLet() throws Exception{
  parseLet(getNextToken(true, false).toString(), getNextToken(true, false).toString(), getNextToken(true, true));
}

void parseLet(String variable, String action, Token secondToken) throws Exception{
  //println("parseLet: [" + variable + "](" + parseVariables(_Vars.hasKey(variable) ? _Vars.get(variable) : "0", true, true) + ") " + action + " [" + secondToken + "](" + parseVariables(_Vars.hasKey(secondToken.toString()) ? _Vars.get(secondToken.toString()) : "0", true, true) + ")");
  switch(action){
    case "++":
      updateVariable(variable, str(getNumberVarAsToken(variable).toInteger() + 1));
      //updateVariable(variable, getNumberVarAsToken(variable).updateNumber("+", new Token("1", 1)).getNumber());
      return;
    
    case "--":
      updateVariable(variable, str(getNumberVarAsToken(variable).toInteger() - 1));
      //updateVariable(variable, getNumberVarAsToken(variable).updateNumber("-", new Token("1", 1)).getNumber());
      return;
  }
  
  Token firstVar = getNumberVarAsToken(variable);
  Token secondVar;
  if(secondToken.isType(TokenType.Expression)){
    //println("here @ " + getLineIndex() + " in " + getFile().file);
    Expression expr = Compile.expression(stripStr(secondToken.toString()), false); // get expression to eval
    secondVar = answerToStr("parseLet", "secondToken", expr.eval().answer()); // then eval it and grab answer
    if(secondVar.isType(TokenType.Error)){
      appendOutput("\\!{parseLet: (" + variable + " " + action + " \"" + secondToken + "\") is of unknown type!}");
      return;
    }
  }else{
    secondVar = parseVariables(secondToken.toString(), true, true);
  }
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseLet: [" + variable + "](" + firstVar + ") " + action + " [" + secondToken + "](" + secondVar + ")");
  
  if(firstVar.isNumber() && secondVar.isNumber()){
    updateVariable(variable, str(parseLet(firstVar.toInteger(), action, secondVar.toInteger())));
    //updateVariable(variable, firstVar.updateNumber(action, secondVar).getNumber());
  }else{
    switch(action){
      case "+=":
        if(_Vars.hasKey(variable)){ updateVariable(variable, _Vars.get(variable) + secondVar.toString()); }
        else{ updateVariable(variable, secondVar.toString()); }
        break;
      
      case "-=":
        if(_Vars.hasKey(variable)){ updateVariable(variable, _Vars.get(variable).replace(secondVar.toString(), "")); }
        break;
      
      case "=":
        // println(".let " + variable + " = " + secondVar.String);
        if(secondToken.isType(TokenType.Expression)){
          updateVariable(variable, secondVar.toString());
        }else{
          updateVariable(variable, parseVariables(secondToken.toString(), false, true).toString());
        }
        break;
    }
  }
}

// TODO: would it make more sense for parseLet to handle int/float stuff and return a VariableReturn?
int parseLet(int firstVar, String action, int secondVar){
  switch(action){
    case "+=": return firstVar + secondVar; // Addition
    case "-=": return firstVar - secondVar; // Subtraction
    case "*=": return firstVar * secondVar; // Multiplication
    case "/=": return firstVar / secondVar; // Division
    case "%=": return firstVar % secondVar; // Modulo
    case "&=": return firstVar & secondVar; // Bitwise AND
    case "|=": return firstVar | secondVar; // Bitwise OR
    case "^=": return firstVar ^ secondVar; // Bitwise XOR
    case "<<=": return firstVar << secondVar; // Shift Left
    case ">>=": return firstVar >> secondVar; // Arithmetic Shift Right (Maintain Sign Bit)
    case ">>>=": return firstVar >>> secondVar; // Logical Shift Right (Zero Sign Bit)
    case "=": return secondVar; // Assignment
    default:
      log(Log.Always, Log.Error, Log.Output, "parseLet: " + action + " is an unknown action!");
      return secondVar;
  }
}

void createVariable(String var_, String value_, boolean overwrite){
  if(!_Vars.hasKey(var_) || overwrite){
    updateVariable(var_, value_);
  }
}

void updateVariable(String var_, String value_){
  _Vars.set(var_, value_);
  
  if(var_.startsWith("__")){
    value_ = stripStr(value_); // strip leading and trailing "
    switch(var_){
      //case "__ext_db": ext_db = value_; break;
      case "__baseIncludePath": // can't be set by code, only by command line arg!
        break; // still have to eat the attempt to set, lest the actual value get munged...
      
      case "__strictPathTraversal":
        if(!strictPathTraversalSet){
          strictPathTraversal = splitFilepath(value_.replace("\"", ""));
          strictPathTraversalSet = true;
        }
        break;
      
      default:
        boolean valueBool = false;
    
        switch(value_.toLowerCase()){
          case "true": valueBool = true; break;
          case "false": break;
          default:
            Token tmp = null; // might want to do this at top of function, then switch on tmp.Type
            try{ tmp = parseVariables(value_, true, true); }
            catch(Exception e){ log(Log.Error, "How in the heck did you create an error while setting a variable!? " + e.toString()); }
            
            if(tmp != null && tmp.isNumber()){
              switch(var_){ // update numerical directive variables
                case "__minLogLevel": minLogLevel = tmp.toInteger(); break;
                case "__hyperVerboseOutput": hyperVerboseOutput = tmp.toInteger(); break;
              }
            }
            return;
        }
        
        switch(var_){ // update boolean directive variables
          case "__maintainComments": maintainComments = valueBool; break;
          case "__showLines": showLines = valueBool; break;
          case "__concatenateFiles": concatenateFiles = valueBool; break;
          case "__initEmptyStacks": initEmptyStacks = valueBool; break;
          case "__ignoreMacroRecreate": ignoreMacroRecreate = valueBool; break;
          case "__outputBinaryFile": outputBinaryFile = valueBool; break;
          case "__hexNotUnicode": hexNotUnicode = valueBool; break;
          case "__asmMultipleSplit": asmMultipleSplit = valueBool; break;
          case "__filePathSlashDir": filePathSlashDir = valueBool; break;
        }
        break;
    }
  }
}

//String getGlobalVariable(String name, boolean checkMacroArgs);
//String getMacroArgument(String name, boolean checkGlobalVars);

String getVariable(String name, boolean global) throws Exception{
  //println("getVariable: " + name + ", " + global);
  //println(getIndex());
  if(global && _Vars != null && _Vars.hasKey(name)){
    return _Vars.get(name);
  }else if(!global){
    MacroArg[] lineMacroArgs = CurrentMacroArgs;
    //print("lineMacroArgs: ");printArray(lineMacroArgs);
    if(lineMacroArgs != null && CurrentWorker.Macro != null){
      MacroArg[] curMacro = CurrentWorker.Macro.Args;
      //print("curMacro: ");print("<" + curMacro.length + ">");printArray(curMacro);
      for(int a = 0; a < curMacro.length; a++){
        // if(name is number)
        //   return curMacro[name.integer];
        //   // this would give us the ability to handle an unknown-at-asm-time amount of macro args
        //   // allowing us to pass an 'unlimited' amount of args to a macro, and then handle it in a loop
        //   // would the proper term be function overloading? even though its a macro?
        //   // might be easier to have a #function to get macro args by index rather than complicate getVariable()...
        // else if...
        if(curMacro[a].Name.equals(name)){
          if(a >= lineMacroArgs.length || lineMacroArgs[a].Name.length() == 0){ // ["this","is","a"], ["this","","","token"]
            if(curMacro[a].Value != null){ return curMacro[a].Value; }
            else{ return "\\!{macro arg '" + name + "' does not have a default value!}"; }
          }else{
            return parseVariables(lineMacroArgs[a].Name, true, true).toString();
          }
        }
      }
    }
  }
  
  return "\\!{getVariable:unknown_" + (global ? "var" : "arg") + ", " + name + "}";
}

String getBuiltin(String name){
  switch(name){
    case "@": return str(getLineIndex()); // get current file index
    case "*": return str(_output.size() + 1); // get total output line count
    case "filename": return CurrentWorker.File.file.Name; // get current file name
    case "argc": return str(CurrentMacroArgs != null ? CurrentMacroArgs.length : 0); // how many args does this macro instance have?
    case "versionMajor": return _version_major; // allow getting the version of the program
    case "versionMinor": return _version_minor; // allow getting the version of the program
    case "versionPatch": return _version_patch; // allow getting the version of the program
    case "versionRC": return _version_preRelease; // allow getting the version of the program
    case "version": return _VERSION; // allow getting the version of the program
  }
  
  return "\\!{getBuiltin:unknown_var, " + name + "}";
}

/*
  %identifier = macro argument
  %%id = global variable
  %?id = drop '?' and pass un-parsed "%id" onwards (allows deferring var parsing through several macros or assignments)
  %??id = drop one '?' and pass "%?id"
  %#id = drop leading "%#" and padd "id" (allows building macros with macros)
  %?#id = drop '?' and pass "%#id"
  
  change syntax? to \%{identifier} or? \%identifier%
    allows picking out stuff from anywhere in the code (strings, labels, args, etc.)
    and allows adding extra stuff \%{passCount, identifier}
    maybe seperate symbol per type? (\% = macro arg, \& = global var, \# = built-in function)
      macro arg would be \%{identifier} or? \%identifier%
      global var would be \&{identifier} or? \&identifier&
      built-in functions syntax could be \#{func, (arg, arg2)} or? \#func{arg1, arg2} or? \#func{arg1, arg2}#
      using {} grabs attention better...
*/

Token parseVariables(String line, boolean parseNum, boolean allowEscape) throws Exception{ // going through entire line to convert remaining bits into final output
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseVariables: " + line);
  if(line == null){ return null; } // new VariableReturn("");
  String value = "";
  
  for(int i = 0; i < line.length(); i++){
    char c = line.charAt(i);
    
    switch(c){
      case '\\':
        if(allowEscape == true){
          logVerbose(Log.Minimum, Log.Function, Log.Console, "parseVariables:cleanEscape");
          Token output = cleanEscape(line, i, true);
          i = output.getIndex();
          value += output.toString();
        }else{
          value += c;
        }
        break;
      
      default:
        value += c;
        break;
    }
  }
  
  if(parseNum && value.length() > 0){ // TODO: figure out how to 'pass through' hex values and the like to output file!
    Token tmp = tryInt(value);
    if(tmp.isNumber()){ return tmp; }
  }
  
  return new Token(value);
}
