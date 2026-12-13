enum StructType{
  String,
  Struct
}

class Struct{
  StructType Type;
  String Name;
  String String;
  HashMap<String, Struct> Values; // A struct can contain any kind of value, even other structs...
}

boolean checkStructs(String struct) throws Exception{
  if(struct == null){ return false; }
  String[] subTokens = split(struct, '.'); // FDD.DSR
  if(subTokens != null && subTokens[0] != null){
    if(Structs.containsKey(subTokens[0])){
      // what do?
    }
  }
  //Macro tmp = Macros.get(macro);
  //if(tmp != null){
  //  //println("checkMacro: " + macro);
  //  //print("pushing macro args: ");printArray(CurrentMacroArgs);
  //  pushMacroArgs(CurrentMacroArgs);
  //  pushTmpVars();
  //  //println("setting macro args @ " + CurrentWorker.getOrigin() + getFileName() + " @ " + (getIndex()+1));
  //  CurrentMacroArgs = getMacroArgs(CurrentLineInput, CurrentInputIndex).clone();
  //  //printArray(CurrentMacroArgs);
  //  Workers.add(new Worker(CurrentWorker));
  //  CurrentWorker = new Worker(tmp);
  //  setIndex(-1); // needs to be -1 due to a ++ at end of main loop
  //  return true;
  //}
  return false;
}

String checkSubStructs(Struct struct, String name){
  if(struct.Type == StructType.String && struct.Name == name){
    return struct.String;
  }else if(struct.Values.containsKey(name)){
    //return struct.Values.get(name);
  }
  return null;
}
