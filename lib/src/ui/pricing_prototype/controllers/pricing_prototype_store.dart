import 'package:flutter/widgets.dart';

/// The example numbers on the Prototypes page; nothing is saved.
class PricingPrototypeStore extends ChangeNotifier {
  final purchasePriceController = TextEditingController(text: '40,00');

  final contentAmountController = TextEditingController(text: '1000');

  final amountUsedController = TextEditingController(text: '60');

  final costController = TextEditingController(text: '40,00');

  final operationalMarginController = TextEditingController(text: '30');

  final profitMarginController = TextEditingController(text: '20');

  @override
  void dispose() {
    purchasePriceController.dispose();
    contentAmountController.dispose();
    amountUsedController.dispose();
    costController.dispose();
    operationalMarginController.dispose();
    profitMarginController.dispose();
    super.dispose();
  }
}
