import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../data/repositories/budget_repository.dart';
import '../../logic/budget_settings_controller.dart';

class BudgetSettingsScreen extends StatelessWidget {
  const BudgetSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = Get.find<BudgetRepository>();
    final controller = Get.put(BudgetSettingsController(repository));

    final currentYear = DateTime.now().year;
    final formKey = GlobalKey<FormState>();
    
    // Initialize controllers with existing budget or defaults
    final yearController = TextEditingController(text: currentYear.toString());
    final amountController = TextEditingController();
    final currencyController = TextEditingController(text: AppConstants.defaultCurrency);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Obx(() {
        if (controller.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty && controller.currentBudget == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  controller.errorMessage,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.refresh,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Info Card
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          controller.currentBudget == null
                              ? 'Set your annual travel budget for $currentYear'
                              : 'Update your annual travel budget',
                          style: TextStyle(color: Colors.blue[900]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Year
              TextFormField(
                controller: yearController..text = controller.currentBudget?.year.toString() ?? currentYear.toString(),
                decoration: const InputDecoration(
                  labelText: 'Year',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                  enabled: false,
                ),
                readOnly: true,
              ),
              const SizedBox(height: 16),

              // Total Amount
              TextFormField(
                controller: amountController..text = controller.currentBudget?.totalAmount.toString() ?? '',
                decoration: InputDecoration(
                  labelText: 'Total Budget',
                  hintText: 'Enter your annual budget',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.attach_money),
                  prefixText: AppConstants.currencySymbol,
                  helperText: 'This is the total amount you plan to spend on travel this year',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => Validators.validatePositiveNumber(
                  value,
                  fieldName: 'Budget amount',
                ),
              ),
              const SizedBox(height: 16),

              // Currency
              DropdownButtonFormField<String>(
                value: controller.currentBudget?.currency ?? AppConstants.defaultCurrency,
                decoration: const InputDecoration(
                  labelText: 'Currency',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_exchange),
                ),
                items: const [
                  DropdownMenuItem(value: 'CNY', child: Text('CNY (¥)')),
                  DropdownMenuItem(value: 'USD', child: Text('USD (\$)')),
                  DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                  DropdownMenuItem(value: 'GBP', child: Text('GBP (£)')),
                  DropdownMenuItem(value: 'JPY', child: Text('JPY (¥)')),
                ],
                onChanged: (value) {
                  if (value != null) currencyController.text = value;
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              Obx(() => ElevatedButton(
                    onPressed: controller.isSaving
                        ? null
                        : () => _saveBudget(
                              context,
                              formKey,
                              controller,
                              int.parse(yearController.text),
                              amountController.text,
                              currencyController.text,
                            ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: controller.isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            controller.currentBudget == null
                                ? 'Create Budget'
                                : 'Update Budget',
                          ),
                  )),

              // Show current budget info if exists
              if (controller.currentBudget != null) ...[
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Current Budget Information',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _buildInfoRow(
                  context,
                  'Budget ID',
                  controller.currentBudget!.id.toString(),
                ),
                _buildInfoRow(
                  context,
                  'Created',
                  controller.currentBudget!.createdAt != null
                      ? controller.currentBudget!.createdAt!
                          .toLocal()
                          .toString()
                          .split('.')[0]
                      : 'N/A',
                ),
              ],
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Future<void> _saveBudget(
    BuildContext context,
    GlobalKey<FormState> formKey,
    BudgetSettingsController controller,
    int year,
    String amountText,
    String currency,
  ) async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    final amount = double.parse(amountText);
    final success = await controller.saveBudget(year, amount, currency);

    if (success && context.mounted) {
      Get.snackbar(
        'Success',
        'Budget ${controller.currentBudget?.id == null ? "created" : "updated"} successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green[100],
      );
    } else if (context.mounted && controller.errorMessage.isNotEmpty) {
      Get.snackbar(
        'Error',
        controller.errorMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
      );
    }
  }
}
