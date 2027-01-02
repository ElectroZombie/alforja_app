import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:alforja/methods/bar_message_method.dart';
import 'package:alforja/bloc/login_bloc.dart';
import 'package:alforja/widgets/object_widgets/button_widget.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  // ignore: library_private_types_in_public_api
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController passC = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<LoginBloc>().add(LoginLoadJsons());
  }

  @override
  Widget build(BuildContext context) {
    var colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surfaceContainerHighest,
      appBar: AppBar(
        backgroundColor: colors.onPrimaryFixedVariant,
        title: const Text(
          "INICIO DE SESIÓN",
          style: TextStyle(fontSize: 20),
        ),
        leading: const Icon(Icons.login),
      ),
      body: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginAccepted) {
            notifyActivationSuccess("Activación Completa", Colors.green, context);
          } else if (state is LoginDeclined) {
            notifyActivationFailure("Clave Incorrecta", Colors.redAccent, context);
          }
        },
        child: Padding(
          padding: EdgeInsets.only(
              top: (MediaQuery.of(context).size.height * 0.5) / 10),
          child: SizedBox(
            width: (MediaQuery.of(context).size.width * 9) / 10,
            height: (MediaQuery.of(context).size.height * 3.5) / 10,
            child: Stack(
              children: [
                Row(children: [
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: colors.tertiary,
                    child: Icon(
                      Icons.person,
                      color: colors.onTertiary,
                    ),
                  ),
                ]),
                Column(
                  children: [
                    const SizedBox(height: 7),
                    ListTile(
                      tileColor: colors.primary,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: colors.tertiary, width: 1.75),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      titleAlignment: ListTileTitleAlignment.titleHeight,
                      subtitle: BlocBuilder<LoginBloc, LoginState>(
                        builder: (context, state) {
                          String displayValue = '';
                          if (state is LoginLoaded) {
                            displayValue = state.value;
                          } else if (state is LoginError) {
                            displayValue = state.message;
                          }
                          return Column(
                            children: [
                              SizedBox(
                                height: (MediaQuery.of(context).size.height * 0.10) / 10,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: () => context.read<LoginBloc>().add(LoginCopyValue(displayValue)),
                                    icon: const Icon(Icons.copy_rounded),
                                    tooltip: "COPIAR",
                                  ),
                                  Text(
                                    displayValue,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontFamily: "Times new roman",
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: (MediaQuery.of(context).size.height * 0.35) / 10,
                              ),
                              TextFormField(
                                decoration: InputDecoration(
                                  icon: const Icon(Icons.text_fields_rounded),
                                  fillColor: colors.surface,
                                  labelText: "INTRODUZCA LA CLAVE",
                                  labelStyle: const TextStyle(fontSize: 10),
                                  filled: true,
                                  constraints: BoxConstraints.loose(const Size.fromHeight(35)),
                                  border: OutlineInputBorder(
                                    borderSide: BorderSide(color: colors.tertiary, width: 1.75),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                cursorColor: colors.tertiary,
                                controller: passC,
                                maxLength: null,
                                keyboardType: TextInputType.text,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.onPrimary,
                                ),
                                onEditingComplete: () {
                                  context.read<LoginBloc>().add(LoginCheckWord(passC.text));
                                },
                              ),
                              SizedBox(
                                height: (MediaQuery.of(context).size.height * 0.35) / 10,
                              ),
                              TextButton(
                                onPressed: () => context.read<LoginBloc>().add(LoginCheckWord(passC.text)),
                                style: buttonStyleWidget(colors),
                                child: const Text("INICIAR SESIÓN"),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}