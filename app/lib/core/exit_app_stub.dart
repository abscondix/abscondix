/// web 版 exitApp：SystemNavigator.pop（浏览器关闭标签由用户手动）。
library;

import 'package:flutter/services.dart' show SystemNavigator;

Future<void> exitApp() => SystemNavigator.pop();
