enum TargetType {
  website(0),
  application(1);
  final int position;

  const TargetType(this.position);
  static List<TargetType> allTargetTypes (){
    return [website, application];
  }
}