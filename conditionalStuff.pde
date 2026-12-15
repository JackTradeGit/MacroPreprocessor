boolean checkIf(boolean default_) throws Exception{
  return checkIf(getNextToken(true, false), getNextToken(true, false), getNextToken(true, false), getNextToken(true, false), default_);
}

boolean checkIf(Token firstToken, Token action, Token secondToken, Token thirdToken, boolean default_) throws Exception{
  if(firstToken.toString().equals("") || !action.isType(TokenType.String)){ return default_; } // || action.equals("") || secondToken.string.equals("")
  //println("checkIf: [" + firstToken.toString() + "] " + action.toString() + " [" + secondToken.toString() + "]");
  if(!firstToken.isNumber() || !secondToken.isNumber()){
    logVerbose(Log.Minimum, Log.Function, Log.Console, "checkIf: [" + firstToken.toString() + "] " + action.toString() + " [" + secondToken.toString() + "]");
    switch(action.toString()){
      case "==":
        // println("checkIf: " + firstToken + "(" + firstVar.String + ") ?=? " + secondVar.String);
        return firstToken.toString().equals(secondToken.toString()); // check if strings are equal
      
      case "!=":
        return !firstToken.toString().equals(secondToken.toString());
      
      case "": // check if firstVar.String is true/false, or if firstToken.string is a defined variable
        switch(firstToken.toString()){
          case "true": return true;
          case "false": return false;
          default: return _Vars.hasKey(firstToken.toString());
        }
      
      default:
        log(Log.Always, Log.Error, Log.Output, "checkIf.string.unknownOperator: " + action);
        return default_;
    }
  }else{
    int comp = Integer.compare(firstToken.toInteger(), secondToken.toInteger());//compare(firstVar, secondVar);//
    boolean invert = false;
    if(thirdToken == null || thirdToken.toString().equals("") || thirdToken.toString().startsWith(";")){
      logVerbose(Log.Minimum, Log.Function, Log.Console, "checkIf: [" + firstToken.toString() + "] " + action.toString() + " [" + secondToken.toString() + "]");
      switch(action.toString()){
        case "==": // same
          return comp == 0;
        
        case "!=": // not same
          return comp != 0;
        
        case ">": // greater than
          return comp > 0;
        
        case "<": // less than
          return comp < 0;
        
        case ">=": // greater than or equal
          return comp >= 0;
        
        case "<=": // less than or equal
          return comp <= 0;
        
        default:
          log(Log.Always, Log.Error, Log.Output, "checkCondition.twovar.unknownOperator: " + action);
          return default_;
      }
    }else{
      logVerbose(Log.Minimum, Log.Function, Log.Console, "checkIf: [" + firstToken.toString() + "] " + action.toString() + " [" + secondToken.toString() + "]" + " [" + thirdToken.toString() + "]");
      switch(action.toString()){
        case "<!>": // not between
          invert = true;
        case "<>": // between
          if(!thirdToken.isNumber()){
            return default_; // NAN
          }else{
            int comp2 = Integer.compare(firstToken.toInteger(), thirdToken.toInteger());//compare(firstVar, thirdVar);
            return (comp > 0 && comp2 < 0) ^ invert; // v2 < v1 < v3
          }
        
        case "<!=>": // not between or equal
          invert = true;
        case "<=>": // between or equal
          if(!thirdToken.isNumber()){
            return default_; // NAN
          }else{
            int comp2 = Integer.compare(firstToken.toInteger(), thirdToken.toInteger());//compare(firstVar, thirdVar);
            return ((comp > 0 && comp2 < 0) || comp == 0 || comp2 == 0) ^ invert; // v2 <= v1 <= v3
          }
        
        default:
          log(Log.Always, Log.Error, Log.Output, "checkCondition.trivar.unknownOperator: " + action);
          return default_;
      }
    }
  }
}

//int compare(Token var1, Token var2){
//  switch(var1.Type){
//    case Integer:
//      switch(var2.Type){
//        case Integer:
//          //println(var1.getNumber() + " I:I " + var2.getNumber() + " = " + Double.compare(var1.Integer, var2.Integer));
//          return Double.compare(var1.Integer, var2.Integer);
//        case Float:
//          //println(var1.getNumber() + " I:F " + var2.getNumber() + " = " + Double.compare(var1.Integer, var2.Float));
//          return Double.compare(var1.Integer, var2.Float);
//        default:
//          log(Log.Always, Log.Error, Log.ConOut, "compare.invalidType: var2 is of type \"" + var2.type() + "\"");
//          return 0;
//      }
    
//    case Float:
//      switch(var2.Type){
//        case Integer:
//          //println(var1.getNumber() + " F:I " + var2.getNumber() + " = " + Double.compare(var1.Float, var2.Integer));
//          return Double.compare(var1.Float, var2.Integer);
//        case Float:
//          //println(var1.getNumber() + " F:F " + var2.getNumber() + " = " + Double.compare(var1.Float, var2.Float));
//          return Double.compare(var1.Float, var2.Float);
//        default:
//          log(Log.Always, Log.Error, Log.ConOut, "compare.invalidType: var2 is of type \"" + var2.type() + "\"");
//          return 0;
//      }
    
//    default:
//      log(Log.Always, Log.Error, Log.ConOut, "compare.invalidType: var1 is of type \"" + var2.type() + "\"");
//      return 0;
//  }
//}

boolean checkCase() throws Exception{
  //VariableReturn switchValue = parseVariables(peekMacroArgs()[0]);
  int state = 0;
  StringList output = new StringList();
  
  Token token = getNextToken(true, false);
  for(; getCharacterIndex() < getLineLength() && state != -1; incCharacterIndex()){
    switch(state){
      case 0:
        switch(token.toString()){
          case "[": // start of value list
            state = 1;
            break;
          default: // must be a single value
            if(CurrentMacroArgs != null){ return checkIf(new Token(CurrentMacroArgs[0].Name), new Token("=="), token, null, false); }
            else{ return false; }
        }
        break;
      
      case 1:
        switch(token.toString()){
          case "]": state = -1; break; // end of value list
          case "..": state = 2; break; // denotes value range
          case ",": break; // eat value seperator
          default: output.append(token.toString()); break; // must be a value
        }
        break;
      
      case 2: // denotes value range {Ruby range syntax} ([1..4] == [1,2,3,4])([1,2,10..13] == [1,2,10,11,12,13])([1..4,10..8] == [1,2,3,4,10,9,8])
        if(output.size() > 0){
          for(int i = int(output.get(output.size()-1)) + 1; i <= token.toInteger(); i++){ output.append(str(i)); }
        }else{
          for(int i = 0; i <= token.toInteger(); i++){ output.append(str(i)); }
        }
        state = 1;
        break;
    }
  }
  
  return false;
}
