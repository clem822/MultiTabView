part of '../View/multiple_tabbed_view.dart';

enum MultipleTabbedViewControllerViewZone { top, bottom, left, right }

class MultipleTabbedViewController {
  final MultipleTabbedViewModel _model;

  TabbedViewModel? _currentView;

  MultipleTabbedViewController({MultipleTabbedViewModel? model}) : _model = model ?? MultipleTabbedViewModel(TabbedViewModel([])) {
    _currentView = _getFirstView();
  }

  TabbedViewModel _getFirstView() {
    TabbedViewModel internalGetFirstView(MultipleChildrenParentViewModel parentView) {
      for (var child in parentView._children) {
        switch (child) {
          case MultipleTabbedViewModel():
            throw Exception("MultipleTabbedViewModel should not be used as a child view.");
          case TabbedViewModel():
            return child;
          default:
            return internalGetFirstView(child as MultipleChildrenParentViewModel);
        }
      }
      throw Exception("No TabbedViewModel found in the hierarchy.");
    }

    return switch (_model._child) {
      MultipleTabbedViewModel() => throw Exception("MultipleTabbedViewModel should not be used as a child view."),
      TabbedViewModel() => _model._child as TabbedViewModel,
      _ => internalGetFirstView(_model._child as MultipleChildrenParentViewModel),
    };
  }

  void addTabInCurrentView(TabModel tab) {
    _currentView ??= _getFirstView();
    _currentView!.addTab(tab);
  }

  void closeCurrentTab() {
    _currentView?.removeSelectedTab();
  }

  void closeAllTabs() {
    _currentView?.removeAllTabs();
  }

  void closeAllTabsExceptCurrent() {
    // TODO
  }

  void moveTabToNewView(TabModel tab, MultipleTabbedViewControllerViewZone zone) {
    // TODO: A utiliser dans le cas du drop sur zone bleu
  }

  void addTabLeftOf(TabbedViewModel reference, TabModel tab) {
    ParentViewModel? savedParent = reference._parent;
    if (savedParent is MultipleTabbedViewRowModel) {
      savedParent.insertBefore(reference, TabbedViewModel([tab]));
    } else {
      MultipleTabbedViewRowModel newRow = MultipleTabbedViewRowModel([
        TabbedViewModel([tab]),
        reference,
      ]);
      if (savedParent is MultipleTabbedViewColumnModel) {
        savedParent.replaceChild(reference, newRow);
      } else if (savedParent is MultipleTabbedViewModel) {
        savedParent.replaceChild(newRow);
      }
    }
  }

  void addTabRightOf(TabbedViewModel reference, TabModel tab) {
    ParentViewModel? savedParent = reference._parent;
    if (savedParent is MultipleTabbedViewRowModel) {
      savedParent.insertAfter(reference, TabbedViewModel([tab]));
    } else {
      MultipleTabbedViewRowModel newRow = MultipleTabbedViewRowModel([
        reference,
        TabbedViewModel([tab]),
      ]);
      if (savedParent is MultipleTabbedViewColumnModel) {
        savedParent.replaceChild(reference, newRow);
      } else if (savedParent is MultipleTabbedViewModel) {
        savedParent.replaceChild(newRow);
      }
    }
  }

  void addTabTopOf(TabbedViewModel reference, TabModel tab) {
    ParentViewModel? savedParent = reference._parent;
    if (savedParent is MultipleTabbedViewColumnModel) {
      savedParent.insertBefore(reference, TabbedViewModel([tab]));
    } else {
      MultipleTabbedViewColumnModel newColumn = MultipleTabbedViewColumnModel([
        TabbedViewModel([tab]),
        reference,
      ]);
      if (savedParent is MultipleTabbedViewRowModel) {
        savedParent.replaceChild(reference, newColumn);
      } else if (savedParent is MultipleTabbedViewModel) {
        savedParent.replaceChild(newColumn);
      }
    }
  }

  void addTabBottomOf(TabbedViewModel reference, TabModel tab) {
    ParentViewModel? savedParent = reference._parent;
    if (savedParent is MultipleTabbedViewColumnModel) {
      savedParent.insertAfter(reference, TabbedViewModel([tab]));
    } else {
      MultipleTabbedViewColumnModel newColumn = MultipleTabbedViewColumnModel([
        reference,
        TabbedViewModel([tab]),
      ]);
      if (savedParent is MultipleTabbedViewRowModel) {
        savedParent.replaceChild(reference, newColumn);
      } else if (savedParent is MultipleTabbedViewModel) {
        savedParent.replaceChild(newColumn);
      }
    }
  }

  void setModifiedState(GlobalKey key, bool modified) {
    void internalSetModifiedState(BaseViewModel model) {
      switch (model) {
        case MultipleTabbedViewModel parent:
          internalSetModifiedState(parent._child);
        case MultipleChildrenParentViewModel parent:
          parent._children.forEach(internalSetModifiedState);
        case TabbedViewModel tabbedView:
          tabbedView.setModifiedState(key, modified);
      }
    }

    internalSetModifiedState(_model);
  }
}
