import 'package:fielddesk/core/theme/app_colors.dart';
import 'package:fielddesk/featuer/presention/page/home_note_page.dart';
import 'package:fielddesk/featuer/presention/widget/custom_text_form_field.dart';
import 'package:fielddesk/services/auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthHomeNotePage extends StatefulWidget {
  const AuthHomeNotePage({super.key});

  @override
  State<AuthHomeNotePage> createState() =>
      _AuthHomeNotePageState();
}

class _AuthHomeNotePageState
    extends State<AuthHomeNotePage> {

  final emailConteoller = TextEditingController();
  final passwordConteoller = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool obscurePassword = true;
  bool login = true;

  Future<void> authenticate() async {
    if (isLoading) return;

    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = login
          ? await AuthSupa().login(
        emailConteoller.text.trim(),
        passwordConteoller.text,
      )
          : await AuthSupa().signUp(
        emailConteoller.text.trim(),
        passwordConteoller.text,
      );

      if (!mounted) return;

      if (response.session != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => HomeNotePage(),
          ),
              (route) => false,
        );
      }
      else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please confirm your email before signing in.',
            ),
          ),
        );

        setState(() {
          login = true;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }


  @override
  void dispose() {
    emailConteoller.dispose();
    passwordConteoller.dispose();
    super.dispose();
  }
  @override

  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 450,
            ),
            child: Form(
              key: formKey,
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 24.h,
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 35.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    login
                        ? 'Welcome\nback.'
                        : 'Create your\naccount.',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(
                      fontSize: 40.sp,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    login
                        ? 'Sign in to access your notes.'
                        : 'Start organizing your notes today.',
                    style: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 15.sp,
                    ),
                  ),
                  SizedBox(height: 40.h),
                  Text(
                    'Email address',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  CustomTextFormField(
                    controller: emailConteoller,
                    enabled: !isLoading,
                    hintText: 'example@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icon(Icons.email_outlined, size: 22.r),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }

                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(value.trim())) {
                        return 'Please enter a valid email';
                      }

                      return null;
                    },
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'Password',
                    style: TextStyle(
                      color: AppColors.textColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  CustomTextFormField(
                    controller: passwordConteoller,
                    enabled: !isLoading,
                    obscureText: obscurePassword,
                    hintText: 'Enter your password',

                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }

                      if (!login && value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }

                      return null;
                    },

                    prefixIcon: Icon(
                      Icons.lock_outline,
                      size: 22.r,
                    ),

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                  // Login / Sign Up
                  SizedBox(
                    height: 56.h,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : authenticate,

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),

                      child: isLoading
                          ? SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      ):Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(width: 24.w),

                          Text(
                            login ? 'Sign in' : 'Sign up',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 24.r,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 32.h),

                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade700,
                        ),
                      ),

                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                        ),
                        child: Text(
                          login
                              ? 'NEW HERE?'
                              : 'ALREADY REGISTERED?',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11.sp,
                            letterSpacing: 1,
                          ),
                        ),
                      ),

                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),

                  SizedBox(
                    height: 54.h,
                    child:
                    OutlinedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                        setState(() {
                          login = !login;
                        });
                      },

                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(
                          color: AppColors.primary,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),

                      child: Text(
                        login
                            ? 'Create an account'
                            : 'Back to sign in',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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