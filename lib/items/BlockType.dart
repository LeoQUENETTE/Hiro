enum Blocktype {
  total('Total', 0),
  temp('Temporary', 1),
  priority('Priority', 2);

  final String label;
  final int position;
  const Blocktype(this.label, this.position);

  static List<Blocktype> allBlockTypes(){
    return [total, temp, priority];
  }
}

Blocktype stringToBlockType(String value){
  switch (value){
    case 'Total':
      return Blocktype.total;
    case 'Temporary':
      return Blocktype.temp;
    case 'Priority':
      return Blocktype.priority;
    default:
      throw Exception('Unknown Blocktype');
  }
}

Blocktype intToBlockType(int value){
  switch (value){
    case 0:
      return Blocktype.total;
    case 1:
      return Blocktype.temp;
    case 2:
      return Blocktype.priority;
    default:
      throw Exception('Unknown Blocktype');
  }
}