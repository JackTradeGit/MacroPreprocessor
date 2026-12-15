String cleanUnicode(String input){ // \\{0022} counts as more characters than it should...
  String output = "";
  int state = 0;
  String code = "";
  for(int i = 0; i < input.length(); i++){
    char c = input.charAt(i);
    switch(state){
      case 0:
        switch(c){
          case '\\':
            state = 1;
            break;
          
          default:
            output += c;
            break;
        }
        break;
      
      case 1:
        switch(c){
          case 'u':
            state = 2;
            break;
          
          default:
            output += "\\" + c;
            state = 0;
            break;
        }
        break;
      
      case 2:
        if(isHex(c)){
          code += c;
        }else if(c == '}'){
          output += char(parseInt(code));
          code = "";
          state = 0;
        }
        break;
    }
  }
  
  return output;
}

String stripStr(String input){
  if(input == null){ return null; }
  input = input.startsWith("\"") ? input.substring(1) : input; // strip leading and trailing "
  return input.endsWith("\"") ? input.substring(0, input.length()-1) : input;
}

String lowerCase(String input){
  if(input == null){ return null; }
  return input.toLowerCase();
}

int checkBoolean(String input){
  switch(input.toLowerCase()){
    case "true": return 1;
    case "false": return 0;
    default: return -1;
  }
}

enum checkBooleanAction{
  AND,
  OR,
  XOR,
  NAND,
  NOR,
  XNOR,
}
String checkBoolean(MacroArg a, MacroArg b, checkBooleanAction action){
  int A = checkBoolean(a.Name);
  int B = checkBoolean(b.Name);
  
  if(A == -1 || B == -1){ return "\\!{checkBoolean: A or B input is not a bool!}"; }
  
  boolean output = false;
  switch(action){
    case AND: output = A + B == 2; break;
    case OR: output = A + B >= 1; break;
    case XOR: output = A != B; break;
    case NAND: output = A + B != 2; break;
    case NOR: output = A + B < 2; break;
    case XNOR: output = A == B; break;
  }
  
  return output ? "true" : "false";
}

Token answerToStrType(String func, String type, Answer answer){
  switch(type.toLowerCase()){
    case "boolean":
    case "bool":
      return new Token(answer.toBoolean()); // return a boolean
    case "integer":
    case "int":
      return new Token(answer.toInteger()); // return an int
    case "float":
      return new Token(answer.toFloat()); // return a float
    default:
      return new Token(TokenType.Error, "\\!{answerToStrType." + func + ": unknown return type \"" + type + "\"}");
  }
}

Token answerToStr(String func, String name, Answer answer){
  Object dumb = answer.value; // this is dumb, but also the only way to dynamically check what type the answer is?
  if(dumb instanceof Boolean){
    return new Token(answer.toBoolean());
  }else if(dumb instanceof Integer || dumb instanceof Float || dumb instanceof Double || dumb instanceof Long){
    return new Token(answer.toInteger());
  }else{
    return new Token(TokenType.Error, "\\!{answerToStr." + func + ": " + name + " is of unknown type! (" + answer.getClass().getSimpleName() + ")}");
  }
}

String buildVersion(String[] ver){
  String version = "V" + ver[0] + "." + ver[1]; // Vmajor.minor
  if(ver[2] != null){ version += "." + ver[2]; } // .patch
  if(ver[3] != null){ version += "-pr." + ver[3]; } // -pr.prerelease
  return version;
}

String[] splitVersion(String input){
  input = input.toLowerCase();
  input = input.startsWith("v") ? input.substring(1) : input; // strip leading 'V'
  
  String[] tmp = split(input, "."); // 2.2.0-pr.1 -> [2, 2, 0-pr, 1]
  
  if(tmp.length > 3){ // how do we handle 5.9-pr.1?
    tmp[2] = split(tmp[2], "-")[0]; // 0-pr -> 0
  }
  
  //String[] out = new String[4];
  //for(int i = 0; i < out.length && i < tmp.length; i++){
  //  out[i] = tmp[i];
  //}
  
  return tmp;
}

