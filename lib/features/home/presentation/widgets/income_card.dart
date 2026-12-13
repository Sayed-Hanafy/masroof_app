import 'package:flutter/material.dart';
import 'package:masroof_app/core/constants/app_colors.dart';
import 'package:masroof_app/core/constants/app_size.dart';

class CustomIncomeCard extends StatelessWidget {
  final double totalIncome;

  const CustomIncomeCard({super.key, required this.totalIncome});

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
                          "إجمالي الدخل",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      const Icon(Icons.arrow_downward, size: 20),
                    ],
                  ),
                  
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${totalIncome.toStringAsFixed(2)} EGP',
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
              color: AppLightColors.secondaryNumberColor,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}
