enum Day{
  monday('Mon','Lun','Monday','Lundi',0),
  tuesday('Tue','Mar','Tuesday','Mardi',1),
  wednesday('Wed','Mer','Wednesday', 'Mercredi',2),
  thursday('Thu','Jeu','Thursday','Jeudi',3),
  friday('Fri','Ven','Friday','Vendredi',4),
  saturday('Sat','Sam','Saturday','Samedi',5),
  sunday('Sun','Dim','Sunday','Dimanche',6);

  final String eng_short;
  final String fr_short;
  final String eng_name;
  final String fr_name;
  final int position;
  const Day(this.eng_short, this.fr_short, this.eng_name, this.fr_name, this.position);
}

List<Day> getAllDays(){
  return [Day.monday, Day.tuesday, Day.wednesday, Day.thursday, Day.friday, Day.saturday, Day.sunday];
}
Day getDayByInt(int id){
  return [Day.monday, Day.tuesday, Day.wednesday, Day.thursday, Day.friday, Day.saturday, Day.sunday][id];
}