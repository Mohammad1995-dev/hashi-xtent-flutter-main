import 'package:flutter/src/widgets/framework.dart';

abstract class SignInEvents {
  const SignInEvents();
}

class Animate1 extends SignInEvents {
  final double animateHeight;
  Animate1(this.animateHeight);
}

class SignInEvent extends SignInEvents {
  String email;
  String password;
  BuildContext context;

  SignInEvent(this.email, this.password, this.context);
}

class signInWithFacebook extends SignInEvents {
  BuildContext context;
  signInWithFacebook(this.context);
}

class signInWithGmail extends SignInEvents {
  BuildContext context;
  signInWithGmail(this.context);
}
