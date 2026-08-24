import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/service_locator.dart';
import 'providers/bci_provider.dart';
import 'theme/app_theme.dart';
import 'views/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Dependency Inversion Principle (DIP) Service Locator
  ServiceLocator.instance.initialize();

  runApp(
    ChangeNotifierProvider(
      create: (_) => BciProvider(
        studentRepository: ServiceLocator.instance.studentRepository,
        courseRepository: ServiceLocator.instance.courseRepository,
        enrolmentRepository: ServiceLocator.instance.enrolmentRepository,
        studentValidator: ServiceLocator.instance.studentValidator,
        courseValidator: ServiceLocator.instance.courseValidator,
        studentFilterStrategy: ServiceLocator.instance.studentFilterStrategy,
        courseFilterStrategy: ServiceLocator.instance.courseFilterStrategy,
        enrolmentService: ServiceLocator.instance.enrolmentService,
        studentController: ServiceLocator.instance.studentController,
        courseController: ServiceLocator.instance.courseController,
        enrolmentController: ServiceLocator.instance.enrolmentController,
        feeCalculatorController: ServiceLocator.instance.feeCalculatorController,
        notificationController: ServiceLocator.instance.notificationController,
      )..initData(),
      child: const BciApp(),
    ),
  );
}

class BciApp extends StatelessWidget {
  const BciApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<BciProvider>(context);

    return MaterialApp(
      title: 'BCI Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: provider.isLoading
          ? Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'BCI Management System',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Loading student & course database...',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    const SizedBox(
                      width: 140,
                      child: LinearProgressIndicator(),
                    ),
                  ],
                ),
              ),
            )
          : const MainShell(),
    );
  }
}
