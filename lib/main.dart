import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bloc/evaluator_bloc.dart';
import 'core/evaluator_service.dart';
import 'views/evaluator_screen.dart';

void main() {
  runApp(const AlgorithmEvaluatorApp());
}

class AlgorithmEvaluatorApp extends StatelessWidget {
  const AlgorithmEvaluatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Algorithm Performance Evaluator',
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00FF88),
          brightness: Brightness.dark,
          surface: const Color(0xFF1E1E1E),
          surfaceContainer: const Color(0xFF252526),
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      ),
      home: BlocProvider(
        create: (context) => EvaluatorBloc(EvaluatorService()),
        child: const EvaluatorScreen(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}
