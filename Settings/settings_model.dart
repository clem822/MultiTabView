import 'package:flutter/material.dart';

class SettingsModel extends InheritedModel<String> {
  final Color Function(bool selected)? tabColor;
  final Color? tabBarBackgroundColor;

  const SettingsModel({
    super.key,
    this.tabColor,
    this.tabBarBackgroundColor,
    required super.child,
  });

  static SettingsModel of(BuildContext context, {required String aspect}) {
    return InheritedModel.inheritFrom<SettingsModel>(context, aspect: aspect)!;
  }

  @override
  bool updateShouldNotify(SettingsModel oldWidget) {
    return tabColor != oldWidget.tabColor;
  }

  @override
  bool updateShouldNotifyDependent(SettingsModel oldWidget, Set<String> dependencies) {
    return dependencies.contains('tabColor') && tabColor != oldWidget.tabColor ||
        dependencies.contains('tabBarBackgroundColor') && tabBarBackgroundColor != oldWidget.tabBarBackgroundColor;
  }
}
