import 'dart:async';
import 'dart:convert';
import 'package:bloc/bloc.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:alforja/db/db_general.dart';

/// Events for the login BLoC.
abstract class LoginEvent {}

/// Loads the word and hash lists from assets.
class LoginLoadJsons extends LoginEvent {}

/// Checks the entered word against the SHA-256 hash list.
class LoginCheckWord extends LoginEvent {
  final String text;
  LoginCheckWord(this.text);
}

/// Copies the displayed value to the clipboard.
class LoginCopyValue extends LoginEvent {
  final String valor;
  LoginCopyValue(this.valor);
}

/// States for the login BLoC.
abstract class LoginState {}

/// Initial state, before anything has loaded.
class LoginInitial extends LoginState {}

/// Loading the JSON assets.
class LoginLoading extends LoginState {}

/// Loaded successfully: [value] is the word to show, [listW] the accepted hashes.
class LoginLoaded extends LoginState {
  final String value;
  final List<String> listW;
  LoginLoaded({required this.value, required this.listW});
}

/// An error occurred while loading or checking.
class LoginError extends LoginState {
  final String message;
  LoginError(this.message);
}

/// The entered word was accepted (activation succeeded).
class LoginAccepted extends LoginState {}

/// The entered word was rejected (activation failed).
class LoginDeclined extends LoginState {}

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(LoginInitial()) {
    on<LoginLoadJsons>(_onLoadJsons);
    on<LoginCheckWord>(_onCheckWord);
    on<LoginCopyValue>(_onCopyValue);
  }

  Future<void> _onLoadJsons(
      LoginLoadJsons event, Emitter<LoginState> emit) async {
    emit(LoginLoading());
    try {
      final jsonG = await rootBundle.loadString("assets/json/guayaba_words.json");
      final jsonW = await rootBundle.loadString("assets/json/sha_words.json");

      final dataG = await jsonDecode(jsonG);
      final dataW = await jsonDecode(jsonW);

      final listG =
          List<String>.from(dataG.map((e) => e['word'] as String));
      final listW =
          List<String>.from(dataW.map((e) => e['sha_word'] as String));

      if (listG.isEmpty) {
        emit(LoginError('No hay palabras disponibles'));
        return;
      }

      final value = listG[DateTime.now().millisecondsSinceEpoch % listG.length];
      emit(LoginLoaded(value: value, listW: listW));
    } catch (e) {
      emit(LoginError('Error cargando recursos: $e'));
    }
  }

  Future<void> _onCheckWord(
      LoginCheckWord event, Emitter<LoginState> emit) async {
    if (state is! LoginLoaded) return;
    final loaded = state as LoginLoaded;

    final text = event.text.trim();
    if (text.isEmpty) {
      emit(LoginDeclined());
      return;
    }

    final convert = sha256.convert(utf8.encode(text)).toString();

    if (loaded.listW.contains(convert)) {
      await DB.activate(true);
      emit(LoginAccepted());
    } else {
      emit(LoginDeclined());
    }
  }

  Future<void> _onCopyValue(
      LoginCopyValue event, Emitter<LoginState> emit) async {
    await Clipboard.setData(ClipboardData(text: event.valor));
  }
}
