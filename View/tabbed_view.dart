part of 'multiple_tabbed_view.dart';

class DraggingZone extends StatefulWidget {
  final Function() onDragEnter;
  final Function() onDragExit;
  final Function(TabModel) onDragAccept;

  const DraggingZone({super.key, required this.onDragEnter, required this.onDragExit, required this.onDragAccept});

  @override
  State<DraggingZone> createState() => _DraggingZoneState();
}

class _DraggingZoneState extends State<DraggingZone> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<TabModel>(
      onMove: (details) {
        widget.onDragEnter();
        setState(() {
          hovered = true;
        });
      },
      onLeave: (data) {
        widget.onDragExit();
        setState(() {
          hovered = false;
        });
      },
      onAcceptWithDetails: (details) {
        widget.onDragAccept(details.data);
        setState(() {
          hovered = false;
        });
      },
      builder: (context, candidateData, rejectedData) {
        return IgnorePointer(
          child: Container(
            color: Colors.transparent,
          ),
        );
      },
    );
  }
}

class Tab extends StatefulWidget {
  final TabModel model;
  final bool selected;
  final Function() onClose;
  final Function() onDragStarted;
  final Function() onDragCompleted;

  const Tab({
    super.key,
    required this.model,
    required this.selected,
    required this.onClose,
    required this.onDragStarted,
    required this.onDragCompleted,
  });

  @override
  State<Tab> createState() => _TabState();
}

class _TabState extends State<Tab> {
  bool closeButtonHovered = false;

  @override
  Widget build(BuildContext context) {
    SettingsModel settingsModel = InheritedModel.inheritFrom<SettingsModel>(context, aspect: 'tabColor')!;
    Widget w = ListenableBuilder(
      listenable: widget.model,
      builder: (context, child) => IntrinsicWidth(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 100,
          ),
          child: Container(
            height: 30,
            color: (settingsModel.tabColor != null)
                ? settingsModel.tabColor!(widget.selected)
                : widget.selected
                    ? Colors.blueGrey
                    : Colors.grey,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(3.0),
                  child: Text(widget.model.title),
                ),
                const Spacer(),
                IconButton(
                  icon: (!widget.model.modified || closeButtonHovered)
                      ? const Icon(Icons.close, size: 15)
                      : const Icon(Icons.fiber_manual_record, size: 15),
                  onPressed: widget.onClose,
                  onHover: (value) => setState(() {
                    closeButtonHovered = value;
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Draggable<TabModel>(
      data: widget.model,
      feedback: Opacity(
        opacity: 0.5,
        child: w,
      ),
      onDragStarted: widget.onDragStarted,
      onDragCompleted: widget.onDragCompleted,
      child: w,
    );
  }
}

class TabDraggingZone extends StatefulWidget {
  final bool hovered;
  final Color? hoveringColor;
  final Function() onDragEnter;
  final Function() onDragExit;
  final Function(TabModel) onDragAccept;

  const TabDraggingZone({
    super.key,
    required this.hovered,
    this.hoveringColor,
    required this.onDragEnter,
    required this.onDragExit,
    required this.onDragAccept,
  });

  @override
  State<TabDraggingZone> createState() => _TabDragZoneZoneState();
}

class _TabDragZoneZoneState extends State<TabDraggingZone> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<TabModel>(
      onMove: (details) {
        if (!hovered) {
          setState(() => hovered = true);
          widget.onDragEnter();
        }
      },
      onLeave: (data) {
        setState(() => hovered = false);
        widget.onDragExit();
      },
      onAcceptWithDetails: (details) {
        setState(() => hovered = false);
        widget.onDragAccept(details.data);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 3,
          height: 30,
          color: (widget.hovered || hovered) ? widget.hoveringColor ?? Colors.black : Colors.transparent,
        );
      },
    );
  }
}

class TabBar extends StatefulWidget {
  const TabBar({super.key});

