import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/widegts/image_picker.dart';

final _firebase = FirebaseAuth.instance;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();

  var _isLogin = true;
  var _enteredEmail = '';
  var _enteredPassword = '';
  var _userName = '';
  File? _selectedImage;
  var _isAuthenticated = false;

  void _submit() async {
    var _isValid = _form.currentState!.validate();

    if (!_isValid) {
      return;
    }

    _form.currentState!.save();
    try {
      setState(() {
        _isAuthenticated = true;
      });
      if (_isLogin) {
        final userCredential = await _firebase.signInWithEmailAndPassword(
            email: _enteredEmail, password: _enteredPassword);
      } else {
        final userCredential = await _firebase.createUserWithEmailAndPassword(
            email: _enteredEmail, password: _enteredPassword);

        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
          'username': _userName,
          'email': _enteredEmail,
        });
      }
    } on FirebaseAuthException catch (error) {
      if (error.code == 'email-already-in-use') {}
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message ?? 'authentication failed'),
        ),
      );
      setState(() {
        _isAuthenticated = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.only(
                  top: 10,
                  bottom: 5,
                  left: 15,
                  right: 15,
                ),
                width: 350,
                child: Image.asset('assets/images/chatIcon.png'),
              ),
              Card(
                  margin: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                          key: _form,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!_isLogin)
                                const UserImagePicker(
                                    // onPickedmage: (){}
                                    // (pickedImage) {
                                    // _selectedImage = pickedImage;
                                    // },
                                    ),
                              TextFormField(
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.all(10),
                                  labelText: 'Email Address',
                                ),
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                textCapitalization: TextCapitalization.none,
                                validator: (value) {
                                  if (value == null ||
                                      value.trim().isEmpty ||
                                      !value.contains('@')) {
                                    return 'please enter a valid email address';
                                  }
                                  return null;
                                },
                                onSaved: (newValue) {
                                  _enteredEmail = newValue!;
                                },
                              ),
                              if (!_isLogin)
                                TextFormField(
                                  decoration: const InputDecoration(
                                      labelText: 'UserName',
                                      contentPadding: EdgeInsets.all(10)),
                                  validator: (value) {
                                    if (value == null ||
                                        value.trim().length < 4 ||
                                        value.isEmpty) {
                                      return 'invalid name. name should be at least 4 characters';
                                    }
                                    return null;
                                  },
                                  onSaved: (newValue) {
                                    _userName = newValue!;
                                  },
                                ),
                              TextFormField(
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.all(10),
                                  labelText: 'Password',
                                ),
                                obscureText: true,
                                validator: (value) {
                                  if (value == null || value.length < 6) {
                                    return 'password should be at least 6 characters';
                                  }
                                  return null;
                                },
                                onSaved: (newValue) {
                                  _enteredPassword = newValue!;
                                },
                              ),
                              const SizedBox(
                                height: 20,
                              ),
                              if (_isAuthenticated)
                                const CircularProgressIndicator(),
                              if (!_isAuthenticated)
                                ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer),
                                    onPressed: _submit,
                                    child: Text(_isLogin ? 'login' : 'Signup')),
                              if (!_isAuthenticated)
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _isLogin = _isLogin ? false : true;
                                    });
                                  },
                                  child: Text(_isLogin
                                      ? 'Crate Account'
                                      : 'I already have an account'),
                                ),
                            ],
                          )),
                    ),
                  ))
            ],
          ),
        ),
      ),
    );
  }
}
