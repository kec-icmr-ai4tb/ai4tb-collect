import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth/auth_controller.dart';
import 'core/auth/roles.dart';
import 'core/db/app_database.dart';
import 'core/i18n/app_localizations.dart';
import 'core/i18n/locale_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/cough/cough_prototype_screen.dart';
import 'features/dataset/dataset_screen.dart';
import 'features/dev/dev_tools_screen.dart';
import 'features/dev/style_gallery_screen.dart';
import 'features/export/export_screen.dart';
import 'features/home/home_screen.dart';
import 'features/labs/lab_entry_screen.dart';
import 'features/labs/labs_screen.dart';
import 'features/labs/participant_labs_screen.dart';
import 'features/login/auth_gate.dart';
import 'features/records/amend_screen.dart';
import 'features/records/record_screen.dart';
import 'features/records/records_screen.dart';
import 'features/settings/activity_screen.dart';
import 'features/settings/person_screens.dart';
import 'features/settings/settings_screen.dart';
import 'features/upload/upload_screen.dart';
import 'features/visit/unfinished_screen.dart';
import 'features/visit/visit_screen.dart';

/// Routes only the admin may open; anyone else is sent back to Home.
const _adminOnly = ['/export', '/upload', '/settings', '/activity', '/dev'];

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    redirect: (context, state) {
      final path = state.uri.path;
      final admin = ref.read(signedInWorkerProvider)?.role == WorkerRoles.admin;
      return !admin && _adminOnly.any(path.startsWith) ? '/' : null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'visit/:id',
            builder: (context, state) => VisitScreen(visitId: state.pathParameters['id']!),
          ),
          GoRoute(path: 'unfinished', builder: (context, state) => const UnfinishedScreen()),
          GoRoute(
            path: 'records',
            builder: (context, state) => const RecordsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => RecordScreen(visitId: state.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'amend/:step',
                    builder: (context, state) => AmendScreen(
                      visitId: state.pathParameters['id']!,
                      step: int.tryParse(state.pathParameters['step']!) ?? -1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: 'labs',
            builder: (context, state) => const LabsScreen(),
            routes: [
              GoRoute(
                path: ':studyId',
                builder: (context, state) => ParticipantLabsScreen(studyId: state.pathParameters['studyId']!),
                routes: [
                  GoRoute(
                    path: 'test/:testId',
                    builder: (context, state) {
                      final testId = state.pathParameters['testId']!;
                      return LabEntryScreen(
                        studyId: state.pathParameters['studyId']!,
                        kind: LabEntryKind.test,
                        testId: testId == 'new' ? null : testId,
                        testType: state.uri.queryParameters['type'],
                        reason: state.uri.queryParameters['reason'],
                      );
                    },
                  ),
                  GoRoute(
                    path: 'xray',
                    builder: (context, state) => LabEntryScreen(
                      studyId: state.pathParameters['studyId']!,
                      kind: LabEntryKind.xray,
                      reason: state.uri.queryParameters['reason'],
                    ),
                  ),
                  GoRoute(
                    path: 'final',
                    builder: (context, state) => LabEntryScreen(
                      studyId: state.pathParameters['studyId']!,
                      kind: LabEntryKind.classification,
                      reason: state.uri.queryParameters['reason'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(path: 'dataset', builder: (context, state) => const DatasetScreen()),
          GoRoute(path: 'export', builder: (context, state) => const ExportScreen()),
          GoRoute(path: 'upload', builder: (context, state) => const UploadScreen()),
          GoRoute(path: 'activity', builder: (context, state) => const ActivityScreen()),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(path: 'add-person', builder: (context, state) => const AddPersonScreen()),
              GoRoute(
                path: 'pin',
                builder: (context, state) {
                  final (:worker, :own) = state.extra! as ({WorkerRow worker, bool own});
                  return SetPinScreen(worker: worker, own: own);
                },
              ),
              GoRoute(path: 'recovery', builder: (context, state) => const NewRecoveryCodeScreen()),
            ],
          ),
          GoRoute(
            path: 'dev',
            builder: (context, state) => const DevToolsScreen(),
            routes: [
              GoRoute(path: 'cough-test', builder: (context, state) => const CoughPrototypeScreen()),
              GoRoute(path: 'style', builder: (context, state) => const StyleGalleryScreen()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class Ai4tbApp extends ConsumerWidget {
  const Ai4tbApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildAppTheme(),
      locale: ref.watch(localeProvider),
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AuthGate(child: child ?? const SizedBox.shrink()),
      debugShowCheckedModeBanner: false,
    );
  }
}
