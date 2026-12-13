import 'package:flutter/material.dart';
import 'package:masroof_app/core/constants/app_colors.dart';
import 'package:masroof_app/core/constants/app_size.dart';

class CustomOutcomeCard extends StatelessWidget {
  final double totalExpense;

  const CustomOutcomeCard({super.key, required this.totalExpense});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 105,
              decoration: BoxDecoration(
                color: AppLightColors.wightColor,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          "إجمالي المصروفات",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppLightColors.primaryNumberColor,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_upward,
                        size: 20,
                        color: AppLightColors.primaryNumberColor,
                      ),
                    ],
                  ),
                 
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${totalExpense.toStringAsFixed(2)} EGP',
                      style: TextStyle(fontSize: AppSize.sp20),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 8,
            height: 105,
            decoration: BoxDecoration(
              color: AppLightColors.primaryNumberColor,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
