import 'package:flutter_test/flutter_test.dart';

// Import individual test files
import './users_test.dart' as users_test;
import './birds_test.dart' as birds_test;
import './achievements_test.dart' as achievements_test;
import './observations_test.dart' as observations_test;
import './user_achievements_test.dart' as user_achievements_test;

void main() {
  users_test.main();
  birds_test.main();
  achievements_test.main();
  observations_test.main();
  user_achievements_test.main();
}
