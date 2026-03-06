import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:local_sales/database/database.dart';
import 'package:local_sales/main.dart';
import 'package:local_sales/pages/settings.dart';

class Header extends StatefulWidget {
  const Header({super.key});

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> {
  DateTime today = DateTime.now().toLocal();
  String? date;

  @override
  void initState() {
    super.initState();
    date = DateFormat('EEE, d / M / y').format(today);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white),
      padding: EdgeInsets.only(top: 40, left: 0, right: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 40,
                width:
                    MediaQuery.of(context).size.width *
                    0.82, // Reduced slightly to give Settings more room
                padding: const EdgeInsets.only(left: 15),
                alignment: Alignment.centerLeft,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromARGB(255, 28, 162, 167),
                      Color.fromARGB(255, 90, 239, 199),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Icon(Icons.shopping_bag_rounded, color: Colors.white),
                    const SizedBox(width: 10),
                    // Wrap the text in Expanded to force it to stay within the Container
                    Expanded(
                      // Inside header.dart, replace the hardcoded Text widget:
                      child: FutureBuilder<BusinessData?>(
                        future: database.getBusiness(),
                        builder: (context, snapshot) {
                          // Show the stored name, or a placeholder while loading
                          String name = snapshot.data?.name ?? "My Business";

                          return Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ), // Small padding before the edge of the gradient
                  ],
                ),
              ),
              // The Settings icon now has a guaranteed spot on the right
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.black),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsPage(),
                    ),
                  );
                },
              ),
            ],
          ),
          Container(
            padding: EdgeInsets.only(top: 4, left: 15, right: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Welcome Back"),
                Text(
                  date!,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
