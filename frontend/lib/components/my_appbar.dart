// ignore_for_file: prefer_const_constructors, unnecessary_null_in_if_null_operators, depend_on_referenced_packages, implementation_imports, unnecessary_import

// Importing necessary libraries
import 'package:appointment_app/utils/config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/container.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// This class is used to create custom AppBar at the top of the page
class MyAppBar extends StatefulWidget implements PreferredSizeWidget {
  const MyAppBar(
      {super.key, this.appTitle, this.route, this.icon, this.actions});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  final String? appTitle;
  final String? route;
  final FaIcon? icon;
  final List<Widget>? actions;

  @override
  State<MyAppBar> createState() => _MyAppBarState();
}

class _MyAppBarState extends State<MyAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: true,
      backgroundColor: Config.primaryColor,
      elevation: 0,
      title: Text(
        widget.appTitle!,
        style: TextStyle(
          fontSize: 20,
          color: Colors.white,
        ),
      ),
      leading: widget.icon != null
          ? Container(
              margin: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: IconButton(
                onPressed: () {
                  if (widget.route != null) {
                    Navigator.of(context).pushNamed(widget.route!);
                  } else {
                    Navigator.of(context).pop();
                  }
                },
                icon: widget.icon!,
                iconSize: 16,
                color: Colors.white,
              ),
            )
          : null,
      actions: widget.actions ?? null,
    );
  }
}
