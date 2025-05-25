part of '../View/multiple_tabbed_view.dart';

sealed class BaseViewModel with ChangeNotifier {
  ParentViewModel? _parent;
}

sealed class ParentViewModel extends BaseViewModel {}

class MultipleTabbedViewModel extends ParentViewModel {
  BaseViewModel _child;

  MultipleTabbedViewModel(BaseViewModel child) : _child = child {
    _child._parent = this;
  }

  void replaceChild(BaseViewModel newChild) {
    _child = newChild;
    newChild._parent = this;
    notifyListeners();
  }
}

sealed class MultipleChildrenParentViewModel extends ParentViewModel {
  final List<BaseViewModel> _children;

  MultipleChildrenParentViewModel(List<BaseViewModel> children) : _children = children {
    for (var child in children) {
      child._parent = this;
    }
  }

  void replaceChild(BaseViewModel oldChild, BaseViewModel newChild) {
    int index = _children.indexOf(oldChild);
    if (index != -1) {
      _children[index] = newChild;
      newChild._parent = this;
      notifyListeners();
    }
  }

  void insertBefore(BaseViewModel child, BaseViewModel newChild) {
    int index = _children.indexOf(child);
    if (index != -1) {
      _children.insert(index, newChild);
      newChild._parent = this;
      notifyListeners();
    }
  }

  void insertAfter(BaseViewModel child, BaseViewModel newChild) {
    int index = _children.indexOf(child);
    if (index != -1) {
      _children.insert(index + 1, newChild);
      newChild._parent = this;
      notifyListeners();
    }
  }

  void remove(BaseViewModel child) {
    int index = _children.indexOf(child);
    if (index != -1) {
      _children.removeAt(index);
      if (_children.length == 1) {
        if (_parent is MultipleChildrenParentViewModel) {
          (_parent as MultipleChildrenParentViewModel).replaceChild(this, _children[0]);
        } else if (_parent is MultipleTabbedViewModel) {
          (_parent as MultipleTabbedViewModel).replaceChild(_children[0]);
        }
      } else {
        notifyListeners();
      }
    }
  }
}

class MultipleTabbedViewColumnModel extends MultipleChildrenParentViewModel {
  MultipleTabbedViewColumnModel(super.children);
}

class MultipleTabbedViewRowModel extends MultipleChildrenParentViewModel {
  MultipleTabbedViewRowModel(super.children);
}

class TabbedViewModel extends BaseViewModel {
  UnmodifiableListView<(String, Widget)> _tabs;
  int? _selectedTab;

  TabbedViewModel(List<(String, Widget)> tabs, {int selectedTab = 0})
      : _tabs = UnmodifiableListView(tabs),
        _selectedTab = selectedTab;

  UnmodifiableListView<(String, Widget)> get tabs => _tabs;
  int? get selectedTab => _selectedTab;

  void selectTab(int index) {
    if (index >= 0 && index < _tabs.length) {
      _selectedTab = index;
      notifyListeners();
    }
  }

  void addTab((String title, Widget widget) tab) {
    _tabs = UnmodifiableListView([..._tabs, tab]);
    _selectedTab = _tabs.length - 1;
    notifyListeners();
  }

  void insertTab(int index, (String title, Widget widget) tab) {
    if (index >= 0 && index <= _tabs.length) {
      _tabs = UnmodifiableListView([..._tabs.slice(0, index), tab, ..._tabs.slice(index)]);
      _selectedTab = index;
      notifyListeners();
    }
  }

  void removeTab(int index) {
    if (index >= 0 && index < _tabs.length) {
      _tabs = UnmodifiableListView([..._tabs.slice(0, index), ..._tabs.slice(index + 1)]);
      if (_tabs.isEmpty) {
        _selectedTab = null;
      } else if (_selectedTab != null && _selectedTab! >= index) {
        _selectedTab = max<int>(_selectedTab! - 1, 0);
      }
      if (_tabs.isEmpty && _parent is MultipleChildrenParentViewModel) {
        (_parent as MultipleChildrenParentViewModel).remove(this);
      } else {
        notifyListeners();
      }
    }
  }

  void removeSelectedTab() {
    if (_selectedTab != null) {
      removeTab(_selectedTab!);
    }
  }

  void removeAllTabs() {
    _tabs = UnmodifiableListView([]);
    _selectedTab = null;
    if (_parent is MultipleChildrenParentViewModel) {
      (_parent as MultipleChildrenParentViewModel).remove(this);
    } else {
      notifyListeners();
    }
  }
}
