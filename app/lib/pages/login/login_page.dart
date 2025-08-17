import 'package:app/components/snackbar_manager.dart';
import 'package:app/pages/login/login_page_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sign_in_button/sign_in_button.dart';

class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final passwordFocusNode = useFocusNode();

    final loginState = ref.watch(loginPageControllerProvider);
    final loginController = ref.read(loginPageControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(loginState.isSignUp ? 'Sign Up' : 'Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(passwordFocusNode),
                    validator: loginController.validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passwordController,
                    focusNode: passwordFocusNode,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                    obscureText: true,
                    onTapOutside: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    textInputAction: TextInputAction.done,
                    validator: loginController.validatePassword,
                  ),
                  const SizedBox(height: 24),
                  if (loginState.isLoading)
                    const CircularProgressIndicator()
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final email = emailController.text.trim();
                            final password = passwordController.text.trim();

                            final success = await loginController.handleAuth(
                              email,
                              password,
                            );

                            if (!success) {
                              final message = loginState.isSignUp
                                  ? 'Sign up failed. Please try again.'
                                  : 'Login failed. Please check your credentials.';
                              SnackBarManager.showError(message: message);
                            }
                          }
                        },
                        child: Text(loginState.isSignUp ? 'Sign Up' : 'Login'),
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Divider(height: 32, thickness: 1),
                  const Text(
                    'OR',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: SignInButton(
                      Buttons.google,
                      text: 'Continue with Google',
                      onPressed: loginState.isLoading
                          ? () {}
                          : () async {
                              final success = await loginController
                                  .signInWithGoogle();
                              if (!success) {
                                SnackBarManager.showError(
                                  message:
                                      'Google sign in failed. Please try again.',
                                );
                              }
                            },
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      loginController.toggleSignUpMode();
                    },
                    child: Text(
                      loginState.isSignUp
                          ? 'Already have an account? Login'
                          : "Don't have an account? Sign Up",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
