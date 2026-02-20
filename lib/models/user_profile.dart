class UserProfile {
  String? uid;
  String? fullName;
  String? email;
  String? username;
  int? age;
  String? country;

  UserProfile(
      {this.uid,
        this.fullName,
        this.email,
        this.username,
        this.age,
        this.country});

  UserProfile.fromJson(Map<String, dynamic> json) {
    uid = json['uid'];
    fullName = json['fullName'];
    email = json['email'];
    username = json['username'];
    age = json['age'];
    country = json['country'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['uid'] = this.uid;
    data['fullName'] = this.fullName;
    data['email'] = this.email;
    data['username'] = this.username;
    data['age'] = this.age;
    data['country'] = this.country;
    return data;
  }
}