boolean compareVersions(String version, String action, String first, String second) throws Exception{
  version = stripStr(version);
  action = stripStr(action);
  first = stripStr(first);
  second = stripStr(second);
  //println("compareVersions: " + version + " " + action + " " + first + " " + second);
  logVerbose(Log.Minimum, Log.Function, Log.Console, "compareVersions: " + version + " " + action + " " + first + " " + second);
  if(version == null){ log(Log.Always, Log.Error, Log.Output, "compareVersions: version to check is required!"); return false; }
  if(action == null){ log(Log.Always, Log.Error, Log.Output, "compareVersions: action to try is required!"); return false; }
  if(first == null){ log(Log.Always, Log.Error, Log.Output, "compareVersions: version to check against is required!"); return false; }
  
  if(second != null){
    switch(action){
      case "<!=>": // not between or equal
        return compareVersions(version, "<", first, null) || compareVersions(version, ">", second, null);
      
      case "<=>": // between or equal
        return compareVersions(version, ">=", first, null) && compareVersions(version, "<=", second, null);
      
      case "<!>": // not between
        return compareVersions(version, "<=", first, null) || compareVersions(version, ">=", second, null);
      
      case "<>": // between
        return compareVersions(version, ">", first, null) && compareVersions(version, "<", second, null);
      
      default:
        log(Log.Minimum, Log.Warning, Log.Output, "compareVersions: only min is required to use #check/compareVer, max is unnecessary.");
        break;
    }
  }
  
  String[] verArr = splitVersion(version);
  String[] v1 = splitVersion(first);
  
  boolean cond = true;
  for(int i = 0; i < verArr.length && i < v1.length; i++){
    if(verArr[i] == null || v1[i] == null){
      cond = false;
      break;
    }
    logVerbose(Log.Minimum, Log.Function, Log.Console, "compareVersions: " + v1[i] + " : " + verArr[i]);
    cond &= v1[i].equals(verArr[i]); // _version == v1
  }
  
  logVerbose(Log.Minimum, Log.Function, Log.Console, "compareVersions: " + cond);
  
  switch(action){
    case "!=": // not same
      return !cond;
    
    case "==": // same
      return cond;
    
    case ">=": // greater than or equal
      if(cond == true){ return true; }
      action = ">";
      break;
    
    case "<=": // less than or equal
      if(cond == true){ return true; }
      action = "<";
      break;
    
    case "<!=>": // not between or equal
    case "<=>": // between or equal
    case "<!>": // not between
    case "<>": // between
      log(Log.Always, Log.Error, Log.Output, "compareVersions: checking between requires both min and max!");
      return false;
  }
  
  cond = false;
  switch(action){
    case ">": // greater than
      for(int i = 0; i < verArr.length; i++){
        if(checkIf(new Token(getArr(verArr, i)), new Token(">"), new Token(getArr(v1, i)), null, false)){
          cond = true;
          break; // break out of loop
        }
      }
      return cond;
    
    case "<": // less than
      for(int i = 0; i < verArr.length; i++){
        //println(verArr[i] + " < " + v1[i] + " = " + checkIf(verArr[i] != null ? verArr[i] : "-1", "<", v1[i] != null ? v1[i] : "-1", null, false));
        if(checkIf(new Token(getArr(verArr, i)), new Token("<"), new Token(getArr(v1, i)), null, false)){
          cond = true;
          break; // break out of loop
        }
      }
      return cond;
  }
  
  log(Log.Always, Log.Error, Log.Output, "compareVersions: " + action + " is an unknown action!");
  return false;
}

int getArr(String[] ver, int index){
  return ver.length > index && ver[index] != null ? int(ver[index]) : -1;
}

String getLabelUUID(){
  return UUID.randomUUID().toString().replace('-', '_');
}

boolean isAlpha(char c){
  return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
}

