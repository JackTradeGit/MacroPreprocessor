// built-in functions

String parseFunction(String input) throws Exception{
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseFunction: " + input);
  MacroArg[] args = getMacroArgs(input, 0);
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseFunction:args = " + args.toString());
  //VariableReturn[] argsInt = new VariableReturn[args.length];
  //printArray(args);
  
  //for(int i = 0; i < args.length; i++){
  //  argsInt[i] = tryInt(args[i]);
  //}
  
  switch(args[0].Name){
    case "strLen":
      return str(cleanUnicode(args[1].Name).length());
    
    case "str":
      return "\"" + args[1].Name + "\"";
    
    case "stripStr":
      return stripStr(args[1].Name); // strip leading and trailing "
    
    case "random":
      Token min = tryInt(args[1].Name);
      Token max = tryInt(args[2].Name);
      if(min.isNumber() && max.isNumber()){
        return str(random(min.toInteger(), max.toInteger()));
      }else{
        return "\\!{random, min/max has NAN type}";
      }
    
    case "randomInt":
      min = tryInt(args[1].Name);
      max = tryInt(args[2].Name);
      if(min.isNumber() == true && max.isNumber()){
        return str((int)random(min.toInteger(), max.toInteger()));
      }else{
        return "\\!{randomInt, min/max has NAN type}";
      }
    
    case "pow":
      Token base = tryInt(args[1].Name);
      Token exponent = tryInt(args[2].Name);
      if(base.isNumber() && exponent.isNumber()){
        return str(pow(base.toInteger(), exponent.toInteger()));
      }else{
        return "\\!{pow, base/exponent has NAN type}";
      }
    
    case "goto":
      Token gotoNum = tryInt(args[1].Name);
      if(gotoNum.isNumber()){
        setLineIndex(gotoNum.toInteger());
        return "";
      }else{
        return "\\!{goto, " + args[1].Name + " is not a number!}";
      }
    
    case "toInt":
      min = tryInt(args[1].Name);
      if(min.isNumber()){
        return min.toString();
      }else{
        return "\\!{toInt, " + args[1].Name + " is not a number!}";
      }
    
    case "uuid":
      return getLabelUUID();
    
    case "label":
      updateVariable(args[1].Name, args[2].Name);
      return args[2].Name;
    
    case "arg": // get a macro arg by index
      //println("parseFunction:arg " + args[1].Name + " == " + CurrentMacroArgs[parseVariables(args[1].Name).Integer].Name);
      //print("parseFunction:arg ");
      //printArray(CurrentMacroArgs);
      int argIndex = parseVariables(args[1].Name, true, true).toInteger();
      if(argIndex >= 0 && argIndex < CurrentMacroArgs.length){
        //println("[" + parseVariables(args[1].Name).Integer + "] = " + CurrentMacroArgs[parseVariables(args[1].Name).Integer].Name);
        return CurrentMacroArgs[argIndex].Name;
      }else{
        //println();
        return "\\!{parseFunction.arg: Index " + argIndex + " out of bounds for length " + CurrentMacroArgs.length + "}";
      }
    
    //case "args": // get multiple macro args by index using ruby syntax? [1..4,10..8] == [1,2,3,4,10,9,8]
      //break;
    
    case "ifdef":
      return _Vars.hasKey(args[1].Name) ? "true" : "false";
    
    case "ifndef":
      return !_Vars.hasKey(args[1].Name) ? "true" : "false";
    
    case "ifmacro":
      return Macros.containsKey(args[1].Name) ? "true" : "false";
    
    case "ifnmacro":
      return !Macros.containsKey(args[1].Name) ? "true" : "false";
    
    case "and": return checkBoolean(args[1], args[2], checkBooleanAction.AND);
    case "or": return checkBoolean(args[1], args[2], checkBooleanAction.OR);
    case "xor": return checkBoolean(args[1], args[2], checkBooleanAction.XOR);
    case "nand": return checkBoolean(args[1], args[2], checkBooleanAction.NAND);
    case "nor": return checkBoolean(args[1], args[2], checkBooleanAction.NOR);
    case "xnor": return checkBoolean(args[1], args[2], checkBooleanAction.XNOR);
    
    case "pushTmp": // save a global var to the stack and set it to a tmp value
      _TmpGlobalVars.put(args[1].Name,_Vars.get(args[1].Name));
      updateVariable(args[1].Name, args[2].Name);
      return "";
    
    case "popTmp": // pop a tmp var from the stack early
      updateVariable(args[1].Name, _TmpGlobalVars.get(args[1].Name));
      _TmpGlobalVars.remove(args[1].Name);
      return "";
    
    case "checkVer":
      if(args.length < 3){ return "\\!{checkVer: not enough args " + (args.length-1) + "is < 2}"; }
      return str(compareVersions(_VERSION, args[1].Name, args[2].Name, args.length > 3 ? args[3].Name : ""));
    
    case "compareVer":
      if(args.length < 4){ return "\\!{compareVer: not enough args " + (args.length-1) + "is < 3}"; }
      return str(compareVersions(args[1].Name, args[2].Name, args[3].Name, args.length > 4 ? args[4].Name : ""));
    
    case "debug":
      print("debug output: ");//printArray(args);
      for(int i = 1; i < args.length; i++){
        print(parseVariables(args[i].Name, true, true).toString());
      }
      println();
      return "";
    
    case "comment":
      appendOutput("; " + stripStr(args[1].Name));
      return "";
    
    case "throw": // throw an exception...
      throw new Exception("Exception encountered in " + getFile().file + " @ " + getLineIndex() + ": " + args[1].Name);
    
    case "backslash": // hacky way of being able to use backslash, 'cause otherwise cleanEscape() just outputs unicode...
      return "\\";
    
    case "formatStr":
      // \#{formatStr, "this is a {0} that {1} to be {2}", string, needs, formatted}
      // \#{formatStr, "this is a {string} that {needs} to be {formatted}"}
      // may need to change how args[] is populated, so that we can know indices...
      return "\\!{parseFunction.formatStr: not currently implemented!}";
    
    case "toUpperCase":
      return args[1].Name.toUpperCase();
    
    case "toLowerCase":
      return args[1].Name.toLowerCase();
    
    case "toDecimal":
      //println("<toDecimal>");
      Token tmp = tryInt(args[1].Name);
      if(tmp.isNumber()){
        return tmp.toString();
      }else{
        return "\\!{parseFunction.toDecimal: " + args[1].Name + " is not a number!}";
      }
    
    case "toHex":
      //println("<toDecimal>");
      tmp = tryInt(args[1].Name);
      if(tmp.isNumber()){
        return "0x" + hex(tmp.toInteger(),8);
      }else{
        return "\\!{parseFunction.toHex: " + args[1].Name + " is not a number!}";
      }
    
    case "eval": // used for Quark's QScript? or some other complex scripting engine?
      return "\\!{parseFunction.eval: not currently implemented!}";
    
    case "algo": // \#{eval, "out = a * b", out}
      Algorithm algo = Compile.algorithm(stripStr(args[1].Name), false); // get algorithm to eval
      Answer answer = algo.eval().answer(args[2].Name); // then eval it and grab answer
      if(args.length == 4){
        return answerToStrType("expr", args[3].Name, answer).toString(); // return an answer of a known type
      }else{
        return answerToStr("expr", "result", answer).toString(); // attempt to automatically find type
      }
    
    case "expr": // \#{expr, "10 * 2.5"}
      Expression expr = Compile.expression(stripStr(args[1].Name), false); // get expression to eval
      answer = expr.eval().answer(); // then eval it and grab answer
      if(args.length == 3){
        return answerToStrType("expr", args[2].Name, answer).toString(); // return an answer of a known type
      }else{
        return answerToStr("expr", "result", answer).toString(); // attempt to automatically find type
      }
  }
  
  return "\\!{parseFunction: unknown function \"" + args[0].Name + "\"}";
}


