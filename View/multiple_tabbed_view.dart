import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Settings/settings_model.dart';

part '../Model/multiple_tabbed_view_model.dart';
part '../Controller/multiple_tabbed_view_controller.dart';
part 'tabbed_view.dart';

class MultipleTabbedViewView extends StatelessWidget {
  final MultipleTabbedViewController controller;
  final Color Function(bool selected)? tabColor;
  final Color? tabBarBackgroundColor;

  const MultipleTabbedViewView({
    super.key,
    required this.controller,
    this.tabColor,
    this.tabBarBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsModel(
      tabColor: tabColor,
      tabBarBackgroundColor: tabBarBackgroundColor,
      child: _InnerView(model: controller._model, controller: controller),
    );
  }
}

class _InnerView extends StatelessWidget {
  final BaseViewModel model;
  final MultipleTabbedViewController controller;

  const _InnerView({super.key, required this.model, required this.controller});

  @override
  Widget build(BuildContext context) {
    switch (model) {
      case MultipleTabbedViewModel():
        return ListenableBuilder(
          listenable: model as MultipleTabbedViewModel,
          builder: (context, child) => _InnerView(model: (model as MultipleTabbedViewModel)._child, controller: controller),
        );
      case MultipleTabbedViewRowModel():
        return ListenableBuilder(
          listenable: model as MultipleTabbedViewRowModel,
          builder: (context, child) => Row(
            children: (model as MultipleTabbedViewRowModel)._children.map((childModel) {
              return Expanded(
                child: _InnerView(model: childModel, controller: controller),
              );
            }).toList(),
          ),
        );
      case MultipleTabbedViewColumnModel():
        return ListenableBuilder(
          listenable: model as MultipleTabbedViewColumnModel,
          builder: (context, child) => Column(
            children: (model as MultipleTabbedViewColumnModel)._children.map((childModel) {
              return Expanded(
                child: _InnerView(model: childModel, controller: controller),
              );
            }).toList(),
          ),
        );
      case TabbedViewModel():
        return TabbedView(model: model as TabbedViewModel, controller: controller);
    }
  }
}