boolean isHex(char c){
  return isNumber(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F');
}

boolean isBinary(char c){
  return (c == '0' || c == '1' || c == '|');
}

boolean isOctal(char c){
  return c >= '0' && c <= '7';
}

boolean isNumber(char c){
  return c >= '0' && c <= '9';
}

boolean isWhitespace(char c){
  return c == ' ' || c == '\t' || c == '\n' || c == '\r';
}

String octalToHex(String input_){
  if(input_ == null){ return null; }
  int value = 0;
  for(int i = 0; i < input_.length(); i++){
    value <<= 3;
    value |= input_.charAt(i) - 0x30;
  }
  return hex(value,4);
}

void outputLine(boolean skip) throws Exception{
  if(skip == true){
    logVerbose(Log.Minimum, Log.Function, Log.Console, "outputLine skipped: \"" + CurrentLineOutput + "\"");
  }else{
    boolean empty = isLineEmpty(CurrentLineOutput);
    if(empty){ // the current line is blank...
      if(!isLineEmpty(getLastOutputLine())){ // ...but the last one wasn't...
        _output.append(""); // ...so output a blank line for aesthetics.
      }
    }else{ // the current line is not blank...
      String tmp = cleanComments(parseVariables(CurrentLineOutput, false, true).toString()); // ...so clean up any remaining escaped stuff or comments...
      if(tmp != null && tmp.length() > 0){ // ...and if not null or empty afterwards...
        appendOutput(tmp);
      }
    }
  }
}

boolean isLineEmpty(String line){
  if(line == null || line.strip().length() == 0){ return true; }
  for(int i = 0; i < line.length(); i++){
    char c = line.charAt(i);
    if(c == ';'){ return true; }
    if(!isWhitespace(c)){ return false; }
  }
  return true;
}

String cleanComments(String line){
  if(maintainComments){ return line; }
  String output = "";
  int state = 0;
  boolean inString = false;
  
  for(int i = 0; i < line.length() && state != -1; i++){
    char c = line.charAt(i);
    
    switch(c){
      case '"':
        output += c;
        inString = !inString;
        break;
      
      case ';':
        if(inString){
          output += c;
        }else{
          state = -1;
        }
        break;
      
      default:
        output += c;
        break;
    }
  }
  
  return output;
}

void cleanMultilineComments() throws Exception{
  int depth = 0;
  for(; getLineIndex() < getFileLength(); incLineIndex()){
    if(maintainComments){ _output.append("; " + getLine()); }
    setCharacterIndex(0);
    Token token = getNextToken(false, false);
    switch(token.toString()){
      case "/*":
        depth++; // handle nested multiline comments
        continue;
      
      case "*/":
        depth--;
        if(depth <= 0){
          //if(token.nextIndex < line.length()){ // this won't work due to processInput() always starting at beginning of line...
            //decIndex(); // need to --lineIndex due to being ++ on next iteration of processInput()
          //} // as such, code can't follow the "*/" of a multiline comment...
          return; // end of (nested) multiline comments
        }
        continue; // end of current nested multiline comment
    }
    
    //println(line + ":" + depth);
    while(token.hasIndex() && token.getIndex() < getLineLength()){ // handle multiline comments that exist on a single line
      switch(token.toString()){
        case "/*":
          depth++; // handle nested multiline comments
          break;
        
        case "*/":
          depth--;
          if(depth <= 0){
            //if(token.nextIndex < line.length()){ // this won't work due to processInput() always starting at beginning of line...
              //decIndex(); // need to --lineIndex due to being ++ on next iteration of processInput()
            //} // as such, code can't follow the "*/" of a multiline comment...
            return; // end of (nested) multiline comments
          }
          break; // end of current nested multiline comment
      }
      token = getNextToken(false, false); // get next token on same line
    }
  }
}

Token tryInt(String in) throws Exception{
  String output = "";
  int state = 0;
  boolean valid = true;
  //boolean isFloat = false;
  int type = -1; // -1 = no prefix, 0 = +, 1 = -, 2 = ~
  
  //println("<tryInt: " + in + ">");
  
  //perform self check on number overflow?
  //should work for any radix?
  //radix = 10;
  //notOverflow = intVal < (Integer.MAX_VALUE - digVal) / radix;
  //if(notOverflow){ intVal = (intVal * radix) + digVal; }
  //else{ } // value (would) overflow, therefore we need to error out
  
  char c = ' ';
  for(int i = 0; i < in.length(); i++){
    c = in.charAt(i);
    //print(state + ":" + c);
    switch(state){
      case 0:
        switch(c){
          case '0':
            state = 1;
            break;
          
          case ' ':
          case '\t':
            break;
          
          case '+': type = 0; break;
          case '-': type = 1; break;
          case '~': type = 2; break;
          
          default:
            output += c;
            state = 5;
            break;
        }
        break;
      
      case 1:
        switch(c){
          case 'x': // hexadecimal
            state = 2;
            break;
          
          case 'b': // binary
            state = 3;
            break;
          
          case 'o': // octal
            state = 4;
            break;
          
          //case '.': // float
          //  output += "0.";
          //  isFloat = true;
          //  state = 5;
          //  break;
          
          default: // decimal
            state = 5;
            break;
        }
        break;
      
      case 2: // hexadecimal
        if(isHex(c)){
          valid = true;
          output += c;
        }else if(c == ' ' || c == '\t'){
          valid = true;
          state = -1;
        }else{
          valid = false;
          state = -1;
        }
        break;
      
      case 3: // binary
        if(isBinary(c)){
          valid = true;
          output += c;
        }else if(c == ' ' || c == '\t'){
          valid = true;
          state = -1;
        }else{
          valid = false;
          state = -1;
        }
        break;
      
      case 4: // octal
        if(isOctal(c)){
          valid = true;
          output += c;
        }else if(c == ' ' || c == '\t'){
          valid = true;
          state = -1;
        }else{
          valid = false;
          state = -1;
        }
        break;
      
      case 5: // decimal
        if(isNumber(c)){
          valid = true;
          output += c;
        //}else if(c == '.'){
          //output += c;
          //isFloat = true;
        //}else if(c == ' ' || c == '\t'){
          //valid = true;
          //state = -1;
        }else{
          valid = false;
          state = -1;
        }
        break;
    }
  }
  
  switch(state){
    case 1: // just '0' as input!
      output = "0";
      state = 5;
      break;
    case 5:
      if(!isNumber(c)){
        valid = false;
      }
      break;
  }
  
  int value = 0;
  float valueF = 0;
  if(valid){
    switch(state){
      case 2: // hexadecimal
        //value = parseInt(output, 16);
        value = parseHex(output);
        //println(output + ":" + value);
        break;
      
      case 3: // binary
        //value = parseInt(output, 2);
        value = parseBin(output);
        break;
      
      case 4: // octal
        //value = parseInt(output, 8);
        value = parseOct(output);
        break;
      
      case 5: // decimal
        value = parseInt(output, 10);
        //if(isFloat){ valueF = parseFloat(output, 10); }
        //else{ value = parseInt(output, 10); }
        break;
      
      default: // if a line is just spaces or tabs...
        valid = false;
        break;
    }
  }
  
  if(valid){
    switch(type){
      default: // Positive || No Prefix
        return new Token(in, value);
        //return new Token(in, isFloat ? valueF : value);
      case 1: // Negative
        return new Token(in, -value);
        //return new Token(in, isFloat ? -valueF : -value);
      case 2: // Invert
        return new Token(in, ~value);
    }
  }
  else{ return new Token(in); }
}

int parseHex(String input){
  input = input.toUpperCase();
  int output = 0;
  
  for(int i = 0; i < input.length(); i++){
    char c = input.charAt(i);
    
    output <<= 4;
    if(c >= '0' && c <= '9'){ output |= c - '0'; }
    else if(c >= 'A' && c <= 'F'){ output |= c - ('0' + 7); }
  }
  
  return output;
}

int parseBin(String input){
  int output = 0;
  
  for(int i = 0; i < input.length(); i++){
    char c = input.charAt(i);
    
    output <<= 1;
    if(c >= '0' && c <= '1'){ output |= c - '0'; }
  }
  
  return output;
}

int parseOct(String input){
  int output = 0;
  
  for(int i = 0; i < input.length(); i++){
    char c = input.charAt(i);
    
    output <<= 1;
    if(c >= '0' && c <= '7'){ output |= c - '0'; }
  }
  
  return output;
}