// built-in functions

String parseStackFunction(String input) throws Exception{
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseStackFunction: " + input);
  MacroArg[] args = getMacroArgs(input, 0);
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseStackFunction:args = " + args.toString());
  //VariableReturn[] argsInt = new VariableReturn[args.length];
  //printArray(args);
  String output = "";
  
  if(args.length < 2){ return "\\!{parseStackFunction: not enough parameters!"; }
  
  String sName = args[1].Name;
  if(Stacks.size() <= 0){ // no stacks exist
    if(initEmptyStacks && args[0].Name.equals("push")){ // but we are pushing data
      g_PUSHNEW(args[1].Name, args[2].Name); // so create new stack and append
    }else if(args[0].Name.equals("createStack")){
      g_CREATESTACK(sName);
    }else{
      output = "\\!{parseStackFunction:noStacks, " + sName + "}"; // otherwise output error message
    }
  }else{
    if(Stacks.containsKey(sName)){ // stack exists
      int len = g_DEPTH(sName);
      String tmp1;
      String tmp2; // why yes, my preprocessor will be turing complete...
      String tmp3;
      String tmp4;
      int idx;
      if(len > 0){ // stack has AT LEAST 1 value
        switch(args[0].Name){
          case "push": // ([TOS] - TOS)
            g_PUSH(sName, args[2].Name);//println("parseStackFunction.push: " + sName + " = " + args[2].Name);
            break;
          
          case "pop": // (TOS - [TOS])
            output = g_POP(sName);
            break;
          
          case "TOS":
          case "peek": // (TOS - TOS [TOS])
            output = g_PEEK(sName);
            logVerbose(Log.Minimum, Log.Function, Log.Console, "parseStackFunction.TOS: " + sName + " = " + output);
            break;
          
          case "NOS": // (NOS TOS - NOS TOS [NOS])
            output = g_PEEK(sName, 1);
            logVerbose(Log.Minimum, Log.Function, Log.Console, "parseStackFunction.NOS: " + sName + " = " + output);
            break;
          
          case "3RD": // (3RD NOS TOS - 3RD NOS TOS [3RD])
            output = g_PEEK(sName, 2);
            break;
          
          case "contains": // (... [value] - ... [true/false])
            output = g_CONTAINS(sName, args[2].Name) ? "true" : "false";
            break;
          
          case "clear": // (3RD NOS TOS - )
            g_CLEAR(sName);
            break;
          
          case "pushArgs": // ([Macro, Args] - Macro Args)
            for(int i = 0; i < CurrentMacroArgs.length; i++){
              g_PUSH(sName, CurrentMacroArgs[i].Name);
            }
            break;
          
          case "pushRevArgs": // ([Macro, Args] - Args Macro)
            for(int i = CurrentMacroArgs.length - 1; i >= 0; i--){
              g_PUSH(sName, CurrentMacroArgs[i].Name);
            }
            break;
          
          case "pick": // (v1 v2 v3 #2 - v1 v2 v3 v1) [TOS=0, NOS=1, ...]
            idx = parseVariables(g_POP(sName), true, true).toInteger();
            len = g_DEPTH(sName);
            if(len > idx){
              g_PUSH(sName, g_PEEK(sName, idx));
            }else{
              output = "\\!{parseStackFunction:pick.underflow, " + sName + "}";
            }
            break;
          
          case "pickF": // (v1 v2 v3 [#2] - v1 v2 v3 v1) [TOS=0, NOS=1, ...]
            idx = parseVariables(args[2].Name, true, true).toInteger();
            if(len > idx){
              g_PUSH(sName, g_PEEK(sName, idx));
            }else{
              output = "\\!{parseStackFunction:pickF.underflow, " + sName + "}";
            }
            break;
          
          case "pickO": // (v1 v2 v3 #2 - v1 v2 v3 [v1]) [TOS=0, NOS=1, ...]
            idx = parseVariables(g_POP(sName), true, true).toInteger();
            len = g_DEPTH(sName);
            if(len > idx){
              output = g_PEEK(sName, idx);
            }else{
              output = "\\!{parseStackFunction:pick.underflow, " + sName + "}";
            }
            break;
          
          case "pickFO": // (v1 v2 v3 [#2] - v1 v2 v3 [v1]) [TOS=0, NOS=1, ...]
            idx = parseVariables(args[2].Name, true, true).toInteger();
            if(len > idx){
              output = g_PEEK(sName, idx);
            }else{
              output = "\\!{parseStackFunction:pickF.underflow, " + sName + "}";
            }
            break;
          
          case "pluck": // (v1 v2 v3 #2 - v2 v3 v1) [TOS=0, NOS=1, ...]
            idx = parseVariables(g_POP(sName), true, true).toInteger();
            len = g_DEPTH(sName);
            if(len > idx){
              g_PUSH(sName, g_PLUCK(sName, idx));
            }else{
              output = "\\!{parseStackFunction:pluck.underflow, " + sName + "}";
            }
            break;
          
          case "pluckF": // (v1 v2 v3 [#2] - v2 v3 v1) [TOS=0, NOS=1, ...]
            idx = parseVariables(args[2].Name, true, true).toInteger();
            if(len > idx){
              g_PUSH(sName, g_PLUCK(sName, idx));
            }else{
              output = "\\!{parseStackFunction:pluckF.underflow, " + sName + "}";
            }
            break;
          
          case "pluckO": // (v1 v2 v3 #2 - v2 v3 [v1]) [TOS=0, NOS=1, ...]
            idx = parseVariables(g_POP(sName), true, true).toInteger();
            len = g_DEPTH(sName);
            if(len > idx){
              output = g_PLUCK(sName, idx);
            }else{
              output = "\\!{parseStackFunction:pluck.underflow, " + sName + "}";
            }
            break;
          
          case "pluckFO": // (v1 v2 v3 [#2] - v2 v3 [v1]) [TOS=0, NOS=1, ...]
            idx = parseVariables(args[2].Name, true, true).toInteger();
            if(len > idx){
              output = g_PLUCK(sName, idx);
            }else{
              output = "\\!{parseStackFunction:pluckF.underflow, " + sName + "}";
            }
            break;
          
          case "poke": // (v1 v2 v3 v4 #1 - v1 v4 v3) [TOS=0, NOS=1, ...]
            idx = parseVariables(g_POP(sName), true, true).toInteger();
            len = g_DEPTH(sName);
            if(len > 0){
              tmp1 = g_POP(sName);
              len = g_DEPTH(sName);
              if(len > idx){
                g_POKE(sName, tmp1, idx);
                break;
              }
            }
            output = "\\!{parseStackFunction:poke.underflow, " + sName + "}";
            break;
          
          case "pokeF": // (v1 v2 v3 [v4 #1] - v1 v4 v3) [TOS=0, NOS=1, ...]
            idx = parseVariables(args[2].Name, true, true).toInteger();
            if(len > idx){
              g_POKE(sName, args[3].Name, idx);
            }else{
              output = "\\!{parseStackFunction:pokeF.underflow, " + sName + "}";
            }
            break;
          
          case "depth": // (v1 v2 v3 - v1 v2 v3 #3)
            output = str(len);
            break;
          
          case "rot": // (n1 n2 n3 - n2 n3 n1)
            if(len >= 3){
              tmp3 = g_POP(sName);
              tmp2 = g_POP(sName);
              tmp1 = g_POP(sName);
              g_PUSH(sName, tmp2);
              g_PUSH(sName, tmp3);
              g_PUSH(sName, tmp1);
            }else{
              output = "\\!{parseStackFunction:rot.underflow, " + sName + "}";
            }
            break;
          
          case "-rot": // (n1 n2 n3 - n3 n1 n2)
            if(len >= 3){
              tmp3 = g_POP(sName);
              tmp2 = g_POP(sName);
              tmp1 = g_POP(sName);
              g_PUSH(sName, tmp3);
              g_PUSH(sName, tmp1);
              g_PUSH(sName, tmp2);
            }else{
              output = "\\!{parseStackFunction:-rot.underflow, " + sName + "}";
            }
            break;
          
          case "spin": // (n1 n2 n3 - n3 n2 n1)
            if(len >= 3){
              tmp3 = g_POP(sName);
              tmp2 = g_POP(sName);
              tmp1 = g_POP(sName);
              g_PUSH(sName, tmp3);
              g_PUSH(sName, tmp2);
              g_PUSH(sName, tmp1);
            }else{
              output = "\\!{parseStackFunction:spin.underflow, " + sName + "}";
            }
            break;
          
          case "tuck": // (v1 v2 - v2 v1 v2)
            if(len >= 2){
              tmp2 = g_POP(sName);
              tmp1 = g_POP(sName);
              g_PUSH(sName, tmp2);
              g_PUSH(sName, tmp1);
              g_PUSH(sName, tmp2);
            }else{
              output = "\\!{parseStackFunction:tuck.underflow, " + sName + "}";
            }
            break;
          
          case "tuckF": // (v1 v2 - v2 v1 v2)
            if(len >= 2){
              tmp1 = g_POP(sName);
              g_PUSH(sName, args[2].Name);
              g_PUSH(sName, tmp1);
              g_PUSH(sName, args[2].Name);
            }else{
              output = "\\!{parseStackFunction:tuckF.underflow, " + sName + "}";
            }
            break;
          
          case "nip": // (v1 v2 - v2)
            if(len >= 2){
              tmp1 = g_POP(sName);
              g_POP(sName);
              g_PUSH(sName, tmp1);
            }else{
              output = "\\!{parseStackFunction:nip.underflow, " + sName + "}";
            }
            break;
          
          case "under": // (v1 v2 - v1 v1 v2)
            if(len >= 2){
              tmp1 = g_POP(sName);
              g_PUSH(sName, g_PEEK(sName));
              g_PUSH(sName, tmp1);
            }else{
              output = "\\!{parseStackFunction:under.underflow, " + sName + "}";
            }
            break;
          
          case "swap": // (v1 v2 - v2 v1)
            if(len >= 2){
              tmp2 = g_POP(sName);
              tmp1 = g_POP(sName);
              g_PUSH(sName, tmp2);
              g_PUSH(sName, tmp1);
            }else{
              output = "\\!{parseStackFunction:swap.underflow, " + sName + "}";
            }
            break;
          
          case "drop": // (v1 v2 - v1)
            g_POP(sName);
            break;
          
          case "dup": // (v1 - v1 v1)
            g_PUSH(sName, g_PEEK(sName));
            break;
          
          case "over": // (v1 v2 - v1 v2 v1)
            if(len >= 2){
              g_PUSH(sName, g_PEEK(sName, 1));
            }else{
              output = "\\!{parseStackFunction:over.underflow, " + sName + "}";
            }
            break;
          
          case "2swap": // (v1 v2 v3 v4 - v3 v4 v1 v2)
            if(len >= 4){
              tmp4 = g_POP(sName);
              tmp3 = g_POP(sName);
              tmp2 = g_POP(sName);
              tmp1 = g_POP(sName);
              g_PUSH(sName, tmp3);
              g_PUSH(sName, tmp4);
              g_PUSH(sName, tmp1);
              g_PUSH(sName, tmp2);
            }else{
              output = "\\!{parseStackFunction:2swap.underflow, " + sName + "}";
            }
            break;
          
          case "2drop": // (v1 v2 -)
            if(len >= 2){
              g_POP(sName);
              g_POP(sName);
            }else{
              output = "\\!{parseStackFunction:2drop.underflow, " + sName + "}";
            }
            break;
          
          case "2dup": // (v1 v2 - v1 v2 v1 v2)
            if(len >= 2){
              g_PUSH(sName, g_PEEK(sName, 1));
              g_PUSH(sName, g_PEEK(sName, 1));
            }else{
              output = "\\!{parseStackFunction:2dup.underflow, " + sName + "}";
            }
            break;
          
          case "2over": // (v1 v2 v3 v4 - v1 v2 v3 v4 v1 v2)
            if(len >= 4){
              g_PUSH(sName, g_PEEK(sName, 3));
              g_PUSH(sName, g_PEEK(sName, 3));
            }else{
              output = "\\!{parseStackFunction:2over.underflow, " + sName + "}";
            }
            break;
          
          case "1+": // (v1 - v1)
            if(len >= 1){
              g_POKE(sName, str(parseVariables(g_PEEK(sName), true, true).toInteger() + 1), 0);
            }else{
              output = "\\!{parseStackFunction:1+.underflow, " + sName + "}";
            }
            break;
          
          case "1-": // (v1 - v1)
            if(len >= 1){
              g_POKE(sName, str(parseVariables(g_PEEK(sName), true, true).toInteger() - 1), 0);
            }else{
              output = "\\!{parseStackFunction:1-.underflow, " + sName + "}";
            }
            break;
        }
      }else{ // stack is empty
        switch(args[0].Name){
          case "push": g_PUSH(sName, args[2].Name); break; // push to top of stack
          case "pushArgs": // ([Macro, Args] - Macro Args)
            for(int i = 0; i < CurrentMacroArgs.length; i++){
              g_PUSH(sName, CurrentMacroArgs[i].Name);
            }
            break;
          case "pushRevArgs": // ([Macro, Args] - Args Macro)
            for(int i = CurrentMacroArgs.length - 1; i >= 0; i--){
              g_PUSH(sName, CurrentMacroArgs[i].Name);
            }
            break;
          case "depth": output = "0"; break; // stack exists but has zero elements
          case "createStack": output = "\\!{parseStackFunction:" + args[0].Name + ", \"" + sName + "\" already exists!}"; break; // stack already exists
          default: output = "\\!{parseStackFunction:" + args[0].Name + ".underflow, " + sName + "}"; break; // stack underflow error
        }
      }
    }else{ // stack does not exist
      switch(args[0].Name){
        case "createStack": // create a new, empty stack
          g_CREATESTACK(sName);
          break;
        case "push":
          if(initEmptyStacks == true){
            g_PUSHNEW(args[1].Name, args[2].Name); // create new stack and append
            break;
          }
        default: output = "\\!{parseStackFunction:" + args[0].Name + ".doesNotExist, " + sName + "}"; break; // stack does not exist error
      }
    }
  }
  
  return output;
}

String parseFileFunction(String input) throws Exception{
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseFileFunction: " + input);
  MacroArg[] args = getMacroArgs(input, 0);
  logVerbose(Log.Minimum, Log.Function, Log.Console, "parseFileFunction:args = " + args.toString());
  String output = "";
  
  switch(args[0].Name){
    case "create": // create a new output file
    case "open": // open a pre-existing file
    case "close": // close and save a file early (will happen automatically at end of program)
    case "get": // get an entry at index
    case "set": // set an entry at index
    case "clear": // remove all entries
    case "size": // length of file (in lines!)
    case "remove": // remove an entry at index
    case "append": // add entry at end of file
    case "hasValue": // check if a value is a part of the file
    //case "sort": // free function from StringList
    //case "sortReverse": // free function from StringList
    //case "reverse": // free function from StringList
    //case "shuffle": // free function from StringList
    //case "lower": // free function from StringList
    //case "upper": // free function from StringList
  }
  
  return output;
}
