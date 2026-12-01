import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class IconPickerScreen extends StatelessWidget {
  const IconPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("选择图标"),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: Center(
            child: Text("Free", style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 40, left: 16, right: 16),
        children: [
          _buildCategory(context, "人体基本生存需求", [
            FontAwesomeIcons.utensils, FontAwesomeIcons.mugHot, FontAwesomeIcons.beer,
            FontAwesomeIcons.burger, FontAwesomeIcons.pizzaSlice, FontAwesomeIcons.apple,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.toilet, FontAwesomeIcons.bed, FontAwesomeIcons.couch,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.bath, FontAwesomeIcons.shower, FontAwesomeIcons.handsBubbles,
            FontAwesomeIcons.tooth, FontAwesomeIcons.pills,
          ]),

          _buildCategory(context, "公事", [
            FontAwesomeIcons.bookOpen, FontAwesomeIcons.penNib, FontAwesomeIcons.graduationCap,
            FontAwesomeIcons.laptop, FontAwesomeIcons.briefcase, FontAwesomeIcons.calculator,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.phone, FontAwesomeIcons.video, FontAwesomeIcons.comments,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.lightbulb, FontAwesomeIcons.globe, FontAwesomeIcons.bullseye,
            FontAwesomeIcons.moon,
          ]),

          _buildCategory(context, "家务杂事", [
            FontAwesomeIcons.broom, FontAwesomeIcons.shirt, FontAwesomeIcons.bucket,
            FontAwesomeIcons.trashCan,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.cartShopping, FontAwesomeIcons.bagShopping, FontAwesomeIcons.hammer,
            FontAwesomeIcons.batteryFull, FontAwesomeIcons.download, FontAwesomeIcons.car,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.dog, FontAwesomeIcons.cat, FontAwesomeIcons.baby,
            FontAwesomeIcons.cubes,
          ]),

          _buildCategory(context, "享受的放松活动", [
            FontAwesomeIcons.personRunning, FontAwesomeIcons.personWalking, FontAwesomeIcons.dumbbell,
            FontAwesomeIcons.spa, FontAwesomeIcons.personSwimming, FontAwesomeIcons.bicycle,
            FontAwesomeIcons.basketball, FontAwesomeIcons.tree,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.gamepad, FontAwesomeIcons.mobileScreen, FontAwesomeIcons.music,
            FontAwesomeIcons.film, FontAwesomeIcons.tv, FontAwesomeIcons.headphones,
            FontAwesomeIcons.camera, FontAwesomeIcons.paintbrush, FontAwesomeIcons.smoking,
            const SizedBox(width: double.infinity, height: 16),
            FontAwesomeIcons.carSide, FontAwesomeIcons.bus, FontAwesomeIcons.plane,
            FontAwesomeIcons.hourglass, FontAwesomeIcons.road,
          ]),
        ],
      ),
    );
  }

  Widget _buildCategory(BuildContext context, String title, List<dynamic> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 16),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.0,
            ),
          ),
        ),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: items.map((item) {
            // 👇 核心修改：把 IconData 换成 FaIconData
            if (item is FaIconData) {
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => Navigator.pop(context, item as dynamic), // 强行无视类型检查
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: FaIcon(
                      item,
                      size: 30,
                      color: const Color(0xFF333333),
                    ),
                  ),
                ),
              );
            }
            return item as Widget;
          }).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}