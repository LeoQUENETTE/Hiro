import 'package:uuid/uuid.dart';

abstract class Content {
  final String uuid;
  final int daily_consumption_minutes;
  final int weekly_consumption_minutes;

  @override
  String toString(){
    return 'UUID : $uuid | Daily consumption (Minutes) : $daily_consumption_minutes | Weekly consumption (Minutes) : $weekly_consumption_minutes';
  }

  String getName();
  String getImagePath();
  Content({required this.uuid, required this.daily_consumption_minutes, required this.weekly_consumption_minutes});

  Map<String, dynamic> toMap(){
    return {'daily_consumption_minutes' : daily_consumption_minutes, 'weekly_consumption_minutes' : weekly_consumption_minutes};
  }

  factory Content.fromMap(Map<String, dynamic> map){
    if (map['website'] != null){
      return Website.fromMap(map['website']);
    }else if (map['application']){
      return Application.fromMap(map['application']);
    }
    else {
      throw Exception('Unhandled fromMap in Content, neither "website" or "application" present');
    }
  }

  @override
  bool operator ==(Object other) {
    // TODO: implement ==
    return
      identical(this, other) ||
      (
        other is Content &&
        runtimeType == other.runtimeType &&
        other.uuid == uuid
      );
  }
  @override
  int get hashCode => Object.hash(runtimeType, uuid);
}

class Website extends Content{
  final String url;
  Website({
    required this.url,
    required super.daily_consumption_minutes,
    required super.weekly_consumption_minutes,
    required super.uuid});

  @override
  String toString(){
    return 'url : $url | ${super.toString()}';
  }

  @override
  String getName() {
    return url;
  }

  @override
  Map<String, dynamic> toMap(){
    final lower_case_url = url.toLowerCase();
    return {'website_uuid' : uuid, 'url' : lower_case_url, ...super.toMap()};
  }

  factory Website.fromMap(Map<String, dynamic> map){
    final website = Website(
        uuid: map['website_uuid'] ,
        url: map['url'],
        daily_consumption_minutes: map['daily_consumption_minutes'],
        weekly_consumption_minutes: map['weekly_consumption_minutes']
    );
    return website;
  }

  @override
  String getImagePath() {return url;}
}

class Application extends Content{
  final String name;
  final String logo_path; // TODO voir comment stocker ou chercher le logo d'une app

  Application({required this.name,required this.logo_path, required super.daily_consumption_minutes, required super.weekly_consumption_minutes}) : super(uuid : Uuid().v4());

  @override
  String toString() {
    return 'Name : $name | ${super.toString()}';
  }

  @override
  String getName(){
    return name;
  }

  @override
  String getImagePath() {return logo_path;}

  @override
  Map<String, dynamic> toMap(){
    return {'application_uuid' : uuid, 'name' : name, 'logo_path' : logo_path, ...super.toMap()};
  }


  factory Application.fromMap(Map<String, dynamic> map){
    return Application(
        name: map['name'],
        logo_path: map['logo_path'],
        daily_consumption_minutes: map['daily_consumption_minutes'],
        weekly_consumption_minutes: map['weekly_consumption_minutes']
    );
  }
}