  @override
  State<TabBar> createState() => _TabBarState();
}

enum DraggingState { idle, dragging, accepted }

class _TabBarState extends State<TabBar> {
  List<bool> dragingZoneHovered = [];
  int? tabCount;
  DraggingState draggingState = DraggingState.idle;
  int addedTabIndex = -1;

  TabDraggingZone buildTabDragZone(int index, {bool transparent = false}) {
    return TabDraggingZone(
      hovered: dragingZoneHovered[index],
      hoveringColor: (transparent) ? Colors.transparent : null,
      onDragEnter: () {
        setState(() => dragingZoneHovered[index] = true);
      },
      onDragExit: () {
        setState(() => dragingZoneHovered[index] = false);
      },
      onDragAccept: (data) {
        if (draggingState == DraggingState.dragging) {
          draggingState = DraggingState.accepted;
          addedTabIndex = index;
        }
        setState(() {
          dragingZoneHovered[index] = false;
        });
        context.read<TabbedViewModel>().insertTab(index, data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    SettingsModel settingsModel = InheritedModel.inheritFrom<SettingsModel>(context, aspect: 'tabBarBackgroundColor')!;
    List<TabModel> tabs = context.select<TabbedViewModel, List<TabModel>>((TabbedViewModel model) => model.tabs);

    if (tabCount == null || tabCount != tabs.length) {
      setState(() {
        tabCount = tabs.length;
        dragingZoneHovered = List.generate(tabs.length + 1, (index) => false);
      });
    }

    return Container(
      color: settingsModel.tabBarBackgroundColor ?? Colors.transparent,
      child: Stack(
        children: [
          Row(
            children: [
              buildTabDragZone(0),
              for (int i = 0; i < tabs.length; i++) ...[
                Stack(
                  children: [
                    Positioned.fill(
                      child: Row(
                        children: [
                          Expanded(
                            child: buildTabDragZone(i, transparent: true),
                          ),
                          Expanded(
                            child: buildTabDragZone(i + 1, transparent: true),
                          ),
                        ],
                      ),
                    ),
                    IgnorePointer(
                      ignoring: draggingState != DraggingState.idle,
                      child: GestureDetector(
                        onTap: () => context.read<TabbedViewModel>().selectTab(i),
                        child: Selector<TabbedViewModel, int?>(
                          selector: (context, TabbedViewModel model) => model.selectedTab,
                          builder: (context, selectedTab, child) {
                            return Tab(
                              model: tabs[i],
                              selected: selectedTab == i,
                              onClose: () => context.read<TabbedViewModel>().removeTab(i),
                              onDragStarted: () {
                                setState(() {
                                  draggingState = DraggingState.dragging;
                                });
                              },
                              onDragCompleted: () {
                                if (draggingState == DraggingState.accepted && addedTabIndex < i) {
                                  i++;
                                }
                                setState(() {
                                  draggingState = DraggingState.idle;
                                });
                                context.read<TabbedViewModel>().removeTab(i);
                              },
                            );
                          },
                        ),
                      ),
                    )
                  ],
                ),
                buildTabDragZone(i + 1),
              ],
              Expanded(
                child: buildTabDragZone(tabs.length, transparent: true),
              ),
            ],
          )
        ],
      ),
    );
  }
}

enum ContentViewZone { top, bottom, left, right, center, none }

class ContentView extends StatefulWidget {
  final Widget child;
  final Function(ContentViewZone zone, TabModel data) onDragAccept;

  const ContentView({super.key, required this.child, required this.onDragAccept});

  @override
  State<ContentView> createState() => _ContentViewState();
}

class _ContentViewState extends State<ContentView> {
  ContentViewZone hoveredZone = ContentViewZone.none;

  void onDragAccept(data) {
    widget.onDragAccept(hoveredZone, data);
    setState(() => hoveredZone = ContentViewZone.none);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        // Left + Right blue zones
        Positioned.fill(
          child: IgnorePointer(
            child: Row(
              children: [
                Flexible(child: Container(color: (hoveredZone == ContentViewZone.left) ? Colors.blue.withAlpha(100) : Colors.transparent)),
                Flexible(child: Container(color: (hoveredZone == ContentViewZone.right) ? Colors.blue.withAlpha(100) : Colors.transparent)),
              ],
            ),
          ),
        ),
        // Top + Bottom blue zones
        Positioned.fill(
          child: IgnorePointer(
            child: Column(
              children: [
                Flexible(child: Container(color: (hoveredZone == ContentViewZone.top) ? Colors.blue.withAlpha(100) : Colors.transparent)),
                Flexible(child: Container(color: (hoveredZone == ContentViewZone.bottom) ? Colors.blue.withAlpha(100) : Colors.transparent)),
              ],
            ),
          ),
        ),
        // Center blue zones
        Positioned.fill(
          child: IgnorePointer(
            child: Container(color: (hoveredZone == ContentViewZone.center) ? Colors.blue.withAlpha(100) : Colors.transparent),
          ),
        ),
        // Drag targets
        Positioned.fill(
          child: Row(
            children: [
              // Left
              Flexible(
                child: DraggingZone(
                  onDragEnter: () => setState(() => hoveredZone = ContentViewZone.left),
                  onDragExit: () => setState(() => hoveredZone = ContentViewZone.none),
                  onDragAccept: onDragAccept,
                ),
              ),
              // Middle
              Flexible(
                flex: 2,
                child: Column(
                  children: [
                    // Top
                    Flexible(
                      child: DraggingZone(
                        onDragEnter: () => setState(() => hoveredZone = ContentViewZone.top),
                        onDragExit: () => setState(() => hoveredZone = ContentViewZone.none),
                        onDragAccept: onDragAccept,
                      ),
                    ),
                    // Center
                    Flexible(
                      flex: 2,
                      child: DraggingZone(
                        onDragEnter: () => setState(() => hoveredZone = ContentViewZone.center),
                        onDragExit: () => setState(() => hoveredZone = ContentViewZone.none),
                        onDragAccept: onDragAccept,
                      ),
                    ),
                    // Bottom
                    Flexible(
                      child: DraggingZone(
                        onDragEnter: () => setState(() => hoveredZone = ContentViewZone.bottom),
                        onDragExit: () => setState(() => hoveredZone = ContentViewZone.none),
                        onDragAccept: onDragAccept,
                      ),
                    ),
                  ],
                ),
              ),
              // Right
              Flexible(
                child: DraggingZone(
                  onDragEnter: () => setState(() => hoveredZone = ContentViewZone.right),
                  onDragExit: () => setState(() => hoveredZone = ContentViewZone.none),
                  onDragAccept: onDragAccept,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}

class TabbedView extends StatefulWidget {
  final TabbedViewModel model;
  final MultipleTabbedViewController controller;

  const TabbedView({super.key, required this.model, required this.controller});

  @override
  State<TabbedView> createState() => _TabbedViewState();
}

class _TabbedViewState extends State<TabbedView> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.model,
      child: Consumer<TabbedViewModel>(builder: (context, model, child) {
        return Column(
          children: [
            const TabBar(),
            Expanded(
              child: ContentView(
                onDragAccept: (ContentViewZone zone, TabModel data) {
                  switch (zone) {
                    case ContentViewZone.center:
                      model.addTab(data);
                    case ContentViewZone.left:
                      widget.controller.addTabLeftOf(model, data);
                    case ContentViewZone.right:
                      widget.controller.addTabRightOf(model, data);
                    case ContentViewZone.top:
                      widget.controller.addTabTopOf(model, data);
                    case ContentViewZone.bottom:
                      widget.controller.addTabBottomOf(model, data);
                    default:
                  }
                },
                child: (model.selectedTab != null && model.tabs.isNotEmpty)
                    ? IndexedStack(
                        index: model.selectedTab,
                        children: model.tabs.map((tab) => tab.widget).toList(),
                      )
                    : Center(child: Text("No opened tab")),
              ),
            ),
          ],
        );
      }),
    );
  }
}
