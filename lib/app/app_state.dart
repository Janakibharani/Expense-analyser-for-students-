import '../db/app_database.dart';
import '../providers/dashboard_provider.dart';

final AppDatabase appDb = AppDatabase();
final DashboardProvider dashboardProvider =
    DashboardProvider(appDb);
