// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:careid_doctor/core/routes/app_routes.dart';
import 'package:careid_doctor/data/models/clinical_models.dart';
import 'package:careid_doctor/features/qr_scan/camera_permission_screen.dart';
import 'package:careid_doctor/features/qr_scan/qr_processing_screen.dart';
import 'package:careid_doctor/features/qr_scan/qr_verification_success_screen.dart';
import 'package:careid_doctor/features/qr_scan/qr_error_screen.dart';
import 'package:careid_doctor/features/qr_scan/scan_history_screen.dart';
import 'package:careid_doctor/features/patients/patient_summary_screen.dart';

Future<void> captureDoctorWidget(WidgetTester tester, Widget screen, String filename, {Size physicalSize = const Size(390, 844)}) async {
  print('--> Starting Doctor screen $filename');
  tester.view.physicalSize = physicalSize;
  tester.view.devicePixelRatio = 1.0;

  final key = GlobalKey();

  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Plus Jakarta Sans',
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
    ),
    routes: {
      AppRoutes.cameraPermission: (_) => const CameraPermissionScreen(),
      AppRoutes.qrProcessing: (_) => const Scaffold(body: Text('Processing')),
      AppRoutes.dashboard: (_) => const Scaffold(body: Text('Dashboard')),
      AppRoutes.patientDirectory: (_) => const Scaffold(body: Text('Directory')),
      AppRoutes.appointmentsOverview: (_) => const Scaffold(body: Text('Appointments')),
      AppRoutes.doctorProfile: (_) => const Scaffold(body: Text('Profile')),
      AppRoutes.notificationCenter: (_) => const Scaffold(body: Text('Notifications')),
      AppRoutes.patientSummary: (_) => const Scaffold(body: Text('Summary')),
      AppRoutes.patientProfile: (_) => const Scaffold(body: Text('PatientProfile')),
    },
    home: RepaintBoundary(
      key: key,
      child: screen,
    ),
  ));
  tester.takeException();
  await tester.pump(const Duration(milliseconds: 100));
  tester.takeException();
  await tester.pump(const Duration(milliseconds: 100));
  tester.takeException();

  final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final ui.Image image = await boundary.toImage(pixelRatio: 1.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final bytes = byteData!.buffer.asUint8List();

  final outDir = Directory(r'C:\Users\PABANI\.gemini\antigravity\brain\940411e7-b698-4c49-9373-7dd07e8651b0\scratch');
  final rawFile = File('${outDir.path}/${filename.replaceAll('.png', '.raw')}');
  final header = Uint8List(8);
  final bdata = ByteData.sublistView(header);
  bdata.setUint32(0, image.width);
  bdata.setUint32(4, image.height);

  final fullData = Uint8List(8 + bytes.length);
  fullData.setRange(0, 8, header);
  fullData.setRange(8, 8 + bytes.length, bytes);
  rawFile.writeAsBytesSync(fullData, flush: true);
  print('--> Saved $filename (${rawFile.path}, ${image.width}x${image.height})');
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    FlutterError.onError = (details) {};
  });

  const testPatient = Patient(
    id: 'p-eleanor-thompson',
    name: 'Eleanor Thompson',
    age: 42,
    gender: 'Female',
    bloodGroup: 'B Positive',
    careId: '8821-990-212',
    isCritical: false,
    queueStatus: 'in_progress',
    scheduledTime: '10:30 AM',
    primaryComplaint: 'Hypertension & Type 2 Diabetes Management',
    allergies: ['Penicillin', 'Latex', 'Peanuts'],
    chronicConditions: ['Hypertension', 'Type 2 Diabetes'],
  );

  testWidgets('Capture D-2: Camera Permission Screen', (tester) async {
    await captureDoctorWidget(
      tester,
      const CameraPermissionScreen(),
      'actual_doctor_camera_permission.png',
    );
  });

  testWidgets('Capture D-3: QR Processing Screen', (tester) async {
    await captureDoctorWidget(
      tester,
      const QrProcessingScreen(autoNavigate: false),
      'actual_doctor_qr_processing.png',
    );
  });

  testWidgets('Capture D-4: QR Verification Success Screen', (tester) async {
    await captureDoctorWidget(
      tester,
      const QrVerificationSuccessScreen(patientArg: testPatient),
      'actual_doctor_verification_success.png',
    );
  });

  testWidgets('Capture D-5: QR Error Screen', (tester) async {
    await captureDoctorWidget(
      tester,
      const QrErrorScreen(
        errorTitle: 'QR Code Expired',
        errorMessage: 'This code is no longer valid or not\nrecognized by the system.',
      ),
      'actual_doctor_qr_error.png',
    );
  });

  testWidgets('Capture D-6: Scan History Screen', (tester) async {
    await captureDoctorWidget(
      tester,
      const ScanHistoryScreen(),
      'actual_doctor_scan_history.png',
    );
  });

  testWidgets('Capture D-7: Patient Summary Screen', (tester) async {
    await captureDoctorWidget(
      tester,
      const PatientSummaryScreen(patientArg: testPatient),
      'actual_doctor_patient_summary.png',
    );
  });
}
