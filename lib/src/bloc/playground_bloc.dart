import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/layout_instruction.dart';
import '../services/llm_service.dart';

class PlaygroundState extends Equatable {
  final LayoutInstruction instruction;
  final bool isLoading;
  final String? errorMessage;

  const PlaygroundState({
    required this.instruction,
    this.isLoading = false,
    this.errorMessage,
  });

  factory PlaygroundState.initial() => const PlaygroundState(
        instruction: LayoutInstruction(
          titleText: 'My Profile',
          backgroundColor: 'blue',
          accentColor: 'white',
        ),
      );

  PlaygroundState copyWith({
    LayoutInstruction? instruction,
    bool? isLoading,
    String? errorMessage,
  }) {
    return PlaygroundState(
      instruction: instruction ?? this.instruction,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [instruction, isLoading, errorMessage];
}

class PlaygroundEvent extends Equatable {
  final String type; // e.g. initialize, applyPrompt, reset
  final String? payload;
  const PlaygroundEvent._(this.type, {this.payload});
  factory PlaygroundEvent.initializeRequested() => const PlaygroundEvent._('init');
  factory PlaygroundEvent.promptSubmitted(String prompt) =>
      PlaygroundEvent._('prompt', payload: prompt);
  factory PlaygroundEvent.resetRequested() => const PlaygroundEvent._('reset');

  @override
  List<Object?> get props => [type, payload];
}

class PlaygroundBloc extends Bloc<PlaygroundEvent, PlaygroundState> {
  final LlmService _llm = LlmService();

  PlaygroundBloc() : super(PlaygroundState.initial()) {
    on<PlaygroundEvent>((event, emit) async {
      switch (event.type) {
        case 'init':
          emit(PlaygroundState.initial());
          break;
        case 'reset':
          emit(PlaygroundState.initial());
          break;
        case 'prompt':
          final String prompt = event.payload ?? '';
          emit(state.copyWith(isLoading: true, errorMessage: null));
          try {
            final compiled = await _llm.compile(prompt);
            final merged = state.instruction.copyWith(
              titleText: compiled.titleText,
              backgroundColor: compiled.backgroundColor,
              accentColor: compiled.accentColor,
              emphasizeSaveButton: compiled.emphasizeSaveButton,
              profileCard: compiled.profileCard,
            );
            emit(state.copyWith(instruction: merged, isLoading: false));
          } catch (e) {
            emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
          }
          break;
      }
    });
  }
}


