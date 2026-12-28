import 'package:flutter/material.dart';
import '../../services/iap_service.dart';
import '../../services/progress_repository.dart';
import 'ui/screens/home_screen.dart';

class ShadowChroniclesApp extends StatefulWidget {
  const ShadowChroniclesApp({
    super.key,
    ProgressRepository? repository,
    IapService? iapService,
  })  : _repository = repository,
        _iapService = iapService;

  final ProgressRepository? _repository;
  final IapService? _iapService;

  @override
  State<ShadowChroniclesApp> createState() => _ShadowChroniclesAppState();
}

class _ShadowChroniclesAppState extends State<ShadowChroniclesApp> {
  late final ProgressRepository _repository;
  late final IapService _iapService;

  @override
  void initState() {
    super.initState();
    _repository = widget._repository ?? ProgressRepository();
    _iapService = widget._iapService ?? FreeForAllStubIapService();
    if (!_repository.isLoaded) {
      _repository.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shadow Chronicles: 50 Trials',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A10),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF7043),
          brightness: Brightness.dark,
        ),
      ),
      home: HomeScreen(
        repository: _repository,
        iapService: _iapService,
      ),
    );
  }
}
