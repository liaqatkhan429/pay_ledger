import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pay_ledger/model/onboarding.dart';
import 'package:pay_ledger/views/home.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  PageController controller = PageController();
  int currentIndex = 0;
  Timer? timer;

  List<Onboarding> onboardingList = [
    Onboarding(image: "assets/candidate1.png", title: "Manage Your Customers Easily", description: "Add customers and keep all their payment records in one secure place."),
    Onboarding(image: "assets/candidate2.png", title: "Track Payments & Currency Rates", description: "Record date, amount received, currency, exchange rate and view live market rates for reference."),
    Onboarding(image: "assets/candidate3.png", title: "Clear Records in PKR", description: "Convert payments into PKR using your own rate and maintain accurate, offline records anytime."),
  ];

  @override
  void initState() {
    super.initState();
    controller = PageController();

    timer = Timer.periodic(const Duration(seconds: 2), (Timer timer) {
      if (currentIndex < onboardingList.length - 1) {
        currentIndex++;
      } else {
        currentIndex = 0;
      }

      controller.animateToPage(
        currentIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }


  @override
  void dispose() {
    controller.dispose();
    timer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: controller,
              itemCount: onboardingList.length,
              onPageChanged: (index){
              currentIndex = index;
              },
              itemBuilder: (context, i){
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(onboardingList[i].image.toString()),
                  SizedBox(height: 20,),
                  Text(onboardingList[i].title.toString(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.mulish(
                    fontSize: 30,
                    fontWeight: FontWeight.w600,
                  ),),
                  SizedBox(height: 20,),
                  Text(onboardingList[i].description.toString(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.mulish(
                      fontSize: 15,
                      fontWeight: FontWeight.w100,
                    ),
                  ),
                ],
              ),
            );
          }),

        // smooth indicator
          Positioned(
            bottom: 115,
            left: 0,
            right: 0,
            child: Center(
              child:  SmoothPageIndicator(
                controller: controller,
                count: onboardingList.length,
                effect: CustomizableEffect(
                  activeDotDecoration: DotDecoration(
                    width: 32,
                    height: 12,
                    color: Colors.indigo,
                    rotationAngle: 180,
                    verticalOffset: -10,
                    borderRadius: BorderRadius.circular(24),
                    dotBorder: DotBorder(
                      padding: 2,
                      width: 2,
                      color: Colors.indigo,
                    ),
                  ),
                  dotDecoration: DotDecoration(
                    width: 24,
                    height: 12,
                    color: Colors.grey,
                    dotBorder: DotBorder(
                      padding: 2,
                      width: 2,
                      color: Colors.grey,
                    ),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(2),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(2)),

                    verticalOffset: 0,
                  ),
                  spacing: 6.0,
                ),
              ),
            ),
          ),

          // Button
          Positioned(
            bottom: 18,
            right: 15,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 600),
                    pageBuilder: (context, animation, secondaryAnimation) =>
                    const CustomerListView(),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {

                      final slideAnimation = Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ));

                      final fadeAnimation = Tween<double>(
                        begin: 0.0,
                        end: 1.0,
                      ).animate(animation);

                      return SlideTransition(
                        position: slideAnimation,
                        child: FadeTransition(
                          opacity: fadeAnimation,
                          child: child,
                        ),
                      );
                    },
                  ),
                );

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white, // text & icon color
                elevation: 8,
                shadowColor: Colors.black54,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Get Started',
                style: GoogleFonts.mulish(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),

        ],
      ),
    );
  }
}
