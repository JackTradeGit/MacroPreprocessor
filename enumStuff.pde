// Enums differ from Structs in that they can't be changed once defined, and only? allow numbers, enums, and strings
// an Enum entry can also have more than one value associated to it...
// __FDD.CTRL.Enable

/*
.enum Flags = {
  Carry = 0, // operates like c++ enums, in that the subsequent entries will be +=1
  Zero = 1,  // could also manually set each entries value...
  Decimal,
  Execute,
  Level0,
  Level1,
  Level2,
  Level3,
  flag8,
  flag9,
  QSaturation,
  softWareInt,
  Bit0,
  Bit1,
  oVerflow,
  Negative
}

.enum FlagGroups = {
  Carry, // enums entries default to starting at 0
  Zero,
  Decimal,
  Execute,
  Level = {4..7}, // Ruby range sytax can be used to say multiple value belong to one entry
  flag8,
  flag9,
  QSaturation,
  softWareInt,
  Bit = {12, 13}, // or just comma separated values...
  oVerflow,
  Negative
}

.macro getFlags name, dest
  .let value = \#{inEnum, FlagGroups, \%{name}}
  ...
  UBFX reg_Flags, \%{dest}, \#{enumValueLength, FlagGroups, \%{value}}, \#{enumValueFirst, FlagGroups, \%{value}}

.macro getFlag name, dest
  .let value = \#{inEnum, Flags, \%{name}}
  ...
  UBFX reg_Flags, \%{dest}, 1, \#{enumValue, Flags, \%{value}}

.macro modFlag type, name
  .let value = \#{inEnum, Flags, \%{name}}
  ...
  BTS reg_Flags, \#{enumValue, Flags, \%{value}}
  ...
  BTR reg_Flags, \#{enumValue, Flags, \%{value}}
  ...
  BTC reg_Flags, \#{enumValue, Flags, \%{value}}
  ...
  BIT reg_Flags, \#{enumValue, Flags, \%{value}}
*/

class EnumEntry{
  StringList values;
}

class Enum{
  HashMap<String, EnumEntry> Entries;
  
  
}

boolean checkEnums(String token) throws Exception{
  if(token == null){ return false; }
  String[] subTokens = split(token, '.'); // Flags.Carry
  if(subTokens != null && subTokens[0] != null){
    if(Enums.containsKey(subTokens[0])){
      // what do?
    }
  }
  return false;
}
