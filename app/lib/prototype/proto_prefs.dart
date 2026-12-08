/// 原型偏好（v13）：新增按钮位置——默认右下（右利手），可切左下（左利手）。
/// 正式版走 meta KV 持久化；原型用 ValueNotifier 演示联动。
library;

import 'package:flutter/foundation.dart';

/// false=右下（默认），true=左下
final ValueNotifier<bool> protoFabLeft = ValueNotifier(false);
