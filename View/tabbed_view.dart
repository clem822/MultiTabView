part of 'multiple_tabbed_view.dart';

class DraggingZone extends StatefulWidget {
  final Function() onDragEnter;
  final Function() onDragExit;
  final Function((String, Widget)) onDragAccept;

  const DraggingZone({super.key, required this.onDragEnter, required this.onDragExit, required this.onDragAccept});

  @override
  State<DraggingZone> createState() => _DraggingZoneState();
}

class _DraggingZoneState extends State<DraggingZone> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<(String, Widget)>(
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

class Tab extends StatelessWidget {
  final String title;
  final bool selected;
  final Widget content;
  final Function() onClose;
  final Function() onDragStarted;
  final Function() onDragCompleted;

  const Tab({
    super.key,
    required this.title,
    required this.selected,
    required this.content,
    required this.onClose,
    required this.onDragStarted,
    required this.onDragCompleted,
  });

  @override
  Widget build(BuildContext context) {
    SettingsModel settingsModel = InheritedModel.inheritFrom<SettingsModel>(context, aspect: 'tabColor')!;
    Widget w = IntrinsicWidth(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: 100,
        ),
        child: Container(
          height: 30,
          color: (settingsModel.tabColor != null)
              ? settingsModel.tabColor!(selected)
              : selected
                  ? Colors.blueGrey
                  : Colors.grey,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(3.0),
                child: Text(title),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 15),
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ),
    );

    return Draggable<(String, Widget)>(
      data: (title, content),
      feedback: Opacity(
        opacity: 0.5,
        child: w,
      ),
      onDragStarted: onDragStarted,
      onDragCompleted: onDragCompleted,
      child: w,
    );
  }
}

class InterTabZone extends StatefulWidget {
  final bool hovered;
  final Function() onDragEnter;
  final Function() onDragExit;
  final Function((String, Widget)) onDragAccept;

  const InterTabZone({
    super.key,
    required this.hovered,
    required this.onDragEnter,
    required this.onDragExit,
    required this.onDragAccept,
  });

  @override
  State<InterTabZone> createState() => _InterTabZoneState();
}

class _InterTabZoneState extends State<InterTabZone> {
  bool hovered = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<(String, Widget)>(
      onMove: (details) {
        setState(() => hovered = true);
        widget.onDragEnter();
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
          color: (widget.hovered || hovered) ? Colors.black : Colors.transparent,
        );
      },
    );
  }
}

class TabBar extends StatefulWidget {
  final TabbedViewModel model;
  final Function(int index) removeTab;
  final Function(int index, (String, Widget)) addTab;

  const TabBar({
    super.key,
    required this.model,
    required this.removeTab,
    required this.addTab,
  });

  @override
  State<TabBar> createState() => _TabBarState();
}

enum DraggingState { idle, dragging, accepted }

class _TabBarState extends State<TabBar> {
  List<bool> hoveredInterTabZones = [];
  DraggingState draggingState = DraggingState.idle;
  int addedTabIndex = -1;

  @override
  void initState() {
    super.initState();
    updateHoveredInterTabZones();
    widget.model.addListener(updateHoveredInterTabZones);
  }

  @override
  void dispose() {
    widget.model.removeListener(updateHoveredInterTabZones);
    super.dispose();
  }

  void updateHoveredInterTabZones() {
    setState(() {
      hoveredInterTabZones = List.generate(widget.model.tabs.length + 1, (index) => false);
    });
  }

  void onDragEnter(int index) {
    setState(() => hoveredInterTabZones[index] = true);
  }

  void onDragExit(int index) {
    setState(() => hoveredInterTabZones[index] = false);
  }

  void onDragAccept(int index, data) {
    if (draggingState == DraggingState.dragging) {
      draggingState = DraggingState.accepted;
      addedTabIndex = index;
    }
    setState(() {
      hoveredInterTabZones[index] = false;
    });
    widget.addTab(index, data);
  }

