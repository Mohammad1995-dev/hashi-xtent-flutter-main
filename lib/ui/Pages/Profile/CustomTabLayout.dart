import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/profile_bloc.dart';
import 'bloc/profile_state.dart';

class CustomTabLayout extends StatefulWidget {
  final List<String> tabs;
  final void Function(String tabName, BuildContext context) onTabSelected;

  CustomTabLayout({required this.tabs, required this.onTabSelected});

  @override
  _CustomTabLayoutState createState() => _CustomTabLayoutState();
}

class _CustomTabLayoutState extends State<CustomTabLayout> with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.tabs.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          child: TabBar(
            controller: _tabController,
            tabs: widget.tabs.map((tab) => Tab(text: tab)).toList(),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: widget.tabs.map((tab) => _buildTabContent(tab, context)).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabContent(String tabName, BuildContext context) {
    if (tabName == 'Posts') {
      return ListView.builder(
        itemCount: 40,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('Post $index'),
            subtitle: Text('Subtitle $index'),
            leading: Icon(Icons.post_add),
            onTap: () {
              // يمكنك إضافة وظيفة عند الضغط على العنصر في القائمة
            },
          );
        },
      );
    } else {
      return Center(
        child: ElevatedButton(
          onPressed: () => widget.onTabSelected(tabName, context),
          child: Text('Load $tabName Data'),
        ),
      );
    }
  }
}
