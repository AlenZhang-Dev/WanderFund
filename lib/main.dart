import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/repositories/budget_repository.dart';
import 'logic/dashboard_controller.dart';
import 'logic/trip_controller.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/trip_list_screen.dart';
import 'ui/screens/trip_form_screen.dart';
import 'ui/screens/trip_detail_screen.dart';
import 'ui/screens/expense_form_screen.dart';
import 'ui/screens/budget_settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with project credentials
  await Supabase.initialize(
    url: 'https://tjddluzygpialxjvoebl.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRqZGRsdXp5Z3BpYWx4anZvZWJsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njc0MDM0NDIsImV4cCI6MjA4Mjk3OTQ0Mn0.AaugSF06h-FBbYyARIAOser-juOcwdPaxZQSyVi1Fj0',
  );

  runApp(const WanderFundApp());
}

class WanderFundApp extends StatelessWidget {
  const WanderFundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'WanderFund',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialBinding: BindingsBuilder(() {
        // Initialize repository with Supabase client
        final repository = BudgetRepository(Supabase.instance.client);
        Get.put(DashboardController(repository));
        Get.put(TripController(repository));
        Get.put(repository); // Make repository available globally
      }),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const DashboardScreen()),
        GetPage(name: '/trips', page: () => const TripListScreen()),
        GetPage(name: '/trip-form', page: () => const TripFormScreen()),
        GetPage(name: '/trip-detail', page: () => const TripDetailScreen()),
        GetPage(name: '/expense-form', page: () => const ExpenseFormScreen()),
        GetPage(name: '/budget-settings', page: () => const BudgetSettingsScreen()),
      ],
    );
  }
}
