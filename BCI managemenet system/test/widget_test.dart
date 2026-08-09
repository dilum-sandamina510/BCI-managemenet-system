import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:bci_management_system/main.dart';
import 'package:bci_management_system/core/service_locator.dart';
import 'package:bci_management_system/providers/bci_provider.dart';

void main() {
  testWidgets('BCI Management System smoke test', (WidgetTester tester) async {
    ServiceLocator.instance.initialize();

    // Build our app wrapped in provider and trigger a frame.
    await tester.pumpWidget(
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
        ),
        child: const BciApp(),
      ),
    );

    // Verify title text exists during splash/main loading
    expect(find.text('BCI Management System'), findsOneWidget);
  });
}