  @override
  Widget build(BuildContext context) {
    SettingsModel settingsModel = InheritedModel.inheritFrom<SettingsModel>(context, aspect: 'tabBarBackgroundColor')!;
    return Container(
      color: settingsModel.tabBarBackgroundColor ?? Colors.transparent,
      child: Row(
        children: [
          for (int i = 0; i < widget.model.tabs.length; i++) ...[
            InterTabZone(
              hovered: hoveredInterTabZones[i],
              onDragEnter: () => onDragEnter(i),
              onDragExit: () => onDragExit(i),
              onDragAccept: (data) => onDragAccept(i, data),
            ),
            Stack(
              children: [
                GestureDetector(
                  onTap: () => widget.model.selectTab(i),
                  child: Tab(
                    title: widget.model.tabs[i].$1,
                    selected: widget.model.selectedTab == i,
                    content: widget.model.tabs[i].$2,
                    onClose: () => widget.removeTab(i),
                    onDragStarted: () {
                      draggingState = DraggingState.dragging;
                    },
                    onDragCompleted: () {
                      if (draggingState == DraggingState.accepted && addedTabIndex < i) {
                        i++;
                      }
                      draggingState = DraggingState.idle;
                      widget.removeTab(i);
                    },
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: DraggingZone(
                          onDragEnter: () => onDragEnter(i),
                          onDragExit: () => onDragExit(i),
                          onDragAccept: (data) => onDragAccept(i, data),
                        ),
                      ),
                      Expanded(
                        child: DraggingZone(
                          onDragEnter: () => onDragEnter(i + 1),
                          onDragExit: () => onDragExit(i + 1),
                          onDragAccept: (data) => onDragAccept(i + 1, data),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          InterTabZone(
            hovered: hoveredInterTabZones[widget.model.tabs.length],
            onDragEnter: () => onDragEnter(widget.model.tabs.length),
            onDragExit: () => onDragExit(widget.model.tabs.length),
            onDragAccept: (data) => onDragAccept(widget.model.tabs.length, data),
          ),
          Expanded(
            child: SizedBox(
              height: 30,
              child: DraggingZone(
                onDragEnter: () => onDragEnter(widget.model.tabs.length),
                onDragExit: () => onDragExit(widget.model.tabs.length),
                onDragAccept: (data) => onDragAccept(widget.model.tabs.length, data),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum ContentViewZone { top, bottom, left, right, center, none }

class ContentView extends StatefulWidget {
  final Widget child;
  final Function(ContentViewZone zone, (String, Widget) data) onDragAccept;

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
    return ListenableBuilder(
      key: ObjectKey(widget.model.hashCode), // To prevent exchanges between states and widget ?
      listenable: widget.model,
      builder: (context, child) {
        return Column(
          children: [
            TabBar(
              model: widget.model,
              removeTab: (int index) => widget.model.removeTab(index),
              addTab: (int index, (String, Widget) data) => widget.model.insertTab(index, data),
            ),
            Expanded(
              child: ContentView(
                onDragAccept: (ContentViewZone zone, (String, Widget) data) {
                  switch (zone) {
                    case ContentViewZone.center:
                      widget.model.addTab(data);
                    case ContentViewZone.left:
                      widget.controller.addTabLeftOf(widget.model, data);
                    case ContentViewZone.right:
                      widget.controller.addTabRightOf(widget.model, data);
                    case ContentViewZone.top:
                      widget.controller.addTabTopOf(widget.model, data);
                    case ContentViewZone.bottom:
                      widget.controller.addTabBottomOf(widget.model, data);
                    default:
                  }
                },
                child: (widget.model.selectedTab != null && widget.model.tabs.isNotEmpty)
                    ? widget.model.tabs[widget.model.selectedTab!].$2
                    : Center(child: Text("No opened tab")),
              ),
            ),
          ],
        );
      },
    );
  }
}
